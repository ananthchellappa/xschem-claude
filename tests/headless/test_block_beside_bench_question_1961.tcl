# test_block_beside_bench_question_1961.tcl -- issue 1961: the `Already open` box comes
# at the doors that open a block BESIDE its bench too (doc/claude/issues/1961-*.md).
#
# What the user saw: the bench with an unsaved edit, the block selected, File > `Open
# selected schematic in new window` (Alt-e where the stock keys are in use; with the
# Cadence-style keys Alt-e is another command): a new tab one level down, on the block,
# and no box. That tab holds the bench above the block, so the two tabs take over each
# other's unsaved edits on their ways up, which is what the box of issue 1954 warns of.
#
# What each band holds:
#   K   the STOCK key of that entry (Alt-e; not the user's form, where the Cadence-style
#       keys give Alt-e another command), generated through the engine's key door: the box,
#       its words (the one text of issue 1954), Cancel (no tab, no window, the sheet, the
#       selection, the unsaved edit and the autosave file as they were), OK (the tab).
#   M   File > `Open selected schematic in new window`, invoked: the same.
#   L   one level down (the block edited, the bench edited above): the box names the
#       sheet the asking tab shows; OK opens two levels down.
#   W   windows instead of tabs (tabs switched off): the same box; Cancel leaves no window.
#   H   the Descend form's road (hi_descend ... target=new_tab), typed in the Execute
#       TCL dialog: the same box; Cancel leaves no tab.
#   D   the doors as a hand presses them: the plain key of the Descend form with the
#       block selected (New tab, New window) and with the pick, the form answered by its
#       own button; Ctrl-Shift-x of the Cadence-style keys, through that file's own line.
#   S   the same requests as script text: not asked, the tab as before the issue.
#   N   without a display nothing can be asked: the tab as before the issue.
#
# `tk_messageBox` is a recorder. No row marks a request by hand itself: a door does.
#
# WHICH ROWS CARRY THE CHANGE. Red on the code before the issue: K1 K2 K3, M1, L1 L2, W1,
# H1 H2, D1 to D6 (D1 to D6 red on the first cut of the issue too: the doors carried no
# mark). Green before and after (they hold what must not change): S1 S2, N1.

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
set scratch [test_scratch beside_question_1961]
test_sim_registry_isolate
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }

set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
proc fx_sym {file} {
    set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
    append t "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
    append t "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
    append t "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
    append t "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
    wfile [file join $::scratch $file] $t
}
file mkdir [file join $scratch lib2]
fx_sym blk.sym
fx_sym lib2/sub.sym
wfile [file join $scratch lib2 sub.sch] "$head
C {devices/iopin} -100 0 0 0 {name=p1 lab=A}
C {devices/iopin} -100 40 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=4k}
C {devices/lab_pin} 100 -30 0 0 {name=l1 lab=A}
C {devices/lab_pin} 100 30 0 0 {name=l2 lab=B}"
wfile [file join $scratch blk.sch] "$head
N 100 -100 100 -30 {}
N 100 30 100 100 {}
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}
C {devices/res} 300 160 0 0 {name=R3 value=2k}
C {devices/lab_pin} 300 130 0 0 {name=l3 lab=A}
C {devices/lab_pin} 300 190 0 0 {name=l4 lab=B}
C {colib2/sub.sym} 600 100 0 0 {name=xs}
C {devices/lab_pin} 560 100 0 0 {name=l0 lab=A}
C {devices/lab_pin} 640 100 2 0 {name=l1 lab=B}"
set tb_text "$head
N 0 -100 0 -30 {}
N 0 30 0 100 {}
N 200 -100 200 -30 {}
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -100 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 100 0 0 {name=l2 lab=0}
C {devices/lab_pin} 200 -100 0 0 {name=l3 lab=IN}
C {devices/res} 200 0 0 0 {name=R1 value=1k}
C {devices/lab_pin} 200 30 0 0 {name=l4 lab=0}
C {colib/blk.sym} 500 0 0 0 {name=x1}
C {devices/lab_pin} 460 0 0 0 {name=l5 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=l6 lab=0}"
wfile [file join $scratch tb.sch] $tb_text
wfile [file join $scratch other.sch] $tb_text
wfile [file join $scratch tb2.sch] $tb_text

