# test_more_sentences_in_status_line_1988.tcl -- issue 1988: more sentences a door of
# the schematic window said in the Command window alone get a short form, the way
# out first, in that window's own status line (doc/claude/issues/1988-*.md).
#
#   D  the way down: a typed `hi_descend view=...` is told in the Command window
#      alone, as before; the way down still goes down
#   P  the property form: Library/Cell/View emptied, naming no cell, naming a view
#      that is no symbol; the cure followed takes the line down
#   N  no noise: a redraw says nothing again, a later line stands in its place
#   H  the full house, filled for real (every place for a window or tab taken):
#      the Descend form's `New tab` is refused with its sentence and its short form,
#      opens nothing and takes over nothing; with a place free it opens
#
# WHICH ROWS CARRY THE REPAIR: the receipt R8-N-fix.md says how each was seen red.

source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
    flush stdout
}
proc group {name script} {
    if {[catch {uplevel 1 $script} e] == 1} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        incr ::fail
    }
}

set ::autosave_backup 1
## for row Z1 at the end: was an autosave file of an untitled sheet in the startup folder before this suite
set ::litter0 [file exists [file join [test_startup_dir] untitled~.sch]]
set no_recent_files 1 ; set ::update_recent_files 0
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch more_sentences_in_status_line_1988]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
proc wfile {p body} { file mkdir [file dirname $p] ; set f [open $p w]; puts $f $body; close $f }

# THE FIXTURE, in the scratch folder
#   tb    two wires, V1, RD, x1 (blk)
#   oth   a sheet no design uses (the last tab of the full house shows it)
#   olib  a library in the lib/cell/view layout: oblk (symbol and schematic views),
#         oblk2 (a symbol view alone)
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set symtext "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append symtext "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append symtext "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append symtext "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append symtext "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
set blktext "$head
N 100 -100 100 -30 {}
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}"
wfile [file join $scratch blk.sym] $symtext
wfile [file join $scratch blk.sch] $blktext
wfile [file join $scratch olib oblk symbol oblk.sym] $symtext
wfile [file join $scratch olib oblk schematic oblk.sch] $blktext
wfile [file join $scratch olib oblk2 symbol oblk2.sym] $symtext
wfile [file join $scratch oth.sch] "$head
C {devices/res} 100 0 0 0 {name=R1 value=1k}
C {devices/res} 300 160 0 0 {name=R3 value=2k}"
wfile [file join $scratch tb.sch] "$head
N 0 -100 0 -30 {lab=IN}
N 0 30 0 100 {}
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -100 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 100 0 0 {name=l2 lab=0}
C {devices/res} 350 0 0 0 {name=RD value=9k}
C {colib/blk.sym} 500 0 0 0 {name=x1}
C {devices/lab_pin} 460 0 0 0 {name=l5 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=l6 lab=0}"
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $scratch"
puts $f "DEFINE olib [file join $scratch olib]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set TOP [file join $scratch tb.sch]
set OTH [file join $scratch oth.sch]
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir

