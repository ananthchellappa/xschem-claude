# test_in_hand_given_up_when_sheet_replaced_1996.tcl -- issue 1996: what is in hand is given up
# when another sheet takes the window (doc/claude/issues/1996-*.md).
#
# The user's steps: a wire begun and not ended, File > Open, another sheet. The wire went on
# from a point of the old sheet over the new one, and the next click stored a wire there.
#
#   W*  a wire begun: at File > Open, at a script's load, at a reload, at File > Clear Schematic;
#       what a Cancel, a cancelled file dialog and a file that cannot be read leave in hand
#   S*  the siblings: a line, a rectangle and a polygon begun, a symbol in hand, a move and a
#       copy under way, a selection rectangle being dragged, the wire command resting; with
#       other things selected; what Yes at `save file?` saves and gives up
#   X*  the product's own `save file?` answered with a generated click, and a load typed in the
#       Command window (the rows above stand in for the boxes)
#
# Rows read what a user has after the door and after the NEXT action (a click on the new
# sheet): the objects on the new sheet, its mark, and the FILES beside the old cell from disk.
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R9-B-fix.md.
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc group {name script} {
    if {[catch {uplevel 1 $script} e] == 1} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        incr ::fail
    }
}

set ::autosave_backup 1
set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch in_hand_1996]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
proc wbin {p t} { set f [open $p w]; fconfigure $f -translation binary; puts -nonewline $f $t; close $f }

# THE FIXTURE, in the scratch folder: tb (V1, R1, x1 of blk), blk (R1), other (R7).
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append t "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append t "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append t "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append t "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
wfile [file join $scratch blk.sym] $t
set BLKTEXT "$head
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}"
wfile [file join $scratch blk.sch] $BLKTEXT
wfile [file join $scratch other.sch] "$head
C {devices/res} 100 0 0 0 {name=R7 value=7k}"
set TBTEXT "$head
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -30 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}
C {devices/res} 200 0 0 0 {name=R1 value=1k}
C {devices/lab_pin} 200 -30 0 0 {name=l3 lab=IN}
C {devices/lab_pin} 200 30 0 0 {name=l4 lab=0}
C {colib/blk.sym} 500 0 0 0 {name=x1}
C {devices/lab_pin} 460 0 0 0 {name=la1 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=lb1 lab=0}"
wfile [file join $scratch tb.sch] $TBTEXT
# a file a person reads with `source`: script text, with a load in it
wfile [file join $scratch loads.tcl] "xschem load {[file join $scratch other.sch]}"

set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $scratch"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir
set ::descend_readonly 0
set TB    [file join $scratch tb.sch]
set TBB   [file join $scratch tb~.sch]
set BLK   [file join $scratch blk.sch]
set BLKB  [file join $scratch blk~.sch]
set OTHER [file join $scratch other.sch]
set ::FILE0 [rbin $TB]
set ::BLK0 [rbin $BLK]

proc at {} { list [xschem get currsch] [file tail [xschem get schname]] }
proc idx {nm} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
    }
    return -1
}
proc has {nm} { expr {[idx $nm] >= 0} }
proc baks {} { return [lsort [glob -nocomplain -directory $::scratch -tails *~*]] }
proc one_window {} {
    foreach w [xschem windows] {
        set p [lindex $w 0]
        if {$p eq {.drw}} continue
        catch {xschem new_schematic switch $p {} 0}
        catch {xschem set_modify 0}
        catch {xschem new_schematic destroy $p {} 0}
    }
    catch {xschem new_schematic switch .drw {} 0}
}
proc fresh {{sheet {}}} {
    one_window
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back 0 }
    catch {xschem set readonly 0}
    xschem set_modify 0
    xschem clear force
    catch {file attributes $::scratch -permissions 0755}
    catch {file attributes $::TB -permissions 0644}
    foreach f [glob -nocomplain -directory $::scratch *~*] { file delete -force $f }
    foreach f [glob -nocomplain -directory $::scratch kept*.sch] { file delete -force $f }
    wbin $::TB $::FILE0
    wbin $::BLK $::BLK0
    # the cells' files are older than anything this run writes beside them, as saved cells are
    file mtime $::TB [expr {[clock seconds] - 100}]
    file mtime $::BLK [expr {[clock seconds] - 100}]
    set ::autosave_backup 1
    set ::descend_readonly 0
    if {$sheet eq {}} { set sheet $::TB }
    xschem load $sheet
    xschem unselect_all
    return [at]
}
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc down {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem descend ; xschem unselect_all ; return [at] }
# what the user has: the level and sheet, the device, the mark, the autosave files on disk
proc state {nm} { list [at] has=[has $nm] mod=[xschem get modified] files=[baks] }
proc saved_has {file nm} { return [regexp "name=$nm\\M" [rbin $file]] }