set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $scratch"
puts $f "DEFINE colib2 [file join $scratch lib2]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set TOP [file join $scratch tb.sch]
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir
# the user's own descend opens the block as the settings say; this suite edits a block
set ::descend_readonly 0

proc at {} { list [xschem get currsch] [file tail [xschem get schname]] }
proc idx {nm} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
    }
    return -1
}
proc bak {name} { return [file join $::scratch [file rootname $name]~.sch] }
proc bakbytes {name} { set b [bak $name]; if {![file exists $b]} { return nofile }; return [rbin $b] }

proc nwin {} { return [llength [xschem windows]] }
proc cur {} { return [xschem get current_win_path] }
proc open_top {} {
    catch {xschem new_schematic switch .drw {} 0}
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back }
    xschem set_modify 0
    foreach b [glob -nocomplain -directory $::scratch *~.sch] { file delete -force $b }
    xschem load $::TOP
    xschem set netlist_type spice
    xschem unselect_all
    return [at]
}
# every window but the first closed, nothing asked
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
proc edit {inst} { xschem unselect_all ; xschem select instance [idx $inst] ; xschem delete ; xschem unselect_all }
proc down {inst} { xschem unselect_all ; xschem select instance [idx $inst] ; xschem descend ; xschem unselect_all ; return [at] }

proc nwin {} { return [llength [xschem windows]] }
proc cur {} { return [xschem get current_win_path] }
proc open_top {} {
    catch {xschem new_schematic switch .drw {} 0}
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back }
    xschem set_modify 0
    foreach b [glob -nocomplain -directory $::scratch *~.sch] { file delete -force $b }
    xschem load $::TOP
    xschem set netlist_type spice
    xschem unselect_all
    return [at]
}
# every window but the first closed, nothing asked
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
proc edit {inst} { xschem unselect_all ; xschem select instance [idx $inst] ; xschem delete ; xschem unselect_all }
proc down {inst} { xschem unselect_all ; xschem select instance [idx $inst] ; xschem descend ; xschem unselect_all ; return [at] }
set BLK [file join $scratch blk.sch]
set OTHER [file join $scratch other.sch]
# the recorder that stands in for the box
set ::BOXES {} ; set ::ANSWER cancel
if {[llength [info commands ::tk_messageBox]]} { rename ::tk_messageBox ::bq_real_box }
proc tk_messageBox {args} {
    set m {} ; catch { set m [dict get $args -message] }
    lappend ::BOXES $m
    return $::ANSWER
}
proc words {{i 0}} { return [string map [list \n { }] [lindex $::BOXES $i]] }
# a request as SCRIPT TEXT: the command itself, called from this file
proc as_text {answer script} {
    set ::BOXES {} ; set ::ANSWER $answer
    if {[catch {uplevel 1 $script} r]} { return "ERR:$r" }
    return [llength $::BOXES]
}
# a line handed to the pipe's own reader, as --pipe hands it: written to a file, read from a channel
proc pipe_line {answer line} {
    set ::BOXES {} ; set ::ANSWER $answer
    set pf [file join $::scratch pipe_line.txt]
    wfile $pf $line
    set ch [open $pf r]
    set rc [catch {stdin_repl_read $ch} r]
    catch {close $ch}
    if {$rc} { return "ERR:$r" }
    return [llength $::BOXES]
}
# THE DOORS, generated: a key on the current schematic window, an entry of a menu
proc key {answer keysym state} {
    set ::BOXES {} ; set ::ANSWER $answer
    if {[catch {xschem callback [cur] 2 0 0 $keysym 0 0 $state} r]} { return "ERR:$r" }
    return [llength $::BOXES]
}
proc entry {answer m label} {
    set ::BOXES {} ; set ::ANSWER $answer
    if {![winfo exists $m]} { return "NO MENU $m" }
    set n [$m index end]
    for {set i 0} {$i <= $n} {incr i} {
        if {[$m type $i] in {separator tearoff}} continue
        if {[$m entrycget $i -label] eq $label} {
            if {[catch {$m invoke $i} r]} { return "ERR:$r" }
            return [llength $::BOXES]
        }
    }
    return "NO ENTRY '$label' in $m"
}

