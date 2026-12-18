# test_same_cell_refusal_where_you_look_2348.tcl -- issue 2348
# (doc/claude/issues/2348-*.md): a refusal of the same-cell key (Ctrl-Alt-h of the Cadence
# key set, `select_same_cell`, utils/select_same_cell.tcl) is said short where the designer
# looks too.
#
# The key changes nothing when what is selected names no cell (a wire, several things, a
# note with no lib/cell in it, nothing here and nothing in the Library Manager). Its
# sentence was said in the Command window alone, which lies under the schematic window in
# the layout the workarea's start line gives. The whole sentence stays there, word for
# word; a short form that names the way out is said in the status line of the window the
# editor is on, by the proc of issue 2321 (xschem::short_say, src/ciw.tcl).
#
# Bands (both arms)
#   I2348-N  the words: every refusing arm hands its whole sentence to the Command window
#            and leaves the selection as it was; where no window can show a short line
#            nothing is written and nothing raises; the key's own use says no short form
# Bands (display arm only; the suite makes the Command window where the run has none)
#   I2348-S  the short form in the status line, held, for each refusing arm; what is
#            selected stays selected, by each object's own identity (a wire, a wire and a
#            device, nothing, a note, one pin of a device); one key further on
#            (`u`, the Delete key, `u`); a move under way keeps its own line and goes on;
#            a form that waits keeps the keyboard and stays up
# Bands (with the session log: run_suites.sh --logdir, the display lane of the full run)
#   I2348-L  a refusal writes no line into the session log's file; the log given again
#            in this xschem and in a FRESH xschem (another process) ends as the session,
#            with one key further on in both (the Delete key, `u`)
#
# Controls (rows that say where the short form is NOT written)
#   I2348-N3 the key's own use (one instance selected)
#   I2348-S6 a move under way: the status line is the move's own
#
#   I2348-D  three more doors of the Cadence key set that answered in the Command window
#            alone and say a short form now: Ctrl-e and Alt-e at the top level
#            (cadence::return_one_level, cadence::return_to_top, utils/cadence_nav.tcl) and
#            the text-size keys with nothing selected (textsize_apply,
#            utils/text_resize.tcl); Ctrl-e one level down goes up and says no short form
#
#   I2348-R  the other doors of the key set that answered in the Command window alone: the
#            key `d` with nothing selected, Alt-x, Ctrl-Shift-n, Ctrl-Alt-d, Ctrl-Alt-n,
#            Ctrl-Alt-s (it raises the Library Manager), the wheel with Alt and with
#            Alt-Shift, Alt-Shift-c, the ports and wire-labels toggle; a picked cell with no
#            symbol view, a sheet that is editable or read-only already, the way down and
#            the way up that fail, the highlight style that cannot be stepped; each row's
#            name says how the door is reached here
#
# In the bands N, S, D and L the keys themselves are not pressed: their bindings run the
# procs named above, and the rows call those procs. Seen red on the helpers before the cure (S2348_UTILS names a
# folder that holds them): doc/claude/left_1915_batch/receipts/R15-I-fix.md.
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_same_cell_refusal_where_you_look_2348
#   tests/headless/run_suites.sh test_same_cell_refusal_where_you_look_2348
#   tests/headless/run_suites.sh --logdir test_same_cell_refusal_where_you_look_2348

set PL_SUITE [file normalize [info script]]
source [file join [file dirname [info script]] press_lines_2249.tcl]
source [file join [file dirname [info script]] scratch.tcl]
set suite_name same_cell_refusal_2348
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]

# The window's own size, before the first sheet: the clicks below are worked out from the zoom
# that zoom_full gives, and a test home that other suites used hands on the last window's size.
if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}
set ::autosave_backup 0