proc idx {nm} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
    }
    return -1
}
# the autosave files beside the cells: each with its size and the time it was written, so
# that a file written again, with other content or the same, shows
proc baks {} {
    set t {}
    foreach f [lsort [glob -nocomplain -directory $::scratch -tails *~*]] {
        set p [file join $::scratch $f]
        lappend t [list $f [file size $p] [exec stat -c %y $p]]
    }
    return $t
}
proc fresh {} {
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back 0 }
    xschem set_modify 0
    foreach f [glob -nocomplain -directory $::scratch *~*] { file delete -force $f }
    xschem set readonly 0
    xschem load $::TOP
    xschem unselect_all
    catch {xschem statusmsg { }}
    return [list [xschem get currsch] [file tail [xschem get schname]]]
}
# WHAT THE COMMAND WINDOW WAS TOLD: every line given to it, on both arms. The stand-in
# answers nothing, as the product's own proc does (the action log's mirror goes through it).
set ::said {}
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::ciw_echo_1988 }
proc ::ciw_echo {line {tag {}}} {
    lappend ::said $line
    if {[llength [info commands ::ciw_echo_1988]]} { catch {::ciw_echo_1988 $line $tag} }
    return
}
proc said {pat} { set n 0 ; foreach m $::said { if {[string match $pat $m]} { incr n } } ; return $n }
proc saidline {pat} { foreach m $::said { if {[string match $pat $m]} { return $m } } ; return {} }
set ::BG {}
if {$GUI} { proc ::bgerror {msg} { lappend ::BG $msg ; puts "note: a background error: [string range $msg 0 200]" } }
# a box that asks is answered OK and noted (the way down into a new tab, pressed, asks
# first whether to open the sheet beside the one that shows it: issue 1961)
set ::asked {}
if {$GUI} { proc ::tk_messageBox {args} { lappend ::asked $args ; return ok } }
set ::NOTED {}
proc note_once {s} { if {$s ne {} && [lsearch -exact $::NOTED $s] < 0} { lappend ::NOTED $s ; puts "note: as the product says it: $s" } }
# the status line: the label of the window the editor is on (a display), else the
# editor's own record of the line
proc sline {} {
    set t {}
    if {$::GUI} { catch {set t [[xschem get top_path].statusbar.1 cget -text]} } \
    else { catch {set t [xschem get statusmsg]} }
    return [string trim $t]
}
# does the line fit its label (the label cuts what does not fit, at its end)? Without a
# display there is no label: 1.
proc fits {} {
    if {!$::GUI} { return 1 }
    update
    set w [xschem get top_path].statusbar.1
    set need [font measure [$w cget -font] [$w cget -text]]
    puts "note: the status line has [winfo width $w] px on a screen of [winfo screenwidth .]x[winfo screenheight .]; this line needs $need px; the Command window in view: [xschem::notify_ciw_visible]"
    return [expr {$need <= [winfo width $w]}]
}
# a thing done once a condition holds (a bounded poll, no fixed wait)
proc when {cond script {n 400}} {
    if {[uplevel #0 [list expr $cond]]} { uplevel #0 $script ; return }
    if {$n <= 0} { puts "note: `when` gave up on {$cond}" ; return }
    after 50 [list when $cond $script [expr {$n - 1}]]
}
# the way down as a hand presses it: key e on the sheet (the Cadence profile's binding,
# the product's own script for it); with no display the command it calls
proc door_e {} {
    if {!$::GUI} { return [hi_descend] }
    set d [xschem get top_path].drw
    if {[bind $d <Key-e>] eq {}} { bind $d <Key-e> [hi_descend_keybind_script] }
    raise [winfo toplevel $d] ; focus -force $d ; update
    for {set i 0} {$i < 50 && [focus] ne $d} {incr i} { after 20 ; update }
    if {[focus] ne $d} { error "the sheet does not hold the keyboard" }
    event generate $d <KeyPress> -keysym e ; update
    event generate $d <KeyRelease> -keysym e ; update
    return {}
}
proc settle {{n 6}} { for {set i 0} {$i < $n} {incr i} { update idletasks ; update } }
proc cur {} { xschem get current_win_path }
# what a place shows: its sheet, how many devices, its level, its mark of an edit, the
# window's title
proc tabinfo {w} {
    set c [cur]
    xschem new_schematic switch $w ; if {$::GUI} { update }
    set t {} ; if {$::GUI} { catch {set t [wm title [winfo toplevel [xschem get top_path].drw]]} }
    set r [list [file tail [xschem get schname]] [xschem get instances] [xschem get currsch] [xschem get modified] $t]
    xschem new_schematic switch $c ; if {$::GUI} { update }
    return $r
}

# =============================================================================
# D  the way down, typed
# =============================================================================
group D {
    fresh
    # A TYPED COMMAND (a script): the Command window alone, as before
    set ::said {}
    set b3 [sline]
    set rc [catch {hi_descend view=nosuch inst=x1} r]
    check "D3 `hi_descend view=nosuch inst=x1` TYPED OR SAID BY A SCRIPT: its sentence is in the Command window, where it was typed, and the status line is left as it was ({raised, answer}; the sentence told; the status line as before; held; the level)" \
        [list [list $rc $r] [said {hi_descend: no view "nosuch" for x1 (have: *}] [expr {[sline] eq $b3}] [xschem get statusmsg_hold] [xschem get currsch]] \
        {{0 0} 1 1 0 0}
    # the way down still goes down (a script; the form's own road is in group H)
    catch {xschem statusmsg { }}
    set rc [catch {hi_descend inst=x1} r]
    check "D7 THE WAY DOWN STILL GOES DOWN, AND SAYS NOTHING IN THE STATUS LINE ({raised, answer}; the level; the sheet; held)" \
        [list [list $rc $r] [xschem get currsch] [file tail [xschem get schname]] [xschem get statusmsg_hold]] \
        {{0 1} 1 blk.sch 0}
    fresh
}

# =============================================================================
# P  the property form's Library / Cell / View rows
# =============================================================================
set P_EMPTY {Fill Library, Cell and View, all three: master unchanged (Edit properties)}
set P_NOCELL {Name a cell and a view that exist: no 'symbol' view for olib/no_such_cell (master unchanged)}
set P_NOSYM {Name a symbol view in the View row: 'schematic' of olib/oblk is not one (master unchanged)}
group P {
    if {!$GUI} {
        puts "skip: P1 N1 PF1 N2 N3 P2 PV PF2 P3 the property form (the form is a window: no display on this arm)"
    } else {
        set SYM [file join $scratch olib oblk symbol oblk.sym]
        ## THE AUTOSAVE IS OFF FOR THIS GROUP. Its sheet is the untitled one, and a device placed
        ## there with the autosave on writes untitled~.sch into the startup folder, where it stays
        ## when the suite ends (row G1 of test_no_untitled_litter, red on the display arm of the
        ## full regression). The group is about the property form's sentences; the groups that
        ## read the autosave file beside the bench keep it on (put back below).
        set ::autosave_backup 0
        xschem clear force schematic
        xschem instance $SYM 0 0 0 0 {name=x7}
        xschem set_modify 0
        xschem unselect_all ; xschem select instance 0
        set ref0 [xschem getprop instance 0 cell::name]
        xschem edit_prop ; settle
        set rows0 {} ; catch {set rows0 [list [.dialog.flcv.e0 get] [.dialog.flcv.e1 get] [.dialog.flcv.e2 get]]}
        # the Cell row emptied, then the form's Apply button
        catch {.dialog.flcv.e1 delete 0 end}
        catch {xschem statusmsg { }}
        set ::said {}
        set rc [catch {.dialog.fb.apply invoke} r]
        set held [xschem get statusmsg_hold] ; settle
        set st [sline] ; note_once [saidline {Library/Cell/View*}] ; note_once "status line: $st"
        check "P1 THE PROPERTY FORM, THE CELL ROW EMPTIED, Apply: the Command window is told the old sentence, once; the status line is given the short form, held, whole in its label; the master is the one it was (the form's three rows as it opened; raised; the sentence told; the status line; held; fits; the master as before)" \
            [list $rows0 $rc [said {Library/Cell/View must all be set*master unchanged}] $st $held [fits] \
                  [expr {[xschem getprop instance 0 cell::name] eq $ref0}]] \
            [list {olib oblk symbol} 0 1 $P_EMPTY 1 1 1]
        xschem redraw ; update
        check "N1 A REDRAW SAYS NOTHING AGAIN AND LEAVES THE LINE (lines told about the master; the status line)" \
            [list [said {*master unchanged}] [sline]] [list 1 $P_EMPTY]
        # PF1 the cure followed: the row put back as it was, Apply: the line that still stands is taken down
        catch {.dialog.flcv.e1 delete 0 end ; .dialog.flcv.e1 insert 0 oblk}
        set ::said {}
        set rc [catch {.dialog.fb.apply invoke} r] ; settle
        check "PF1 THE CURE FOLLOWED (the Cell row as it was), Apply: nothing is said about the master, and the line `master unchanged` that still stood is taken down (raised; lines told about the master; the status line still reads it; the master as before)" \
            [list $rc [said {*master unchanged}] [expr {[sline] eq $P_EMPTY}] [expr {[xschem getprop instance 0 cell::name] eq $ref0}]] \
            {0 0 0 1}
        # a line that came after it stands: the take-down leaves what is not its own
        catch {.dialog.flcv.e1 delete 0 end}
        catch {.dialog.fb.apply invoke} ; settle
        catch {xschem statusmsg -hold {a refusal that came after it}} ; update
        check "N2 A REFUSAL THAT COMES AFTER IT STANDS IN ITS PLACE (the status line)" [sline] {a refusal that came after it}
        catch {.dialog.flcv.e1 delete 0 end ; .dialog.flcv.e1 insert 0 oblk}
        catch {.dialog.fb.apply invoke} ; settle
        check "N3 AND THE CURE FOLLOWED THEN LEAVES THAT LATER LINE ALONE (the status line)" [sline] {a refusal that came after it}
        # a cell that is not there
        catch {.dialog.flcv.e1 delete 0 end ; .dialog.flcv.e1 insert 0 no_such_cell}
        catch {xschem statusmsg { }}
        set ::said {}
        set rc [catch {.dialog.fb.apply invoke} r]
        set held [xschem get statusmsg_hold] ; settle
        set st [sline] ; note_once [saidline {no '*' symbol view for*}] ; note_once "status line: $st"
        check "P2 THE CELL ROW NAMING A CELL THAT IS NOT THERE, Apply: the Command window is told the old sentence, once; the status line says what to do first and names the cell, held, whole in its label (raised; the sentence told; the status line; held; fits; the master as before)" \
            [list $rc [said {no 'symbol' symbol view for olib/no_such_cell*master unchanged}] $st $held [fits] \
                  [expr {[xschem getprop instance 0 cell::name] eq $ref0}]] \
            [list 0 1 $P_NOCELL 1 1 1]
        # the View row naming a view the cell HAS, which is no symbol
        catch {.dialog.flcv.e1 delete 0 end ; .dialog.flcv.e1 insert 0 oblk}
        catch {.dialog.flcv.e2 delete 0 end ; .dialog.flcv.e2 insert 0 schematic}
        catch {xschem statusmsg { }}
        set ::said {}
        set rc [catch {.dialog.fb.apply invoke} r]
        set held [xschem get statusmsg_hold] ; settle
        set st [sline] ; note_once [saidline {no '*' symbol view for*}] ; note_once "status line: $st"
        check "PV THE VIEW ROW `schematic` ON A CELL THAT HAS A SCHEMATIC VIEW, Apply: the Command window is told the old sentence, once; the status line names the View row and says that the view is no symbol: it does not say the cell has no such view (the cell has the view; raised; the sentence told; the status line; held; fits; the master as before)" \
            [list [file exists [file join $scratch olib oblk schematic oblk.sch]] $rc [said {no 'schematic' symbol view for olib/oblk*master unchanged}] $st $held [fits] \
                  [expr {[xschem getprop instance 0 cell::name] eq $ref0}]] \
            [list 1 0 1 $P_NOSYM 1 1 1]
        # PF2 the cure followed: another cell that has a symbol view: the master changes, the line goes
        catch {.dialog.flcv.e2 delete 0 end ; .dialog.flcv.e2 insert 0 symbol}
        catch {.dialog.flcv.e1 delete 0 end ; .dialog.flcv.e1 insert 0 oblk2}
        set ::said {}
        set rc [catch {.dialog.fb.apply invoke} r] ; settle
        set ref1 [xschem getprop instance 0 cell::name]
        check "PF2 THE CURE FOLLOWED (another cell, one that has a symbol view), Apply: the master changes, and no line that says `master unchanged` is left standing (raised; lines told about the master; the master is the other cell; the status line says master unchanged)" \
            [list $rc [said {*master unchanged}] [string match *oblk2* $ref1] [string match {*master unchanged*} [sline]]] \
            {0 0 1 0}
        catch {slickprop::cancel} ; catch {destroy .dialog} ; settle
        check "P3 NO BOX WAS LEFT UP AND NOTHING RAISED IN THE BACKGROUND (the form; background errors)" \
            [list [winfo exists .dialog] $::BG] {0 {}}
        xschem set_modify 0
        set ::autosave_backup 1
    }
    fresh
}

# =============================================================================
# H  the full house, for real: every place for a window or a tab taken
# =============================================================================
set D_NOWIN {Close a window or tab, or choose Current window: no new one could be opened}
group H {
    fresh
    set w0 [cur]
    set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
    # D8 places free, the kind of place this session starts with (a window, or a place
    # without one): the scripted way into a new place opens it, as before
    set n8 [xschem get ntabs]
    set ::said {} ; set ::asked {}
    set rc [catch {hi_descend inst=x1 target=new_tab} r]
    if {$GUI} { update }
    set nw8 [cur]
    check "D8 WITH PLACES FREE `hi_descend inst=x1 target=new_tab` SAID BY A SCRIPT OPENS THE NEW PLACE AS BEFORE ({raised, answer}; refusals told; one place more; a new place, level, sheet)" \
        [list [list $rc $r] [said {hi_descend: could not*}] [expr {[xschem get ntabs] == $n8 + 1}] \
              [list [expr {$nw8 ne $w0}] [xschem get currsch] [file tail [xschem get schname]]]] \
        {{0 1} 0 1 {1 1 blk.sch}}
    if {$nw8 ne $w0} {
        catch {xschem set_modify 0}
        catch {xschem new_schematic destroy $nw8 {}} ; if {$GUI} { update }
    }
    catch {xschem new_schematic switch $w0} ; if {$GUI} { update }
    xschem unselect_all
    if {$GUI} { set ::tabbed_interface 1 ; setup_tabbed_interface ; update }
    # the house is filled by the editor's own command until it takes no more
    set made {}
    for {set i 0} {$i < 60} {incr i} {
        set b [xschem get ntabs]
        catch {xschem new_schematic create {} {}} ; if {$GUI} { update }
        if {[xschem get ntabs] == $b} break
        lappend made [xschem get last_created_window]
    }
    set full [xschem get ntabs]
    puts "note: the house: [llength $made] more places made beside the first, then the editor took no more"
    if {[llength $made] < 2} {
        puts "skip: D4 D5 D5b D6 the full house (this arm makes no second place for a sheet)"
    } else {
        # the last place shows another sheet, with an edit that is not saved
        set last [lindex $made end]
        xschem new_schematic switch $last ; if {$GUI} { update }
        xschem load $::OTH
        xschem select instance [idx R3] ; xschem delete ; xschem unselect_all
        # the first place: the bench, with an edit that is not saved
        xschem new_schematic switch $w0 ; if {$GUI} { update }
        xschem select instance [idx RD] ; xschem delete ; xschem unselect_all
        set last0 [tabinfo $last]
        set baks0 [baks]
        # D4 said by a script: the Command window alone
        catch {xschem statusmsg { }}
        set ::said {} ; set ::asked {}
        set b4 [sline]
        set rc [catch {hi_descend inst=x1 target=new_tab} r]
        set baks4 [baks]
        check "D4 `hi_descend inst=x1 target=new_tab` SAID BY A SCRIPT IN THE FULL HOUSE: refused in the Command window alone; nothing is opened, the last place is not taken over, no autosave file is written, written again or removed ({raised, answer}; the sentence told; the status line as before; held; the editor is on the first place, level; places; autosave files beside the cells, with size and time, as before; there are some; the last place as before)" \
            [list [list $rc $r] [said {hi_descend: could not open a new window/tab}] [expr {[sline] eq $b4}] [xschem get statusmsg_hold] \
                  [list [expr {[cur] eq $w0}] [xschem get currsch]] [expr {[xschem get ntabs] == $full}] \
                  [expr {$baks4 eq $baks0}] [expr {[llength $baks0] > 0}] [expr {[tabinfo $last] eq $last0}]] \
            {{0 0} 1 1 0 {1 0} 1 1 1 1}
        if {!$GUI} {
            puts "skip: D5 D5b D6 the Descend form in the full house (the form is a window: no display on this arm)"
        } else {
            # D5 pressed: key e on the block, the Descend form, New tab, OK
            xschem unselect_all ; xschem select instance [idx x1]
            catch {xschem statusmsg { }}
            set ::said {} ; set ::asked {} ; set ::formseen 0
            when {[winfo exists .hi_descend.b.ok] && [winfo ismapped .hi_descend.b.ok]} {
                set ::formseen 1
                set ::hi_descend_dlg_target new_tab
                .hi_descend.b.ok invoke
            }
            set baks5 [baks]
            set rc [catch {door_e} r]
            set held [xschem get statusmsg_hold] ; update
            set baks5b [baks]
            set st [sline] ; note_once [saidline {hi_descend: could not*}] ; note_once "status line: $st"
            check "D5 KEY e ON THE BLOCK, THE DESCEND FORM, `New tab`, OK, IN THE FULL HOUSE: the Command window is told the sentence, once; the status line is given the short form, the way out first, held, whole in its label; no box asks first (raised; the form came up; boxes that asked; the sentence told; the status line; held; fits)" \
                [list $rc $::formseen [llength $::asked] [said {hi_descend: could not open a new window/tab}] $st $held [fits]] \
                [list 0 1 0 1 $D_NOWIN 1 1]
            check "D5b AND NOTHING IS OPENED OR TAKEN OVER: the editor is on the first place at the bench's level, the block is still selected, the bench keeps its edit and its mark; the last place keeps its sheet, its edit, its mark and its title; no autosave file is written, written again or removed (on the first place, level; selected; RD on the bench, modified; places; autosave files beside the cells, with size and time, as before the press; the last place as before; its mark; its title holds a star)" \
                [list [list [expr {[cur] eq $w0}] [xschem get currsch]] [lindex [xschem selected_set] 0] [list [idx RD] [xschem get modified]] \
                      [expr {[xschem get ntabs] == $full}] [expr {$baks5b eq $baks5}] [expr {[tabinfo $last] eq $last0}] [lindex $last0 3] \
                      [string match {*\**} [lindex $last0 4]]] \
                [list {1 0} x1 {-1 1} 1 1 1 1 1]
            puts "note: the last place, before and after: $last0"
            # D6 one place free: the same press opens the new tab
            set gone [lindex $made 0]
            xschem new_schematic switch $gone ; update
            xschem set_modify 0
            xschem new_schematic destroy $gone {} ; update
            set made [lrange $made 1 end]
            xschem new_schematic switch $w0 ; update
            set free [xschem get ntabs]
            xschem unselect_all ; xschem select instance [idx x1]
            catch {xschem statusmsg { }}
            set ::said {} ; set ::asked {} ; set ::formseen 0
            when {[winfo exists .hi_descend.b.ok] && [winfo ismapped .hi_descend.b.ok]} {
                set ::formseen 1
                set ::hi_descend_dlg_target new_tab
                .hi_descend.b.ok invoke
            }
            set rc [catch {door_e} r] ; update
            set nw [cur]
            check "D6 WITH ONE PLACE FREE THE SAME PRESS OPENS THE NEW TAB: the question of issue 1961 is asked, the block is shown one level down in a new place, and nothing is refused (raised; the form came up; one place was free; boxes that asked; refusals told; a new place, level, sheet; places; the status line is the refusal's)" \
                [list $rc $::formseen [expr {$free == $full - 1}] [llength $::asked] [said {hi_descend: could not*}] \
                      [list [expr {$nw ne $w0 && $nw ni $made}] [xschem get currsch] [file tail [xschem get schname]]] \
                      [expr {[xschem get ntabs] == $full}] [expr {[sline] eq $D_NOWIN}]] \
                {0 1 1 1 0 {1 1 blk.sch} 1 0}
            if {$nw ne $w0 && $nw ni $made} { lappend made $nw }
        }
    }
    # the places made here are closed again, nothing saved
    catch {xschem new_schematic switch $w0}
    foreach w $made {
        if {![catch {xschem new_schematic switch $w}] && [cur] eq $w} {
            catch {xschem set_modify 0}
            catch {xschem new_schematic destroy $w {}} ; if {$GUI} { update }
        }
        catch {xschem new_schematic switch $w0}
    }
    check "H9 THE PLACES MADE HERE ARE CLOSED AGAIN (places beside the first; the editor is on the first)" \
        [list [xschem get ntabs] [expr {[cur] eq $w0}]] {0 1}
    xschem set_modify 0
    if {$GUI} { set ::tabbed_interface $tabs0 ; catch {setup_tabbed_interface} ; update }
    if {$GUI} { check "H10 NOTHING RAISED IN THE BACKGROUND" $::BG {} }
    fresh
}

xschem set_modify 0
## Z1: the suite runs with the autosave on (groups D and H read the folder beside the bench for
## it), so an edit of the UNTITLED sheet would leave untitled~.sch in the startup folder. In the
## full regression's display lane that folder is shared by every case, and the last case of the
## list (test_no_untitled_litter, row G1) finds the file without knowing who left it.
check "Z1 THIS SUITE LEAVES NO AUTOSAVE FILE OF AN UNTITLED SHEET IN ITS STARTUP FOLDER (one that stood there before is not its own)" \
    [expr {$::litter0 || ![file exists [file join [test_startup_dir] untitled~.sch]]}] 1
if {$fail == 0} { puts "OVERALL: ok ($npass checks)" } else { puts "OVERALL: $fail FAILED ($npass ok)" }
puts "RESULT: [expr {$fail == 0 ? {ALL PASS} : "$fail FAIL"}]"
exit [expr {$fail != 0}]
