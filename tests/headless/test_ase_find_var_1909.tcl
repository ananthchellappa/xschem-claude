# tests/headless/test_ase_find_var_1909.tcl -- ASE-L, Find in design and Find
# next (issue 1909).
#
# The user, 2026-12-04: "in ASE-L, right-click on a variable in the Design
# Variables pane and pick "Find in design" (currently we only have Add, Edit,
# Delete) and, next thing, the schematic (if it's not open, it will be opened -
# like Session > Design Window) and Xschem will descend to necessary level and
# select the element containing this variable (the first of them). If user
# leaves this one selected, she may, then, in ASE-L, right click on same
# variable, and choose "Find next" (normally greyed out) and she will be taken
# to next one". And, the same evening: "let's add support for : netlist does
# contain it (through a symbol's default, for example)".
#
# Spec     doc/claude/specs/ase_l.md, "Find in design"
# Issue    doc/claude/issues/1909-*.md
# Code     src/spice_netlist.c hier_instances(), hier_instances_expands(),
#          hier_sel_park(), hier_sel_unpark(), selection_park(),
#          selection_unpark(); src/scheduler.c the `hier_instances`,
#          `window_selection`, `selection_park`, `selection_unpark` branches and
#          `netlist -internal`; src/ase_window.tcl ase::ui::var_find and the
#          var_find_* procs, ase::ui::pane_ctx_prepare
#
# Bands (both arms):
#   W   a whole word: not inside an identifier, not a unit letter, not a key
#   U   one instance: on itself, through its symbol's template, through its
#       symbol's format; the cases that are not a use
#   E   the engine: what `xschem hier_instances` lists and where it descends
#   P   the promise, a row for each word of "the window is as it was", on both
#       undo engines
#   R   the Redo history across the command, read on the SHEET, both engines
#   D   `xschem selection_park` and `xschem selection_unpark`
#   O   the uses of the fixture in Find's order
#   N   the netlist's text: the lines that name a variable, and their instances
#   S   `xschem window_selection`
#   V   a vector instance on the way: entered through its first element
# Bands (display arm; a `skip:` line each without a display):
#   A   Find's netlist raises no dialog
#   M   the menus: their entries, the right-click that selects, what is greyed
#   F   Find and Find next in a real design window
#   X   the netlist is asked: the outcomes, and a row for each word of "the
#       design window is where it was", read after a redraw
#   G   what Find refuses, and the state of two sessions
#
# REGISTERED IN BOTH LISTS: bands M, F, X and G need a display.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_ase_find_var_1909
#   tests/headless/run_suites.sh test_ase_find_var_1909

source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
set ::abortnames {}
proc group {name script} {
    if {[catch {uplevel 1 $script} e]} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        lappend ::abortnames $name
        incr ::fail
    }
}

set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch ase_find_var_1909]
test_sim_registry_isolate

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rfile {p} { set f [open $p r]; set t [read $f]; close $f; return $t }

# =============================================================================
# THE FIXTURE: a library `colib` in the scratch folder, and a second one,
# `colib2`, in a folder of its own, for the block inside the block (so the walk
# ends in another directory than the one it started in)
#   tb    R1 value=wn, R2 value=10u m=2, R3 value=two m=two, R4 value=wnx,
#         x1 and x2 (blk, used twice), xp (a spice_primitive block), xq (a
#         spice_stop block), Rd (rdef: no value of its own), Rd2 (rdef, with
#         its own value), Rf (rfmt), Rt (rtcl: its format is evaluated), CODE (a
#         code block), l1 a net label called labv; the sheet's own netlist
#         property names nlonly
#         x3 (blk2, a second kind of block, last on the sheet)
#   blk   R1 value='2*wn', xs (sub, block inside block), R3 value=1k
#   sub   R1 value='wsub*2', R2 value=wn, R3 value=ord
#   blk2  R1 value=ord
#   prim, stop   one resistor each, which a netlist never writes
# Symbols: rdef's TEMPLATE names rdefv; rfmt's FORMAT names rfmtv; rtcl's
# format is `tcleval(... $::fx1909_val)`, so only the netlist holds nlinst;
# sub's template gives its parameter ws the default wsubdef.
# =============================================================================
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set LIC "*\n* TOP LICENCE TEXT\n*\n"
proc fx_sym {file type format template {extra {}}} {
    set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
    append t "K {type=$type\nformat=\"$format\"\ntemplate=\"$template\"$extra}\n"
    append t "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
    append t "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
    append t "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
    wfile [file join $::scratch $file] $t
}
fx_sym blk.sym  subcircuit {@name @pinlist @symname} {name=x1}
file mkdir [file join $scratch lib2]
fx_sym lib2/sub.sym  subcircuit {@name @pinlist @symname ws=@ws} {name=x1 ws=wsubdef}
fx_sym blk2.sym subcircuit {@name @pinlist @symname} {name=x1}
fx_sym prim.sym subcircuit {@name @pinlist @symname} {name=x1} "\nspice_primitive=true"
fx_sym stop.sym subcircuit {@name @pinlist @symname} {name=x1} "\nspice_stop=true"
fx_sym rdef.sym resistor   {@name @pinlist @value} {name=R1 value=rdefv}
fx_sym rfmt.sym resistor   {@name @pinlist rfmtv} {name=R1} "\nlvs_format=\"@name @pinlist lvsv\""
fx_sym rtcl.sym resistor   {tcleval(@name @pinlist $::fx1909_val)} {name=R1}
set ::fx1909_val nlinst

