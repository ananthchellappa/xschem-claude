# test_already_open_question_1954.tcl -- issue 1954: the `already open` question also
# sees a sheet a window went down from, and is asked from the same window too, with
# words that say what is at stake -- at the doors a hand uses, and only there
# (doc/claude/issues/1954-*.md).
#
# What the user saw: tab 1, one device deleted and not saved, Ctrl-x into a block; the
# bench opened again came up as a second tab with the SAVED bench and no question; each
# tab then took over the other's unsaved edits on its way back up. The older question
# `Warning: <file> already open.` came only when ANOTHER window was SHOWING the sheet.
#
# Three things are held here:
#   the OLDER case   another window or tab shows the sheet: asked exactly as before the
#                    issue, on every road, for a hand and for a script (bands O).
#   the NEW cases    a window went down from the sheet, or the asking window holds it
#                    and the open makes another view: asked at a door a hand uses, real
#                    or generated (bands N, Q, C, B) ...
#   ... and nowhere else: the same request as script text -- this file, a file it
#                    sources, an `after` body, a string evaluated at the top level --
#                    is not asked and gets what it got before the issue (band S).
#
# What each band holds:
#   D   where a sheet is open (`xschem check_loaded -above`); the older answer of
#       `xschem check_loaded` is as it was. Both arms.
#   H   the mark a door puts on its request: off in script text, on inside a door, off
#       again in a file the door's handler reads. Both arms.
#   O   the older case on each road, as script text and through a door (O1 to O10, O8a):
#       asked as before the issue -- the same count of boxes, the same windows after
#       Cancel and after OK; run on the code before the issue these legs read the same
#       (O8a since issue 2109: one box where that road asked twice) --
#       and, by the ruling of 7 December, with the NEW words (that leg is red there).
#   N   the new cases through the doors: keys on the schematic window (Ctrl-o, Alt-o,
#       Ctrl-Shift-O, generated through `xschem callback`), the File menu's entries
#       (Open, Open in new window, Open most recent, the Open recent list), invoked.
#   Q   the user's steps through a door: the words, Cancel, OK.
#   S   the same requests as script text, the pipe's own reader included (S6 to S9).
#   C   the cure the box names: the sheet edited in one of the two views only.
#   B   the real box, not a stand-in: its words wrap inside it, its buttons are on the
#       screen.
#
# The file dialog is stood in for (it answers the bench); `tk_messageBox` is a recorder
# in every band but B. No row marks a request by hand itself: a door does, or nobody.
#
# WHICH ROWS CARRY THE CHANGE. Red on the code before the issue: D1 to D4, H1 to H4, N1
# to N8, Q1 to Q4, B1, S9, and the words' leg of every row of O but O9. Green before and
# after (they hold what must not change): D5, D6, O9, S1 to S8, C1 to C4.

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
set scratch [test_scratch already_open_question_1954]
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
if {[llength [info commands ::tk_messageBox]]} { rename ::tk_messageBox ::ao_real_box }
proc tk_messageBox {args} {
    set m {} ; catch { set m [dict get $args -message] }
    lappend ::BOXES $m
    return $::ANSWER
}
proc words {{i 0}} { return [string map [list \n { }] [lindex $::BOXES $i]] }
# a request as SCRIPT TEXT: the command itself, called from this file
proc text {answer script} {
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
# the file dialog stood in for: it answers ::DLG
set ::DLG $TOP
proc dialog_stub {on} {
    if {$on} {
        rename ::load_file_dialog ::ao_real_lfd
        proc ::load_file_dialog {args} { return $::DLG }
    } else {
        rename ::load_file_dialog {} ; rename ::ao_real_lfd ::load_file_dialog
    }
}
# the recent list holds the bench, and the File menu's list is built from it
proc recent_is {f} { set tctx::recentfile [list $f] ; catch {setup_recent_menu} }
# the two fixtures of the new cases
#   same   this tab deleted R1 on the bench (not saved) and went down into the block
#   other  tab 1 went down from the bench; tab 2 shows another sheet and is the current one
proc fx_same {} { one_window ; open_top ; edit R1 ; down x1 }
proc fx_other {} { one_window ; open_top ; down x1 ; xschem new_schematic create {} $::OTHER 0 }
# the fixture of the older case: tab 1 SHOWS the bench, tab 2 shows another sheet and is current
proc fx_older {} { one_window ; open_top ; xschem new_schematic create {} $::OTHER 0 }

# =============================================================================
# D -- where a sheet is open
# =============================================================================
group D {
    open_top
    check "D1 the bench shown by this window: the window, the level, shown, this window" [xschem check_loaded -above $TOP] {.drw 0 1 1}
    down x1
    check "D2 after the way down into the block the bench is still held, above the sheet shown" [xschem check_loaded -above $TOP] {.drw 0 0 1}
    check "D3 and the block is the sheet shown, one level down" [xschem check_loaded -above $BLK] {.drw 1 1 1}
    down xs
    check "D4 two levels down: the block is held above too" [xschem check_loaded -above $BLK] {.drw 1 0 1}
    check "D5 a sheet no window holds answers nothing" [xschem check_loaded -above $OTHER] {}
    check "D6 the older answer is as it was: only the sheet a window shows (the bench, the block, the lowest sheet)" \
        [list [xschem check_loaded $TOP] [xschem check_loaded $BLK] [xschem check_loaded [file join $scratch lib2 sub.sch]]] {{} {} .drw}
    open_top
}

# =============================================================================
# H -- the mark a door puts on its request
# =============================================================================
group H {
    set a [catch {already_open_by_hand} r1]
    set ::h_after ? ; after 1 {set ::h_after [catch {already_open_by_hand} ::h_r]} ; vwait ::h_after
    set ::h_str ? ; catch {uplevel #0 {set ::h_str [already_open_by_hand]}}
    check "H1 script text carries no mark: this file, an `after` body, a string evaluated at the top level" \
        [list $a $r1 $::h_after [expr {[info exists ::h_r] ? $::h_r : {?}}] $::h_str] {0 0 0 0 0}
    set ::h_in ? ; set rc [catch {by_hand {set ::h_in [already_open_by_hand]}} r]
    check "H2 a door marks what it runs, and the mark is gone when the door's run is over (inside; after)" \
        [list $rc $::h_in [catch {already_open_by_hand} r2] $r2] {0 1 0 0}
    set hf [file join $scratch h_file.tcl]
    wfile $hf "set ::h_file \[already_open_by_hand\]"
    set ::h_file ? ; set rc [catch {by_hand [list source $hf]} r]
    check "H3 a file that a door's handler reads is script text again, and an error inside a door takes the mark off too" \
        [list $rc $::h_file [catch {by_hand {error boom}} e] $e [catch {already_open_by_hand} r3] $r3] {0 0 1 boom 0 0}
    set ::h_pipe ? ; set pf [file join $scratch h_pipe.txt] ; wfile $pf {by_hand {set ::h_pipe [already_open_by_hand]}}
    set ch [open $pf r] ; set rc [catch {stdin_repl_read $ch} r] ; catch {close $ch}
    check "H4 while the pipe's reader evaluates a line no door's mark counts, and the mark counts again when the line is done (inside the line; after it)" \
        [list $rc $::h_pipe [catch {by_hand {already_open_by_hand}} r4] $r4] {0 0 0 1}
}

# =============================================================================
# O -- THE OLDER CASE, AS BEFORE THE ISSUE: another tab SHOWS the sheet
# =============================================================================
group O {
    if {!$GUI} { puts "skip: O1 to O9 the older case on each road (no display on this arm)" ; return }
    # one question, one text (the driver's ruling of 7 December): the older case is asked as before
    # the issue and says the new words: where the sheet is open, what is at stake, the cure, the buttons
    proc neww {w where} {
        return [expr {[string match "tb.sch is already open in $where.*" $w] && [string match {*unsaved edits*} $w]
                      && [string match {*in one of them only*} $w] && [string match {*OK opens it*Cancel opens nothing*} $w]
                      && ![string match {*Warning:*} $w] && ![string match "*$::scratch*" $w]}]
    }
    dialog_stub 1
    set keep_nfb $::new_file_browser ; set ::new_file_browser 0
    set keep_oinw $::open_in_new_window ; set ::open_in_new_window 0
    recent_is $TOP
    foreach {row what how} {
        O1 {`xschem load -gui`, script text}                 {text cancel {xschem load -gui $TOP}}
        O2 {`xschem load_new_window <file>`, script text}    {text cancel {xschem load_new_window $TOP}}
        O3 {File > Open over the window, the menu entry}     {entry cancel .menubar.file Open}
        O4 {File > Open over the window, the key Ctrl-o}     {key cancel 111 4}
        O5 {File > Open recent, the list's entry}            {entry cancel .menubar.file.recent tb.sch}
    } {
        fx_older ; set n0 [nwin]
        set nb [eval $how]
        check "$row the older case, $what: asked once, as before the issue, with the new words (asked; the words; windows; where)" \
            [list $nb [neww [words] {another tab or window}] [nwin] [at]] [list 1 1 $n0 {0 other.sch}]
    }
    fx_older ; set n0 [nwin]
    set nb [text ok {xschem load -gui $TOP}]
    check "O6 the older case, OK: the box, then one window more on the bench" [list $nb [nwin] [at]] [list 1 [expr {$n0 + 1}] {0 tb.sch}]
    fx_older ; set n0 [nwin] ; set w2 [cur]
    set nb [text cancel {xschem new_schematic create {} $TOP 0}]
    check "O7 the older case, `xschem new_schematic create`: asked once, as before, with the new words; Cancel opens nothing and shows the tab that shows the sheet" \
        [list $nb [neww [words] {another tab or window}] [nwin] [at] [expr {[cur] ne $w2}]] [list 1 1 $n0 {0 tb.sch} 1]
    one_window ; open_top ; set n0 [nwin]
    set nb [text cancel {xschem new_schematic create {} $TOP 0}]
    check "O10 the older case of that road from the very tab that shows the sheet: asked once, as before; the words say `this tab or window`" \
        [list $nb [neww [words] {this tab or window}] [nwin] [at]] [list 1 1 $n0 {0 tb.sch}]
    set ::open_in_new_window 1
    fx_older ; set n0 [nwin]
    set nb [entry cancel .menubar.file Open]
    check "O8 the older case, File > Open with `open in new window` set: Cancel at the first box opens nothing" [list $nb [nwin]] [list 1 $n0]
    fx_older ; set n0 [nwin]
    set nb [entry ok .menubar.file Open]
    # issue 2109: this road asked twice (the Open command, then the command it runs, for the
    # same file); the second box is gone, and one OK opens the window
    check "O8a and with OK that road asks once (issue 2109: the command the Open command runs asks no second time), with the new words, then opens the window" \
        [list $nb [neww [words 0] {another tab or window}] [nwin] [at]] [list 1 1 [expr {$n0 + 1}] {0 tb.sch}]
    set ::open_in_new_window $keep_oinw
    fx_older ; set n0 [nwin]
    set nb [entry cancel .menubar.file {Open in new window}]
    check "O9 the older case, File > Open in new window (the file dialog's road): never asked on this road, and not now; the window opens" [list $nb [nwin] [at]] [list 0 [expr {$n0 + 1}] {0 tb.sch}]
    set ::new_file_browser $keep_nfb
    dialog_stub 0
    one_window ; open_top
}

# =============================================================================
# N -- THE NEW CASES THROUGH THE DOORS (another tab went down from the bench)
# =============================================================================
group N {
    if {!$GUI} { puts "skip: N1 to N8 the new cases through the doors (no display on this arm)" ; return }
    dialog_stub 1
    set keep_nfb $::new_file_browser ; set ::new_file_browser 0
    set keep_oinw $::open_in_new_window ; set ::open_in_new_window 0
    recent_is $TOP
    foreach {row what how oinw} {
        N1 {the key Ctrl-o (File > Open over the window)}                      {key cancel 111 4} 0
        N2 {the key Ctrl-o with `open in new window` set}                      {key cancel 111 4} 1
        N3 {the key Alt-o (open in a new tab or window)}                       {key cancel 111 8} 0
        N4 {the key Ctrl-Shift-O (open most recent)}                           {key cancel 79 5}  0
        N5 {the menu entry File > Open}                                        {entry cancel .menubar.file Open} 0
        N6 {the menu entry File > Open in new window}                          {entry cancel .menubar.file {Open in new window}} 0
        N7 {the menu entry File > Open most recent}                            {entry cancel .menubar.file {Open most recent}} 0
        N8 {the entry of the File > Open recent list}                          {entry cancel .menubar.file.recent tb.sch} 0
    } {
        fx_other ; set n0 [nwin]
        set ::open_in_new_window $oinw
        set nb [eval $how]
        set ::open_in_new_window 0
        set w [words]
        check "$row a tab went down from the bench, the bench asked for in another tab through $what: asked ONCE, with the new words; Cancel opens nothing and leaves the tab on its sheet" \
            [list $nb [string match {*tb.sch is already open in another tab or window, which went down from it into a block and now shows blk.sch.*unsaved edits*} $w] [nwin] [at]] [list 1 1 $n0 {0 other.sch}]
    }
    set ::open_in_new_window $keep_oinw
    set ::new_file_browser $keep_nfb
    dialog_stub 0
    one_window ; open_top
}

# =============================================================================
# Q -- the user's steps through a door: this tab edited the bench and went down
# =============================================================================
group Q {
    if {!$GUI} { puts "skip: Q1 Q2 Q3 Q4 the box in the user's steps (no display on this arm)" ; return }
    recent_is $TOP
    fx_same
    set b0 [bakbytes tb.sch]
    set n0 [nwin] ; set w0 [cur]
    update idletasks ; set t0 [wm title [xschem get topwindow]]
    set nb [entry cancel .menubar.file.recent tb.sch]
    set w [words]
    update idletasks ; set t1 [wm title [xschem get topwindow]]
    check "Q1 this tab went down from the edited bench; the bench asked for again from it (the File > Open recent entry): the box comes, once" $nb 1
    check "Q1a its words name the bench, say that this tab or window went down from it and what it shows now, say what is at stake, name the cure and say what OK and Cancel do" \
        [list [string match {*tb.sch is already open*} $w] [string match {*in this tab or window, which went down from it*} $w] [string match {*blk.sch*} $w] \
              [string match {*unsaved edits*} $w] [string match {*in one of them only*} $w] [string match {*OK opens it*Cancel opens nothing*} $w]] {1 1 1 1 1 1}
    check "Q2 Cancel opens nothing and leaves everything as it was (windows; the window; its title; where it is; the autosave file byte for byte)" \
        [list [expr {[nwin] == $n0}] [expr {[cur] eq $w0}] [expr {$t1 eq $t0}] [at] [expr {[bakbytes tb.sch] eq $b0}]] {1 1 1 {1 blk.sch} 1}
    xschem go_back
    check "Q2a and the way back up shows the bench with its edit and its mark" [list [at] [idx R1] [xschem get modified]] {{0 tb.sch} -1 1}
    down x1
    set nb [entry ok .menubar.file.recent tb.sch]
    check "Q3 OK opens the window all the same: the box came, there is one window more, and it shows the bench as saved" \
        [list $nb [expr {[nwin] == $n0 + 1}] [at] [expr {[idx R1] >= 0}]] {1 1 {0 tb.sch} 1}
    # from the second tab, which SHOWS the bench, while the first went down from it: the key Ctrl-Shift-O
    # finds the bench shown here and opens nothing; the Open recent entry asks about the tab that went down
    set nb [entry cancel .menubar.file.recent tb.sch]
    set w [words]
    check "Q4 asked from the second tab: the box says another one went down from the bench (the box; the words; no window more)" \
        [list $nb [string match {*in another tab or window, which went down from it*} $w] [string match {*blk.sch*} $w] [expr {[nwin] == $n0 + 1}]] {1 1 1 1}
    one_window ; open_top
}

# =============================================================================
# S -- THE SAME REQUESTS AS SCRIPT TEXT: not asked, the windows of before the issue
# =============================================================================
group S {
    if {!$GUI} { puts "skip: S1 to S5 script text on the roads (no display on this arm)" ; return }
    foreach {row fx} {S1 fx_same S2 fx_other} {
        set got {}
        foreach sc {
            {xschem load -gui $TOP}
            {xschem load_new_window $TOP}
            {xschem new_schematic create {} $TOP 0}
        } {
            $fx ; set n0 [nwin]
            set nb [text cancel $sc]
            lappend got [list $nb [expr {[nwin] - $n0}] [at]]
        }
        check "$row script text in this file ([expr {$fx eq {fx_same} ? {this tab went down from the bench} : {another tab went down from it}}]): `xschem load -gui`, `xschem load_new_window`, `xschem new_schematic create` are not asked and open their window, as before the issue (boxes; windows more; where)" \
            $got {{0 1 {0 tb.sch}} {0 1 {0 tb.sch}} {0 1 {0 tb.sch}}}
    }
    # an `after` body, a file read with `source`, a string evaluated at the top level
    fx_same ; set n0 [nwin]
    set ::BOXES {} ; set ::ANSWER cancel ; set ::s_done 0
    after 1 {catch {xschem load -gui $::TOP} ; set ::s_done 1} ; vwait ::s_done
    check "S3 the request in an `after` body: not asked, the window opens" [list [llength $::BOXES] [expr {[nwin] - $n0}] [at]] {0 1 {0 tb.sch}}
    fx_same ; set n0 [nwin]
    set sf [file join $scratch s_file.tcl]
    wfile $sf "xschem load_new_window \$::TOP"
    set nb [text cancel {source $sf}]
    check "S4 the request in a file read with `source`: not asked, the window opens" [list $nb [expr {[nwin] - $n0}] [at]] {0 1 {0 tb.sch}}
    fx_same ; set n0 [nwin]
    set nb [text cancel {uplevel #0 {xschem load -gui $::TOP}}]
    check "S5 the request as a string evaluated at the top level: not asked, the window opens" [list $nb [expr {[nwin] - $n0}] [at]] {0 1 {0 tb.sch}}
    # THE PIPE'S OWN READER (stdin_repl_read), fed a line from a channel as --pipe feeds it: a line
    # that carries a reopen flag, and a line that feeds a key through `xschem callback`, are script
    # text all the same; before the issue each gave a second tab unasked
    recent_is $TOP
    foreach {row what line} {
        S6 {a reopen flag (`xschem load -gui -lastopened`)}        {xschem load -gui -lastopened}
        S7 {a reopen flag of `xschem load_new_window`}             {xschem load_new_window -lastopened}
        S8 {a key fed through `xschem callback` (Ctrl-Shift-O)}    {xschem callback [xschem get current_win_path] 2 0 0 79 0 0 5}
    } {
        fx_same ; set n0 [nwin]
        set nb [pipe_line cancel $line]
        check "$row a line on the pipe with $what: not asked, the window opens as before the issue (boxes; windows more; where; the reader's count back at 0)" \
            [list $nb [expr {[nwin] - $n0}] [at] [expr {[info exists ::script_text_depth] ? $::script_text_depth : 0}]] {0 1 {0 tb.sch} 0}
    }
    fx_same ; set n0 [nwin]
    pipe_line cancel {error boom}
    set nb [key cancel 79 5]
    check "S9 after a line on the pipe that raised an error, the key itself in the window is asked again (the box; no window more)" [list $nb [expr {[nwin] - $n0}]] {1 0}
    one_window ; open_top
}

# =============================================================================
# C -- the cure the box names: the sheet edited in one of the two views only
# =============================================================================
group C {
    if {!$GUI} { puts "skip: C1 to C4 the cure the box names (no display on this arm)" ; return }
    # the second view through File > Open in new window: it opens editable (the recent list opens read-only)
    dialog_stub 1
    fx_same
    set b0 [bakbytes tb.sch]
    set w1 [cur]
    set cb [entry ok .menubar.file {Open in new window}]
    dialog_stub 0
    set w2 [cur]
    # the second view only looks: down into the block and back up, no edit
    down x1
    xschem go_back
    set second [list [at] [expr {[idx R1] >= 0}] [xschem get modified]]
    # what someone who only looks does next: a Save (there is nothing to save), then the close
    set f0 [rbin $TOP]
    set src [catch {xschem save} sr]
    set c3 [list $src [expr {[rbin $TOP] eq $f0}] [expr {[bakbytes tb.sch] eq $b0}]]
    catch {xschem exit closewindow}
    set c4 [list [nwin] [expr {[bakbytes tb.sch] eq $b0}]]
    catch {xschem new_schematic switch $w1 {} 0}
    xschem go_back
    check "C1 the first view edits, the second only looks (down and up): the second shows the bench as saved, the first comes back up with its own edit and its mark" \
        [list [expr {$w2 ne $w1}] $second [at] [idx R1] [xschem get modified]] {1 {{0 tb.sch} 1 0} {0 tb.sch} -1 1}
    puts "note: C the second view was opened through File > Open in new window; boxes on the way: $cb"
    check "C2 and the autosave file on the disk is byte for byte the first view's" [expr {[bakbytes tb.sch] eq $b0}] 1
    check "C3 a Save pressed in the view that only looks writes nothing (it raised; the cell's file as before; the autosave file as before)" $c3 {0 1 1}
    check "C4 that view closed: one window is left and the autosave file is still the first view's" $c4 {1 1}
    one_window ; open_top
}

# =============================================================================
# B -- the real box
# =============================================================================
rename ::tk_messageBox {}
if {[llength [info commands ::ao_real_box]]} { rename ::ao_real_box ::tk_messageBox }
group B {
    if {!$GUI} { puts "skip: B1 the real box (no display on this arm)" ; return }
    recent_is $TOP
    fx_same
    set n0 [nwin]
    set ::ao_box {}
    proc ao_read {} {
        foreach t [winfo children .] {
            if {[winfo class $t] ne {Dialog} && ![string match .__tk__messagebox* $t]} continue
            if {![winfo ismapped $t]} continue
            set msg {} ; catch { set msg [$t.msg cget -text] }
            set in 1
            foreach b [list $t.ok $t.cancel] {
                if {![winfo exists $b]} { set in 0 ; continue }
                set x [winfo rootx $b] ; set y [winfo rooty $b]
                if {$x < 0 || $y < 0 || $x + [winfo width $b] > [winfo screenwidth .] || $y + [winfo height $b] > [winfo screenheight .]} { set in 0 }
            }
            set wrap 0 ; catch { set wrap [expr {[winfo reqwidth $t.msg] <= [winfo width $t] && [winfo width $t] <= [winfo screenwidth .]}] }
            set ::ao_box [list [string map [list \n { }] $msg] $in $wrap [wm title $t]]
            catch { $t.cancel invoke }
            return
        }
        # polled for as long as the open has not returned: a box that comes late on a busy
        # machine is still read and answered; the suite's watchdog is the bound
        if {!$::ao_done} { set ::ao_timer [after 50 ao_read] }
    }
    set ::ao_done 0
    set ::ao_timer [after 50 ao_read]
    set m .menubar.file.recent
    set rc [catch {$m invoke 0} r]
    set ::ao_done 1
    catch {after cancel $::ao_timer}
    lassign $::ao_box msg in wrap title
    check "B1 the real box in the user's steps (the Open recent entry): it came, titled `Already open`, its words are the ones above, both buttons are on the screen, the text wraps inside the box; Cancel opened nothing" \
        [list $rc $title [string match {*tb.sch is already open in this tab or window, which went down from it*unsaved edits*in one of them only*} $msg] $in $wrap [expr {[nwin] == $n0}] [at]] {0 {Already open} 1 1 1 1 {1 blk.sch}}
    puts "note: B1 the box said: $msg"
    one_window
    open_top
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