set SUB [file join $scratch lib2 sub.sch]
proc flat {s} { return [string map [list \n { }] $s] }
proc sel {inst} { xschem unselect_all ; xschem select instance [idx $inst] }
proc selnames {} { return [xschem selected_set] }
# what must be as it was after Cancel: the windows, the current one, the level and sheet,
# the unsaved mark, the instances, the selection, the autosave file's bytes
proc state {name} { list [nwin] [cur] [at] [xschem get modified] [xschem get instances] [selnames] [expr {[bakbytes $name] eq {nofile} ? {nofile} : [string length [bakbytes $name]]}] }
proc menu_of {label} {
    foreach m {.menubar.file .menubar.file.menu} {
        if {![winfo exists $m]} continue
        set n [$m index end]
        for {set i 0} {$i <= $n} {incr i} {
            if {[$m type $i] in {separator tearoff}} continue
            if {[$m entrycget $i -label] eq $label} { return $m }
        }
    }
    return {}
}
# a line typed in the Execute TCL dialog and sent with its own button
proc typed {answer line} {
    set ::BOXES {} ; set ::ANSWER $answer
    if {[catch {tclcmd} r] || ![winfo exists .tclcmd.t.t]} { return NODIALOG }
    .tclcmd.t.t delete 1.0 end ; .tclcmd.t.t insert 1.0 $line
    set rc [catch {tclcmd_ok_button} r]
    catch {destroy .tclcmd}
    if {$rc} { return "ERR:$r" }
    return [llength $::BOXES]
}
# every window but the first closed. A tab opened beside its bench holds the edited bench
# above the block, and its close asks `UNSAVED data: want to exit?`: the recorder answers
# that one `ok` (close, nothing saved), whatever the row's answer was.
rename one_window one_window_asked
proc one_window {} { set was $::ANSWER ; set ::ANSWER ok ; one_window_asked ; set ::ANSWER $was ; set ::BOXES {} }
set ALT 8
set LABEL {Open selected schematic in new window}

group K {
    if {!$GUI} { puts "skip: K1 K2 K3 the key Alt-e (no display on this arm)" ; return }
    one_window ; open_top ; edit R1 ; sel x1
    set before [state tb.sch]
    set nb [key cancel 101 $ALT]
    check "K1 the bench edited, the block selected, the entry's stock key (Alt-e): the box comes once, with the one text of issue 1954 naming the bench in this tab" \
        [list $nb [flat [lindex $::BOXES 0]]] [list 1 [flat [already_open_words $TOP $TOP 1 1]]]
    check "K2 Cancel: no tab and no window came; the window, the level, the sheet, the unsaved mark, the instances, the selection and the autosave file are as they were" \
        [state tb.sch] $before
    one_window ; open_top ; edit R1 ; sel x1
    set nb [key ok 101 $ALT]
    set got [list $nb [nwin] [at]]
    xschem go_back
    check "K3 OK: the box came once and the tab opened one level down on the block; its Ctrl-e lands on the bench, held above" \
        [concat $got [list [at]]] [list 1 2 {1 blk.sch} {0 tb.sch}]
    one_window ; open_top
}