set pins "C {devices/iopin} -100 0 0 0 {name=p1 lab=A}\nC {devices/iopin} -100 40 0 0 {name=p2 lab=B}"
wfile [file join $scratch lib2 sub.sch] "$head
$pins
C {devices/res} 100 0 0 0 {name=R1 value='wsub*2'}
C {devices/res} 200 0 0 0 {name=R2 value=wn}
C {devices/res} 300 0 0 0 {name=R3 value=ord}"
wfile [file join $scratch blk2.sch] "$head
$pins
C {devices/res} 100 0 0 0 {name=R1 value=ord}"
wfile [file join $scratch blk.sch] "$head
$pins
C {devices/res} 100 0 0 0 {name=R1 value='2*wn'}
C {colib2/sub.sym} 300 0 0 0 {name=xs}
C {devices/res} 500 0 0 0 {name=R3 value=1k}"
wfile [file join $scratch prim.sch] "$head
$pins
C {devices/res} 100 0 0 0 {name=R1 value=hidden1}"
wfile [file join $scratch stop.sch] "$head
$pins
C {devices/res} 100 0 0 0 {name=R1 value=hidden2}"
set tbhead "v {xschem version=3.4.8RC file_version=1.3\n$LIC}\nG {}\nK {}\nV {}\nS {.param zz='2*nlonly'}\nF {}\nE {}"
wfile [file join $scratch tb.sch] "$tbhead
N -300 -200 -200 -200 {}
C {devices/lab_pin} -300 -200 0 0 {name=l1 lab=labv}
C {devices/res} 0 0 0 0 {name=R1 value=wn}
C {devices/res} 100 0 0 0 {name=R2 value=10u m=2}
C {devices/res} 200 0 0 0 {name=R3 value=two m=two}
C {devices/res} 300 0 0 0 {name=R4 value=wnx}
C {colib/blk.sym} 0 200 0 0 {name=x1}
C {colib/blk.sym} 200 200 0 0 {name=x2}
C {colib/prim.sym} 400 200 0 0 {name=xp}
C {colib/stop.sym} 600 200 0 0 {name=xq}
C {colib/rdef.sym} 0 400 0 0 {name=Rd}
C {colib/rdef.sym} 200 400 0 0 {name=Rd2 value=5k}
C {colib/rfmt.sym} 400 400 0 0 {name=Rf}
C {colib/rtcl.sym} 600 400 0 0 {name=Rt}
C {devices/code} 0 600 0 0 {name=CODE only_toplevel=false value=\".param cb='3*codev'\"}
C {colib/blk2.sym} 800 200 0 0 {name=x3}"
# a design with a vector instance, for band V
wfile [file join $scratch tbv.sch] "$head
C {devices/res} 0 0 0 0 {name=R1 value=1k}
C {colib/blk2.sym} 0 200 0 0 {name=xv\[1:0\]}"
# a design with a block whose schematic file is not there, for the alert row
fx_sym nosch.sym subcircuit {@name @pinlist @symname} {name=x1}
wfile [file join $scratch tbn.sch] "$head
C {devices/res} 0 0 0 0 {name=R1 value=1k}
C {colib/nosch.sym} 0 200 0 0 {name=xn}"
# a second design, for a second session
wfile [file join $scratch tb2.sch] "$head
C {devices/res} 0 0 0 0 {name=RA value=wn}
C {devices/res} 100 0 0 0 {name=RB value='wn/2'}"

set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $scratch"
puts $f "DEFINE colib2 [file join $scratch lib2]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set TOP [file join $scratch tb.sch]
set BLK [file join $scratch blk.sch]
set SUB [file join $scratch lib2 sub.sch]

# an instance row of the engine's answer by name, and one field of it
proc hrow {hier file name} {
    foreach e $hier {
        if {[file normalize [lindex $e 0]] ne [file normalize $file]} { continue }
        foreach i [lindex $e 1] { if {[lindex $i 0] eq $name} { return $i } }
    }
    return {}
}
proc hfiles {hier} { return [lmap e $hier {file tail [lindex $e 0]}] }

# =============================================================================
# W -- A WHOLE WORD
# =============================================================================
group W {
    foreach {text name nokey exp what} {
        {wn}            wn 0 1 {the word alone}
        {2*wn}          wn 0 1 {in an expression}
        {'wn+1'}        wn 0 1 {quoted}
        {{wn}}          wn 0 1 {in braces}
        {wnx}           wn 0 0 {the head of a longer identifier}
        {awn}           wn 0 0 {the tail of a longer identifier}
        {w_n wn2 _wn}   wn 0 0 {three longer identifiers}
        {W=WN}          wn 0 1 {another letter case}
        {10u}           u  0 0 {the unit letter of a number}
        {2.5m}          m  0 0 {the unit letter after a fraction}
        {1.u}           u  0 0 {the unit letter after a dot}
        {'u*2'}         u  0 1 {the same letter as a name}
        {@wn}           wn 0 0 {a token reference}
        {$wn}           wn 0 0 {a Tcl variable}
        {w=@w m=wn}     wn 1 1 {a format: the value side}
        {wn=@w}         wn 1 0 {a format: the key in front of the =}
        {wn = 3}        wn 1 0 {a key with blanks before the =}
        {wn==3}         wn 1 1 {a comparison is not a key}
        {wn=3}          wn 0 1 {the key counts where keys are not excluded}
        {a.b(wn)}       wn 0 1 {inside a call}
        {}              wn 0 0 {an empty text}
        {wn}            {} 0 0 {an empty name}
    } {
        check "W $what: `$name` in `$text`" [ase::ui::var_find_word $text $name $nokey] $exp
    }
    check "W the format refers to a token: whole, not a longer one" \
        [list [ase::ui::var_find_format_refs {@name @pinlist @w} w] \
              [ase::ui::var_find_format_refs {@name @pinlist @wn} w] \
              [ase::ui::var_find_format_refs {l=@l w=@w@m} w] \
              [ase::ui::var_find_format_refs {} w]] {1 0 1 0}
}

# =============================================================================
# U -- ONE INSTANCE
# rows are {name symbol type subfile attributes template format}
# =============================================================================
group U {
    set F {@name @pinlist @value w=@w}
    check "U on the instance: the attribute that names it" \
        [ase::ui::var_find_inst_use wn [list M1 n.sym nmos {} {name=M1 w=wn l=1u} {name=M1 w=1u l=1u} $F]] {inst w}
    check "U two attributes of one instance are one use, naming both" \
        [ase::ui::var_find_inst_use two [list R3 r.sym resistor {} {name=R3 value=two m=two} {name=R1 value=1k m=1} $F]] \
        {inst {value m}}
    check "U the instance's own name is not a use" \
        [ase::ui::var_find_inst_use wn [list wn n.sym nmos {} {name=wn w=1u} {name=M1 w=1u} $F]] {}
    check "U a net label's name is not a use" \
        [ase::ui::var_find_inst_use wn [list l1 lab_pin.sym label {} {name=l1 lab=wn} {name=l1 lab=xxx} {}]] {}
    check "U a code block's text is a use" \
        [ase::ui::var_find_inst_use codev [list CODE code.sym netlist_commands {} \
            "name=CODE only_toplevel=false value=\".param cb='3*codev'\"" {name=s1 value=blabla} {}]] {inst value}
    check "U the template's default, when the instance has no such attribute and the format writes it" \
        [ase::ui::var_find_inst_use wn [list M1 n.sym nmos {} {name=M1 l=1u} {name=M1 w=wn l=1u} $F]] {template w}
    check "U not when the instance carries its own value" \
        [ase::ui::var_find_inst_use wn [list M1 n.sym nmos {} {name=M1 w=2u} {name=M1 w=wn} $F]] {}
    check "U not when the format never writes that token" \
        [ase::ui::var_find_inst_use wn [list M1 n.sym nmos {} {name=M1} {name=M1 q=wn} $F]] {}
    check "U an expanded subcircuit: the template is the .subckt line's defaults, format or not" \
        [ase::ui::var_find_inst_use wn [list x1 b.sym subcircuit /x/b.sch {name=x1} {name=x1 q=wn} {@name @pinlist @symname}]] \
        {template q}
    check "U an expanded subcircuit that passes its own value: not a use" \
        [ase::ui::var_find_inst_use wn [list x1 b.sym subcircuit /x/b.sch {name=x1 q=3} {name=x1 q=wn} {@name @pinlist @symname q=@q}]] {}
    check "U an expanded subcircuit whose own value never reaches the deck: the default stands" \
        [ase::ui::var_find_inst_use wn [list x1 b.sym subcircuit /x/b.sch {name=x1 q=3} {name=x1 q=wn} {@name @pinlist @symname}]] \
        {template q}
    check "U the format itself" \
        [ase::ui::var_find_inst_use rfmtv [list Rf rfmt.sym resistor {} {name=Rf} {name=R1} {@name @pinlist rfmtv}]] {format {}}
    check "U a format's key and its token reference are not the variable" \
        [ase::ui::var_find_inst_use w [list M1 n.sym nmos {} {name=M1} {name=M1} {@name @pinlist w=@w}]] {}
    check "U on the instance wins over its symbol" \
        [ase::ui::var_find_inst_use wn [list M1 n.sym nmos {} {name=M1 l=wn} {name=M1 w=wn} {@name w=@w l=@l wn}]] {inst l}
    check "U a prefix of another variable is not that variable" \
        [ase::ui::var_find_inst_use w [list M1 n.sym nmos {} {name=M1 w=wn} {name=M1 w=wn} $F]] {}
    # the attributes that NAME a thing (the driver's choice, issue 1909)
    check "U a variable `x` is not used by a device because it carries spiceprefix=X" \
        [ase::ui::var_find_inst_use x [list M1 n.sym nmos {} {name=M1 w=1u spiceprefix=X} {name=M1 w=1u spiceprefix=X} {@spiceprefix@name @pinlist w=@w}]] {}
    check "U the attributes that name a thing and give no value: each, on the instance" \
        [lmap a [ase::ui::var_find_naming] {
            ase::ui::var_find_inst_use zv [list I1 s.sym nmos {} "name=I1 $a=zv" {name=I1} {@name @pinlist}]
        }] {{} {} {} {} {} {} {} {} {}}
    check "U and each in the symbol's template, also on a subcircuit the deck expands" \
        [lmap a [ase::ui::var_find_naming] {
            ase::ui::var_find_inst_use zv [list x1 b.sym subcircuit /x/b.sch {name=x1} "name=x1 $a=zv" "@name @pinlist @symname @$a"]
        }] {{} {} {} {} {} {} {} {} {}}
    check "U the list is the nine the rule names" \
        [ase::ui::var_find_naming] {name lab spiceprefix model schematic symname footprint device type}
    check "U the verifier's cases: model=nfet, footprint=TRUE, schematic=colib/alt2.sch" \
        [list [ase::ui::var_find_inst_use nfet [list M1 n.sym nmos {} {name=M1 model=nfet w=1u} {name=M1 model=nfet} {@name @pinlist @model w=@w}]] \
              [ase::ui::var_find_inst_use true [list U1 u.sym ic {} {name=U1 footprint=TRUE} {name=U1} {@name @pinlist}]] \
              [ase::ui::var_find_inst_use alt2 [list x9 b.sym subcircuit /x/alt2.sch {name=x9 schematic=colib/alt2.sch} {name=x1} {@name @pinlist @symname}]] \
              [ase::ui::var_find_inst_use colib [list x9 b.sym subcircuit /x/alt2.sch {name=x9 schematic=colib/alt2.sch} {name=x1} {@name @pinlist @symname}]]] \
        {{} {} {} {}}
    check "U an attribute beside a naming one still counts" \
        [ase::ui::var_find_inst_use x [list M1 n.sym nmos {} {name=M1 w=x spiceprefix=X} {name=M1 w=1u spiceprefix=X} {@spiceprefix@name @pinlist w=@w}]] {inst w}
    # an attribute the format writes as a NODE of a subcircuit call names a net
    set FN {@name @pinlist @VCCPIN @VSSPIN @symname w=@w m=@m}
    check "U a supply net given on an attribute (VCCPIN=VCC, a node before @symname) is not a use of a variable VCC" \
        [ase::ui::var_find_inst_use VCC [list x3 inv.sym subcircuit /x/inv.sch {name=x3 VCCPIN=VCC VSSPIN=VSS w=1 m=1} {name=x1 VCCPIN=VCC VSSPIN=VSS w=1 m=1} $FN]] {}
    check "U nor is the symbol's default for that node, when the instance does not carry it" \
        [ase::ui::var_find_inst_use VCC [list x8 inv.sym subcircuit /x/inv.sch {name=x8 w=1 m=1} {name=x1 VCCPIN=VCC VSSPIN=VSS w=1 m=1} $FN]] {}
    check "U a parameter of the same instance that holds the variable is still a use, and names the parameter alone" \
        [ase::ui::var_find_inst_use VCC [list x3 inv.sym subcircuit /x/inv.sch {name=x3 VCCPIN=VCC VSSPIN=VSS w='2*VCC' m=1} {name=x1 VCCPIN=VCC VSSPIN=VSS w=1 m=1} $FN]] {inst w}
    check "U the nodes of a format: bare tokens before @symname; not the name, the pins, a parameter, nor anything behind @symname" \
        [list [ase::ui::var_find_node_tokens $FN] \
              [ase::ui::var_find_node_tokens {@spiceprefix@name @@A @@Y @VCCPIN @symname @extra w=@w}] \
              [ase::ui::var_find_node_tokens {@name @pinlist @value}] \
              [ase::ui::var_find_node_tokens {@name @pinlist @symname}] [ase::ui::var_find_node_tokens {}]] \
        {{VCCPIN VSSPIN} VCCPIN {} {} {}}
    check "U on a device that is no subcircuit call a bare token is its value: a source's value still counts" \
        [ase::ui::var_find_inst_use VCC [list V2 vsource.sym voltage_source {} "name=V2 value=\"dc 'VCC'\"" {name=V1 value=3} {@name @pinlist @value}]] {inst value}
    # a comment line of a code block
    set cb "name=CODE only_toplevel=false value=\".param a=1\n* cmv is only talked about here\n   \t* and here, cmv, behind blanks\n.param b='2*cbv'\""
    check "U a comment line of a code block (first character that is not a blank is `*`) does not count; its other lines do" \
        [list [ase::ui::var_find_inst_use cmv [list CODE code.sym netlist_commands {} $cb {name=s1 value=blabla} {}]] \
              [ase::ui::var_find_inst_use cbv [list CODE code.sym netlist_commands {} $cb {name=s1 value=blabla} {}]]] \
        {{} {inst value}}
    check "U on a device that is no code block, a line of a value that starts with `*` is the rest of an expression" \
        [ase::ui::var_find_inst_use mv [list R1 r.sym resistor {} "name=R1 value=\"'2\n*mv'\"" {name=R1 value=1k} {@name @pinlist @value}]] {inst value}
    check "U the code block's text without its comment lines" \
        [ase::ui::var_find_code_text "a\n*b\n \t* c\nd*e"] "a\nd*e"
}

# =============================================================================
# E -- THE ENGINE
# =============================================================================
group E {
    xschem load $TOP
    set H [xschem hier_instances]
    check "E one element per schematic, the sheet shown first, each once (the block used twice too)" \
        [hfiles $H] {tb.sch blk.sch blk2.sch sub.sch}
    check "E it goes where a SPICE netlist expands a subcircuit: not into a spice_primitive, not through spice_stop" \
        [list [lindex [hrow $H $TOP x1] 3] [lindex [hrow $H $TOP x2] 3] \
              [lindex [hrow $H $TOP xp] 3] [lindex [hrow $H $TOP xq] 3] [lindex [hrow $H $BLK xs] 3]] \
        [list $BLK $BLK {} {} $SUB]
    check "E the instances of a sheet in their order" \
        [lmap i [lindex [lindex $H 0] 1] {lindex $i 0}] {l1 R1 R2 R3 R4 x1 x2 xp xq Rd Rd2 Rf Rt CODE x3}
    check "E a row: name, symbol, type, no sheet, its attributes" \
        [lrange [hrow $H $TOP R3] 0 4] {R3 devices/res resistor {} {name=R3 value=two m=two}}
    check "E a row carries its symbol's template and the SPICE format the netlister writes it through" \
        [lrange [hrow $H $TOP Rd] 5 6] {{name=R1 value=rdefv} {@name @pinlist @value}}
    check "E a format that is evaluated is given as it is written" \
        [lindex [hrow $H $TOP Rt] 6] {tcleval(@name @pinlist $::fx1909_val)}
    set ::lvs_netlist 1
    set flvs [lindex [hrow [xschem hier_instances] $TOP Rf] 6]
    set ::lvs_netlist 0
    check "E the format is the one a netlist would be written through now: the LVS one in an LVS run, the plain one after" \
        [list $flvs [lindex [hrow [xschem hier_instances] $TOP Rf] 6]] {{@name @pinlist lvsv} {@name @pinlist rfmtv}}
    check "E every row has the seven fields" \
        [lsort -unique [lmap e $H {lsort -unique [lmap i [lindex $e 1] {llength $i}]}]] 7
    check "E the top file given, and it is the sheet shown: the same answer" \
        [expr {[xschem hier_instances $TOP] eq $H}] 1
    # an edit that is not saved counts
    xschem setprop instance R4 value wn
    check "E the sheet shown is read from memory: an edit that is not saved counts" \
        [list [lindex [hrow [xschem hier_instances] $TOP R4] 4] \
              [expr {[string first {value=wnx} [rfile $TOP]] >= 0}]] {{name=R4 value=wn} 1}
    xschem load $TOP
    # standing on a lower sheet
    xschem descend -inst x2
    set HL [xschem hier_instances]
    check "E on a lower sheet, no top given: that sheet and what is under it" [hfiles $HL] {blk.sch sub.sch}
    set HT [xschem hier_instances $TOP]
    check "E on a lower sheet, the top given: the sheet shown, then the top, then the rest, each once" \
        [hfiles $HT] {blk.sch tb.sch sub.sch blk2.sch}
    check "E the window still stands where it stood" \
        [list [xschem get currsch] [file tail [xschem get schname]] [xschem get sch_path]] {1 blk.sch .x2.}
    xschem go_back
    xschem set semaphore 1
    set r [catch {xschem hier_instances} e]
    xschem set semaphore 0
    check "E a busy window refuses, and says what to do" \
        [list $r [string match {*busy*ask again*} $e]] {1 1}
    # a placement riding the pointer: the walk would bake it into the sheet
    set n0 [xschem get instances]
    xschem place_symbol devices/res
    set r [catch {xschem hier_instances} e]
    set n1 [xschem get instances]
    xschem abort_operation
    check "E with a placement under way it refuses and says how to end it; the placement is still the user's to cancel" \
        [list $r [string match {*placement*press Esc, then ask again} $e] [expr {$n1 - $n0}] [expr {[xschem get instances] - $n0}] \
              [catch {xschem hier_instances}]] {1 1 1 0 0}
    # a top that is no readable schematic file: an error that names it
    set st0 [list [xschem get currsch] [xschem get schname] [xschem get instances]]
    set out {}
    foreach {t why} [list [file join $scratch blk.sym] {it is a symbol} $scratch {it is a directory} \
                          [file join $scratch nosuch.sch] {there is no such file}] {
        set r [catch {xschem hier_instances $t} e]
        lappend out [list $r [string match "*the top '$t' is not a readable schematic file ($why); give the schematic file*" $e]]
    }
    check "E a top that is a symbol, a directory or no file at all: an error that names it and says why" $out {{1 1} {1 1} {1 1}}
    check "E and the window is where it was after the three refusals" \
        [list [xschem get currsch] [xschem get schname] [xschem get instances]] $st0
    # the sheet shown under another spelling is the sheet shown: once, from memory
    set alt [file join $scratch lib2 .. tb.sch]
    set lnk [file join $scratch tblink.sch]
    file delete -force $lnk
    set haslink [expr {![catch {file link -symbolic $lnk $TOP}]}]
    xschem setprop instance R4 value wn
    set Ha [xschem hier_instances $alt]
    check "E the top spelled with a `..` on the way is the sheet shown: listed once, as it is in memory" \
        [list [hfiles $Ha] [lindex [hrow $Ha $TOP R4] 4]] {{tb.sch blk.sch blk2.sch sub.sch} {name=R4 value=wn}}
    if {$haslink} {
        set Hl [xschem hier_instances $lnk]
        check "E the top given through a symbolic link is the sheet shown too" \
            [list [hfiles $Hl] [lindex [hrow $Hl $TOP R4] 4]] {{tb.sch blk.sch blk2.sch sub.sch} {name=R4 value=wn}}
    } else {
        puts "skip: E the top given through a symbolic link (this file system makes none)"
    }
    file delete -force $lnk
    xschem load $TOP
}

# =============================================================================
# P -- THE PROMISE: THE WINDOW IS AS IT WAS (both undo engines)
# =============================================================================
proc p_state {} {
    set copy [file join $::scratch p_copy.sch]
    file delete -force $copy
    xschem fluid_trace write $copy
    set objs [rfile $copy]
    file delete -force $copy
    set title {}
    if {[info exists ::has_x] && [info commands wm] ne {}} { catch {set title [wm title .]} }
    return [dict create \
        objects $objs \
        modified [xschem get modified] \
        title $title \
        level [list [xschem get currsch] [xschem get sch_path] [xschem get schname] [xschem get current_name] [xschem get current_dirname]] \
        zoom [list [xschem get zoom] [xschem get xorigin] [xschem get yorigin]] \
        hilights [xschem hilight_snapshot] \
        markers [xschem pin_marker list] \
        readonly [xschem get readonly] \
        selection [list [xschem get lastsel] [xschem selection] [xschem selected_set] [xschem selected_wire] [xschem get first_sel]] \
        draws [xschem get drawcount] \
        symbols [xschem get symbols] \
        header [xschem get header_text] \
        format [xschem get netlist_format_attr] \
        filetime [regexp -all {Warning} [xschem check_symbols]]]
}
foreach eng {disk memory} {
    group P-$eng {
        xschem load $TOP
        xschem undo_type $eng
        set w0 [xschem get wires]
        # the user's two last edits, not saved
        xschem wire 0 800 100 800
        xschem wire 0 840 100 840
        xschem hilight_netname labv
        xschem pin_marker add R1 0
        xschem unselect_all
        xschem select instance 2
        xschem select wire 0
        xschem select pin 1 0
        xschem zoom_box -50 -50 450 300
        if {[info exists ::has_x]} { update }
        # another format attribute chosen since the last netlist of this window
        set fmt0 [xschem get format]
        xschem set format fx1909_fmt
        set a [p_state]
        set H [xschem hier_instances]
        set b [p_state]
        xschem set format [expr {$fmt0 eq {<NULL>} ? {} : $fmt0}]
        check "P $eng fixture: two unsaved edits, a selection of an instance, a wire and a pin of another instance, a highlight, a marker, a view that is not the whole sheet" \
            [list [expr {[xschem get wires] - $w0}] [dict get $a modified] [lindex [dict get $a selection] 0] \
                  [lsort [lmap r [lindex [dict get $a selection] 1] {lindex $r 0}]] \
                  [expr {[llength [dict get $a markers]] > 0}] [expr {[xschem get hilight_nets] > 0}] [llength $H]] \
            {2 1 3 {instance pin wire} 1 1 4}
        check "P $eng the sheet's objects, the unsaved edits with them" \
            [expr {[dict get $a objects] eq [dict get $b objects]}] 1
        check "P $eng the modified flag" [dict get $b modified] [dict get $a modified]
        if {[dict get $a title] ne {}} {
            check "P $eng the title" [dict get $b title] [dict get $a title]
        } else {
            puts "skip: P $eng the title (no display: there is no window title to read)"
        }
        check "P $eng the hierarchy level, the path and the sheet's names" [dict get $b level] [dict get $a level]
        check "P $eng the zoom and the origin" [dict get $b zoom] [dict get $a zoom]
        check "P $eng the highlights" [expr {[dict get $a hilights] eq [dict get $b hilights]}] 1
        check "P $eng the pin markers" [dict get $b markers] [dict get $a markers]
        check "P $eng the read-only flag (off)" [dict get $b readonly] [dict get $a readonly]
        check "P $eng the selection: how many, each selected object with its id (the instance, the wire, the pin), which was first" \
            [dict get $b selection] [dict get $a selection]
        if {[info exists ::has_x]} {
            check "P $eng nothing was drawn" [dict get $b draws] [dict get $a draws]
        } else {
            puts "skip: P $eng nothing was drawn (no display: nothing is ever drawn, the count cannot move)"
        }
        check "P $eng the symbols in memory" [dict get $b symbols] [dict get $a symbols]
        check "P $eng the header text of the sheet (its licence lines)" \
            [list [string match "*TOP LICENCE TEXT*" [dict get $a header]] [expr {[dict get $b header] eq [dict get $a header]}]] {1 1}
        check "P $eng the format attribute the last netlist was written through, though another one is chosen now" \
            [list [dict get $b format] [expr {[dict get $a format] ne {fx1909_fmt}}]] [list [dict get $a format] 1]
        check "P $eng the time the file was read at: no symbol is called newer than the sheet, before or after" \
            [list [dict get $a filetime] [dict get $b filetime]] {0 0}
        # the undo history: an undo undoes the user's last edit
        xschem undo
        check "P $eng an undo after it undoes the user's LAST edit" [expr {[xschem get wires] - $w0}] 1
        xschem undo
        check "P $eng and the next undo the one before" [expr {[xschem get wires] - $w0}] 0
        xschem redo
        check "P $eng and a redo brings one back" [expr {[xschem get wires] - $w0}] 1
        # read-only: the flag set, asked again
        xschem set readonly 1
        set z0 [list [xschem get zoom] [xschem get xorigin] [xschem get yorigin]]
        xschem hier_instances
        check "P $eng the read-only flag (on), and the view once more" \
            [list [xschem get readonly] [expr {[list [xschem get zoom] [xschem get xorigin] [xschem get yorigin]] eq $z0}]] {1 1}
        xschem set readonly 0
        # a script that left undo switched off: the walk's own save and restore
        # still work (the undo shield), and the switch is as the script left it
        set o0 [dict get [p_state] objects]
        xschem set no_undo 1
        set hn [llength [xschem hier_instances]]
        xschem set no_undo 0
        check "P $eng with undo switched off by a script the whole hierarchy is still read and the sheet still comes back" \
            [list $hn [expr {[dict get [p_state] objects] eq $o0}] [file tail [xschem get schname]] [xschem get currsch]] {4 1 tb.sch 0}
        # a second call changes nothing either (the walk leaves no residue)
        set c [p_state]
        xschem hier_instances
        xschem hier_instances
        set d [p_state]
        check "P $eng asked twice more: objects, level, zoom, selection, highlights as they were" \
            [lmap k {objects level zoom selection hilights modified} {expr {[dict get $c $k] eq [dict get $d $k]}}] \
            {1 1 1 1 1 1}
        # The walk this command is built on. Until issue 1916 it was the control
        # here: `xschem list_hierarchy` moved the view, dropped the selection and
        # left the window in the last sheet's directory. It leaves them now
        # (tests/headless/test_walks_leave_window_1916.tcl holds each word, and
        # was red on the build before); this row holds that the two walks agree.
        xschem zoom_box -50 -50 450 300
        set z1 [list [xschem get zoom] [xschem get xorigin] [xschem get yorigin]]
        set d1 [xschem get current_dirname]
        xschem select instance 2
        set s1 [xschem get lastsel]
        xschem list_hierarchy
        check "P $eng `xschem list_hierarchy`, the same walk, leaves the view, the selection and the sheet's directory too (issue 1916); the time the file was read at it keeps (issue 1913)" \
            [list [expr {[list [xschem get zoom] [xschem get xorigin] [xschem get yorigin]] eq $z1}] \
                  [expr {$s1 > 0 && [xschem get lastsel] == $s1}] [expr {[xschem get current_dirname] eq $d1}] \
                  [expr {[regexp -all {Warning} [xschem check_symbols]] > 0}]] {1 1 1 0}
        xschem undo_type disk
    }
}

# =============================================================================
# R -- THE REDO HISTORY ACROSS THE COMMAND, READ ON THE SHEET (both engines)
# =============================================================================
proc r_sheet {} {
    set copy [file join $::scratch r_copy.sch]
    file delete -force $copy
    xschem fluid_trace write $copy
    set t [rfile $copy]
    file delete -force $copy
    return $t
}
foreach eng {disk memory} {
    group R-$eng {
        xschem load $TOP
        xschem undo_type $eng
        set s0 [r_sheet]
        xschem wire 0 800 100 800
        set s1 [r_sheet]
        xschem wire 0 840 100 840
        set s2 [r_sheet]
        check "R $eng fixture: three different sheets (the file, one edit, two edits)" \
            [list [expr {$s0 ne $s1}] [expr {$s1 ne $s2}] [expr {$s0 ne $s2}]] {1 1 1}
        # one undone edit
        xschem undo
        set u1 [expr {[r_sheet] eq $s1}]
        xschem hier_instances
        set k1 [expr {[r_sheet] eq $s1}]
        xschem redo
        check "R $eng one edit undone, the command, Redo: the sheet with the second edit is back" \
            [list $u1 $k1 [expr {[r_sheet] eq $s2}]] {1 1 1}
        xschem redo
        check "R $eng and a Redo more does nothing" [expr {[r_sheet] eq $s2}] 1
        # two undone edits
        xschem undo ; xschem undo
        set u0 [expr {[r_sheet] eq $s0}]
        xschem hier_instances
        xschem hier_instances
        set r {}
        xschem redo ; lappend r [expr {[r_sheet] eq $s1}]
        xschem redo ; lappend r [expr {[r_sheet] eq $s2}]
        check "R $eng two edits undone, the command twice, Redo, Redo: the first edit's sheet, then the second's" \
            [list $u0 $r] {1 {1 1}}
        # an undo, a redo and a new edit after the command
        xschem undo
        xschem hier_instances
        xschem undo
        set a0 [expr {[r_sheet] eq $s0}]
        xschem redo
        set a1 [expr {[r_sheet] eq $s1}]
        xschem wire 0 880 100 880
        set s3 [r_sheet]
        xschem undo
        set a2 [expr {[r_sheet] eq $s1}]
        xschem redo
        set a3 [expr {[r_sheet] eq $s3}]
        xschem redo
        check "R $eng after the command: Undo, Redo, a new edit, Undo, Redo, and a Redo more (the new edit ended the old Redo history, as any edit does)" \
            [list $a0 $a1 [expr {$s3 ne $s2 && $s3 ne $s1}] $a2 $a3 [expr {[r_sheet] eq $s3}]] {1 1 1 1 1 1}
        xschem undo ; xschem undo ; xschem undo
        check "R $eng and all the way down: the file's sheet" [expr {[r_sheet] eq $s0}] 1
        xschem undo_type disk
    }
}

# the title after the user's NEXT save: the engine remembers the modified state
# it last showed (prev_set_modify), every sheet the walk loads resets that, and
# a save that finds it reset leaves the `*` in the title
foreach eng {disk memory} {
    group T-$eng {
        if {![info exists ::has_x] || [info commands wm] eq {}} {
            puts "skip: R $eng the title after a save that follows the command, and the colours of the Netlist and Simulate buttons (no display: there is no title and no button to read)"
        } else {
            set tp [file join $scratch tbp.sch]
            file copy -force $TOP $tp
            xschem load $tp
            xschem undo_type $eng
            xschem wire 0 800 100 800
            update
            set t1 [wm title .]
            xschem hier_instances
            xschem save
            update
            set t2 [wm title .]
            check "R $eng a modified sheet, the command, then a save: the title loses its `*`" \
                [list [string match {*tbp.sch\*} $t1] [string match {*tbp.sch} $t2] [xschem get modified]] {1 1 0}
            # the Netlist and Simulate buttons say what the user's last netlist
            # and simulation came to; the walk's reloads reset them as an edit does
            set nlf [file join $scratch t_probe.spice]
            xschem netlist -noalert $nlf
            file delete -force $nlf
            set mb [xschem get top_path].menubar
            set wp [xschem get current_win_path]
            $mb entryconfigure Simulate -background Green
            set ::tctx::${wp}_simulate Green
            update
            set b0 [list [$mb entrycget Netlist -background] [set ::tctx::${wp}_netlist] [$mb entrycget Simulate -background]]
            xschem hier_instances
            update
            set b1 [list [$mb entrycget Netlist -background] [set ::tctx::${wp}_netlist] [$mb entrycget Simulate -background]]
            xschem wire 0 880 100 880
            update
            set b2 [$mb entrycget Netlist -background]
            check "R $eng the Netlist and Simulate buttons keep the colours the user's netlist and simulation gave them (control: an edit takes the Netlist button's)" \
                [list [expr {[lindex $b0 0] in {red Green}}] [expr {$b1 eq $b0}] [expr {$b2 ni {red Green}}]] {1 1 1}
            xschem set modified 0
            xschem undo_type disk
            xschem load $TOP
        }
    }
}

# =============================================================================
# D -- `xschem selection_park`, `xschem selection_unpark`
# =============================================================================
proc d_sel {} {
    return [list [xschem get lastsel] [lsort [xschem selection]] [xschem selected_set] [xschem selected_wire] [xschem get first_sel]]
}
group D {
    xschem load $TOP
    xschem unselect_all
    xschem select instance 2
    xschem select wire 0
    xschem select pin 1 0
    set d0 [d_sel]
    set v [xschem selection_park]
    check "D fixture: an instance, a wire and a pin of another instance are selected" \
        [list [lindex $d0 0] [lsort [lmap r [lindex $d0 1] {lindex $r 0}]]] {3 {instance pin wire}}
    check "D parked: nothing is selected on the sheet" [list [xschem get lastsel] [xschem selection]] {0 {}}
    check "D put back: every kind, each with its id, and which was first" \
        [list [xschem selection_unpark $v] [expr {[d_sel] eq $d0}]] {1 1}
    # across the thing it is for: a netlist, which unselects
    set v [xschem selection_park]
    set nlf [file join $scratch d_probe.spice]
    xschem netlist -noalert -internal $nlf
    file delete -force $nlf
    check "D across a netlist: the selection comes back as it was" \
        [list [xschem get lastsel] [xschem selection_unpark $v] [expr {[d_sel] eq $d0}]] {0 1 1}
    # the sheet no longer holds the objects the value was taken from
    set v [xschem selection_park]
    xschem wire 0 800 100 800
    xschem select instance 3
    check "D on a sheet whose objects are not the ones the value was parked from: 0, and nothing is selected" \
        [list [xschem selection_unpark $v] [xschem get lastsel] [xschem selection]] {0 0 {}}
    check "D a value that is no parked selection is an error and changes nothing" \
        [list [xschem select instance 3 ; catch {xschem selection_unpark {1 2 3}}] [catch {xschem selection_unpark {}}] \
              [catch {xschem selection_unpark}] [xschem get lastsel]] {1 1 1 1}
    xschem load $TOP
}

# =============================================================================
# O -- THE USES OF THE FIXTURE, IN FIND'S ORDER
# =============================================================================
proc uses_of {name} {
    set r [ase::ui::var_find_uses $::H $::TOP $name]
    return [lmap u [dict get $r uses] {
        list [file tail [dict get $u file]] [dict get $u path] [dict get $u inst] [dict get $u how] [dict get $u tokens]
    }]
}
group O {
    xschem load $TOP
    set ::H [xschem hier_instances $TOP]
    check "O the top sheet first, then depth first; a block used twice is searched once, through the first path" \
        [uses_of wn] {{tb.sch {} R1 inst value} {blk.sch x1 R1 inst value} {sub.sch {x1 xs} R2 inst value}}
    check "O the schematics read" [dict get [ase::ui::var_find_uses $::H $TOP wn] sheets] 4
    check "O depth first: the block inside the first block comes before the second block of the top sheet" \
        [uses_of ord] {{sub.sch {x1 xs} R3 inst value} {blk2.sch x3 R1 inst value}}
    check "O a prefix of another variable finds nothing" [uses_of w] {}
    check "O a unit letter finds nothing" [list [uses_of u] [uses_of m]] {{} {}}
    check "O two attributes of one instance: one use" [uses_of two] {{tb.sch {} R3 inst {value m}}}
    check "O in a sub-block only" [uses_of wsub] {{sub.sch {x1 xs} R1 inst value}}
    check "O in a code block" [uses_of codev] {{tb.sch {} CODE inst value}}
    check "O through a symbol's template default only: the instance without its own value, not the one with" \
        [uses_of rdefv] {{tb.sch {} Rd template value}}
    check "O through a symbol's format only" [uses_of rfmtv] {{tb.sch {} Rf format {}}}
    check "O a subcircuit's parameter default, on the instance that does not pass it" \
        [uses_of wsubdef] {{blk.sch x1 xs template ws}}
    check "O what a netlist never writes is not found: inside a spice_primitive, behind spice_stop" \
        [list [uses_of hidden1] [uses_of hidden2]] {{} {}}
    check "O a net's name, the netlist-only names and a name nowhere: no instance" \
        [list [uses_of labv] [uses_of nlonly] [uses_of nlinst] [uses_of nowhere]] {{} {} {} {}}
    check "O letter case: none" [llength [uses_of WN]] 3
    # standing on a lower sheet, the same answer from the design's top
    xschem descend -inst x2
    set ::H [xschem hier_instances $TOP]
    check "O asked while the window stands on a lower sheet: the same uses, from the design's top" \
        [uses_of wn] {{tb.sch {} R1 inst value} {blk.sch x1 R1 inst value} {sub.sch {x1 xs} R2 inst value}}
    xschem go_back
    set ::H [xschem hier_instances $TOP]
    check "O the words that say how a variable reaches the element" \
        [list [ase::ui::var_find_how v {how inst tokens value}] \
              [string match {*default of its symbol (ws)*not written on this element} [ase::ui::var_find_how v {how template tokens ws}]] \
              [string match {*netlist format of its symbol*} [ase::ui::var_find_how v {how format tokens {}}]] \
              [ase::ui::var_find_how v {how netlist tokens {}}]] \
        {{} 1 1 {; the netlist names v on the line of this element, and it is written on no instance}}
    check "O first listing wins: a file listed twice (the sheet shown from memory, then read again) is taken as it is in memory" \
        [lmap o [ase::ui::var_find_order [list [list /d/a.sch [list [list R1 r.sym resistor {} {name=R1 value=mem} {} {}]]] \
                                               [list /d/a.sch [list [list R1 r.sym resistor {} {name=R1 value=disk} {} {}]]]] /d/a.sch] \
            {lindex [lindex [lindex $o 2] 0] 4}] {{name=R1 value=mem}}
    check "O where: the top level, or the dotted path" \
        [list [ase::ui::var_find_where {}] [ase::ui::var_find_where {x1 xs}]] {{the top level} x1.xs}
}

# =============================================================================
# N -- THE NETLIST'S TEXT
# =============================================================================
set NL "** sch_path: /d/tb.sch
**.subckt tb
R1 net1 net2 wn m=1
R9 a b
+ 'w9*nlv' m=1
XM1 d g s b nfet w=1u nlv=3
* a comment about nlv
x1 a b blk
**** begin user architecture code
.param zz='2*nlv'
.param nlv=5
**** end user architecture code
**.ends

* expanding   symbol:  colib/blk.sym # of pins=2
** sym_path: /d/blk.sym
** sch_path: /d/blk.sch
.subckt blk A B nlv=1
R1 A B '2*nlv' m=1
nlv a b 1k
.ends
.end"
group N {
    set L [ase::ui::var_find_netlist_lines $NL nlv]
    check "N the lines that name it: a continuation joined; not a comment, a .subckt line, a first word or a key" \
        [lmap l $L {lrange $l 0 1}] {{{} R9} {{} .param} {/d/blk.sch R1}}
    check "N a joined line is one line" [lindex [lindex $L 0] 2] {R9 a b  'w9*nlv' m=1}
    check "N the place, for a sentence" \
        [list [ase::ui::var_find_line_place [lindex $L 0]] [ase::ui::var_find_line_place [lindex $L 2]]] \
        {{the top level, line 'R9'} {subcircuit blk, line 'R1'}}
    check "N a name the netlist does not hold" [ase::ui::var_find_netlist_lines $NL nowhere] {}
    # the reader (issue 1909, the verifier's finding 8)
    set NL2 "** sch_path: /d/tb.sch
**.subckt tb
R8 a b
   + 'w8*nq1' m=1
\t+ k=2
.control
print nq4
alter R1 = nq4
let nq4 = 3
.endc
R2 a nq5 1k
Xnq5 a b nq5
**.ends
** sch_path: /d/outer.sch
.subckt outer A B
R1 A B nq2
.subckt inner C D
R2 C D nq3
.ends
R3 A B nq2
.ends
R4 a b nq2
.end"
    set Lq1 [ase::ui::var_find_netlist_lines $NL2 nq1]
    check "N a continuation line with blanks before its `+` is joined to the line it continues" \
        [lmap l $Lq1 {lrange $l 0 2}] {{{} R8 {R8 a b  'w8*nq1' m=1  k=2}}}
    check "N after the `.ends` of a subcircuit written inside another, the outer one goes on; after its own, the top level" \
        [lmap l [ase::ui::var_find_netlist_lines $NL2 nq2] {lrange $l 0 1}] {{/d/outer.sch R1} {/d/outer.sch R3} {{} R4}}
    set Lq3 [ase::ui::var_find_netlist_lines $NL2 nq3]
    check "N a subcircuit with no `** sch_path:` line of its own is named by its name, not by the schematic of the one around it" \
        [list [lmap l $Lq3 {lrange $l 0 1}] [ase::ui::var_find_line_place [lindex $Lq3 0]]] {{{inner R2}} {subcircuit inner, line 'R2'}}
    set Lq4 [ase::ui::var_find_netlist_lines $NL2 nq4]
    check "N the lines of a `.control` block are marked as such (a key in front of an = still does not count)" \
        [lmap l $Lq4 {list [lindex $l 1] [lindex $l 3]}] {{print 1} {alter 1}}
    check "N the place of a `.control` line, for a sentence" \
        [ase::ui::var_find_line_place [lindex $Lq4 0]] {the top level, .control line 'print'}
    set Hq [list [list /d/tb.sch [list [list print r.sym resistor {} {name=print} {} {@name @pinlist}] \
                                       [list R2 r.sym resistor {} {name=R2} {} {@name @pinlist}] \
                                       [list Xnq5 b.sym subcircuit {} {name=Xnq5} {} {@name @pinlist @symname}]]]]
    lassign [ase::ui::var_find_netlist_uses $Hq /d/tb.sch $Lq4] uq4 oq4
    lassign [ase::ui::var_find_netlist_uses $Hq /d/tb.sch [lmap l $Lq4 {lreplace $l 3 3 0}]] uq4c oq4c
    check "N a `.control` line belongs to no instance, even one called like its first word (control: the same line outside the block is that instance's)" \
        [list [llength $uq4] [llength $oq4] [lmap u $uq4c {dict get $u inst}]] {0 2 print}
    # a net and a subcircuit called like the variable: stops of Find, and the sentence says NAMES
    set Lq5 [ase::ui::var_find_netlist_lines $NL2 nq5]
    lassign [ase::ui::var_find_netlist_uses $Hq /d/tb.sch $Lq5] uq5 oq5
    set how [ase::ui::var_find_how nq5 [lindex $uq5 0]]
    check "N a net or a subcircuit called like the variable: the element's line is a stop, and the sentence says the netlist NAMES it there, never that the element uses it" \
        [list [lmap u $uq5 {dict get $u inst}] $how [regexp {uses|reaches} $how]] \
        {{R2 Xnq5} {; the netlist names nq5 on the line of this element, and it is written on no instance} 0}
    # a line to its instance, over the engine's rows
    set I [list [list R9 r.sym resistor {} {name=R9} {name=R1} {@name @pinlist @value}] \
                [list M1 n.sym nmos {} {name=M1} {name=M1 spiceprefix=X} {@spiceprefix@name @pinlist}] \
                [list m2 n.sym nmos {} {name=m2} {name=M1} {@name @pinlist}] \
                [list M2 n.sym nmos {} {name=M2} {name=M1} {@name @pinlist}]]
    set ::spiceprefix 1
    check "N a line's first word to its instance: by name, by the name it netlists under, in another case; two that fit are none" \
        [list [ase::ui::var_find_line_inst $I R9] [ase::ui::var_find_line_inst $I XM1] \
              [ase::ui::var_find_line_inst $I xm1] [ase::ui::var_find_line_inst $I r9] \
              [ase::ui::var_find_line_inst $I M2] [ase::ui::var_find_line_inst $I .param] \
              [ase::ui::var_find_line_inst [lrange $I 2 3] M2x]] \
        {R9 M1 M1 R9 M2 {} {}}
    check "N two instances that differ only in case, asked in a third spelling: none" \
        [ase::ui::var_find_line_inst [list [list Ra r.sym resistor {} {} {} {@name}] [list rA r.sym resistor {} {} {} {@name}]] RA] {}
    # the fixture's real netlist, written to scratch
    xschem load $TOP
    set nlf [file join $scratch n_probe.spice]
    xschem netlist -noalert $nlf
    set T [rfile $nlf]
    file delete -force $nlf
    set L1 [ase::ui::var_find_netlist_lines $T nlinst]
    set L2 [ase::ui::var_find_netlist_lines $T nlonly]
    check "N the real netlist: the evaluated format's word is on Rt's line; the sheet's own property is a .param line" \
        [list [lmap l $L1 {lrange $l 0 1}] [lmap l $L2 {lrange $l 0 1}]] {{{{} Rt}} {{{} .param}}}
    set HH [xschem hier_instances $TOP]
    lassign [ase::ui::var_find_netlist_uses $HH $TOP $L1] u1 o1
    lassign [ase::ui::var_find_netlist_uses $HH $TOP $L2] u2 o2
    check "N a line an instance answers to is a use, through the netlist" \
        [list [lmap u $u1 {list [file tail [dict get $u file]] [dict get $u path] [dict get $u inst] [dict get $u how]}] [llength $o1]] \
        {{{tb.sch {} Rt netlist}} 0}
    check "N a line no instance answers to is not a use, and is kept to be named" \
        [list [llength $u2] [lmap o $o2 {lindex $o 1}]] {0 .param}
    # a subcircuit's line: its schematic is the netlist's own sch_path line
    set L3 [ase::ui::var_find_netlist_lines $T wsub]
    lassign [ase::ui::var_find_netlist_uses $HH $TOP $L3] u3 o3
    check "N a line inside a subcircuit is brought to the sheet of its `** sch_path:` line, by the first path to it" \
        [lmap u $u3 {list [file tail [dict get $u file]] [dict get $u path] [dict get $u inst]}] {{sub.sch {x1 xs} R1}}
    # the same instance the Signal Browser's reader finds on the sheet itself
    check "N on the sheet, wviewer::hier_device finds the same instance for that word" \
        [lmap r [wviewer::hier_device Rt] {lindex $r 1}] {Rt}
}

# =============================================================================
# Y -- WHERE THE SESSION ITSELF NAMES A VARIABLE (pure)
# =============================================================================
group Y {
    set st [dict create \
        variables {{name spread value 0.03} {name vccg value {agauss(1.8, 'SPREAD', 1)}} {name vcc value vccg} \
                   {name tstop value 1u} {name gm value 2} {name value value 5} {name tt value 1}} \
        analyses {{type op enabled 1} {type tran enabled 1 stop {2*tstop} step 1n}} \
        outputs {{name gain expr {gm*1k} save 1 plot 1} {expr v(vcc) save 1 plot 0}} \
        measurements {{name m1 analysis tran expr {max(v(out))/vcc}}} \
        options {{name reltol value {1e-3*tt}} {name method value gear}} \
        includes {/x/models/tt.lib} pre_commands {{cmd {pre_osdi /x/tt.osdi}}}]
    check "Y a variable only another variable's value holds: that variable is named (no letter case), and not itself" \
        [ase::ui::var_find_session_uses $st spread] {{the variable vccg}}
    check "Y one that the next variable is set to" \
        [ase::ui::var_find_session_uses $st vccg] {{the variable vcc}}
    check "Y a field of an analysis, by the analysis' type" \
        [ase::ui::var_find_session_uses $st tstop] {{the tran analysis}}
    check "Y an output's expression, by the output's name" \
        [ase::ui::var_find_session_uses $st gm] {{the output gain}}
    check "Y an output with no name and a measurement" \
        [ase::ui::var_find_session_uses $st vcc] {{an output with no name} {the measurement m1}}
    check "Y the value of an option, and no file path of an include or of a command" \
        [ase::ui::var_find_session_uses $st tt] {{the option reltol}}
    check "Y a row's own key is no use (a variable called `value`), nor is a longer word" \
        [list [ase::ui::var_find_session_uses $st value] [ase::ui::var_find_session_uses $st stop] \
              [ase::ui::var_find_session_uses $st t]] {{} {} {}}
    check "Y a state with none of the lists" [ase::ui::var_find_session_uses {} x] {}
    check "Y the phrases of a sentence: one, two, three" \
        [list [ase::ui::var_find_and {a}] [ase::ui::var_find_and {a b}] [ase::ui::var_find_and {a b c}]] \
        {a {a and b} {a, b and c}}
}

# =============================================================================
# S -- `xschem window_selection`
# =============================================================================
group S {
    xschem load $TOP
    set win [xschem get current_win_path]
    xschem unselect_all
    check "S nothing selected" [xschem window_selection $win] {0 {}}
    xschem select instance 1
    check "S one instance" [xschem window_selection $win] {1 R1}
    xschem select wire 0
    check "S an instance and a wire: two objects, one name" [xschem window_selection $win] {2 R1}
    xschem unselect_all
    check "S an unknown window is an error" [catch {xschem window_selection .nosuch.drw}] 1
}

# =============================================================================
# V -- A VECTOR INSTANCE ON THE WAY
# =============================================================================
group V {
    set TBV [file join $scratch tbv.sch]
    xschem load $TBV
    set HV [xschem hier_instances $TBV]
    set uv [dict get [ase::ui::var_find_uses $HV $TBV ord] uses]
    check "V the use under a vector instance, with the instance's own name on the path" \
        [lmap u $uv {list [file tail [dict get $u file]] [dict get $u path] [dict get $u inst]}] {{blk2.sch {{xv[1:0]}} R1}}
    check "V the walker alone refuses the bracketed name" \
        [lindex [wviewer::hier_walk {xv[1:0]}] 0] err
    set r [ase::ui::var_find_goto [lindex $uv 0]]
    check "V Find enters it through its first element, asking nothing, and selects the instance" \
        [list $r [file tail [xschem get schname]] [xschem get sch_path] [lmap n [xschem selected_set] {set n}]] \
        {{ok {xv[1:0]}} blk2.sch {.xv[1].} R1}
    xschem unselect_all
    set r [ase::ui::var_find_walk {{xv[1:0]}}]
    check "V already inside one of its elements: nothing moves" \
        [list $r [xschem get sch_path]] {{ok already {xv[1]}} {.xv[1].}}
    set r [ase::ui::var_find_walk {}]
    check "V and the way back to the top" [list [lindex $r 0] [xschem get currsch] [file tail [xschem get schname]]] {ok 0 tbv.sch}
}

# =============================================================================
# THE DISPLAY ARM
# =============================================================================
set VARS {wn w wsubdef rdefv rfmtv nlonly nlinst nowhere two codev u wsub ord}
proc mksession {tag cell} {
    set st [ase::state_default]
    dict set st design [dict create lib colib cell $cell view schematic]
    dict set st rundir [file normalize [file join $::scratch run_$tag]]
    dict set st variables [lmap v $::VARS {list name $v value 1}]
    dict set st analyses [list {type op enabled 1} {type tran enabled 1 step 1n stop 1u}]
    dict set st outputs [list {name o1 expr vdc(a) save 0 plot 0} {name o2 expr vdc(b) save 0 plot 0} \
                              {expr v(c) save 1 plot 0} {expr v(d) save 1 plot 0}]
    set sp [file join $::scratch $tag.state]
    ase::state_save $sp $st
    set key colib/$cell/$tag
    catch {ase::session_close $key}
    ase::session_open $key $sp
    return $key
}
proc pick_var {key name} {
    set tv [ase::ui::window_for $key].body.vars.tv
    set i [lsearch -exact $::VARS $name]
    $tv selection set [list $i]
    ase::ui::pane_selected $key vars
}
proc find {key name {next 0}} {
    pick_var $key $name
    set ::notices {}
    set m [ase::ui::window_for $key].body.vars.ctx
    ase::ui::var_find_menu_state $key $m
    set label [expr {$next ? [ase::ui::lbl_find_next] : [ase::ui::lbl_find_in_design]}]
    if {[$m entrycget $label -state] ne {normal}} { return greyed }
    $m invoke $label
    update
    return [lindex $::notices end]
}
proc next_state {key name} {
    pick_var $key $name
    set m [ase::ui::window_for $key].body.vars.ctx
    ase::ui::var_find_menu_state $key $m
    return [$m entrycget [ase::ui::lbl_find_next] -state]
}
proc where {} {
    return [list [file tail [xschem get schname]] [xschem get sch_path] [lmap n [xschem selected_set] {set n}] [xschem get lastsel]]
}
proc labels {m} {
    set out {}
    for {set i 0} {$i <= [$m index end]} {incr i} {
        if {[$m type $i] eq {separator}} { lappend out - } else { lappend out [$m entrycget $i -label] }
    }
    return $out
}
set DASH "—"
# the action log, when this run has one (`run_suites.sh --logdir`, and the
# regression's display arm); a run with --nolog has no file to read
set LOGF {}
catch {set LOGF [xschem get actionlog_filename]}
proc loglines {} {
    if {$::LOGF eq {} || ![file exists $::LOGF]} { return {} }
    return [split [string trimright [rfile $::LOGF] \n] \n]
}
# every word of "the design window is where it was", read after a redraw
set ::x_hook 0
proc x_state {slot} {
    # issue 1948: a refusal brings the session window to the front (the user's
    # choice of 7 December 2026), and on this screen it then stands over part of
    # the design window. The rows below ask what the design window DRAWS, so it
    # is put on top for the picture; which window is in front is not their
    # question (rows F of test_ase_status_bar_says_it_1948 ask that).
    # (the window manager restacks when it gets to it: waited for, with a bound)
    catch {
        # (a sheet in a tab has a window path of its own and is drawn in the main window)
        set dt .
        catch {set dt [winfo toplevel [xschem get current_win_path]]}
        raise $dt
        set t0 [clock milliseconds]
        while {[lindex [wm stackorder .] end] ne $dt && [clock milliseconds] - $t0 < 3000} { after 20 ; update }
    }
    update ; xschem redraw ; update
    set btn {} ; catch {set btn [[xschem get top_path].menubar entrycget Netlist -background]}
    set tvar {} ; catch {set tvar [set ::tctx::[xschem get current_win_path]_netlist]}
    set copy [file join $::scratch x_copy.sch]
    file delete -force $copy
    xschem fluid_trace write $copy
    set objs [rfile $copy]
    file delete -force $copy
    xschem window_snapshot take $slot
    return [dict create \
        sheet [list [file tail [xschem get schname]] [xschem get sch_path] [xschem get currsch] [xschem get modified] \
                    [xschem get readonly] [xschem get zoom] [xschem get xorigin] [xschem get yorigin] $objs] \
        selection [list [xschem get lastsel] [lsort [xschem selection]] [xschem selected_set] [xschem selected_wire] [xschem get first_sel]] \
        hilights [list [xschem get hilight_nets] [xschem hilight_snapshot]] \
        markers [xschem pin_marker list] \
        button [list $btn $tvar] \
        hook $::x_hook \
        filetime [regexp -all {Warning} [xschem check_symbols]] \
        log [llength [loglines]]]
}
# one row per word, `a` before and `b` after the Find called `what`. `moved`
# 1: Find went to an element, so the sheet, the selection and the view are
# Find's. 2: the window was led to the top sheet and back, which gives the
# sheet's objects new session ids: the selection is compared without them.
proc x_rows {what a b sa sb key var {moved 0}} {
    if {$moved == 2} {
        foreach d {a b} {
            set sel [dict get [set $d] selection]
            lset sel 1 [lmap r [lindex $sel 1] {lrange $r 0 2}]
            dict set $d selection $sel
        }
    }
    if {$moved != 1} {
        set differ {}
        foreach w {file path level modified read-only zoom xorigin yorigin objects} va [dict get $a sheet] vb [dict get $b sheet] {
            if {$va ne $vb} { lappend differ $w }
        }
        check "X $what: the sheet, the level, the modified and read-only flags, the view (the words that differ)" $differ {}
        check "X $what: the selection of every kind (an instance, a wire, a pin of an instance) and which was first" \
            [dict get $b selection] [dict get $a selection]
        check "X $what: the pixels of the design window (how many differ, and the box they lie in)" [xschem window_snapshot diff $sa $sb] {0 -1 -1 -1 -1}
    }
    check "X $what: the highlights (the user's own, none of the netlister's)" \
        [list [lindex [dict get $b hilights] 0] [expr {[lindex [dict get $b hilights] 1] eq [lindex [dict get $a hilights] 1]}]] \
        [list [lindex [dict get $a hilights] 0] 1]
    check "X $what: the pin markers" [dict get $b markers] [dict get $a markers]
    check "X $what: the Netlist button" [dict get $b button] [dict get $a button]
    check "X $what: the user's netlist_postprocess hook was not run" [dict get $b hook] [dict get $a hook]
    check "X $what: the time the file was read at (no symbol is called newer than the sheet)" \
        [list [dict get $a filetime] [dict get $b filetime]] {0 0}
    if {$::LOGF ne {}} {
        check "X $what: the action log got Find's own line and nothing else" \
            [lrange [loglines] [dict get $a log] end] [list "ase::ui::var_find $key 0 $var"]
    } else {
        puts "skip: X $what: the action log got Find's own line and nothing else (this run has no action log: run_suites.sh --logdir)"
    }
}

if {![info exists ::has_x] || [info commands winfo] eq {}} {
    puts "skip: A no dialog from Find's netlist (no display: the netlister raises its dialog only with one)"
    puts "skip: M the menus (no display)"
    puts "skip: F Find and Find next in a design window (no display)"
    puts "skip: X the netlist is asked (no display)"
    puts "skip: G refusals and two sessions (no display)"
} else {
    rename ase::echo ase::echo_real
    proc ase::echo {msg {tag {}}} { lappend ::notices [list $msg $tag] ; return 1 }
    set ::notices {}
    set key {}
    set top {}
    group A {
        # a block whose schematic file is not there: the netlister would say so in
        # a dialog; Find's netlist must not (the CIW is where Find speaks)
        xschem load [file join $scratch tbn.sch]
        rename alert_ alert_1909
        set ::alerts 0
        proc alert_ {args} { incr ::alerts ; return 1 }
        set nlf [file join $scratch a_probe.spice]
        catch {ase::ui::var_find_netlist_write $nlf}
        set a1 $::alerts
        catch {xschem netlist -internal $nlf}
        set a2 $::alerts
        rename alert_ {} ; rename alert_1909 alert_
        file delete -force $nlf
        check "A Find's netlist of a design with a missing sheet raises no dialog (control: the same netlist without -noalert raises one)" \
            [list $a1 [expr {$a2 - $a1}]] {0 1}
    }
    group M {
        xschem load [file join $scratch tb2.sch]   ;# the design is NOT open
        set key [mksession m tb]
        set top [ase::ui::open $key colib tb m]
        wm geometry $top 1100x900+20+20
        update
        set vtv $top.body.vars.tv
        check "M the Design Variables pane's right-click menu" \
            [labels $top.body.vars.ctx] [list "Add…" "Edit…" Delete - {Find in design} {Find next}]
        check "M the other three panes' menus are as they were" \
            [list [labels $top.body.ana.ctx] [lrange [labels $top.body.outs.ctx] 1 end] [labels $top.body.saves.ctx]] \
            [list [list "Add…" "Edit…" Delete] [list "Edit…" Delete] [list "Add…" "Edit…" Delete]]
        check "M the menu bar's Variables menu" \
            [labels $top.mb.variables] [list "Edit…" - {Find in design} {Find next}]
        # nothing selected
        $vtv selection set {}
        ase::ui::var_find_menu_state $key $top.body.vars.ctx
        eval [$top.mb.variables cget -postcommand]
        check "M no variable selected: both greyed out, in both menus" \
            [list [$top.body.vars.ctx entrycget {Find in design} -state] [$top.body.vars.ctx entrycget {Find next} -state] \
                  [$top.mb.variables entrycget {Find in design} -state] [$top.mb.variables entrycget {Find next} -state]] \
            {disabled disabled disabled disabled}
        $vtv selection set {0}
        ase::ui::var_find_menu_state $key $top.body.vars.ctx
        eval [$top.mb.variables cget -postcommand]
        check "M a variable selected, no Find yet: Find in design can be chosen, Find next is greyed out" \
            [list [$top.body.vars.ctx entrycget {Find in design} -state] [$top.body.vars.ctx entrycget {Find next} -state] \
                  [$top.mb.variables entrycget {Find in design} -state] [$top.mb.variables entrycget {Find next} -state]] \
            {normal disabled normal disabled}
        # the right-click that selects, in every pane
        proc rowxy {tv item} {
            $tv see $item ; update idletasks
            lassign [$tv bbox $item] x y w h
            if {$h eq {}} { error "row '$item' of $tv is not on screen (rows: [$tv children {}])" }
            return [list [expr {[winfo rootx $tv] + $x + 6}] [expr {[winfo rooty $tv] + $y + $h / 2}]]
        }
        foreach pane {vars ana outs saves} {
            set tv $top.body.$pane.tv
            if {$pane in {outs saves}} { ase::ui::outputs_tab $key [expr {$pane eq {outs} ? {measures} : {saves}}] ; update }
            set items [$tv children {}]
            set a [lindex $items 0] ; set b [lindex $items 1]
            $tv selection set [list $a]
            ase::ui::pane_ctx_prepare $key $pane {*}[rowxy $tv $b]
            set r1 [$tv selection]
            $tv selection set [list $a $b]
            ase::ui::pane_ctx_prepare $key $pane {*}[rowxy $tv $a]
            set r2 [$tv selection]
            ase::ui::pane_ctx_prepare $key $pane [expr {[winfo rootx $tv] + 6}] [expr {[winfo rooty $tv] + [winfo height $tv] - 3}]
            set r3 [$tv selection]
            check "M $pane: a right-click on a row outside the selection selects it alone; on a selected row, or on no row, the selection stays" \
                [list $r1 $r2 $r3] [list [list $b] [list $a $b] [list $a $b]]
        }
        ase::ui::outputs_tab $key measures ; update
        # the real event: the row under the pointer, then the menu acts on it
        $vtv selection set {0}
        lassign [rowxy $vtv 3] rx ry
        event generate $vtv <Button-3> -rootx $rx -rooty $ry \
            -x [expr {$rx - [winfo rootx $vtv]}] -y [expr {$ry - [winfo rooty $vtv]}]
        update
        catch {tk::MenuUnpost {}}
        catch {$top.body.vars.ctx unpost}
        update
        check "M a real right-click on the fourth variable: that row is the selection, and the one Find acts on" \
            [list [$vtv selection] [ase::ui::var_find_selected $key]] [list 3 [lindex $VARS 3]]
        check "M selecting in one pane still clears the others" \
            [list [$top.body.ana.tv selection] [$top.body.outs.tv selection]] {{} {}}
        # the right-click that selects clears them ITSELF: read with no event loop
        # run in between (the tree's own selection event would do it at the next one)
        set atv $top.body.ana.tv
        $atv selection set [list [lindex [$atv children {}] 0]]
        ase::ui::pane_selected $key ana
        update
        set a0 [llength [$atv selection]]
        ase::ui::pane_ctx_prepare $key vars {*}[rowxy $vtv 2]
        set v1 [$vtv selection] ; set a1 [$atv selection]
        update
        check "M a right-click that selects a row clears the other panes at once, before the event loop runs again" \
            [list $a0 $v1 $a1] {1 2 {}}
    }

    group F {
        check "F fixture: the design is not open in any window" [ase::ui::annot_design_win $key] {}
        rename ase::ui::log_action ase::ui::log_action_1909
        set ::spied {}
        proc ase::ui::log_action {line} { lappend ::spied $line ; ase::ui::log_action_1909 $line }
        set l0 [llength [loglines]]
        set msg [find $key wn]
        set l1 [llength [loglines]]
        set spy1 $::spied
        check "F Find in design opens the design, goes to the first use, selects it alone" \
            [where] {tb.sch . R1 1}
        check "F and says which, where and how many" \
            $msg [list "ase: Find in design $DASH wn: 1 of 3, R1 at the top level" {}]
        check "F a design Find opened is read-only, as Session > Design Window opens it" [xschem get readonly] 1
        check "F Find next can be chosen now, in both menus" \
            [list [next_state $key wn] [eval [$top.mb.variables cget -postcommand] ; $top.mb.variables entrycget {Find next} -state]] \
            {normal normal}
        check "F for another variable it is greyed out; back on the same one it is not" \
            [list [next_state $key two] [next_state $key wn]] {disabled normal}
        set ::spied {}
        set msg [find $key wn 1]
        set l2 [llength [loglines]]
        check "F Find next: into the block, through the first of its two instances" \
            [list [where] $msg] [list {blk.sch .x1. R1 1} [list "ase: Find next $DASH wn: 2 of 3, R1 at x1" {}]]
        check "F each writes ONE line of its own to the action log: which entry it was, and the variable by name" \
            [list $spy1 $::spied] [list [list [list ase::ui::var_find $key 0 wn]] [list [list ase::ui::var_find $key 1 wn]]]
        rename ase::ui::log_action {} ; rename ase::ui::log_action_1909 ase::ui::log_action
        if {$LOGF ne {}} {
            check "F and that line is ALL the log gets: not the load of the design, not the read-only line, not the descend" \
                [list [lrange [loglines] $l0 [expr {$l1 - 1}]] [lrange [loglines] $l1 [expr {$l2 - 1}]]] \
                [list [list "ase::ui::var_find $key 0 wn"] [list "ase::ui::var_find $key 1 wn"]]
        } else {
            puts "skip: F the action log holds Find's line and nothing else (this run has no action log: run_suites.sh --logdir)"
        }
        # the replay form: the line names the variable, whatever row is selected then
        set w0 [where]
        pick_var $key two
        set ::notices {}
        set r [ase::ui::var_find $key 0 wn]
        check "F a replay of `Find in design` for wn, with another row selected: wn's first use, and wn's row is the selection" \
            [list $r [where] [ase::ui::var_find_selected $key] [lindex [lindex $::notices end] 0]] \
            [list 1 {tb.sch . R1 1} wn "ase: Find in design $DASH wn: 1 of 3, R1 at the top level"]
        set ::notices {}
        set r [ase::ui::var_find $key 1 wn]
        check "F a replay of `Find next` goes on from there" [list $r [where]] {1 {blk.sch .x1. R1 1}}
        set ::notices {}
        set r [ase::ui::var_find $key 0 gone1909]
        check "F a replay for a variable the session no longer has: nothing moves, and the CIW names the cure" \
            [list $r [where] [string match "*gone1909 is not a variable of this session any more; add it*" [lindex [lindex $::notices end] 0]]] \
            {0 {blk.sch .x1. R1 1} 1}
        # what Find SAYS is in the log as well, under its line (the real ::ase::echo
        # writes a notice to the CIW pane and, as a comment, to the log file)
        if {$LOGF ne {}} {
            rename ase::echo ase::echo_stub1909 ; rename ase::echo_real ase::echo
            set l3 [llength [loglines]]
            ase::ui::var_find $key 0 wn
            set got [lrange [loglines] $l3 end]
            rename ase::echo ase::echo_real ; rename ase::echo_stub1909 ase::echo
            ase::ui::var_find $key 1 wn
            check "F what Find says is written to the log too, as a comment under Find's line" \
                [list [llength $got] [lindex $got 0] [string match "#= ase: Find in design*wn: 1 of 3, R1 at the top level" [lindex $got 1]] [where]] \
                [list 2 "ase::ui::var_find $key 0 wn" 1 {blk.sch .x1. R1 1}]
        } else {
            puts "skip: F what Find says is written to the log too (this run has no action log: run_suites.sh --logdir)"
        }
        set msg [find $key wn 1]
        check "F Find next: the block inside the block" \
            [list [where] $msg] [list {sub.sch .x1.xs. R2 1} [list "ase: Find next $DASH wn: 3 of 3, R2 at x1.xs" {}]]
        set msg [find $key wn 1]
        check "F after the last use: the first again, said so" \
            [list [where] $msg] \
            [list {tb.sch . R1 1} [list "ase: Find next $DASH wn: 1 of 3, R1 at the top level (that was the last: the first again)" {}]]
        # greyed: the selection is not the one Find left
        xschem unselect_all
        set g1 [next_state $key wn]
        xschem select instance [ase::ui::var_find_index R1]
        set g2 [next_state $key wn]
        xschem select instance [ase::ui::var_find_index R2]
        set g3 [next_state $key wn]
        xschem unselect_all
        xschem select instance [ase::ui::var_find_index R2]
        set g4 [next_state $key wn]
        check "F greyed out with nothing selected; back with the found instance selected again; greyed with a second one selected too, and with another one alone" \
            [list $g1 $g2 $g3 $g4] {disabled normal disabled disabled}
        check "F asked all the same (a menu left posted): it refuses and names the way out" \
            [list [ase::ui::var_find $key 1] [string match "*not the one selection*use Find in design*" [lindex [lindex $::notices end] 0]]] {0 1}
        # the user descends by hand
        find $key wn
        xschem descend -inst x2
        set h1 [next_state $key wn]
        xschem select instance [ase::ui::var_find_index R1]
        check "F greyed out when the user has gone to another sheet by hand, also with an instance of the same name selected there" \
            [list $h1 [lmap n [xschem selected_set] {set n}] [next_state $key wn]] {disabled R1 disabled}
        # Find from a lower sheet: up to the top; the block reached through x2 is left for x1
        set msg [find $key wn]
        check "F Find while the window stands on a lower sheet: back up to the first use" \
            [list [where] [lindex $msg 0]] [list {tb.sch . R1 1} "ase: Find in design $DASH wn: 1 of 3, R1 at the top level"]
        # one use: no Find next
        set msg [find $key two]
        check "F a variable with one use: found, and Find next stays greyed out" \
            [list [where] [lindex $msg 0] [next_state $key two]] \
            [list {tb.sch . R3 1} "ase: Find in design $DASH two: 1 of 1, R3 at the top level" disabled]
        # through the symbol
        set msg [find $key wsubdef]
        check "F through a symbol's default: the instance that takes it, and the sentence says the variable is not written there" \
            [list [where] [lindex $msg 0]] \
            [list {blk.sch .x1. xs 1} "ase: Find in design $DASH wsubdef: 1 of 1, xs at x1; wsubdef comes from the default of its symbol (ws) and is not written on this element"]
        set msg [find $key rdefv]
        check "F a device's template default" \
            [list [where] [string match "*rdefv: 1 of 1, Rd at the top level; rdefv comes from the default of its symbol (value)*" [lindex $msg 0]]] \
            {{tb.sch . Rd 1} 1}
        set msg [find $key rfmtv]
        check "F a symbol's format" \
            [list [where] [string match "*rfmtv: 1 of 1, Rf at the top level; rfmtv is written in the netlist format of its symbol, not on this element" [lindex $msg 0]]] \
            {{tb.sch . Rf 1} 1}
        set msg [find $key codev]
        check "F a code block" [list [where] [lindex $msg 0]] \
            [list {tb.sch . CODE 1} "ase: Find in design $DASH codev: 1 of 1, CODE at the top level"]
        # a use whose sheet cannot be opened is named and passed over
        find $key wn
        set bad  [dict create file [file normalize $BLK] path {nosuch} inst R1 how inst tokens value]
        set good [dict create file [file normalize $TOP] path {} inst R3 how inst tokens value]
        lassign [ase::ui::var_find_try [list $bad $good] 0] ti tres tpassed
        check "F a use whose sheet cannot be opened is passed over with its reason, and the next one is reached" \
            [list $ti [lindex $tres 0] [lindex [lindex $tpassed 0] 0] \
                  [string match {its sheet was not opened (no instance 'nosuch'); the window is at the top level} [lindex [lindex $tpassed 0] 1]] \
                  [where]] {1 ok 0 1 {tb.sch . R3 1}}
        lassign [ase::ui::var_find_try [list $bad] 0] ti tres tpassed
        check "F when none can be reached: no index, each named, the window where it was" \
            [list $ti [llength $tpassed] [where]] {-1 1 {tb.sch . R3 1}}
        # the view
        find $key wsub
        set zfull [list [xschem get zoom] [xschem get xorigin] [xschem get yorigin]]
        xschem zoom_box 150 -60 260 60    ;# R2 of sub.sch in view, R1 outside
        update
        set zin [list [xschem get zoom] [xschem get xorigin] [xschem get yorigin]]
        find $key wn ; find $key wn 1 ; find $key wn 1
        check "F fixture: Find next arrived on the sheet of the third use" [where] {sub.sch .x1.xs. R2 1}
        check "F arriving on another sheet shows it whole" \
            [expr {[list [xschem get zoom] [xschem get xorigin] [xschem get yorigin]] eq $zfull}] 1
        xschem zoom_box 150 -60 260 60
        update
        set zin [list [xschem get zoom] [xschem get xorigin] [xschem get yorigin]]
        pick_var $key wn
        set u [dict create file [file normalize $SUB] path {x1 xs} inst R2 how inst tokens value]
        ase::ui::var_find_goto $u
        set keep [expr {[list [xschem get zoom] [xschem get xorigin] [xschem get yorigin]] eq $zin}]
        dict set u inst R1
        ase::ui::var_find_goto $u
        set whole [expr {[list [xschem get zoom] [xschem get xorigin] [xschem get yorigin]] eq $zfull}]
        check "F on the sheet already shown: the view is kept when the instance is wholly in it, else the whole sheet is shown" \
            [list $keep $whole] {1 1}
        # arriving by a way UP: the level's remembered view is not kept either
        find $key two
        xschem zoom_full ; update
        set ztop [list [xschem get zoom] [xschem get xorigin] [xschem get yorigin]]
        xschem zoom_box -60 -60 60 60 ; update
        set zcorner [xschem get zoom]
        find $key wsub
        find $key wn
        # within 5 % of the whole-sheet zoom: a second zoom_full does not land on
        # the digits of the first (the text boxes are measured at the zoom in
        # force), while the corner's zoom is several times smaller
        check "F arriving by a way up shows the sheet whole too, though the instance lies in the view that level had" \
            [list [where] [expr {abs([xschem get zoom] - [lindex $ztop 0]) < 0.05 * [lindex $ztop 0]}] \
                  [expr {$zcorner < 0.5 * [lindex $ztop 0]}]] {{tb.sch . R1 1} 1 1}
        # a sheet with an unsaved change that Find must leave: the editor's own question
        find $key wn ; find $key wn 1
        xschem set readonly 0
        xschem wire 0 900 100 900
        rename ask_save ask_save_1909
        set ::asked 0
        proc ask_save {args} { incr ::asked ; return {} }
        set msg [find $key two]
        check "F a sheet with an unsaved change: the editor asks; on Cancel the window stays and the CIW says where the search stopped" \
            [list [expr {$::asked > 0}] [lrange [where] 0 1] [xschem get modified] \
                  [string match "*two: 1 of 1, R3 at the top level: the search stopped at x1: *" [lindex $msg 0]] [lindex $msg 1]] \
            {1 {blk.sch .x1.} 1 1 error}
        # the answer No: the edit is dropped, as for any way up, and Find goes on
        proc ask_save {args} { incr ::asked ; return no }
        set msg [find $key two]
        rename ask_save {} ; rename ask_save_1909 ask_save
        check "F on No the sheet is left and Find arrives" \
            [list [where] [lindex $msg 0]] [list {tb.sch . R3 1} "ase: Find in design $DASH two: 1 of 1, R3 at the top level"]
    }

    group X {
        find $key wn
        # what the user has on the design window: a netlist of their own behind
        # them (the Netlist button says how it went), an instance, a wire and a
        # pin of another instance selected, a net highlighted, a pin marker, a
        # view that is not the whole sheet, and a netlist_postprocess hook
        set unl [file join $scratch x_user.spice]
        xschem netlist -noalert $unl
        file delete -force $unl
        xschem unhilight_all
        xschem select instance [ase::ui::var_find_index R1]
        xschem select wire 0
        xschem select pin 2 0
        xschem hilight_netname labv
        xschem pin_marker add R2 0
        xschem zoom_box -350 -250 450 300
        set ::x_hook 0
        set ::netlist_postprocess {incr ::x_hook}
        set rd [file normalize [file join $scratch run_m]]
        set n0 [llength [glob -nocomplain -directory /tmp xschem_find_[pid]_*]]
        set xa [x_state 1]
        check "X fixture: three objects of three kinds selected, a highlight of the user's and no other, a pin marker, the Netlist button coloured by the user's own netlist" \
            [list [lindex [dict get $xa selection] 0] [lsort [lmap r [lindex [dict get $xa selection] 1] {lindex $r 0}]] \
                  [lindex [dict get $xa hilights] 0] [expr {[llength [dict get $xa markers]] > 0}] \
                  [expr {[lindex [dict get $xa button] 0] in {red Green}}]] {3 {instance pin wire} 1 1 1}
        # outcome: the netlist does not name it either
        set msg [find $key nowhere]
        set xb [x_state 2]
        check "X nowhere, not in the netlist either: one sentence, with how many schematics were read" \
            $msg [list "ase: Find in design $DASH nowhere: no instance of the design and no line of its netlist uses it (4 schematics read); nothing else in this session names it" {}]
        x_rows "nowhere (the netlist does not name it)" $xa $xb 1 2 $key nowhere
        # outcome: the netlist names it, on a line no instance answers to
        set xa [x_state 1]
        set msg [find $key nlonly]
        set xb [x_state 2]
        check "X fixture: that Find found the variable in the netlist, on a line that is no element's" \
            [string match "*nlonly: no instance names it, but the netlist does, in the top level, line '.param'*" [lindex $msg 0]] 1
        x_rows "named by the netlist on no element's line" $xa $xb 1 2 $key nlonly
        # outcome: the netlist cannot be written
        xschem set netlist_type verilog
        set xa [x_state 1]
        set msg [find $key nowhere]
        set xb [x_state 2]
        xschem set netlist_type spice
        check "X fixture: that Find could not ask the netlist" \
            [string match "*the netlist could not be asked*" [lindex $msg 0]] 1
        x_rows "the netlist cannot be written" $xa $xb 1 2 $key nowhere
        # outcome: the netlist names it on an element's line, and Find goes there:
        # the selection and the view are Find's now, the rest is as it was
        set xa [x_state 1]
        set msg [find $key nlinst]
        set xb [x_state 2]
        check "X fixture: that Find went to the element the netlist names it on" [lrange [where] 0 2] {tb.sch . Rt}
        x_rows "named by the netlist on an element's line (Find goes there)" $xa $xb 1 2 $key nlinst 1
        unset ::netlist_postprocess
        xschem unhilight_all
        xschem pin_marker clear
        find $key wn
        check "X a prefix of another variable, and a unit letter: the same sentence" \
            [list [string match "*w: no instance of the design and no line of its netlist uses it*" [lindex [find $key w] 0]] \
                  [string match "*u: no instance of the design and no line of its netlist uses it*" [lindex [find $key u] 0]]] {1 1}
        # the design does not name it, another variable of the session does
        set st0 [ase::session_state $key]
        ase::session_update $key [dict replace $st0 variables \
            [lmap r [dict get $st0 variables] {expr {[dict get $r name] eq {u} ? {name u value {2*nowhere}} : $r}}]]
        update
        check "X not in the design, but another variable's value holds it: the sentence names that variable" \
            [lindex [find $key nowhere] 0] \
            "ase: Find in design $DASH nowhere: no instance of the design and no line of its netlist uses it (4 schematics read); this session names it in the variable u"
        ase::session_update $key $st0
        update
        # in the netlist, on a line an instance answers to
        set msg [find $key nlinst]
        check "X in the netlist only, on an element's line: the CIW says where the netlist names it" \
            [lindex $::notices 0] [list "ase: Find in design $DASH nlinst: no instance names it, but the netlist does, in the top level, line 'Rt'" {}]
        check "X and Find goes to that element, saying the variable reaches it through the netlist" \
            [list [where] [lindex $msg 0]] \
            [list {tb.sch . Rt 1} "ase: Find in design $DASH nlinst: 1 of 1, Rt at the top level; the netlist names nlinst on the line of this element, and it is written on no instance"]
        # in the netlist, on a line no instance answers to
        find $key wn
        set msg [find $key nlonly]
        check "X in the netlist only, on a line no instance answers to: named, and not a stop" \
            [list [where] [string match "*nlonly: no instance names it, but the netlist does, in the top level, line '.param'; no instance answers to the top level, line '.param'*" [lindex $msg 0]] \
                  [next_state $key nlonly]] \
            {{tb.sch . R1 1} 1 disabled}
        check "X the scratch netlist is gone, and the run directory got nothing" \
            [list [expr {[llength [glob -nocomplain -directory /tmp xschem_find_[pid]_*]] - $n0}] \
                  [llength [glob -nocomplain -directory $rd *]]] {0 0}
        check "X the netlist ASE-L keeps for the session was not captured from the scratch one" \
            [catch {dict get [ase::session_state $key] netlist_facts}] 1
        # from a lower sheet: the round trip
        find $key wn ; find $key wn 1
        set msg [find $key nlinst]
        check "X asked while the window stands on a lower sheet: the netlist is the design's, and Find goes to the element" \
            [list [where] [string match "*nlinst: 1 of 1, Rt at the top level*" [lindex $msg 0]]] {{tb.sch . Rt 1} 1}
        # the same words when the window stands on a LOWER sheet: the netlist is
        # the design's, written by a round trip to the top sheet and back
        find $key wn ; find $key wn 1
        xschem select pin [ase::ui::var_find_index R3] 0
        xschem hilight_netname A
        xschem zoom_box 50 -60 350 60
        set ::netlist_postprocess {incr ::x_hook}
        set xa [x_state 1]
        set msg [find $key nowhere]
        set xb [x_state 2]
        unset ::netlist_postprocess
        check "X fixture: on the block's sheet, an instance and a pin of another selected, a highlight; the Find asked the netlist and found nothing" \
            [list [lrange [lindex [dict get $xa sheet] 0] 0 0] [lindex [dict get $xa sheet] 1] [lindex [dict get $xa selection] 0] \
                  [lindex [dict get $xa hilights] 0] [string match "*no line of its netlist uses it*" [lindex $msg 0]]] \
            {blk.sch .x1. 2 1 1}
        x_rows "nowhere, asked from a lower sheet" $xa $xb 1 2 $key nowhere 2
        xschem unhilight_all
        # the netlist cannot be written
        xschem set netlist_type verilog
        set msg [find $key nowhere]
        xschem set netlist_type spice
        check "X the netlist cannot be written: no instance names it, and the netlister's reason" \
            [list [string match "*nowhere: no instance of the design names it, and the netlist could not be asked: the design window writes a verilog netlist*" [lindex $msg 0]] \
                  [lindex $msg 1]] {1 error}
    }

    group G {
        # a pick mode owns the design window
        find $key wn
        ase::ui::select_on_design $key {save 1 plot 0}
        update
        set up [expr {[info exists ase::ui::sod(active)] && $ase::ui::sod(active) eq $key}]
        set msg [find $key wn 1]
        set w1 [where]
        catch {ase::ui::sod_end $key}
        update
        check "G under a pick mode Find does not start, and says how to end it" \
            [list $up [string match "*Select On Design is picking on the design; end it with Esc, then ask again" [lindex $msg 0]] [lindex $msg 1]] \
            {1 1 error}
        # two sessions, two designs
        find $key wn
        set key2 [mksession g tb2]
        set top2 [ase::ui::open $key2 colib tb2 g]
        update
        set msg2 [find $key2 wn]
        check "G a second session on a second design finds in its own" \
            [list [file tail [xschem get schname]] [lmap n [xschem selected_set] {set n}] [lindex $msg2 0]] \
            [list tb2.sch RA "ase: Find in design $DASH wn: 1 of 2, RA at the top level"]
        check "G what each session found is its own" \
            [list [dict get $ase::ui::varfind($key) inst] [dict get $ase::ui::varfind($key2) inst]] {R1 RA}
        check "G Find next of the first session is still there, and goes on in ITS design" \
            [list [next_state $key wn] [lindex [find $key wn 1] 0] [file tail [xschem get schname]]] \
            [list normal "ase: Find next $DASH wn: 2 of 3, R1 at x1" blk.sch]
        ase::ui::close $key2
        update
        check "G a closed session's Find is forgotten" [info exists ase::ui::varfind($key2)] 0
        # the design window opened on an ANCESTOR of a session's design: refused
        find $key wn ; find $key wn 1
        set keyo [mksession o blk]
        set topo [ase::ui::open $keyo colib blk o]
        update
        set w0 [where]
        set msgo [find $keyo wn]
        check "G a session whose design is a block, the window standing in that block below ITS top sheet: Find refuses, names the cure, and the window stays" \
            [list $w0 [string match "*the design window is opened on an ancestor of this session's design; open the design itself*ask again" [lindex $msgo 0]] \
                  [lindex $msgo 1] [where]] {{blk.sch .x1. R1 1} 1 error {blk.sch .x1. R1 1}}
        ase::ui::close $keyo
        update
        # the design window closed: Find next is greyed, says so when asked all
        # the same, and Find opens the design again
        find $key wn
        set n1 [next_state $key wn]
        set dw [ase::ui::annot_design_win $key]
        if {$dw ne {.drw}} { xschem new_schematic destroy $dw force } else { xschem clear force }
        update
        set n2 [next_state $key wn]
        pick_var $key wn
        set ::notices {}
        set r [ase::ui::var_find $key 1]
        check "G the design window closed: Find next is greyed out, and asked all the same it says the window is closed and names the cure" \
            [list $n1 [ase::ui::annot_design_win $key] $n2 $r [lindex $::notices end]] \
            [list normal {} disabled 0 [list "ase: Find next $DASH the design window is closed; use Find in design, which opens it again" error]]
        set msg [find $key wn]
        check "G and Find in design opens it again" [list [where] [lindex $msg 0]] \
            [list {tb.sch . R1 1} "ase: Find in design $DASH wn: 1 of 3, R1 at the top level"]
    }
    group Zclose {
        ase::ui::close $key
        update
        check "Z the session closed: nothing of its Find is left" [info exists ase::ui::varfind($key)] 0
    }
}

check "EVERY band above this one RAN TO ITS END (names of any abandoned band)" \
    [list [llength $::abortnames] $::abortnames] {0 {}}

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