# the helpers the Cadence key set sources from utils/, as src/cadence_style_rc does; the
# helper of the key as it was before the cure, for a run that shows the rows red (the receipt)
set uerr {}
proc helper_file {f} {
    set p [file join $::repo utils $f.tcl]
    if {[info exists ::env(S2348_UTILS)] && [file exists [file join $::env(S2348_UTILS) $f.tcl]]} {
        set p [file join $::env(S2348_UTILS) $f.tcl]
        puts "note: S2348_UTILS is set: the helper under test is $p, NOT the tree's utils/$f.tcl"
    }
    return $p
}
foreach f {lib_mgr_helpers cadence_nav bus_resize text_resize select_same_cell find_helper} {
    if {[catch {uplevel #0 [list source [helper_file $f]]} e]} { lappend uerr $f }
}
# the helpers of the other doors of the key set (one of them binds its own key on the canvas)
set uerr2 {}
if {$GUI} {
    foreach f {bus_transpose cadence_clip toggle_pins_netlabels hilight_style_nav} {
        if {[catch {uplevel #0 [list source [helper_file $f]]} e]} { lappend uerr2 $f }
    }
}

# the sentences of the key, whole, and their short forms as the status line shows them
set W_KIND {select one instance, one lib/cell(/view) note, or nothing (use the Library Manager)}
set W_NONE {nothing selected, and the Library Manager is not open}
set W_NOTE {no lib/cell(/view) token in the selected note}
set S_KIND {Same cell: select one instance or one lib/cell note first; see the Command window}
set S_NOTE {Same cell: the selected note names no lib/cell; see the Command window}
set W_TOP  {already at top level}
set W_SIZE {text size: select text notes, pins or net labels first}
set S_TOP  {Already at the top level; see the Command window}
set S_SIZE {Text size: select text notes, pins or net labels first; see the Command window}
set WIRE {200 -100 200 -30}                       ;# the bench's wire over R1, by where it lies

# what the Command window is told: every line handed to ciw_echo is noted and handed on
set ::shown {}
if {[info procs ciw_echo] ne {}} {
    rename ciw_echo ciw_echo_2348
    proc ciw_echo {line {tag {}}} { lappend ::shown [list $line $tag] ; catch {ciw_echo_2348 $line $tag} ; return }
}
# the key's proc: -> {what it raised, what the Command window was told}
proc key_h {} { set ::shown {} ; set rc [catch {select_same_cell} e] ; update idletasks ; list $rc $::shown }
# another door's proc, the same way
proc door {args} { set ::shown {} ; set rc [catch {uplevel #0 $args} e] ; update idletasks ; list $rc $::shown }
# A form named by its title is waited for with a bound (no fixed wait: the machine is shared),
# then `script` is carried out once while it waits (`need`: a widget of the form that must
# be there), then the form is left by `leave`. A form
# that does not come up within the bound is taken down, so that the row fails by its answer.
proc when_up {title need script leave {n 0}} {
    if {![winfo exists .dialog] || ![winfo ismapped .dialog] || [catch {wm title .dialog} t] || $t ne $title || ![winfo exists $need]} {
        if {$n < 150} { set ::when_up_t [after 100 [list when_up $title $need $script $leave [expr {$n + 1}]]] } \
        else { catch {set ::search_found 1} ; catch {destroy .dialog} }
        return
    }
    catch {uplevel #0 $script}
    catch {uplevel #0 $leave}
    if {[winfo exists .dialog]} { catch {set ::search_found 1} ; catch {destroy .dialog} }
}
# A key of the sheet pressed through the binding the key set gives it: the line of
# src/cadence_style_rc that binds it on the canvas is read from that file and put on the
# canvas as it stands there, the canvas is given the keyboard (a key goes to the window
# that has it), the key is given to the canvas, and the binding is taken off again. -> {what it raised, what the Command window was told}
proc rc_key {seq} {
    if {![info exists ::rc_lines]} { set f [open [file join $::repo src cadence_style_rc]] ; set ::rc_lines [split [read $f] \n] ; close $f }
    foreach l $::rc_lines {
        if {[string first "bind .drw <$seq>" $l] == 0 && [regexp {\{(.*)\}\s*$} $l -> body]} {
            bind .drw <$seq> $body
            focus -force .drw ; update
            set ::shown {} ; set rc [catch {event generate .drw <$seq>} e] ; update idletasks
            bind .drw <$seq> {}
            return [list $rc $::shown]
        }
    }
    return [list NOBINDING $seq]
}
# a key the canvas has a binding for already (a helper's own), pressed through it
proc bound_key {seq} { focus -force .drw ; update ; set ::shown {} ; set rc [catch {event generate .drw <$seq>} e] ; update idletasks ; list $rc $::shown }
# a key the editor's own key handler takes (its keysym), the pointer over the sheet
proc ed_key {sym} { set ::shown {} ; pl_hover 275 70 ; set rc [catch {pl_key $sym} e] ; update idletasks ; list $rc $::shown }
# one refusing door: the status line blanked, the door pressed (a script that answers as the
# procs above do) -> the status line's words and whether they are held, the first sentence
# the Command window was told (with the session log on a command's own line is shown there
# too: it is no sentence), whether what was selected is as it was
proc refused {script} {
    s_clear ; set s0 [pl_sel]
    set r [uplevel #0 $script]
    set said {}
    foreach e [lindex $r 1] { if {![string match {xschem *} [lindex $e 0]]} { set said [lindex $e 0] ; break } }
    list [s_line] [xschem get statusmsg_hold] $said [expr {[pl_sel] eq $s0}]
}
proc want {short whole} { list "$short; see the Command window" 1 $whole 1 }
# the status line of the window the editor is on: the label where there is one
proc s_line {} {
    if {$::GUI} {
        set w [xschem get top_path].statusbar.1
        if {[winfo exists $w]} { return [$w cget -text] }
    }
    return [xschem get statusmsg]
}
proc s_clear {} { catch {xschem statusmsg { }} ; if {$::GUI} { update } }
proc sel_wire {} { for {set i 0} {$i < [xschem get wires]} {incr i} { if {[lrange [xschem wire_coord $i] 0 3] eq $::WIRE} { xschem select wire $i ; return $i } } ; return -1 }
proc seldevs {st} { set o {} ; foreach s [dict get $st sel] { if {[lindex $s 0] eq {inst}} { lappend o [lindex $s 1] } } ; lsort $o }
proc has_wire {st} { expr {[lsearch -exact [dict get $st wires] $::WIRE] >= 0} }
proc note {text} { xschem text 100 -250 0 0 $text {} 0.4 1 ; xschem unselect_all ; xschem select text [expr {[xschem get texts] - 1}] }

# ── the words, on both arms ──────────────────────────────────────────────────────────────
group N {
    begin $PL_USER
    set got {}
    s_clear
    xschem unselect_all ; sel_wire
    set s0 [pl_sel] ; lappend got [list wire [key_h] [expr {[pl_sel] eq $s0}]]
    xschem unselect_all ; sel_wire ; xschem select instance [pl_idx R1]
    set s0 [pl_sel] ; lappend got [list two [key_h] [expr {[pl_sel] eq $s0 && [llength $s0] == 2}]]
    xschem unselect_all
    catch {destroy .libmgr}
    set s0 [pl_sel] ; lappend got [list none [key_h] [expr {[pl_sel] eq $s0}]]
    note {a note that names no cell}
    set s0 [pl_sel] ; lappend got [list note [key_h] [expr {[pl_sel] eq $s0 && [llength $s0] == 1}]]
    check "I2348-N1 the helpers of the key load; the proc of Ctrl-Alt-h, with a wire selected, with a wire and a device selected, with nothing selected and no Library Manager, and with a note that names no cell selected: it raises nothing, hands its whole sentence to the Command window word for word (tagged as an error), and what was selected is still selected" \
        [list $uerr $got] [list {} [list \
            [list wire [list 0 [list [list $W_KIND error]]] 1] \
            [list two  [list 0 [list [list $W_KIND error]]] 1] \
            [list none [list 0 [list [list $W_NONE error]]] 1] \
            [list note [list 0 [list [list $W_NOTE error]]] 1]]]
    xschem set_modify 0

    begin $PL_USER
    s_clear
    xschem unselect_all ; sel_wire
    set r [key_h]
    if {!$GUI} {
        check "I2348-N2 NO DISPLAY: the refusal is said through the Command window's own way and nothing else is written: the proc raises nothing, the short form's proc answers nothing, and the status line's record holds no short form" \
            [list [lindex $r 0] [llength [lindex $r 1]] [catch {xschem::short_say {a short form}} a] $a [string match {*see the Command window*} [xschem get statusmsg]]] {0 1 0 {} 0}
    } else {
        puts "skip: I2348-N2 the refusal with no display (this arm has one; run_suites.sh --nogui runs it)"
    }
    s_clear
    xschem unselect_all ; xschem select instance [pl_idx R1]
    set r [key_h]
    check "I2348-N3 THE KEY'S OWN USE (R1 selected): R1 and RD end selected, the Command window is told the count, and no short form is written" \
        [list [lindex $r 0] [seldevs [pl_state]] [string match {selected 2 instance(s) of *} [lindex $r 1 end 0]] [string match {*see the Command window*} [s_line]]] \
        [list 0 {R1 RD} 1 0]
    xschem unselect_all
    s_clear
    set st0 [pl_state]
    set a [door cadence::return_one_level] ; set b [door cadence::return_to_top] ; set c [door textsize_apply grow] ; set d [door textsize_apply shrink]
    check "I2348-N4 THREE MORE DOORS, their whole sentences as they were: Ctrl-e's and Alt-e's procs at the top level and the text-size keys' proc with nothing selected raise nothing, hand the Command window their sentence word for word, and leave the sheet, the level and the selection as they were" \
        [list $a $b $c $d [expr {[pl_state] eq $st0}] [xschem get currsch]] \
        [list [list 0 [list [list $W_TOP {}]]] [list 0 [list [list $W_TOP error]]] [list 0 [list [list $W_SIZE {}]]] [list 0 [list [list $W_SIZE {}]]] 1 0]
}

if {!$GUI} {
    puts "skip: I2348-S I2348-D the short form in the status line (no display)"
} else {
    set made 0
    if {![winfo exists .ciw]} { catch {ciw_create} ; set made 1 ; update }
    group S {
        begin $PL_USER
        s_clear
        xschem unselect_all ; sel_wire
        set st0 [pl_state] ; set m0 [xschem get modified] ; set f0 [focus]
        set r [key_h]
        check "I2348-S1 A WIRE SELECTED: the status line of the window says the short form, held, and names the way out; the Command window has the whole sentence; the sheet, its unsaved mark, the selection (that wire, by where it lies) and the keyboard are as they were" \
            [list [s_line] [xschem get statusmsg_hold] [lindex $r 1 0 0] [expr {[pl_state] eq $st0}] [dict get [pl_state] sel] [expr {[xschem get modified] == $m0}] [expr {[focus] eq $f0}]] \
            [list $S_KIND 1 $W_KIND 1 [list [list wire $WIRE]] 1 1]
        pl_hover 275 70 ; pl_key 117
        set a [expr {[pl_state] eq $st0}]
        pl_key 65535
        set b [list [has_wire [pl_state]] [llength [dict get [pl_state] wires]] [expr {[dict get [pl_state] devs] eq [dict get $st0 devs]}]]
        pl_key 117
        set c [list [has_wire [pl_state]] [expr {[dict get [pl_state] wires] eq [dict get $st0 wires]}]]
        check "I2348-S2 ONE KEY FURTHER ON: `u` after the refusal changes nothing (the refusal made no step); the Delete key then takes that wire and nothing else; `u` puts it back" \
            [list $a $b $c] [list 1 [list 0 [expr {[llength [dict get $st0 wires]] - 1}] 1] {1 1}]
        xschem set_modify 0

        begin $PL_USER
        s_clear
        xschem unselect_all ; sel_wire ; xschem select instance [pl_idx R1]
        set s0 [pl_sel]
        set r [key_h]
        check "I2348-S3 A WIRE AND A DEVICE SELECTED: the same short form; both are still selected" \
            [list [s_line] [xschem get statusmsg_hold] [expr {[pl_sel] eq $s0}] [llength [pl_sel]]] [list $S_KIND 1 1 2]
        s_clear
        xschem unselect_all
        catch {destroy .libmgr}
        set r [key_h]
        check "I2348-S4 NOTHING SELECTED AND NO LIBRARY MANAGER: the short form names the way out; nothing is selected" \
            [list [s_line] [xschem get statusmsg_hold] [lindex $r 1 0 0] [llength [pl_sel]]] [list $S_KIND 1 $W_NONE 0]
        s_clear
        note {a note that names no cell}
        set r [key_h]
        check "I2348-S5 A NOTE THAT NAMES NO CELL SELECTED: its own short form; the note is still selected" \
            [list [s_line] [xschem get statusmsg_hold] [lindex $r 1 0 0] [llength [pl_sel]]] [list $S_NOTE 1 $W_NOTE 1]
        s_clear
        xschem unselect_all
        xschem select pin R1 0
        set p0 [list [xschem get lastsel] [cadence::selkind]]
        set r [key_h]
        check "I2348-S8 ONE PIN OF A DEVICE SELECTED (what a click on a pin's end selects where the key set selects pins): the short form, held; the Command window has the whole sentence; that pin is still the one thing selected" \
            [list [s_line] [xschem get statusmsg_hold] [lindex $r 1 0 0] $p0 [list [xschem get lastsel] [cadence::selkind]]] [list $S_KIND 1 $W_KIND {1 other} {1 other}]
        xschem unselect_all
        xschem set_modify 0

        begin $PL_USER
        s_clear
        xschem unselect_all ; sel_wire
        pl_hover 200 -60 ; pl_key 109 ; pl_hover 230 -40
        set mv [bit 32] ; set l0 [s_line]
        set r [key_h]
        set a [list $mv [bit 32] [string match {*see the Command window*} [s_line]] [lindex $r 1 0 0]]
        esc ; esc
        check "I2348-S6 A MOVE UNDER WAY (the wire in hand after `m`): the refusal is said in the Command window, the status line keeps the move's own words, and the move goes on; Escape then gives the move up and the sheet is as saved" \
            [list $a [bit 32] [has_wire [pl_state]]] [list [list 1 1 0 $W_KIND] 0 1]
        xschem set_modify 0

        begin $PL_USER
        s_clear
        xschem unselect_all ; sel_wire
        set ::s7 {}
        set ::when_up_t [after 100 [list when_up Search .dialog.but.cancel {
            set f0 [focus]
            set r [key_h]
            set ::s7 [list [winfo exists .dialog] [expr {[focus] eq $f0}] [s_line] [lindex $r 1 0 0] [dict get [pl_state] sel]]
        } {.dialog.but.cancel invoke}]]
        catch {property_search}
        after cancel $::when_up_t
        check "I2348-S7 WHILE THE FORM OF Tools > Search WAITS: the refusal leaves the form up and the keyboard where it was; the status line says the short form, the Command window the whole sentence, and the wire is still selected" \
            $::s7 [list 1 1 $S_KIND $W_KIND [list [list wire $WIRE]]]
        xschem unselect_all
        s_clear
    }
    group D {
        begin $PL_USER
        set st0 [pl_state]
        set got {}
        foreach {nm cmd} {ctrl-e cadence::return_one_level alt-e cadence::return_to_top grow {textsize_apply grow} shrink {textsize_apply shrink}} {
            s_clear
            set r [door {*}$cmd]
            lappend got [list $nm [s_line] [xschem get statusmsg_hold] [lindex $r 1 0 0] [expr {[pl_state] eq $st0}] [xschem get currsch]]
        }
        check "I2348-D1 Ctrl-e's and Alt-e's procs at the top level, and the text-size keys' proc with nothing selected: the status line says the short form, held; the Command window has the whole sentence; the sheet, the level and the selection are as they were" \
            $got [list [list ctrl-e $S_TOP 1 $W_TOP 1 0] [list alt-e $S_TOP 1 $W_TOP 1 0] [list grow $S_SIZE 1 $W_SIZE 1 0] [list shrink $S_SIZE 1 $W_SIZE 1 0]]
        s_clear
        down x1
        set l1 [xschem get currsch]
        set r [door cadence::return_one_level]
        check "I2348-D2 Ctrl-e's proc ONE LEVEL DOWN (a control): it goes up, the Command window is told nothing of the top level, and no short form is written" \
            [list $l1 [xschem get currsch] [lsearch -index 0 [lindex $r 1] $W_TOP] [string match {*see the Command window*} [s_line]]] {1 0 -1 0}
        xschem set_modify 0
    }
    group R {
        begin $PL_USER
        xschem unselect_all
        check "I2348-R1 THE KEY `d` WITH NOTHING SELECTED (the key given to the editor's own key handler): the short form, held; the Command window has the whole sentence; no mode is armed" \
            [list $uerr2 [refused {ed_key 100}] [xschem get ui_state]] [list {} [want {Deselect mode: select something first} {Deselect mode: nothing is selected.}] 0]
        unset -nocomplain ::cadence::last_loc
        check "I2348-R2 Alt-x WITH NO PLACE REMEMBERED (the key set's own binding, the key given to the canvas)" \
            [refused {rc_key Alt-Key-x}] [want {Go back down: no place is remembered for this window, use Alt-E first} {no remembered location for this window (use Alt-E first)}]
        set a [refused {rc_key Control-Shift-Key-N}]
        sel_wire
        set b [refused {rc_key Control-Shift-Key-N}]
        set sb [dict get [pl_state] sel]
        xschem unselect_all ; xschem select instance [pl_idx R1]
        set nw0 [llength [wm stackorder .]]
        set c [refused {rc_key Control-Shift-Key-N}]
        set w3 [want {Open read-only: select one instance or one lib/cell note first} {select one instance, or a lib/cell text note, to open its schematic (read-only)}]
        check "I2348-R3 Ctrl-Shift-n WITH NOTHING SELECTED, WITH A WIRE SELECTED AND WITH A DEVICE THAT HAS NO SCHEMATIC SELECTED (the key set's own binding, the key given to the canvas): the wire is still selected; no window is made for the device" \
            [list $a $b $sb $c [expr {[llength [wm stackorder .]] == $nw0}]] [list $w3 $w3 [list [list wire $WIRE]] [want {Open read-only: the selected instance has no schematic view} {selected instance has no schematic view}] 1]
        xschem unselect_all
        set a [refused {rc_key Control-Alt-Key-d}]
        sel_wire
        set b [refused {rc_key Control-Alt-Key-d}]
        note {a note that names no cell}
        set c [refused {rc_key Control-Alt-Key-d}]
        check "I2348-R4 Ctrl-Alt-d (the key set's own binding, the key given to the canvas) WITH NOTHING SELECTED AND NO PLACE REMEMBERED, WITH A WIRE SELECTED, WITH A NOTE THAT IS NO PATH SELECTED" \
            [list $a $b $c] [list \
                [want {Deep location: none is remembered, use Alt-E from a deep view first} {no remembered location (use Alt-E from a deep view first)}] \
                [want {Deep location: select nothing or one word/word/... note first} {Ctrl-Alt-D: select nothing (save Alt-E location) or a word/word/... note (descend)}] \
                [want {Deep location: the selected note is no word/word/... path} {selected note is not a deep location (word/word/...)}]]
        xschem set_modify 0

        begin $PL_USER
        xschem unselect_all
        catch {destroy .libmgr}
        check "I2348-R5 Ctrl-Alt-n WITH NO CELL PICKED IN THE LIBRARY MANAGER (the key set's own binding, the key given to the canvas): nothing is placed" \
            [list [refused {rc_key Control-Alt-Key-n}] [xschem get ui_state] [xschem get instances]] \
            [list [want {Place: select a cell in the Library Manager first} {select at least a cell in the Library Manager}] 0 [llength [pl_names [pl_state]]]]
        sel_wire
        set a [refused {rc_key Control-Alt-Key-s}]
        set up [winfo exists .libmgr]
        set rowa [expr {[winfo exists .libmgr.status] ? [.libmgr.status cget -text] : {NO ROW}}]
        note {a note that names no cell}
        set b [refused {rc_key Control-Alt-Key-s}]
        set rowb [expr {[winfo exists .libmgr.status] ? [.libmgr.status cget -text] : {NO ROW}}]
        # the key used to get the window after a refusal (the sheet's cell is made to be in no
        # library by a stand-in): the row no longer carries the refusal's line
        rename schematic_cellview schematic_cellview_2348 ; proc schematic_cellview {args} { return {} }
        xschem unselect_all
        set c [refused {rc_key Control-Alt-Key-s}]
        rename schematic_cellview {} ; rename schematic_cellview_2348 schematic_cellview
        set rowc [expr {[winfo exists .libmgr.status] ? [string match {Locate: *} [.libmgr.status cget -text]] : {NO ROW}}]
        catch {destroy .libmgr} ; update
        check "I2348-R6 Ctrl-Alt-s WITH A WIRE SELECTED AND WITH A NOTE THAT NAMES NO CELL SELECTED (the key set's own binding, the key given to the canvas): the Library Manager comes up and nothing is located; the short form is in the schematic window's status line AND in the Library Manager's own status row; the key pressed once more with nothing selected on a sheet whose cell is in no library (the key used to get the window; the library's answer is stood in for) says no short form and leaves no line of a refusal in that row" \
            [list $a $up $rowa $b $rowb [lrange $c 1 2] $rowc] \
            [list [want {Locate: select one instance, one lib/cell note or nothing first} {select one instance, one lib/cell text note, or nothing (for the current cell): Library Manager raised, nothing located}] 1 \
                  {Locate: select one instance, one lib/cell note or nothing first; see the Command window} \
                  [want {Locate: the selected note names no lib/cell} {no library/cell (lib/cell) in the selected note: Library Manager raised, nothing located}] \
                  {Locate: the selected note names no lib/cell; see the Command window} \
                  {0 {current cell is not in a registered library: Library Manager raised, nothing located}} 0]
        xschem set_modify 0
        xschem unselect_all
        check "I2348-R7 THE WHEEL WITH Alt, NOTHING SELECTED (no wheel is turned here: the proc its binding runs is called)" \
            [list [refused {door busresize_apply grow}] [refused {door busresize_apply shrink}]] \
            [lrepeat 2 [want {Grow/shrink: select wires, labels, pins or instances first} {grow/shrink: select wires, labels, pins or instances first}]]
        check "I2348-R8 THE WHEEL WITH Alt-Shift, NOTHING SELECTED (no wheel is turned here: the proc its binding runs is called)" \
            [list [refused {door bustranspose_apply up}] [refused {door bustranspose_apply down}]] \
            [lrepeat 2 [want {Transpose: select pins, net labels or instances first} {transpose: select pins, net labels or instances first}]]
        sel_wire
        set b [refused {door cadence::capture_lcv}]
        note {a note that names no cell}
        set c [refused {door cadence::capture_lcv}]
        check "I2348-R9 Alt-Shift-c (the key is not pressed here: the proc its binding runs is called) WITH A WIRE SELECTED, WITH A NOTE THAT HOLDS NO PATH SELECTED" \
            [list $b $c] [list \
                [want {Capture L/C/V: select one instance, one slash-path note or nothing first} {Capture L/C/V: select one instance, one slash-path text note, or nothing (current cell)}] \
                [want {Capture L/C/V: the selected note holds no a/b/c path} {no a/b/c slash path in the selected text note}]]
        xschem set_modify 0

        begin $PL_USER
        xschem unselect_all
        set ::r10 [pl_state]
        set a [refused {bound_key Control-Shift-Key-T}]
        sel_wire
        set b [refused {bound_key Control-Shift-Key-T}]
        xschem unselect_all ; xschem select instance [pl_idx R1]
        set c [lrange [refused {bound_key Control-Shift-Key-T}] 0 1]
        check "I2348-R10 Ctrl-Shift-t, THE PORTS AND WIRE-LABELS TOGGLE (the binding its helper puts on the canvas, the key given to the canvas) WITH NOTHING SELECTED, WITH A WIRE SELECTED, WITH A DEVICE THAT IS NO PORT SELECTED: nothing is converted" \
            [list $a $b $c [expr {[pl_names [pl_state]] eq [pl_names $::r10]}]] [list \
                [want {Toggle pins/labels: select the ports or wire-labels first} {toggle pins/labels: nothing selected -- select the ports/wire-labels first}] \
                [want {Toggle pins/labels: none of the selected are ports or wire-labels} {toggle pins/labels: 1 object(s) selected but none are instances (wires/text?)}] \
                [list {Toggle pins/labels: none of the selected are ports or wire-labels; see the Command window} 1] 1]
        xschem unselect_all
        xschem set_modify 0

        begin $PL_USER
        xschem unselect_all
        catch {xschem library_manager {colib tb}} ; update
        set picked {} ; catch {set picked [lrange [libmgr::selection] 0 1]}
        set a [refused {rc_key Control-Alt-Key-n}]
        catch {destroy .libmgr} ; update
        check "I2348-R11 Ctrl-Alt-n WITH A CELL PICKED IN THE LIBRARY MANAGER THAT HAS NO SYMBOL VIEW (the key set's own binding, the key given to the canvas): nothing comes into hand" \
            [list $picked $a [xschem get ui_state]] [list {colib tb} [want {Place: no symbol view for colib/tb} {no symbol view for colib/tb}] 0]
        set nm [xschem get current_name]
        set a [refused {rc_key Control-Key-2}]
        rc_key Control-Key-at
        set ro [xschem get readonly]
        set b [refused {rc_key Control-Key-at}]
        rc_key Control-Key-2
        check "I2348-R12 Ctrl-2 ON A SHEET THAT IS EDITABLE ALREADY AND Ctrl-Shift-2 ON ONE THAT IS READ-ONLY ALREADY (the key set's own bindings, the keys given to the canvas): there was nothing to do, and the status line says so; the sheet is editable again at the end" \
            [list $a $ro $b [xschem get readonly]] [list [want {Already editable} "$nm: already editable"] 1 [want {Already read-only} "$nm: already read-only"] 0]
        set win [xschem get current_win_path]
        set ::cadence::last_loc($win) {NOPE}
        set a [lrange [refused {rc_key Alt-Key-x}] 0 2]
        set ::cadence::last_loc($win) {R1}
        set b [lrange [refused {rc_key Alt-Key-x}] 0 2]
        unset -nocomplain ::cadence::last_loc
        check "I2348-R13 Alt-x WITH A REMEMBERED PLACE THAT NAMES NO DEVICE OF THE SHEET, AND ONE THAT NAMES A DEVICE WITH NO SCHEMATIC (the key set's own binding, the key given to the canvas; the remembered place is put there by the row): the sheet is still the top" \
            [list $a $b [xschem get currsch]] [list \
                [lrange [want {Descend: instance 'NOPE' is not found on the way down} {instance 'NOPE' not found while descending to NOPE}] 0 2] \
                [lrange [want {Descend: cannot descend into 'R1'} {cannot descend into 'R1'}] 0 2] 0]
        xschem unselect_all
        xschem set_modify 0

        begin $PL_USER
        down x1
        set p [xschem get sch_path]
        rename cadence::return_one_level cadence::return_one_level_2348 ; proc cadence::return_one_level {} {}
        set a [lrange [refused {rc_key Alt-Key-e}] 0 2]
        rename cadence::return_one_level {} ; rename cadence::return_one_level_2348 cadence::return_one_level
        rename cadence::ascend_to_top cadence::ascend_to_top_2348 ; proc cadence::ascend_to_top {} { return 0 }
        set ::cadence::last_loc([xschem get current_win_path]) {x1}
        set b [lrange [refused {rc_key Alt-Key-x}] 0 2]
        rename cadence::ascend_to_top {} ; rename cadence::ascend_to_top_2348 cadence::ascend_to_top
        unset -nocomplain ::cadence::last_loc
        set lv [xschem get currsch]
        xschem go_back
        check "I2348-R14 ONE LEVEL DOWN, Alt-e AND Alt-x WHERE THE WAY UP DOES NOT MOVE (the key set's own bindings, the keys given to the canvas; a save question answered Cancel is stood in for: the way up is made to stay): each says where it stopped; the level is as it was" \
            [list $a $b $lv] [list \
                [list "Return to top: stopped at $p, unsaved edits there; see the Command window" 1 "return-to-top stopped at $p (unsaved edits)"] \
                [lrange [want {Descend: could not return to the top to begin} {cannot return to top to begin descent}] 0 2] 1]
        xschem set_modify 0

        begin $PL_USER
        xschem unselect_all
        rename xschem xschem_2348
        proc xschem {args} { if {[lindex $args 0] eq {decr_hilight_color}} { error {no style} } ; uplevel 1 [linsert $args 0 xschem_2348] }
        set a [lrange [refused {rc_key Alt-Key-minus}] 0 2]
        rename xschem {} ; rename xschem_2348 xschem
        check "I2348-R15 Alt-minus WHERE THE HIGHLIGHT STYLE CANNOT BE STEPPED (the key set's own binding, the key given to the canvas; the editor's step is made to fail by the row)" \
            $a [lrange [want {Highlight style: the cursor could not be stepped} {cannot step the highlight style cursor: no style}] 0 2]
        xschem unselect_all
        xschem set_modify 0

        begin $PL_USER
        sel_wire
        set a [list [cadence::return_one_level] [cadence::open_inst_sch_readonly] [cadence::deeploc_note] [cadence::capture_lcv] [locate_selected_in_libmgr]]
        catch {destroy .libmgr} ; update
        check "I2348-R16 THE PROCS OF FIVE DOORS CALLED WHERE THEY REFUSE (the top level, a wire selected: the way up, open read-only, the deep location, the capture, the locate): each answers nothing, as it did before it said a short form" \
            $a [list {} {} {} {} {}]
        xschem unselect_all
        xschem set_modify 0

        # the Library Manager's row and its reading time. The row makes the time short, waits
        # past it, and puts back the time the helper started with
        proc wait_ms {n} { set ::w2348 0 ; after $n {set ::w2348 1} ; vwait ::w2348 }
        proc lm_row {} { expr {[winfo exists .libmgr.status] ? [.libmgr.status cget -text] : {NO ROW}} }
        begin $PL_USER
        set ms0 [expr {[info exists ::locate_row_ms] ? $::locate_row_ms : {NO TIME}}]
        set f [open [file join $::repo src scheduler.c]] ; set csrc [read $f] ; close $f
        set cms {NO DEFINE} ; regexp {#define STATUSMSG_HOLD_MS ([0-9.]+)} $csrc -> cms
        set ::locate_row_ms 300
        set LINE {Locate: select one instance, one lib/cell note or nothing first; see the Command window}
        sel_wire
        rc_key Control-Alt-Key-s
        set row0 [lm_row]
        wait_ms 900
        check "I2348-R17 Ctrl-Alt-s WITH A WIRE SELECTED, THEN NOTHING MORE (the key set's own binding, the key given to the canvas; the reading time of the Library Manager's row is made short by the row): the row shows the short form, and when its reading time is over the row is empty; the time the helper starts with is the status line's own, as the editor's source has it" \
            [list $row0 [lm_row] [expr {[string is double -strict $ms0] && [string is double -strict $cms] && $ms0 == $cms}]] [list $LINE {} 1]

        rc_key Control-Alt-Key-s
        set row0 [lm_row]
        catch {.libmgr.pw.lib.lb selection set [lindex [.libmgr.pw.lib.lb children {}] 0]} ; update
        set row1 [lm_row]
        wait_ms 900
        check "I2348-R18 Ctrl-Alt-s WITH A WIRE SELECTED, THEN A LIBRARY PICKED IN THE LIBRARY MANAGER BEFORE THE READING TIME IS OVER: the Library Manager's own line is in the row and is still there when the time is over" \
            [list $row0 [string match {library: ?*} $row1] [expr {[lm_row] eq $row1}]] [list $LINE 1 1]

        set ::raised {}
        set had [llength [info commands ::bgerror]]
        if {$had} { rename ::bgerror ::bgerror_2348 }
        proc ::bgerror {m} { lappend ::raised $m }
        rc_key Control-Alt-Key-s
        set row0 [lm_row]
        catch {destroy .libmgr} ; update
        wait_ms 900
        rename ::bgerror {} ; if {$had} { rename ::bgerror_2348 ::bgerror }
        check "I2348-R19 Ctrl-Alt-s WITH A WIRE SELECTED, THEN THE LIBRARY MANAGER CLOSED BEFORE THE READING TIME IS OVER: nothing is raised when the time is over (what a timer raises goes to a stand-in for Tk's error box and is noted)" \
            [list $row0 $::raised [winfo exists .libmgr]] [list $LINE {} 0]
        if {[string is double -strict $ms0]} { set ::locate_row_ms $ms0 } else { unset -nocomplain ::locate_row_ms }
        xschem unselect_all
        xschem set_modify 0
    }
    if {$made} { catch {destroy .ciw} }
}

if {[logfile] eq {}} {
    puts "skip: I2348-L rows -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
} else {
    group L {
        set r [session $PL_USER {pl_click 200 -60 ; key_h} [list {pl_hover 275 70 ; pl_key 65535} {pl_key 117}]]
        lassign [parts $r] lines sess further
        check "I2348-L1 the wire clicked, then the proc of Ctrl-Alt-h (a refusal), then the Delete key and `u`: the file of the session log holds the click's line and no line of the refusal; the session ends with that wire selected; the log given again in this xschem and in a fresh one ends the same, and one key further on the wire is gone and then back in both" \
            [list [same $r] [llength $lines] [string match {xschem select_at *} [lindex $lines 0]] [dict get $sess sel] [has_wire [lindex $further 0]] [has_wire [lindex $further 1]]] \
            [list 1 1 1 [list [list wire $WIRE]] 0 1]
        if {![same $r]} { puts "FAIL-why: [string range [why $r] 0 900]" }
    }
}

uplevel #0 $PL_USER
finish