group M {
    if {!$GUI} { puts "skip: M1 the File menu's entry (no display on this arm)" ; return }
    set m [menu_of $LABEL]
    if {$m eq {}} { puts "skip: M1 the File menu's entry (no such entry in this build's menu)" ; return }
    one_window ; open_top ; edit R1 ; sel x1
    set before [state tb.sch]
    set nb [entry cancel $m $LABEL]
    set after [state tb.sch]
    one_window ; open_top ; edit R1 ; sel x1
    set nb2 [entry ok $m $LABEL]
    check "M1 File > `$LABEL`: the box at Cancel and at OK; Cancel leaves everything as it was; OK opens the tab on the block" \
        [list $nb [expr {$after eq $before}] $nb2 [nwin] [at]] [list 1 1 1 2 {1 blk.sch}]
    one_window ; open_top
}

group L {
    if {!$GUI} { puts "skip: L1 L2 one level down (no display on this arm)" ; return }
    one_window ; open_top ; edit R1 ; down x1 ; edit R3 ; sel xs
    set before [state blk.sch]
    set nb [key cancel 101 $ALT]
    check "L1 one level down, the bench and the block edited, Alt-e on the block's own block: the box names the sheet this tab shows; Cancel leaves everything as it was" \
        [list $nb [flat [lindex $::BOXES 0]] [expr {[state blk.sch] eq $before}]] [list 1 [flat [already_open_words $BLK $BLK 1 1]] 1]
    one_window ; open_top ; edit R1 ; down x1 ; edit R3 ; sel xs
    set nb [key ok 101 $ALT]
    check "L2 OK: the tab opens two levels down" [list $nb [nwin] [at]] [list 1 2 {2 sub.sch}]
    one_window ; open_top
}

group W {
    if {!$GUI} { puts "skip: W1 windows instead of tabs (no display on this arm)" ; return }
    if {![info exists ::tabbed_interface] || !$::tabbed_interface} { puts "skip: W1 windows instead of tabs (tabs are already off here)" ; return }
    one_window ; open_top
    set ::tabbed_interface 0 ; catch {setup_tabbed_interface}
    edit R1 ; sel x1
    set before [state tb.sch]
    set tops [lsort [wm stackorder .]]
    set nb [key cancel 101 $ALT]
    update
    check "W1 tabs switched off: the same box; Cancel leaves no window behind and everything as it was" \
        [list $nb [flat [lindex $::BOXES 0]] [expr {[state tb.sch] eq $before}] [expr {[lsort [wm stackorder .]] eq $tops}]] \
        [list 1 [flat [already_open_words $TOP $TOP 1 1]] 1 1]
    one_window
    set ::tabbed_interface 1 ; catch {setup_tabbed_interface}
    open_top
}

group H {
    if {!$GUI} { puts "skip: H1 H2 the Descend form's road (no display on this arm)" ; return }
    one_window ; open_top ; edit R1 ; sel x1
    set before [state tb.sch]
    set nb [typed cancel {hi_descend target=new_tab mode=edit}]
    if {$nb eq {NODIALOG}} { puts "skip: H1 H2 the Descend form's road (no Execute TCL dialog on this arm)" ; one_window ; open_top ; return }
    check "H1 `hi_descend target=new_tab` typed in the Execute TCL dialog: the same box; Cancel leaves no tab and everything as it was" \
        [list $nb [flat [lindex $::BOXES 0]] [expr {[state tb.sch] eq $before}]] [list 1 [flat [already_open_words $TOP $TOP 1 1]] 1]
    one_window ; open_top ; edit R1 ; sel x1
    set nb [typed ok {hi_descend target=new_tab mode=edit}]
    check "H2 OK: the tab opens on the block" [list $nb [nwin] [at]] [list 1 2 {1 blk.sch}]
    one_window ; open_top
}

