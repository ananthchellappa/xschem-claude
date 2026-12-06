# tests/headless/test_own_hilight_stays_1918.tcl -- a device highlighted by
# itself keeps its colour, and the memory undo engine frees what it holds
# (issue 1918).
#
# A device whose symbol or instance carries `highlight=true` takes the colour
# of a net it sits on, when the option en_hilight_conn_inst is on. The
# highlight table could not tell that from the user's own highlight of the
# device (the device selected and the highlight key, `xschem
# hilight_instname`, a search): both were one row. So the first pass that
# cleared a net took the user's highlight away, and every reload of the sheet
# (the way back from a descend, an undo, a netlist) set the colours again from
# the nets alone. Now the row says whose it is (Hilight_hashentry.own).
#
# The memory undo engine, measured with the same stage: it frees the property
# strings of its slots when the stack is deleted, the colours after an undo
# come from the highlight table as on the disk engine, and the end of a
# hierarchy walk no longer pushes the sheet the walk loaded last into the
# undo history.
#
# Issue    doc/claude/issues/1918-*.md
# Spec     doc/claude/specs/net_hilight_styles.md, "An instance highlighted by itself"
# Code     hilight_inst_own(), propagate_hilights(), drill_hilight(),
#          hilight_snapshot_ctx(), hilight_snapshot_apply() (src/hilight.c);
#          mem_pop_undo(), mem_delete_undo() (src/in_memory_undo.c)
#
# What a row reads is what the user sees: the SVG export of the sheet, where a
# highlighted instance is drawn in its highlight's layer (`shown`), and the
# editor's own "select what is highlighted" (`lit`); the table beside them.
#
# Bands, each on the disk engine (D) and on the memory engine (M):
#   K   the user's own highlight and a net that is lit and cleared
#   L   a device lit through its net, and a pass that sets and clears at once
#   R   reloads of the sheet: descend and back, undo and redo, the walks
#   P   what a pick mode does: the table taken with -clear and put back; the
#       form of that value, which a build without issue 1918 must read too
# and once:
#   W   a tab opened by a descend: the copies of the table it is given (needs
#       a window; a `skip:` line without one)
#   V   the memory undo engine at exit: what it keeps does not grow with the
#       slots it filled, nor with the walks (child processes, allocation log)
#   U   the oldest undo step after a walk, the history full (child processes:
#       the base build dies there)
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_own_hilight_stays_1918
#   tests/headless/run_suites.sh test_own_hilight_stays_1918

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
set scratch [test_scratch own_hilight_stays_1918]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rfile {p} { set f [open $p r]; set t [read $f]; close $f; return $t }

