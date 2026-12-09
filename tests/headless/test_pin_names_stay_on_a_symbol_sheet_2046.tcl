# test_pin_names_stay_on_a_symbol_sheet_2046.tcl -- issue 2046: the names of the pins stay on a
# symbol sheet through `u` and `U` in any netlist mode, with the undo on disk as in memory; the
# command that makes a symbol pin, typed by a person on a sheet that is no symbol, refuses
# with a sentence (doc/claude/issues/2046-*.md; the card
# `pin-names-leave-a-symbol-sheet-at-u-when-its-netlist-mode-is-not-symbol`).
#
# The user's steps: a symbol sheet; Options > Netlist format / Symbol mode > `Spice netlist`;
# an edit; `u`: the names of ALL pins left the sheet, and `U` brought none back. The pins kept
# their `name` attribute. A pin of the form `Add Pin` came back from `U` with no name.
# The cause: the places that make the name texts again and keep them in step with a moved pin
# (synth_pin_views(), pin_views_reconcile_all(), pin_views_reconcile_after_move(),
# src/actions.c) asked the netlist mode, the form that makes the pins asks the sheet's name.
# Now all three ask symbol_sheet(): the symbol mode OR a `.sym` name.
#
#   N*  per netlist mode and undo kind: an edit, `u`, `U`; a pin of the form put down, `u`,
#       `U`; the walk of `u` and `U` against a hand list
#   M*  per netlist mode: a pin moved without its name; a name moved without its pin; a pin
#       copied; the names switched off and on; a reload; a netlist
#   F*  the form asks for the symbol's pin on that sheet in every mode
#   R*  the command typed by a person on a schematic refuses and leaves everything as it
#       was (display arm); the bare command, a script and a symbol sheet are let through
#   C*  the command with a place, a name and a direction marks the sheet as edited
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R10-G-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name pin_names_stay_on_a_symbol_sheet_2046
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]

# a symbol whose two pins own their name texts (as the form `Add Pin` makes them)
set SY [file join $scratch sy.sym]
set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append t "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append t "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 40 0 {}\n"
append t "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=in show_pinname=true name_dx=25 name_dy=-5 name_size=0.2}\n"
append t "B 5 37.5 -2.5 42.5 2.5 {name=B dir=out show_pinname=true name_dx=-25 name_dy=-5 name_size=0.2 name_flip=1}"
wfile $SY $t
set SY0 [rbin $SY]

# what a designer sees on the symbol sheet: the names painted on it, each with its place
proc namepos {} {
    xschem unselect_all
    set o {}
    for {set i 0} {$i < [xschem get texts]} {incr i} {
        xschem select text $i fast nodraw
        lassign [xschem selected_set text] n x y
        lappend o [list [xschem getprop text $i txt_ptr] $x $y]
        xschem unselect_all
    }
    return [lsort $o]
}
proc names {} { set o {} ; foreach e [namepos] { lappend o [lindex $e 0] } ; return $o }
proc pins {} { xschem get rects 5 }
proc pinidx {nm} {
    for {set i 0} {$i < [pins]} {incr i} { if {[xschem getprop rect 5 $i name] eq $nm} { return $i } }
    return -1
}
proc place_of {nm} { foreach e [namepos] { if {[lindex $e 0] eq $nm} { return [lrange $e 1 2] } } ; return none }
proc nlines {} { xschem get lines 4 }
proc inhand {} { expr {([xschem get ui_state] & 16384) != 0} }
# the symbol sheet again as it is saved, in a netlist mode, with an undo kind
proc symstart {mode undo} {
    fresh
    user_settings
    xschem load $::SY
    catch {xschem undo_type $undo}
    xschem set netlist_type $mode
    xschem zoom_full ; update idletasks
}
# an edit of the user's on the symbol sheet: one line away from the pins
proc sedit {} { xschem line 100 100 200 100 }
# a pin of the form `Add Pin`: its command as the form gives it, the pointer, one click
proc formpin {nm x y} {
    set ::pin_new_name $nm ; set ::pin_new_dir in
    xschem add_symbol_pin -place
    hover $x $y ; clickat $x $y
    esc
}