# THE DOORS AS A HAND PRESSES THEM (the second reader's H1): the plain key of the Descend
# form generated in the window that holds the keyboard, the form answered by its own
# button, the pick ended by a click on the block, and Ctrl-Shift-x of the Cadence-style keys.
proc holdkb {} { raise . ; update ; focus -force .drw ; update ; return [expr {[focus] eq {.drw}}] }
# the Descend form, when it comes: its destination set as its radio button sets it, OK pressed.
# Polled with a bound; the suite's watchdog is the last bound.
proc form_answer {target {n 0}} {
    if {[winfo exists .hi_descend.b.ok]} {
        set ::FORM "form:$target"
        if {$target ne {none}} { set ::hi_descend_dlg_target $target }
        set ::hi_descend_dlg_mode edit
        after 30 {catch {.hi_descend.b.ok invoke}}
        return
    }
    if {$n < 200 && !$::FORM_STOP} { after 25 [list form_answer $target [incr n]] }
}
proc hand {target answer script} {
    set ::BOXES {} ; set ::ANSWER $answer ; set ::FORM noform ; set ::FORM_STOP 0
    after 25 [list form_answer $target]
    set rc [catch {uplevel 1 $script} r]
    # the pick's form comes one idle turn after the click: the event loop runs until it was
    # answered or the bound is reached
    set n 0
    while {$::FORM eq {noform} && $target ne {none} && [incr n] < 80} { set ::w8 0 ; after 25 {set ::w8 1} ; vwait ::w8 }
    set n 0
    while {[winfo exists .hi_descend] && [incr n] < 80} { set ::w8 0 ; after 25 {set ::w8 1} ; vwait ::w8 }
    set ::FORM_STOP 1 ; update
    if {$rc} { return "ERR:$r" }
    return [list $::FORM [llength $::BOXES]]
}
proc scr_of {inst} {
    regexp {Instance:\s+(\S+)\s+(\S+)\s+(\S+)\s+(\S+)} [xschem instance_bbox $inst] -> a b c d
    set z [xschem get zoom] ; set xo [xschem get xorigin] ; set yo [xschem get yorigin]
    return [list [expr {int((($a + $c) / 2.0 + $xo) / $z)}] [expr {int((($b + $d) / 2.0 + $yo) / $z)}]]
}
proc click_on {inst} {
    lassign [scr_of $inst] sx sy
    event generate .drw <Motion> -warp 1 -x $sx -y $sy ; update
    event generate .drw <ButtonPress-1> -x $sx -y $sy ; update
    event generate .drw <ButtonRelease-1> -x $sx -y $sy ; update
}