# THE STAND-INS FOR THE BOXES. `save file?` and the close's question (ask_save: the answers are
# taken in turn from ::SAVES: yes, no, {} for Cancel; the question's text is noted), the file
# dialog (the name picked, {} for a cancelled dialog), alert_ and tk_messageBox (the read-only
# box: ok or cancel; the offer `Recover unsaved changes?`): each notes that it was asked.
set ::ASKS {} ; set ::QTEXT {} ; set ::SAVES {} ; set ::PICK {} ; set ::BOXES {} ; set ::ANSWER cancel
set ::ALERTS {} ; set ::WHILE_ASKED {}
foreach p {ask_save alert_ load_file_dialog tk_messageBox} {
    if {[llength [info commands ::$p]]} { rename ::$p ::d1996_real_$p }
}
proc ask_save {args} {
    lappend ::ASKS save
    lappend ::QTEXT [expr {[llength $args] ? [lindex $args 0] : {save file?}}]
    if {$::WHILE_ASKED ne {}} { set s $::WHILE_ASKED ; set ::WHILE_ASKED {} ; uplevel #0 $s }
    set a [lindex $::SAVES 0]
    set ::SAVES [lrange $::SAVES 1 end]
    return $a
}
proc alert_ {args} { lappend ::ALERTS [lindex $args 0] ; return 1 }
proc load_file_dialog {args} { lappend ::ASKS dialog ; return $::PICK }
proc tk_messageBox {args} {
    set m {} ; catch { set m [dict get $args -message] }
    lappend ::ASKS box
    lappend ::BOXES $m
    return $::ANSWER
}
proc reset {} { set ::ASKS {} ; set ::QTEXT {} ; set ::BOXES {} ; set ::ALERTS {} }
# File > Open as the menu's entry runs it
proc file_open {saves pick} {
    reset ; set ::SAVES $saves ; set ::PICK $pick
    set m [xschem get top_path].menubar.file
    catch {$m invoke [$m index Open]} r
    return $::ASKS
}
# a line a person types at a door (the Command window, the Execute TCL dialog: issue 1930's mark,
# typed_mark_on), in a session a person drives (`pipe` 0: the suites are started with --pipe)
proc typed {script saves {pipe 0}} {
    reset ; set ::SAVES $saves
    set had [info exists ::cli_opt_pipe] ; if {$had} { set p0 $::cli_opt_pipe }
    set ::cli_opt_pipe $pipe
    set m [typed_mark_on]
    set rc [catch {uplevel #0 $script} r]
    typed_mark_off $m
    if {$had} { set ::cli_opt_pipe $p0 } else { unset -nocomplain ::cli_opt_pipe }
    return $::ASKS
}


# a File menu entry as the menu runs it; a key on the drawing window
proc file_menu {label saves} {
    reset ; set ::SAVES $saves
    set m [xschem get top_path].menubar.file
    catch {$m invoke [$m index $label]} r
    return $::ASKS
}
proc ctrl_key {keysym saves} {
    reset ; set ::SAVES $saves
    catch {xschem callback .drw 2 400 300 $keysym 0 0 4}
    return $::ASKS
}
proc untitled {} { return [string match untitled* [file tail [xschem get schname]]] }

# THE PRODUCT'S OWN BOXES. `real_boxes` puts ask_save, alert_ and tk_messageBox back for the
# length of `script`; `press` answers the boxes that come up, in turn, with generated clicks
# on the button of that text (polled with a bound; what was pressed is noted with the box's
# title). `ciw_type` enters a line in the Command window and presses Return there.
proc real_boxes {script} {
    foreach p {ask_save alert_ tk_messageBox} { rename ::$p ::standin_$p ; rename ::d1996_real_$p ::$p }
    set had [info exists ::cli_opt_pipe] ; if {$had} { set p0 $::cli_opt_pipe }
    set ::cli_opt_pipe 0
    set rc [catch {uplevel 1 $script} r o]
    if {$had} { set ::cli_opt_pipe $p0 } else { unset -nocomplain ::cli_opt_pipe }
    foreach p {ask_save alert_ tk_messageBox} { rename ::$p ::d1996_real_$p ; rename ::standin_$p ::$p }
    return -options $o $r
}
proc buttons_of {w} {
    set o {}
    foreach c [winfo children $w] {
        if {[winfo class $c] in {Button TButton}} { lappend o $c }
        set o [concat $o [buttons_of $c]]
    }
    return $o
}
proc labels_of {w} {
    set o {}
    foreach c [winfo children $w] {
        if {[winfo class $c] in {Label TLabel Message} && ![catch {$c cget -text} t] && [string trim $t] ne {}} {
            lappend o [string trim [string map [list \n { }] $t]]
        }
        set o [concat $o [labels_of $c]]
    }
    return $o
}
set ::PRESSED {} ; set ::BOXSAID {} ; set ::press_left {} ; set ::press_n 0
proc press_poll {} {
    if {[incr ::press_n] > 400 || ![llength $::press_left]} return
    after 100 press_poll
    foreach w {.dialog .alert .__tk__messagebox} {
        if {![winfo exists $w] || ![winfo viewable $w]} continue
        set want [lindex $::press_left 0]
        foreach b [buttons_of $w] {
            if {[catch {$b cget -text} t] || $t ne $want} continue
            lappend ::PRESSED "[wm title $w]:$want"
            lappend ::BOXSAID [join [labels_of $w] { }]
            set ::press_left [lrange $::press_left 1 end]
            event generate $b <Enter>
            event generate $b <ButtonPress-1> -x 5 -y 5
            event generate $b <ButtonRelease-1> -x 5 -y 5
            return
        }
    }
}
proc press {answers} {
    set ::PRESSED {} ; set ::BOXSAID {} ; set ::press_left $answers ; set ::press_n 0
    after 100 press_poll
}
proc ciw_type {cmd} {
    if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
    set e .ciw.c.e
    if {![winfo exists $e]} { return no-command-window }
    catch {raise .ciw} ; focus -force $e ; update
    $e delete 1.0 end
    $e insert end $cmd
    set n [llength $::ciw_history]
    event generate $e <KeyPress> -keysym Return
    event generate $e <KeyRelease> -keysym Return
    update
    if {[llength $::ciw_history] == $n} { ciw_exec ; return typed-and-run-by-its-proc }
    return typed
}


proc ui {} { return [xschem get ui_state] }
proc cmd {} { return [xschem get last_command] }
# what is in hand: the gesture bits (a wire, a line, a rectangle, a polygon, an arc begun, a move,
# a copy, a paste, a text, a symbol, a pin in hand), without the bit that only says "selected"
proc hand {} { return [expr {[ui] & ~8}] }
# the new sheet as a user sees it: its devices, its wires, its shapes on the drawing layer, its mark
proc sheet {} {
    set c [xschem get rectcolor]
    list [at] inst=[xschem get instances] wires=[xschem get wires] lines=[xschem get lines $c] \
         rects=[xschem get rects $c] polys=[xschem get polygons $c] mod=[xschem get modified]
}
set NEW [list {0 other.sch} inst=1 wires=0 lines=0 rects=0 polys=0 mod=0]
# a click on the sheet: press and release of button 1
proc click {x y} {
    catch {xschem callback .drw 4 $x $y 0 1 0 0}
    catch {xschem callback .drw 5 $x $y 0 1 0 256}
}
proc pointer {x y} { catch {xschem callback .drw 6 $x $y 0 0 0 0} }
# what was in hand is gone, the bench's file is as it was, and nothing was left beside it
proc clean {} { list hand=[hand] cmd=[cmd] bench-as-it-was=[expr {[rbin $::TB] eq $::FILE0}] files=[baks] }
set CLEAN [list hand=0 cmd=0 bench-as-it-was=1 files=]

# ---------------------------------------------------------------------------
# W -- a wire begun and not ended
# ---------------------------------------------------------------------------
group W {
    fresh
    pointer 300 300
    xschem wire gui
    check "W0 a wire begun on the bench: it is in hand, the sheet has no edit yet (the rows below stand on it)" \
        [list wire-begun=[expr {[ui] & 1}] mod=[xschem get modified]] [list wire-begun=1 mod=0]
    xschem load $OTHER
    check "W1 a load of another sheet over the window: the wire begun is given up and the wire command is off;\
           the new sheet is as its file has it" \
        [list {*}[clean] {*}[sheet]] [list {*}$CLEAN {*}$NEW]
    if {$GUI} {
        pointer 500 400 ; click 500 400
        check "W2 THE NEXT ACTION, a click on the new sheet: no wire is stored on it (the click ended the wire\
               begun on the old sheet there)" [sheet] $NEW
        xschem abort_operation
    } else {
        puts "skip: W2 a click on the new sheet needs a display"
    }
    fresh ; pointer 300 300 ; xschem wire gui
    xschem reload
    check "W3 a reload of the sheet: the wire begun is given up too" \
        [list {*}[clean] wires=[xschem get wires] mod=[xschem get modified]] [list {*}$CLEAN wires=0 mod=0]
    fresh ; pointer 300 300 ; xschem wire gui
    set ::autosave_backup 0
    xschem clear force
    check "W4 File > Clear Schematic: the wire begun is given up too" \
        [list hand=[hand] cmd=[cmd] wires=[xschem get wires]] [list hand=0 cmd=0 wires=0]
    set ::autosave_backup 1
    if {$GUI} {
        fresh ; pointer 300 300 ; xschem wire gui
        set asked [file_open {} $OTHER]
        check "W5 File > Open, another sheet picked: the wire begun is given up; the new sheet is as its file has it" \
            [list $asked {*}[clean] {*}[sheet]] [list dialog {*}$CLEAN {*}$NEW]
        pointer 500 400 ; click 500 400
        check "W6 THE NEXT ACTION, a click on the new sheet: no wire is stored on it" [sheet] $NEW
        xschem abort_operation
        fresh ; del R1 ; pointer 300 300 ; xschem wire gui
        set asked [file_open {{}} $OTHER]
        check "W7 File > Open over the edited bench with a wire begun, Cancel at `save file?`: all as it was, the\
               wire begun is still in hand" \
            [list $asked wire-begun=[expr {[ui] & 1}] {*}[state R1]] [list save wire-begun=1 {0 tb.sch} has=0 mod=1 files=tb~.sch]
        set asked [file_open no {}]
        check "W8 No, then the file dialog CANCELLED: the wire begun is still in hand" \
            [list $asked wire-begun=[expr {[ui] & 1}] [at]] [list {save dialog} wire-begun=1 {0 tb.sch}]
        set asked [file_open no [file join $scratch nosuch_1996.sch]]
        check "W9 No, then a name that cannot be read (refused): the wire begun is still in hand" \
            [list $asked wire-begun=[expr {[ui] & 1}] [at]] [list {save dialog} wire-begun=1 {0 tb.sch}]
        xschem abort_operation ; xschem abort_operation
    } else {
        puts "skip: W5-W9 File > Open loads only with a display"
    }
}

# ---------------------------------------------------------------------------
# S -- the siblings: every other thing that can be in hand
# ---------------------------------------------------------------------------
group S {
    fresh ; pointer 300 300 ; xschem wire gui ; xschem abort_operation
    check "S0 the wire command resting between two wires (a wire ended, the command still on)" \
        [list hand=[hand] cmd-on=[expr {[cmd] != 0}]] [list hand=0 cmd-on=1]
    xschem load $OTHER
    check "S1 a load: the wire command is off on the new sheet" [list {*}[clean] {*}[sheet]] [list {*}$CLEAN {*}$NEW]
    if {$GUI} {
        pointer 500 400 ; click 500 400 ; pointer 600 400 ; click 600 400
        check "S2 THE NEXT ACTION, two clicks on the new sheet: no wire is stored on it" [sheet] $NEW
        xschem abort_operation ; xschem abort_operation ; xschem unselect_all
    } else {
        puts "skip: S2 clicks on the new sheet need a display"
    }
    fresh ; pointer 300 300 ; xschem line gui
    set had [expr {[ui] & 4}]
    xschem load $OTHER
    check "S3 a line begun: given up" [list begun=[expr {$had != 0}] {*}[clean] {*}[sheet]] [list begun=1 {*}$CLEAN {*}$NEW]
    fresh ; pointer 300 300 ; xschem rect gui
    set had [expr {[ui] & 2}]
    xschem load $OTHER
    check "S4 a rectangle begun: given up" [list begun=[expr {$had != 0}] {*}[clean] {*}[sheet]] [list begun=1 {*}$CLEAN {*}$NEW]
    fresh ; pointer 300 300 ; xschem polygon gui
    set had [expr {[ui] & 2048}]
    xschem load $OTHER
    check "S5 a polygon begun: DROPPED, not closed and stored (Escape closes it): the bench's file is as it was\
           and no autosave file is left beside it for a shape nobody asked about" \
        [list begun=[expr {$had != 0}] {*}[clean] {*}[sheet]] [list begun=1 {*}$CLEAN {*}$NEW]
    fresh
    xschem place_symbol devices/res.sym
    set had [expr {[ui] & 8192}]
    xschem load $OTHER
    check "S6 a symbol in hand: taken off; it is not on the new sheet, and nothing is left beside the bench" \
        [list in-hand=[expr {$had != 0}] {*}[clean] {*}[sheet]] [list in-hand=1 {*}$CLEAN {*}$NEW]
    xschem load $TB
    check "S7 THE NEXT ACTION, the bench opened again: the symbol that was in hand is not on it" \
        [list inst=[xschem get instances] mod=[xschem get modified]] [list inst=9 mod=0]
    # a move and a copy are begun with their keys (m, c), as a hand begins them
    fresh ; xschem select instance [idx R1] ; pointer 300 300
    catch {xschem callback .drw 2 300 300 109 0 0 0}
    pointer 340 320
    set had [expr {[ui] & 32}]
    if {!$had} {
        puts "skip: S8 a move could not be begun with its key here"
    } else {
        xschem load $OTHER
        check "S8 a move under way: given up" [list {*}[clean] {*}[sheet]] [list {*}$CLEAN {*}$NEW]
    }
    fresh ; xschem select instance [idx R1] ; xschem select instance [idx V1] ; pointer 300 300
    catch {xschem callback .drw 2 300 300 99 0 0 0}
    pointer 340 320
    set had [expr {[ui] & 64}]
    if {!$had} {
        puts "skip: S9 a copy could not be begun with its key here"
    } else {
        xschem load $OTHER
        check "S9 a copy of two selected devices under way: given up; the copies are not on the new sheet, and\
               nothing is left beside the bench" [list {*}[clean] {*}[sheet]] [list {*}$CLEAN {*}$NEW]
    }
    fresh ; xschem select instance [idx R1] ; xschem select instance [idx V1]
    pointer 300 300 ; xschem wire gui
    xschem load $OTHER
    check "S10 a wire begun with two devices selected: given up; nothing is selected on the new sheet" \
        [list {*}[clean] selected=[xschem get lastsel] {*}[sheet]] [list {*}$CLEAN selected=0 {*}$NEW]
    fresh ; pointer 300 300 ; xschem wire gui
    xschem load_new_window $OTHER
    set there [at]
    one_window
    check "S11 an open into a NEW tab or window is not such a door: the wire begun in the first one is still\
           in hand there" [list $there wire-begun=[expr {[ui] & 1}] [at]] [list {0 other.sch} wire-begun=1 {0 tb.sch}]
    xschem abort_operation ; xschem abort_operation
    if {$GUI} {
        # Yes at `save file?` saves what is PUT DOWN, not what is still in hand
        fresh ; del R1
        xschem place_symbol devices/capa.sym
        set had [expr {[ui] & 8192}]
        set asked [file_open yes $OTHER]
        check "S14 an edit, then a symbol in hand, File > Open answered Yes: the bench is SAVED with the edit and\
               WITHOUT the symbol nobody put down; the other sheet comes, nothing is left beside the bench" \
            [list in-hand=[expr {$had != 0}] $asked [at] saved-has-R1=[saved_has $TB R1] \
                  saved-capacitors=[regexp -all {devices/capa} [rbin $TB]] files=[baks] hand=[hand]] \
            [list in-hand=1 {save dialog} {0 other.sch} saved-has-R1=0 saved-capacitors=0 files= hand=0]
        fresh ; del R1
        xschem place_symbol devices/capa.sym
        set asked [typed [list xschem load $OTHER] yes]
        check "S15 the same at a typed `xschem load <other>` answered Yes" \
            [list $asked [at] saved-has-R1=[saved_has $TB R1] saved-capacitors=[regexp -all {devices/capa} [rbin $TB]] files=[baks]] \
            [list save {0 other.sch} saved-has-R1=0 saved-capacitors=0 files=]
        fresh ; del R1
        xschem place_symbol devices/capa.sym
        set asked [file_open {{}} $OTHER]
        check "S16 the same answered Cancel: all as it was, the symbol is still in hand and the bench's file is as it was" \
            [list $asked in-hand=[expr {([ui] & 8192) != 0}] [at] bench-as-it-was=[expr {[rbin $TB] eq $::FILE0}]] \
            [list save in-hand=1 {0 tb.sch} bench-as-it-was=1]
        xschem abort_operation ; xschem abort_operation
        fresh ; del R1 ; pointer 300 300 ; xschem wire gui
        set asked [file_open yes {}]
        check "S17 an edit and a wire begun, File > Open answered Yes, then the file dialog CANCELLED: the bench is\
               saved and stays in the window; the wire begun was given up before the save (after Cancel at\
               `save file?` it stays in hand: row W7)" \
            [list $asked wire-begun=[expr {[ui] & 1}] [at] mod=[xschem get modified] saved-has-R1=[saved_has $TB R1]] \
            [list {save dialog} wire-begun=0 {0 tb.sch} mod=0 saved-has-R1=0]
        # a selection rectangle being dragged (button 1 held on an empty place)
        # (a press on a device begins a move instead: an empty place is looked for)
        set had 0
        foreach {x y} {30 30 60 660 1050 40 700 600} {
            fresh
            pointer $x $y
            catch {xschem callback .drw 4 $x $y 0 1 0 0}
            catch {xschem callback .drw 6 [expr {$x + 60}] [expr {$y + 20}] 0 0 0 256}
            catch {xschem callback .drw 6 [expr {$x + 100}] [expr {$y + 30}] 0 0 0 256}
            set had [expr {[ui] & 16}]
            if {$had} break
            catch {xschem callback .drw 5 [expr {$x + 100}] [expr {$y + 30}] 0 1 0 256}
            xschem abort_operation
        }
        if {!$had} {
            puts "skip: S18 a selection rectangle could not be begun here"
        } else {
            xschem load $OTHER
            check "S18 a selection rectangle being dragged: given up at the load; nothing of it is left on the new sheet" \
                [list {*}[clean] selecting=[expr {[ui] & 16}] {*}[sheet]] [list {*}$CLEAN selecting=0 {*}$NEW]
            catch {xschem callback .drw 5 [expr {$x + 100}] [expr {$y + 30}] 0 1 0 256}
            check "S19 THE NEXT ACTION, the button let go on the new sheet: nothing is selected, the sheet is as its\
                   file has it" [list selected=[xschem get lastsel] {*}[sheet]] [list selected=0 {*}$NEW]
            xschem unselect_all
        }
        # the close of the last tab empties the window: another sheet (an empty one) takes it
        fresh ; del R1 ; pointer 300 300 ; xschem wire gui
        set begun [expr {[ui] & 1}]
        reset ; set ::SAVES no
        catch {close_schematic_window}
        pointer 500 400 ; click 500 400 ; pointer 600 400 ; click 600 400
        check "S20 an edit and a wire begun, then Ctrl-w on the last tab answered No: the window is emptied and the\
               wire begun is given up; THE NEXT ACTION, two clicks in the empty window, draws no wire (it stayed\
               in hand and the next click drew it on the empty sheet)" \
            [list begun=[expr {$begun != 0}] $::ASKS hand=[hand] cmd=[cmd] untitled=[untitled] wires=[xschem get wires] \
                  mod=[xschem get modified] files=[baks]] \
            [list begun=1 save hand=0 cmd=0 untitled=1 wires=0 mod=0 files=]
        xschem abort_operation ; xschem abort_operation ; catch {xschem set_modify 0}
        # a block that was cut and is in hand again: given up before the save, and not lost
        fresh ; xschem select instance [idx R1] ; xschem cut
        pointer 300 300 ; catch {xschem callback .drw 2 300 300 118 0 0 4} ; pointer 380 340
        set inhand [expr {[hand] != 0}]
        set asked [file_open yes $OTHER]
        set clipf [file join $::USER_CONF_DIR .clipboard.sch]
        check "S21 a device cut and its block in hand again (Ctrl-x, Ctrl-v), File > Open answered Yes: the bench is\
               saved as cut, without the block that was in hand; the block is not lost: the clipboard holds it" \
            [list in-hand=$inhand $asked [at] hand=[hand] saved-has-R1=[saved_has $TB R1] \
                  clipboard-has-R1=[expr {[file exists $clipf] && [saved_has $clipf R1]}]] \
            [list in-hand=1 {save dialog} {0 other.sch} hand=0 saved-has-R1=0 clipboard-has-R1=1]
        pointer 300 300 ; catch {xschem callback .drw 2 300 300 118 0 0 4} ; pointer 380 340 ; click 380 340
        check "S22 THE NEXT ACTION, Ctrl-v and a click on the new sheet: the block is put down there" \
            [list has-R1=[has R1] inst=[xschem get instances]] [list has-R1=1 inst=2]
        xschem abort_operation ; xschem abort_operation ; catch {xschem set_modify 0}
    } else {
        puts "skip: S14-S22 `save file?` and the mouse need a display"
    }
    fresh ; pointer 300 300 ; xschem wire gui
    xschem load -keep_symbols -nodraw -noundoreset $OTHER
    xschem load -keep_symbols -nodraw -noundoreset $TB
    check "S13 the tool's own passing loads (-nodraw -noundoreset: another sheet is loaded and the one that was\
           there is loaded again) do not give up what is in hand: the wire begun is still in hand" \
        [list wire-begun=[expr {[ui] & 1}] cmd-on=[expr {[cmd] != 0}] [at]] [list wire-begun=1 cmd-on=1 {0 tb.sch}]
    xschem abort_operation ; xschem abort_operation
    fresh ; pointer 300 300 ; xschem wire gui
    down x1
    check "S12 the way down is not such a door (not this issue's): recorded as it is" [lindex [at] 0] 1
    xschem abort_operation ; xschem abort_operation
}

# ---------------------------------------------------------------------------
# X -- the product's own `save file?`, and a load typed in the Command window
# ---------------------------------------------------------------------------
if {$GUI} {
group X {
    fresh ; del R1
    xschem place_symbol devices/capa.sym
    reset ; set ::PICK $OTHER
    press Yes
    real_boxes { set m [xschem get top_path].menubar.file ; catch {$m invoke [$m index Open]} }
    check "X1 an edit and a symbol in hand, File > Open: the product's own `save file?` box, Yes pressed with a\
           click: the bench is saved with the edit and without the symbol nobody put down, the other sheet comes" \
        [list $::PRESSED [lindex $::BOXSAID 0] [at] saved-has-R1=[saved_has $TB R1] \
              saved-capacitors=[regexp -all {devices/capa} [rbin $TB]] files=[baks] hand=[hand]] \
        [list {{Ask Save:Yes}} {save file?} {0 other.sch} saved-has-R1=0 saved-capacitors=0 files= hand=0]
    fresh ; pointer 300 300 ; xschem wire gui
    set had [expr {[ui] & 1}]
    real_boxes { set how [ciw_type "xschem load -inplace $OTHER"] }
    check "X2 a wire begun, then `xschem load -inplace <other>` TYPED IN THE COMMAND WINDOW: the wire begun is\
           given up and the wire command is off; the new sheet is as its file has it" \
        [list wire-begun=$had [string match typed* $how] {*}[clean] {*}[sheet]] [list wire-begun=1 1 {*}$CLEAN {*}$NEW]
}
} else {
    puts "skip: X1-X2 the product's own box and the Command window need a display"
}

fresh
foreach p {ask_save alert_ load_file_dialog tk_messageBox} {
    catch {rename ::$p {}}
    if {[llength [info commands ::d1996_real_$p]]} { rename ::d1996_real_$p ::$p }
}
foreach f [glob -nocomplain -directory $scratch *~*] { file delete -force $f }

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