# ---------------------------------------------------------------------------
# The fixture. Top: R1 carries highlight=true and sits between NA and NB; R2
# and R3 are plain resistors between NC and ND; x1 is a block between NA and
# NB. The block's sheet: R9 carries highlight=true, R8 does not, both between
# its ports A and B. Every net has two devices on it, so a netlist marks none.
# The sheets of band V have property strings (the six a memory undo slot holds).
# ---------------------------------------------------------------------------
set tail "G {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set props "G {-- vhdl text of the sheet, some bytes of it}\nK {type=subcircuit}\nV {// verilog text of the sheet}\nS {* spice text of the sheet}\nF {// spectre text of the sheet}\nE {# tedax text of the sheet}"
set sym "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append sym "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append sym "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append sym "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append sym "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
set blk "C {devices/iopin} -100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} -100 100 0 0 {name=p2 lab=B}
N -100 -100 300 -100 {lab=A}
N -100 100 300 100 {lab=B}
N 100 -100 100 -30 {lab=A}
N 100 100 100 30 {lab=B}
N 300 -100 300 -30 {lab=A}
N 300 100 300 30 {lab=B}
C {devices/res} 100 0 0 0 {name=R9 value=1k highlight=true}
C {devices/res} 300 0 0 0 {name=R8 value=1k}"
set top "N 0 -30 0 -100 {lab=NA}
N 0 30 0 100 {lab=NB}
N 300 -30 300 -100 {lab=NC}
N 300 30 300 100 {lab=ND}
N 600 -30 600 -100 {lab=NC}
N 600 30 600 100 {lab=ND}
N -40 300 -100 300 {lab=NA}
N 40 300 100 300 {lab=NB}
C {devices/lab_pin} 0 -100 0 0 {name=l1 lab=NA}
C {devices/lab_pin} 0 100 0 0 {name=l2 lab=NB}
C {devices/lab_pin} 300 -100 0 0 {name=l3 lab=NC}
C {devices/lab_pin} 300 100 0 0 {name=l4 lab=ND}
C {devices/lab_pin} -100 300 0 0 {name=l5 lab=NA}
C {devices/lab_pin} 100 300 0 0 {name=l6 lab=NB}
C {devices/lab_pin} 600 -100 0 0 {name=l7 lab=NC}
C {devices/lab_pin} 600 100 0 0 {name=l8 lab=ND}
C {devices/res} 0 0 0 0 {name=R1 value=1k highlight=true}
C {devices/res} 300 0 0 0 {name=R2 value=1k}
C {devices/res} 600 0 0 0 {name=R3 value=1k}
C {hlib/hblk.sym} 0 300 0 0 {name=x1}"
set vhead "v {xschem version=3.4.8RC file_version=1.3}"
wfile [file join $scratch hblk.sym] $sym
wfile [file join $scratch hblk.sch] "$vhead\n$tail\n$blk"
set TOPTEXT "$vhead\n$tail\n$top"
# band V: the same two sheets with property strings, under other names
wfile [file join $scratch vblk.sym] $sym
wfile [file join $scratch vblk.sch] "$vhead\n$props\n$blk"
wfile [file join $scratch vtop.sch] "$vhead\n$props\n[string map {hlib/hblk.sym hlib/vblk.sym} $top]"
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE hlib $scratch"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}

proc fresh {eng} {
    set f [file join $::scratch work_$eng.sch]
    wfile $f $::TOPTEXT
    xschem set modified 0
    xschem load $f
    xschem undo_type $eng
    xschem unhilight_all
    return $f
}
# how many drawn elements of the sheet's SVG export are in the layer of each
# colour asked for: what is on the sheet in that highlight colour
proc shown {args} {
    set f [file join $::scratch shot.svg]
    file delete $f
    xschem print svg $f
    set t [rfile $f]
    set out {}
    foreach n $args { lappend out [regexp -all "class=\"l$n\"" $t] }
    return $out
}
# the instances the editor's own "select what is highlighted" takes
proc lit {} {
    xschem unselect_all
    xschem select_hilight_net
    set s [lsort [xschem selected_set]]
    xschem unselect_all
    return $s
}
# the rows of the highlight table: {token colour} each
proc table {} {
    set out {}
    foreach r [dict get [xschem hilight_snapshot] [xschem get current_win_path] nets] { lappend out [lrange $r 1 2] }
    return [lsort $out]
}
# the three, for a row
proc state {} { return [list [shown 7 9] [table] [xschem get hilight_nets]] }
set OPT0 [expr {[info exists ::en_hilight_conn_inst] ? $::en_hilight_conn_inst : 0}]

foreach {eng band} {disk D memory M} {
    set ::en_hilight_conn_inst 1
    # -----------------------------------------------------------------------
    # the fixture, and what one resistor and one net look like in a colour
    # -----------------------------------------------------------------------
    group "$band fixture" {
        fresh $eng
        set plain [shown 7 9]
        xschem hilight_instname -layer 7 R1
        set RES [lindex [shown 7] 0]
        set own [state]
        xschem unhilight_all
        set ::en_hilight_conn_inst 0
        xschem hilight_netname -layer 9 NA
        set NET [lindex [shown 9] 0]
        xschem unhilight_all
        set ::en_hilight_conn_inst 1
        check "$band fixture ($eng engine): nothing on the sheet is in colour 7 or 9; R1 highlighted by itself in 7 is drawn in it, with one row in the table; net NA in 9 with the option off is drawn in it and no device with it" \
            [list $plain [expr {$RES > 0}] $own [expr {$NET > 0}]] \
            [list {0 0} 1 [list [list $RES 0] {{{ R1} -7}} 1] 1]
        # what a row expects to read
        set OWN  [list [list $RES 0] {{{ R1} -7}} 1]
    }

    # -----------------------------------------------------------------------
    # K — the user's own highlight, and a net that is lit and cleared
    # -----------------------------------------------------------------------
    group "$band K" {
        fresh $eng
        xschem hilight_instname -layer 7 R1
        xschem hilight_netname -layer 9 NC
        set k1a [lindex [shown 7] 0]
        xschem unhilight_netname NC
        check "$band K1 R1 (highlight=true) highlighted by itself, then net NC, which it does not sit on, highlighted and unhighlighted: R1 is still drawn in its colour, its row is in the table, a highlight is present (in colour 7 while NC is lit; then colours 7 and 9, the table, present)" \
            [list $k1a [state]] [list $RES $OWN]
        # the editor's own gesture on a wire of NC
        set wnc -1
        for {set i 0} {$i < [xschem get wires]} {incr i} { if {[xschem net_name_at -wire $i] eq {NC}} { set wnc $i; break } }
        xschem unselect_all ; xschem select wire $wnc ; xschem hilight ; xschem unselect_all
        set k2a [list [expr {$wnc >= 0}] [expr {{NC} in [lmap r [table] { lindex $r 0 }]}]]
        xschem select wire $wnc ; xschem unhilight ; xschem unselect_all
        check "$band K2 ...and by the editor's own gesture, a wire of NC selected, highlighted and unhighlighted (the wire was found and NC was lit; then the state)" \
            [list $k2a [state]] [list {1 1} $OWN]
        # its own net
        xschem hilight_netname -layer 9 NA
        set k3a [shown 7 9]
        xschem unhilight_netname NA
        check "$band K3 the net R1 sits on, NA, highlighted in 9: R1 stays in its own colour and the net is drawn in 9 beside it; NA unhighlighted: R1 is as before (colours 7 and 9 while lit; then the state)" \
            [list $k3a [state]] [list [list $RES $NET] $OWN]
        # a second highlight of R1 does not replace the first, as for a net
        xschem hilight_instname -layer 9 R1
        check "$band K4 R1 highlighted a second time, in 9: the first highlight stands, as a net's does" [state] $OWN
        # the user's own way to take it off
        set k5 [xschem unhilight_instname R1]
        check "$band K5 `xschem unhilight_instname R1` takes it off: nothing is drawn in 7, the table is empty, no highlight is present (its answer; the state)" \
            [list $k5 [state]] {1 {{0 0} {} 0}}
        xschem hilight_instname -layer 7 R1
        xschem unselect_all ; xschem select instance R1 ; xschem unhilight ; xschem unselect_all
        check "$band K6 ...and so does the unhighlight of the selected device" [state] {{0 0} {} 0}
        # the selected device and the highlight key
        xschem unselect_all ; xschem select instance R1 ; xschem hilight ; xschem unselect_all
        set k7a [list [lit] [lmap r [table] { lindex $r 0 }]]
        xschem hilight_netname -layer 9 NC
        xschem unhilight_netname NC
        check "$band K7 R1 selected and highlighted with the editor's highlight command, then NC lit and cleared: R1 is still what `select what is highlighted` takes, and its row stands (before; after)" \
            [list $k7a [list [lit] [lmap r [table] { lindex $r 0 }]]] {{R1 {{ R1}}} {R1 {{ R1}}}}
        xschem unhilight_all
        # a label found by a search on its name
        xschem search exact 0 name l3
        set k8a [list [lit] [lmap r [table] { lindex $r 0 }]]
        xschem hilight_netname -layer 9 NA
        xschem unhilight_netname NA
        check "$band K8 a net label found by a search on its name (the search highlights what it finds), then NA lit and cleared: the label is still highlighted (before; after)" \
            [list $k8a [list [lit] [lmap r [table] { lindex $r 0 }]]] {{l3 {{  l3}}} {l3 {{  l3}}}}
        # ...and the user can take it off again, by either door
        set k8b [list [xschem instname_hilighted l3] [xschem unhilight_instname l3] [lit] [table] [xschem get hilight_nets]]
        xschem search exact 0 name l3
        xschem unselect_all ; xschem select instance l3 ; xschem unhilight ; xschem unselect_all
        xschem hilight_netname -layer 9 NA
        check "$band K8b ...and the label's own highlight can be taken off: `xschem instname_hilighted` answers 1 for it and `xschem unhilight_instname` takes it; and the unhighlight of the selected label, after which a net highlighted elsewhere does not bring it back (answer, taken, what is lit, the table, present; then what is lit beside NA's two labels: R1, through the net; and l3's row)" \
            [list $k8b [lsearch -all -inline -not [lit] l\[15\]] [lsearch -inline -index 0 [table] {  l3}]] {{1 1 {} {} 0} R1 {}}
        xschem unhilight_all
        # the user's own highlight of R1 taken off while its net is lit: R1 follows the net
        xschem hilight_instname -layer 7 R1
        xschem hilight_netname -layer 9 NA
        set k11a [shown 7 9]
        set k11b [xschem unhilight_instname R1]
        set k11c [shown 7 9]
        xschem unhilight_netname NA
        check "$band K11 R1 highlighted by itself in 7 and its net NA in 9; R1's own highlight taken off: R1 takes the net's colour at once; NA unhighlighted: nothing is left (colours 7 and 9 before; the answer; after; the state at the end)" \
            [list $k11a $k11b $k11c [state]] [list [list $RES $NET] 1 [list 0 [expr {$NET + $RES}]] {{0 0} {} 0}]
        # a highlight that drills through devices: it paints each device it passes
        set wna -1
        for {set i 0} {$i < [xschem get wires]} {incr i} { if {[xschem net_name_at -wire $i] eq {NA}} { set wna $i; break } }
        xschem hilight_instname -layer 9 R1
        xschem unselect_all ; xschem select wire $wna ; xschem hilight drill ; xschem unselect_all
        set k10a [list [lindex [shown 9] 0] [expr {{NB} in [lmap r [table] { lindex $r 0 }]}]]
        set d7a [lindex [shown 7] 0]
        xschem unhilight_all
        xschem unselect_all ; xschem select wire $wna ; xschem hilight drill ; xschem unselect_all
        set k10b [list [lindex [shown 9] 0] [expr {{ R1} in [lmap r [table] { lindex $r 0 }]}] [expr {[lindex [shown 7] 0] - $d7a}]]
        xschem unhilight_all
        check "$band K10 R1 highlighted by itself in 9, then NA highlighted with the drill, which goes through R1 to NB and paints the devices it passes: R1 stays in 9 (in colour 9, NB reached; control, the same drill with no highlight of R1's own: nothing in 9, R1 has the row of a device lit through its net, and the drill's colour holds one resistor more)" \
            [list $k10a $k10b] [list [list $RES 1] [list 0 1 $RES]]
        # controls: a plain device, and R1 with the option off
        xschem hilight_instname -layer 7 R2
        xschem hilight_netname -layer 9 NA
        xschem unhilight_netname NA
        set k9a [state]
        xschem unhilight_all
        set ::en_hilight_conn_inst 0
        xschem hilight_instname -layer 7 R1
        xschem hilight_netname -layer 9 NA
        xschem unhilight_netname NA
        set k9b [state]
        set ::en_hilight_conn_inst 1
        xschem unhilight_all
        check "$band K9 control: a plain device (R2), and R1 with the option off, keep their highlight through a net lit and cleared, as they always did" \
            [list $k9a $k9b] [list [list [list $RES 0] {{{ R2} -7}} 1] $OWN]
        # THE DEFAULT SETTING, the option off. One thing changed there with issue 1918 and
        # this row holds it by name: what a search found keeps the search's colour. Before,
        # the label took its net's colour and lost every colour when the net was cleared.
        set ::en_hilight_conn_inst 0
        xschem unhilight_all
        xschem search exact 0 name l1
        set LAB [lindex [shown 7] 0]
        set k12a [list [expr {$LAB > 0}] [lit] [lmap r [table] { lindex $r 0 }]]
        set lrow [lsearch -inline -index 0 [table] {  l1}]
        xschem hilight_netname -layer 9 NA
        set k12b [shown 7 9]
        xschem unhilight_netname NA
        set k12c [list [shown 7 9] [table] [xschem get hilight_nets]]
        set k12d [list [xschem unhilight_instname l1] [state]]
        set ::en_hilight_conn_inst 1
        check "$band K12 the option OFF, the default setting: a net label found by a search on its name (l1, on NA) keeps the search's colour while its net is highlighted in another colour and after that net is unhighlighted, until the user takes it off (found, drawn and in the table; colours 7 and 9 while NA is lit in 9: the label in the search's, the rest of the net in 9; after NA is cleared: the colours, the label's row as the search left it, a highlight present; `xschem unhilight_instname l1`: its answer, and nothing left)" \
            [list $k12a $k12b $k12c $k12d] \
            [list {1 l1 {{  l1}}} [list $LAB [expr {$NET - $LAB}]] [list [list $LAB 0] [list $lrow] 1] {1 {{0 0} {} 0}}]
    }

    # -----------------------------------------------------------------------
    # L — a device lit through its net
    # -----------------------------------------------------------------------
    group "$band L" {
        fresh $eng
        xschem hilight_netname -layer 9 NA
        set LIT [list [list 0 [expr {$NET + $RES}]] [lsort {{NA -9} {{  l1} -9} {{  l5} -9} {{ R1} -9}}] 1]
        check "$band L1 fixture: NA highlighted in 9 with the option on: R1 is drawn in 9 with the net, and has a row" [state] $LIT
        xschem wire 0 800 100 800
        xschem undo
        check "$band L2 an edit and its undo (the sheet read back, the colours set again in one pass that sets and clears): R1 is still drawn in its net's colour" [state] $LIT
        xschem redo
        xschem descend -inst x1
        xschem go_back
        check "$band L3 ...and after a redo, a descend into x1 and the way back (the level; colours 7 and 9)" \
            [list [xschem get currsch] [shown 7 9]] [list 0 [lindex $LIT 0]]
        xschem hilight_instname -layer 7 R1
        set l4a [shown 7 9]
        xschem unhilight_netname NA
        check "$band L4 R1, lit through NA, highlighted by itself in 7: it takes the user's colour; NA unhighlighted: R1 keeps it (colours 7 and 9 while NA is lit; then the colours, R1's row, a highlight present)" \
            [list $l4a [shown 7 9] [lsearch -inline -index 0 [table] { R1}] [xschem get hilight_nets]] \
            [list [list $RES $NET] [list $RES 0] {{ R1} -7} 1]
        xschem unhilight_all
        xschem hilight_netname -layer 9 NA
        xschem unhilight_netname NA
        check "$band L5 control: a device lit only through its net loses colour and row with the net (issue 1911)" [state] {{0 0} {} 0}
        xschem set modified 0
    }

    # -----------------------------------------------------------------------
    # R — reloads of the sheet
    # -----------------------------------------------------------------------
    group "$band R" {
        fresh $eng
        xschem hilight_instname -layer 7 R1
        xschem descend -inst x1
        set below [xschem get currsch]
        xschem go_back
        check "$band R1 R1 highlighted by itself, a descend into x1 and the way back: R1 is drawn in its colour (the level below; the level now; the state)" \
            [list $below [xschem get currsch] [state]] [list 1 0 $OWN]
        xschem wire 0 800 100 800
        xschem undo
        set r2a [state]
        xschem redo
        check "$band R2 ...an edit, its undo, its redo: the same after each" [list $r2a [state] [xschem get wires]] [list $OWN $OWN 9]
        # highlighted AFTER the edit
        xschem unhilight_all
        xschem wire 0 840 100 840
        xschem hilight_instname -layer 7 R1
        xschem undo
        set r3a [state]
        xschem redo
        check "$band R3 an edit, THEN the highlight of R1, then undo and redo: the highlight is no part of the undo history, R1 is drawn in it after each" \
            [list $r3a [state]] [list $OWN $OWN]
        xschem unhilight_all
        xschem hilight_instname -layer 7 R2
        xschem undo
        set r4a [state]
        xschem redo
        check "$band R4 ...the same for a plain device, R2" [list $r4a [state]] \
            [list [list [list $RES 0] {{{ R2} -7}} 1] [list [list $RES 0] {{{ R2} -7}} 1]]
        # a highlight taken off since the edit does not come back with an undo
        xschem wire 0 880 100 880
        xschem unhilight_all
        xschem undo
        check "$band R5 R2 highlighted, an edit, all highlights taken off, undo: nothing is drawn in the colour, the table is empty, no highlight is present" \
            [state] {{0 0} {} 0}
        xschem redo
        # the walks, on the sheet as the file has it (a wire of the rows above, hanging
        # in the air, is a net the netlist marks)
        fresh $eng
        foreach {name cmd} {
            netlist          {xschem netlist -noalert [file join $::scratch out.net]}
            list_hierarchy   {xschem list_hierarchy}
            hier_instances   {xschem hier_instances}
        } {
            xschem unhilight_all
            xschem hilight_instname -layer 7 R1
            set rc [catch {uplevel #0 $cmd} e]
            check "$band R6 R1 highlighted by itself, then `xschem $name`, which loads the sheets below and comes back: R1 is drawn in its colour, and nothing else is highlighted" \
                [list $rc [state]] [list 0 $OWN]
        }
        # on the lower sheet
        xschem unhilight_all
        xschem descend -inst x1
        xschem hilight_instname -layer 7 R9
        set r7a [shown 7 9]
        xschem hilight_netname -layer 9 A
        xschem unhilight_netname A
        set r7b [shown 7 9]
        xschem go_back
        set r7c [shown 7 9]
        xschem descend -inst x1
        check "$band R7 on the sheet of x1, R9 (highlight=true) highlighted by itself: drawn in 7; after its net A is lit and cleared; not on the top sheet; and again after the way up and down" \
            [list $r7a $r7b $r7c [shown 7 9] [lmap r [table] { lindex $r 0 }]] \
            [list [list $RES 0] [list $RES 0] {0 0} [list $RES 0] {{ R9}}]
        xschem go_back
        xschem unhilight_all
        xschem set modified 0
    }

    # -----------------------------------------------------------------------
    # P — the table taken with -clear and put back, as a pick mode does
    # -----------------------------------------------------------------------
    group "$band P" {
        fresh $eng
        xschem hilight_instname -layer 7 R1
        xschem hilight_netname -layer 9 NC
        set win [xschem get current_win_path]
        set snap [xschem hilight_snapshot -clear]
        set p1a [state]
        xschem hilight_restore $snap
        set p1b [lindex [shown 7] 0]
        xschem unhilight_netname NC
        check "$band P1 R1 by itself and net NC highlighted; `xschem hilight_snapshot -clear` takes all, `xschem hilight_restore` puts it back: R1 is drawn in its colour again, and still after NC is unhighlighted (cleared; colour 7 after the restore; the state at the end)" \
            [list $p1a $p1b [state]] [list {{0 0} {} 0} $RES $OWN]
        # the value must read in a build without issue 1918 too (the user runs one beside
        # this one), and such a build's value here. That build skips a key of the record
        # it does not know and refuses a row of `nets` that has not exactly six words.
        set rec [dict get $snap $win]
        set rows [dict get $rec nets]
        set ownrows [expr {[dict exists $rec own] ? [dict get $rec own] : {NO KEY own}}]
        check "$band P2 the value says whose a row is in a form a build without issue 1918 reads: every row of `nets` has six words, and the mark travels in the record's key `own`, which names R1's row and no net's (the lengths of the rows; the key)" \
            [list [lsort -unique [lmap r $rows { llength $r }]] $ownrows] [list 6 [list [list [xschem get sch_path] { R1}]]]
        # what that build writes: no key `own`
        set old [dict create $win [dict remove $rec own]]
        xschem unhilight_all
        set rc [catch {xschem hilight_restore $old} e]
        set p3a [lmap r [table] { lindex $r 0 }]
        set seven [dict create $win [dict replace $rec nets [lmap r $rows { linsert $r end 1 }]]]
        set bad   [dict create $win [dict replace $rec own {{. { R1} 1}}]]
        set stray [dict create $win [dict replace $rec own {{. { R77}}}]]
        set p3b [catch {xschem hilight_restore $seven}]
        set p3c [catch {xschem hilight_restore $bad}]
        set p3d [list [catch {xschem hilight_restore $stray}] [expr {{ R77} in [lmap r [table] { lindex $r 0 }]}]]
        check "$band P3 a value with no key `own`, as a build without issue 1918 writes it, is put back, and its rows are nobody's own (R1, which carries highlight=true, follows its nets again and none is lit); a row of `nets` with a seventh word is refused, as that build refuses it; a row of `own` that is not a path and a token is refused; a row of `own` for a row the value does not hold marks nothing (rc, NC back, R1's row there; rc of the seven words; rc of the bad `own`; rc of the stray one and whether it made a row)" \
            [list [list $rc [expr {{NC} in $p3a}] [expr {{ R1} in $p3a}]] $p3b $p3c $p3d] {{0 1 0} 1 1 {0 0}}
        xschem unhilight_all
        xschem set modified 0
    }
    xschem set modified 0
    xschem undo_type disk
}
set ::en_hilight_conn_inst $OPT0

# ---------------------------------------------------------------------------
# W — the mark in the copies of the table a descend into a new tab makes: the
# copy at the descend (copy_hilights()), and the one a highlight made
# afterwards in the tab above sends down (net_hilight_copy_table_from()). The
# tab below then goes back up to the top sheet with what it was given. And the
# tab that `xschem hilight_restore` fills from another window's record.
# ---------------------------------------------------------------------------
if {[catch {winfo exists .}]} {
    puts "skip: W the user's own highlight in a tab opened by a descend (tabs need a window)"
} else {
    group W {
        set ::en_hilight_conn_inst 1
        fresh disk
        xschem hilight_instname -layer 7 R1
        set WRES [lindex [shown 7] 0]
        xschem unhilight_all
        set first [xschem get current_win_path]
        # the tab is there first, the highlight comes after and is sent down
        hi_descend inst=x1 target=new_tab
        update
        set below [xschem get current_win_path]
        set w1a [list [expr {$below ne $first}] [xschem get currsch]]
        xschem new_schematic switch $first
        xschem hilight_instname -layer 7 R1
        update
        xschem new_schematic switch $below
        xschem go_back
        update
        set w1b [list [xschem get currsch] [lindex [shown 7] 0]]
        xschem hilight_netname -layer 9 NC
        xschem unhilight_netname NC
        check "W1 a tab opened by a descend into x1, then R1 highlighted by itself in the tab above: the tab below, gone back up to the top sheet, draws R1 in its colour, and still after a net is lit and cleared there (a second tab, one level down; the level and colour 7 after the way up; colour 7 at the end; one resistor is that many)" \
            [list $w1a $w1b [lindex [shown 7] 0] [expr {$WRES > 0}]] [list {1 1} [list 0 $WRES] $WRES 1]
        xschem unhilight_all
        xschem set modified 0
        xschem new_schematic switch $first
        xschem new_schematic destroy $below {}
        update
        # the highlight stands first, the descend copies it
        xschem unhilight_all
        xschem hilight_instname -layer 7 R1
        hi_descend inst=x1 target=new_tab
        update
        set below [xschem get current_win_path]
        set w2a [list [expr {$below ne $first}] [xschem get currsch]]
        xschem go_back
        update
        set w2b [list [xschem get currsch] [lindex [shown 7] 0]]
        xschem hilight_netname -layer 9 NC
        xschem unhilight_netname NC
        check "W2 R1 highlighted by itself, then a descend into x1 in a new tab: that tab, gone back up to the top sheet, draws R1 in its colour, and still after a net is lit and cleared there" \
            [list $w2a $w2b [lindex [shown 7] 0]] [list {1 1} [list 0 $WRES] $WRES]
        xschem unhilight_all
        xschem set modified 0
        xschem new_schematic switch $first
        xschem new_schematic destroy $below {}
        update
        # the value taken first, the tab opened afterwards: the value has no record for
        # it, and `xschem hilight_restore` fills it from the first record, marks included
        xschem unhilight_all
        xschem hilight_instname -layer 7 R1
        set snap [xschem hilight_snapshot]
        hi_descend inst=x1 target=new_tab
        update
        set below [xschem get current_win_path]
        set w3a [list [expr {$below ne $first}] [xschem get currsch] [expr {$below in [dict keys $snap]}]]
        set w3r [expr {[xschem hilight_restore $snap] == [dict size $snap]}]
        xschem go_back
        update
        set w3b [list [xschem get currsch] [lindex [shown 7] 0]]
        xschem hilight_netname -layer 9 NC
        xschem unhilight_netname NC
        check "W3 R1 highlighted by itself and the value of `xschem hilight_snapshot` taken, then a tab opened by a descend into x1, for which the value has no record, and the value put back from that tab: the tab, gone back up to the top sheet, draws R1 in its colour, and still after a net is lit and cleared there (a second tab, one level down, not among the value's records; every window the value has a record for is put back as it was; the level and colour 7 after the way up; colour 7 at the end)" \
            [list $w3a $w3r $w3b [lindex [shown 7] 0]] [list {1 1 0} 1 [list 0 $WRES] $WRES]
        xschem unhilight_all
        xschem set modified 0
        xschem new_schematic switch $first
        xschem new_schematic destroy $below {}
        update
        xschem unhilight_all
        set ::en_hilight_conn_inst $OPT0
    }
}

# ---------------------------------------------------------------------------
# V — the memory undo engine at exit. A slot holds the six property strings of
# the sheet; they were freed nowhere when the stack is deleted, so the engine
# kept one set for every slot it had filled. A hierarchy walk fills one slot
# above the stack (mem_pop_undo() pushes before it reads back) and fills the
# same one again the next time: a walk adds one slot once, and nothing per
# walk. No row inside this process can see what is left at exit: child
# xschems, an allocation log (`-d 3 -l <log>`) and src/track_memory.awk's
# total.
# ---------------------------------------------------------------------------
group V {
    set child [file join $scratch v_child.tcl]
    wfile $child [string map [list @SCRATCH@ [list $scratch] @DEFS@ [list $::XSCHEM_LIBRARY_DEFS]] {
        set no_recent_files 1
        set ::XSCHEM_LIBRARY_DEFS @DEFS@
        set ::library_registry_defs_only 1
        set ::XSCHEM_LIBRARY_PATH {}
        xschem load [file join @SCRATCH@ vtop.sch]
        xschem undo_type $::env(V1918_ENG)
        for {set k 0} {$k < $::env(V1918_EDITS)} {incr k} { xschem wire 0 [expr {800 + 40*$k}] 100 [expr {800 + 40*$k}] }
        for {set k 0} {$k < $::env(V1918_WALKS)} {incr k} { xschem netlist -noalert [file join @SCRATCH@ v_out.net] }
        puts "V1918 child: [xschem get wires] wires, netlist [file exists [file join @SCRATCH@ v_out.net]], [string length [xschem get schprop]] bytes of spice text"
        xschem set modified 0
        exit 0
    }]
    proc v_left {eng edits walks} {
        set log [file join $::scratch v_left.log]
        file delete -force $log [file join $::scratch v_out.net]
        set out {}
        catch {exec env V1918_ENG=$eng V1918_EDITS=$edits V1918_WALKS=$walks [info nameofexecutable] --pipe -q --nolog --nogui --norecent -d 3 -l $log --script [file join $::scratch v_child.tcl] 2>@1} out
        set said {}
        regexp -line {^V1918 child: (.*)$} $out -> said
        if {![file exists $log]} { return [list NOLOG $said] }
        if {[catch {exec awk -f [file join $::repo src track_memory.awk] $log nosource} rep]} { return [list ERR $said] }
        file delete -force $log
        if {![regexp {Total leaked memory = ([0-9]+)} $rep -> total]} { return [list NOTOTAL $said] }
        return [list $total $said]
    }
    set e1   [v_left memory 1 0]
    set e4   [v_left memory 4 0]
    set e1w1 [v_left memory 1 1]
    set e1w4 [v_left memory 1 4]
    check "V fixture: each child made its edits and its netlists on the memory engine, on a sheet with property strings (what each said)" \
        [list [lindex $e1 1] [lindex $e4 1] [lindex $e1w1 1] [lindex $e1w4 1] [string is integer -strict [lindex $e1 0]]] \
        [list {9 wires, netlist 0, 25 bytes of spice text} {12 wires, netlist 0, 25 bytes of spice text} \
              {9 wires, netlist 1, 25 bytes of spice text} {9 wires, netlist 1, 25 bytes of spice text} 1]
    check "V1 the memory undo engine frees the property strings of its slots when the stack is deleted: four edits leave at exit what one edit leaves" \
        [lindex $e4 0] [lindex $e1 0]
    check "V2 ...and a hierarchical netlist, which fills one slot above the stack, leaves no more than no netlist" \
        [lindex $e1w1 0] [lindex $e1 0]
    check "V3 a walk adds nothing per walk: four netlists leave what one leaves" \
        [lindex $e1w4 0] [lindex $e1w1 0]
    file delete -force $child
}

# ---------------------------------------------------------------------------
# U — the oldest undo step after a hierarchy walk, once the undo history is
# full. mem_pop_undo() pushed the sheet in the window before it read the
# walk's own slot back, for redo == 4 as for a plain undo; at the end of a
# walk that sheet is the last one the walk loaded, a lower one with its
# symbols removed, and with the history full it went into the slot of the
# oldest step. The user's undo back to that step then put the lower sheet into
# the window, and the program died. Child processes: a row here must be able
# to say so.
# ---------------------------------------------------------------------------
group U {
    set child [file join $scratch u_child.tcl]
    wfile $child [string map [list @SCRATCH@ [list $scratch] @DEFS@ [list $::XSCHEM_LIBRARY_DEFS]] {
        set no_recent_files 1
        set ::XSCHEM_LIBRARY_DEFS @DEFS@
        set ::library_registry_defs_only 1
        set ::XSCHEM_LIBRARY_PATH {}
        xschem load [file join @SCRATCH@ vtop.sch]
        xschem undo_type $::env(U1918_ENG)
        set edits 100
        for {set k 0} {$k < $edits} {incr k} { xschem wire [expr {1000 + 40*$k}] 800 [expr {1020 + 40*$k}] 800 }
        switch $::env(U1918_WALK) {
            netlist        { xschem netlist -noalert [file join @SCRATCH@ u_out.net] }
            list_hierarchy { xschem list_hierarchy }
            hier_instances { xschem hier_instances }
            none           { }
        }
        set n 0
        while {$n < 2 * $edits} { set w [xschem get wires]; xschem undo; if {[xschem get wires] == $w} break; incr n }
        set names {}
        foreach {i s t} [xschem instance_list] { lappend names $i }
        puts "U1918 child: of $edits edits $n undone, [xschem get wires] wires left, instances [lsort $names]"
        xschem set modified 0
        exit 0
    }]
    proc u_ask {eng walk} {
        set out {}
        set rc [catch {exec env U1918_ENG=$eng U1918_WALK=$walk [info nameofexecutable] --pipe -q --nolog --nogui --norecent --script [file join $::scratch u_child.tcl] 2>@1} out]
        if {![regexp -line {^U1918 child: (.*)$} $out -> said]} {
            return "NO ANSWER (the child said: [string range [string trim $out] end-80 end])"
        }
        return $said
    }
    set none(memory) [u_ask memory none]
    set none(disk)   [u_ask disk none]
    set undone -1
    regexp {^of 100 edits ([0-9]+) undone} $none(memory) -> undone
    check "U fixture: more edits than the undo history holds, then undo as far as it goes, with no walk: fewer steps than edits (the history was full), the top sheet's instances at the oldest step, the two engines alike" \
        [list [expr {$undone > 0 && $undone < 100}] [regexp {instances R1 R2 R3 l1 l2 l3 l4 l5 l6 l7 l8 x1$} $none(memory)] [expr {$none(disk) eq $none(memory)}]] {1 1 1}
    foreach walk {netlist list_hierarchy hier_instances} {
        check "U1 the memory undo engine, the history full, then `xschem $walk`, then undo as far as it goes: the oldest step is the one it is with no walk (the top sheet, the same steps and wires)" \
            [u_ask memory $walk] $none(memory)
    }
    set dsk {}
    foreach walk {netlist list_hierarchy hier_instances} { lappend dsk [expr {[u_ask disk $walk] eq $none(disk)}] }
    check "U2 control: the same on the disk engine, which never pushed there" $dsk {1 1 1}
    file delete -force $child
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