set MODES {symbol spice vhdl verilog tedax spectre}
foreach undo {disk memory} { foreach mode $MODES {
    set c "$mode/$undo"
    group N-$c {
        symstart $mode $undo
        check "N-$c-0 the symbol sheet in the mode `$mode`: two pins, their names on the sheet" \
            [list [pins] [names] [xschem get netlist_type]] [list 2 {A B} $mode]
        sedit
        ukey
        check "N-$c-1 an edit, `u`: the names of the pins are still on the sheet" [list [nlines] [names]] {1 {A B}}
        Ukey
        check "N-$c-2 `U`: the edit again, the names still there" [list [nlines] [names]] {2 {A B}}

        symstart $mode $undo
        sedit
        formpin C 0 60
        check "N-$c-3 a pin of the form `Add Pin` put down: three pins, three names" \
            [list [pins] [names] [inhand]] {3 {A B C} 0}
        set walk {}
        foreach k {ukey ukey ukey} { $k ; lappend walk [list [pins] [nlines] [names]] }
        check "N-$c-4 `u` three times: the pin with its name, the edit, nothing; the other names stay" \
            $walk {{2 2 {A B}} {2 1 {A B}} {2 1 {A B}}}
        set walk {}
        foreach k {Ukey Ukey Ukey} { $k ; lappend walk [list [pins] [nlines] [names]] }
        check "N-$c-5 `U` three times: the edit, the pin WITH ITS NAME, nothing" \
            $walk {{2 2 {A B}} {3 2 {A B C}} {3 2 {A B C}}}
        check "N-$c-6 ...and the pins kept their name attribute all along" \
            [lsort [list [xschem getprop rect 5 0 name] [xschem getprop rect 5 1 name] [xschem getprop rect 5 2 name]]] {A B C}
    }
}}

foreach mode $MODES {
    group M-$mode {
        symstart $mode disk
        set a0 [place_of A]
        xschem select rect 5 [pinidx A]
        xschem move_objects 0 100
        xschem unselect_all
        check "M-$mode-0 the pin A moved 100 down without its name: the name goes with it" \
            [place_of A] [list [lindex $a0 0] [expr {[lindex $a0 1] + 100}]]
        ukey
        check "M-$mode-1 `u`: the pin and its name are back where they were" [place_of A] $a0

        symstart $mode disk
        set b0 [place_of B]
        for {set i 0} {$i < [xschem get texts]} {incr i} {
            if {[xschem getprop text $i txt_ptr] eq {B}} { xschem select text $i }
        }
        xschem move_objects 0 -40
        xschem unselect_all
        check "M-$mode-2 the NAME of B moved 40 up without its pin: the pin's attribute holds the new place (a save keeps it)" \
            [list [place_of B] [xschem getprop rect 5 [pinidx B] name_dy]] [list [list [lindex $b0 0] [expr {[lindex $b0 1] - 40}]] -45]

        symstart $mode disk
        xschem select rect 5 [pinidx A]
        xschem copy_objects 0 100
        xschem unselect_all
        check "M-$mode-3 the pin A copied: the copy has its name on the sheet too" [list [pins] [llength [names]]] {3 3}

        symstart $mode disk
        xschem pin_names off
        set off [names]
        xschem pin_names auto
        check "M-$mode-4 the names switched off (Symbol > Pin names > `Hide all pin names`) and on again (`Auto`): none, then both" \
            [list $off [names]] {{} {A B}}

        symstart $mode disk
        sedit ; ukey
        xschem set_modify 0
        xschem reload
        check "M-$mode-5 a reload: the names are on the sheet, and the sheet is in the symbol mode again" \
            [list [pins] [names] [xschem get netlist_type]] {2 {A B} symbol}

        # the netlist's own walk reads the sheet back through the undo. In the mode `spice` only:
        # in the symbol mode a netlist asks which mode is meant and waits for an answer
        if {$mode eq {spice}} {
            symstart $mode disk
            sedit
            catch {xschem netlist}
            check "M-$mode-6 a netlist asked for on the symbol sheet with an edit: the names are on the sheet, the edit too" \
                [list [names] [nlines]] {{A B} 2}
        }
    }
}

group F {
    foreach mode $MODES {
        symstart $mode disk
        check "F-$mode the form `Add Pin` asks for the symbol's pin on a symbol sheet in the mode `$mode`" \
            [addpin::place_verb] add_symbol_pin
    }
    fresh ; user_settings
    check "F-sch ...and for a pin of the schematic on the bench" [addpin::place_verb] add_sch_pin
}