group D {
    if {!$GUI} { puts "skip: D1 to D6 the doors as a hand presses them (no display on this arm)" ; return }
    one_window ; open_top ; xschem zoom_full ; update
    if {![holdkb]} { puts "skip: D1 to D6 the doors as a hand presses them (the schematic window could not take the keyboard)" ; return }
    edit R1 ; sel x1
    set before [state tb.sch]
    set got [hand new_tab cancel {event generate .drw <KeyPress-e>}]
    check "D1 the bench edited, the block selected, the key e (the Descend form), New tab, OK: the box comes once; Cancel leaves no tab and everything as it was" \
        [list $got [flat [lindex $::BOXES 0]] [expr {[state tb.sch] eq $before}]] [list {form:new_tab 1} [flat [already_open_words $TOP $TOP 1 1]] 1]
    one_window ; open_top ; xschem zoom_full ; update ; holdkb ; edit R1 ; sel x1
    set got [hand new_tab ok {event generate .drw <KeyPress-e>}]
    check "D2 the same, OK at the box: the tab opens on the block" [list $got [nwin] [at]] [list {form:new_tab 1} 2 {1 blk.sch}]
    one_window ; open_top ; xschem zoom_full ; update ; holdkb ; edit R1 ; xschem unselect_all
    event generate .drw <KeyPress-e> ; update
    set before [list [nwin] [cur] [at] [xschem get modified] [xschem get instances]]
    set got [hand new_tab cancel {click_on x1}]
    check "D3 nothing selected, the key e (the pick), a click on the block, the form, New tab, OK: the box comes once; Cancel leaves no tab" \
        [list $got [expr {[list [nwin] [cur] [at] [xschem get modified] [xschem get instances]] eq $before}]] [list {form:new_tab 1} 1]
    catch {xschem abort_operation}
    one_window ; open_top ; xschem zoom_full ; update ; holdkb ; edit R1 ; sel x1
    set before [state tb.sch]
    set tops [lsort [wm stackorder .]]
    set got [hand new_window cancel {event generate .drw <KeyPress-e>}]
    update
    check "D4 the key e, New window, OK: the box comes once; Cancel leaves no window and everything as it was" \
        [list $got [expr {[state tb.sch] eq $before}] [expr {[lsort [wm stackorder .]] eq $tops}]] [list {form:new_window 1} 1 1]
    # Ctrl-Shift-x: the binding line of the Cadence-style keys, as that file gives it
    one_window ; open_top ; xschem zoom_full ; update ; holdkb
    set rcf [file join $::XSCHEM_SHAREDIR cadence_style_rc]
    set line {}
    if {[file exists $rcf]} { foreach l [split [rbin $rcf] \n] { if {[string match {bind .drw <Control-Shift-Key-X> *} $l]} { set line $l } } }
    if {$line eq {} || [catch {source [file join $repo utils cadence_nav.tcl]} e] || [catch {uplevel #0 $line} e]} {
        puts "skip: D5 D6 Ctrl-Shift-x of the Cadence-style keys (its binding could not be made here: [string range $e 0 80])"
    } else {
        edit R1 ; sel x1
        set before [state tb.sch]
        set tops [lsort [wm stackorder .]]
        set got [hand none cancel {event generate .drw <Control-Shift-KeyPress-X>}]
        update
        check "D5 Ctrl-Shift-x (the block read-only in a new window), the binding of the Cadence-style keys: the box comes once; Cancel leaves no window and everything as it was" \
            [list [lindex $got 1] [flat [lindex $::BOXES 0]] [expr {[state tb.sch] eq $before}] [expr {[lsort [wm stackorder .]] eq $tops}]] [list 1 [flat [already_open_words $TOP $TOP 1 1]] 1 1]
        sel x1
        set got [hand none ok {event generate .drw <Control-Shift-KeyPress-X>}]
        update
        check "D6 the same, OK: the window opens on the block, read-only" [list [lindex $got 1] [nwin] [at] [xschem get readonly]] [list 1 2 {1 blk.sch} 1]
        bind .drw <Control-Shift-Key-X> {}
    }
    one_window ; open_top
}

group S {
    one_window ; open_top ; edit R1 ; sel x1
    set nb [as_text cancel {open_sub_schematic}]
    check "S1 the same request as script text (`open_sub_schematic`, called from this file): not asked, the tab opens on the block as before the issue" \
        [list $nb [nwin] [at]] [list 0 2 {1 blk.sch}]
    one_window ; open_top ; edit R1 ; sel x1
    set nb [as_text cancel {hi_descend target=new_tab mode=edit}]
    check "S2 `hi_descend target=new_tab` as script text: not asked, the tab opens on the block" \
        [list $nb [nwin] [at]] [list 0 2 {1 blk.sch}]
    one_window ; open_top
}

group N {
    if {$GUI} { puts "skip: N1 without a display (this arm has one)" ; return }
    one_window ; open_top ; edit R1 ; sel x1
    set nb [key cancel 101 $ALT]
    check "N1 without a display the key opens the tab as before the issue and nothing is asked" [list $nb [nwin] [at]] [list 0 2 {1 blk.sch}]
    one_window ; open_top
}

foreach b [glob -nocomplain -directory $scratch *~.sch] { file delete -force $b }

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