# a line a person types at a door (the Command window, the Execute TCL dialog: issue 1930's
# mark), in a session a person drives (the suites are started with --pipe)
proc typed {script} {
    set had [info exists ::cli_opt_pipe] ; if {$had} { set p0 $::cli_opt_pipe }
    set ::cli_opt_pipe 0
    set m [typed_mark_on]
    set code [catch {uplevel #0 $script} res]
    typed_mark_off $m
    if {$had} { set ::cli_opt_pipe $p0 } else { unset -nocomplain ::cli_opt_pipe }
    return [list $code $res]
}
# whether it refused, and how its sentence begins
proc refusal {r} { list [lindex $r 0] [string range [lindex $r 1] 0 23] }
set NOT {add_symbol_pin: not done}
group R {
    start
    set ::pin_new_name TYPEDPIN ; set ::pin_new_dir in
    if {$GUI} {
        check "R0 the command of the symbol's form typed on the bench (a schematic): it refuses with a sentence" \
            [refusal [typed {xschem add_symbol_pin -place}]] [list 1 $NOT]
        check "R1 ...nothing is in hand, the bench is as it was, a clean title, nothing beside it" \
            [list [inhand] [seen] [pins] [beside]] {0 {12 3 0 0} 0 {}}
        ukey
        check "R2 ...and `u` then finds nothing to take back" [seen] {12 3 0 0}
        start
        edit
        set b0 [rbin $TBB]
        check "R3 with an unsaved edit on the bench: it refuses the same" [refusal [typed {xschem add_symbol_pin -place}]] [list 1 $NOT]
        check "R4 ...the edit, the `*` and the autosave file are as they were" \
            [list [seen] [inhand] [expr {[rbin $TBB] eq $b0}]] {{12 4 0 1} 0 1}
        ukey
        check "R5 ...`u` takes the edit back, and only it" [seen] {12 3 0 1}
        start
        check "R6 the same command with a place, a name and a direction typed there: it refuses, no pin is made" \
            [list [refusal [typed {xschem add_symbol_pin 600 -300 TYPEDPIN in}]] [pins] [seen]] [list [list 1 $NOT] 0 {12 3 0 0}]
        set said [lindex [typed {xschem add_symbol_pin -place}] 1]
        check "R7 the sentence names the cure that holds (Symbol > Place symbol pin) and no other" \
            [list [regexp {For a schematic pin use Symbol > Place symbol pin\.$} $said] [regexp {Symbol global attrs} $said]] {1 0}
        # a sheet in the symbol mode is a symbol sheet while it is in that mode: let through
        start
        xschem set netlist_type symbol
        check "R8 after Options > Netlist format / Symbol mode > `Symbol global attrs` the typed command places the pin" \
            [list [lindex [typed {xschem add_symbol_pin -place}] 0] [inhand]] {0 1}
        esc
        xschem set netlist_type spice
        # the symbol sheet, in a mode that is not the symbol mode: let through
        symstart spice disk
        check "R9 typed on a symbol sheet in the mode `spice`: the pin is in hand" \
            [list [lindex [typed {xschem add_symbol_pin -place}] 0] [inhand]] {0 1}
        esc
    } else {
        puts "skip: R0 to R9 -- a command is typed at a door (the Command window) only with a display"
    }
    # a script, a suite, a line on the pipe: as before
    start
    set n0 [llength [xschem objects]]
    xschem add_symbol_pin -place
    check "R10 the command given by a script on the bench places the pin as before" \
        [list [inhand] [expr {[llength [xschem objects]] > $n0}]] {1 1}
    esc
    check "R11 ...Escape takes it away: the bench as it was" [list [inhand] [seen] [beside]] {0 {12 3 0 0} {}}
}

# the command with a place, a name and a direction is an edit as any other: the `*`, the autosave
# file, the question at a close
group C {
    symstart symbol disk
    xschem add_symbol_pin 0 80 NEWC in
    check "C0 `xschem add_symbol_pin 0 80 NEWC in` on the symbol sheet: the pin with its name; the sheet is marked as edited and its autosave file is beside it" \
        [list [pins] [names] [xschem get modified] [beside]] {3 {A B NEWC} 1 sy~.sym}
    if {$GUI} {
        check "C1 ...the title carries the `*`" [string index [wm title [xschem get topwindow]] end] *
        set ::C_ASKS {}
        rename ask_save ask_save_2046
        proc ask_save {args} { lappend ::C_ASKS [expr {[llength $args] ? [lindex $args 0] : {save file?}}] ; return {} }
        catch {xschem clear}
        rename ask_save {} ; rename ask_save_2046 ask_save
        check "C2 ...File > `Clear Schematic` (the command `xschem clear`) asks `save file?`; answered Cancel, the pin is still on the sheet" \
            [list $::C_ASKS [pins] [file tail [xschem get schname]]] {{{save file?}} 3 sy.sym}
    } else {
        puts "skip: C1, C2 -- the title and the question at a close need a display"
    }
    ukey
    check "C3 `u` takes the pin and its name back" [list [pins] [names]] {2 {A B}}
    xschem set_modify 0
}

check "E0 the symbol's file is as the fixture wrote it" [expr {[rbin $SY] eq $SY0}] 1
catch {xschem undo_type disk}
xschem set netlist_type spice
xschem set_modify 0
finish
