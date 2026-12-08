# test_file_doors_ask_1959.tcl -- issue 1959: two questions at the file doors
# (doc/claude/issues/1959-*.md).
#
#   C*  THE CLOSE FROM INSIDE A BLOCK WITH THE AUTOSAVE OFF. The user's steps: delete a
#       source on the bench, go down into a block, `set autosave_backup 0`, the window's
#       close button. It closed with no question. It now asks the question the same close
#       asks with the autosave on, and Cancel leaves everything as it was.
#   O*  A NEWER AUTOSAVE FILE OF AN EARLIER SESSION IS OFFERED. Beside the bench stands
#       `<cell>~.sch`, newer than the bench's file and not written by a window of this
#       session. It was offered only by an open into the window in front. It is now
#       offered by an open that makes a tab or window (File > Open in the user's form),
#       by the doors a hand uses that go through `xschem load_new_window`, and for the
#       sheet of the start line. Yes gives the sheet with those edits and its `*`; No
#       opens it as saved and removes the file; Cancel opens it as saved and leaves the
#       file. A script is never asked, and nothing asks without a display.
#
#   H*  (second pass) THE DOORS OF FILE > OPEN: the menu's entry and Ctrl-o, with the real
#       dialog `Load file` filled and pressed, with `open_in_new_window` off (the default:
#       the sheet comes into the window in front) and on; then Delete, and the autosave
#       file read from disk. And the road Delete, Ctrl-x, Alt-2: the bench is in no window
#       any more, its edit only in the file: offered at the next open, although a window
#       of this session wrote the file. A file whose sheet a window still holds (on
#       screen with its edits, or on its way up) is never offered.
#   M*  (second and third pass) THE START LINE'S OFFER IS FOR A HAND: declined with no
#       display, --pipe, -q, --command and a Tcl file in place of the sheet; made with a
#       --script file and with --nolog; at the timer only a window that still shows the
#       start line's sheet, unedited; an answer after the sheet or the file changed loads
#       nothing and says so, so a script on the start line loses nothing.
#   T*  (after the landing) THE TIP OF THE DAY WAITS FOR THE BOX. The start opens both by
#       a timer; the tip gave up waiting for the box's grab after five seconds and came up
#       over it, and neither could be reached. With the tip switched on: while the box
#       waits the tip is not on screen and the box is whole on screen and on top; after
#       each answer the tip comes; with no autosave file the tip comes as before.
#
# Rows read what a user has after the answer: the sheet (is the device on it), the
# modified mark, and the FILES beside the cell from disk.
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R7-F-fix.md.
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
set scratch [test_scratch file_doors_1959]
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
wfile [file join $scratch blk.sch] "$head
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}"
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
# what an earlier session left unsaved: the bench without V1
regsub {\nC \{devices/vsource\}[^\n]*} $TBTEXT {} EARLIER

set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $scratch"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir
set ::descend_readonly 1   ;# browse mode, as src/cadence_style_rc sets it
set TB    [file join $scratch tb.sch]
set TBB   [file join $scratch tb~.sch]
set OTHER [file join $scratch other.sch]
set ::FILE0 [rbin $TB]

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
proc bakhas {nm} { if {![file exists $::TBB]} { return nofile } ; return [regexp "name=$nm\\M" [rbin $::TBB]] }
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
    xschem set_modify 0
    xschem clear force
    foreach f [glob -nocomplain -directory $::scratch *~*] { file delete -force $f }
    wbin $::TB $::FILE0
    # the bench's file is older than anything this run writes beside it, as a saved cell is
    file mtime $::TB [expr {[clock seconds] - 100}]
    set ::autosave_backup 1
    set ::descend_readonly 1
    if {$sheet eq {}} { set sheet $::TB }
    xschem load $sheet
    xschem unselect_all
    return [at]
}
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc down {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem descend ; xschem unselect_all ; return [at] }
# an autosave file as an earlier session left it: $age seconds NEWER than the bench's file
proc earlier {{age 50}} {
    wbin $::TBB $::EARLIER
    set now [clock seconds]
    file mtime $::TB  [expr {$now - 100}]
    file mtime $::TBB [expr {$now - 100 + $age}]
}

# the recorder that stands in for the boxes: the question of a close, the offer
set ::BOXES {} ; set ::ANSWER cancel
if {[llength [info commands ::tk_messageBox]]} { rename ::tk_messageBox ::fd_real_box }
proc tk_messageBox {args} {
    # the box's two parts, the question and the rest, as one text
    set m {} ; catch { set m [dict get $args -message] }
    catch { append m "\n" [dict get $args -detail] }
    lappend ::BOXES $m
    return $::ANSWER
}
proc asked {answer script} {
    set ::BOXES {} ; set ::ANSWER $answer
    if {[catch {uplevel 1 $script} r]} { return "ERR:$r" }
    return [llength $::BOXES]
}
proc words {{i 0}} { return [string trim [string map [list \n { }] [lindex $::BOXES $i]]] }
proc offered {} { return [expr {[llength $::BOXES] == 1 && [string match {*autosave file*} [words]]}] }
# the close button is pressed with the editor's end stood in for: a close that asks nothing
# would END THE PROCESS (the defect itself), and the row must go red, not the suite dead
# Issue 1997: the close button of the last window takes Quit's road, so its question is the
# box `Ask Save` (Yes, Cancel, No), one for each sheet with unsaved edits. `answer` is the list
# of answers its questions get, in order; the words of each are recorded like a box's.
proc press_close {answer} {
    set ::EXITED 0
    rename ::exit ::fd_real_exit
    proc ::exit {args} { set ::EXITED 1 ; return }
    rename ::ask_save ::fd_real_ask_save
    proc ::ask_save {{ask {save file?}} {cancel 1}} {
        lappend ::BOXES $ask
        set a [lindex $::fd_answers 0] ; set ::fd_answers [lrange $::fd_answers 1 end]
        return [expr {$a eq {cancel} || $a eq {} ? {} : $a}]
    }
    set ::fd_answers $answer
    set n [asked [lindex $answer 0] {main_window_close}]
    rename ::ask_save {}
    rename ::fd_real_ask_save ::ask_save
    rename ::exit {}
    rename ::fd_real_exit ::exit
    return $n
}
# the dialog `Load file`, filled as a hand does: the name typed in its entry, OK pressed
proc fill_dialog {file n} {
    if {[winfo exists .load.buttons_bot.entry] && [winfo viewable .load]} {
        .load.buttons_bot.entry delete 0 end
        .load.buttons_bot.entry insert 0 $file
        after 200 {catch {.load.buttons_bot.ok invoke}}
        return
    }
    if {$n < 150} { after 100 [list fill_dialog $file [expr {$n + 1}]] } else { catch {destroy .load} }
}
# File > Open by a door of the window: menu (the File menu's entry), key (Ctrl-o), toolbar
proc door_open {how answer} {
    set ::BOXES {} ; set ::ANSWER $answer
    after 100 [list fill_dialog $::TB 0]
    switch -- $how {
        menu    { set m [xschem get top_path].menubar.file ; $m invoke [$m index Open] }
        key     { xschem callback .drw 2 400 300 111 0 0 4 }
        toolbar { [xschem get top_path].toolbar.bFileOpen invoke }
    }
    update
    return [llength $::BOXES]
}
# the start line as a hand's, for the length of one row
proc as_hand_launch {script} {
    foreach v {cli_opt_pipe cli_opt_nolog cli_opt_script cli_opt_filename} {
        set had($v) [info exists ::$v]
        if {$had($v)} { set was($v) [set ::$v] }
    }
    set ::cli_opt_pipe 0 ; set ::cli_opt_nolog 0 ; set ::cli_opt_script {} ; set ::cli_opt_filename {}
    set rc [catch {uplevel 1 $script} r]
    foreach v {cli_opt_pipe cli_opt_nolog cli_opt_script cli_opt_filename} {
        if {$had($v)} { set ::$v $was($v) } else { unset -nocomplain ::$v }
    }
    if {$rc} { return "ERR:$r" }
    return $r
}
# the start line's timer, waited for with a bound
proc launch_wait {} {
    if {[info exists ::backup_offer_launch_done]} return
    set t [after 12000 {set ::backup_offer_launch_done timeout}]
    vwait ::backup_offer_launch_done
    after cancel $t
}

# =====================================================================================
# C -- the close from inside a block
# =====================================================================================
group C {
    # what the levels above hold, whatever the setting says: both arms
    fresh ; del V1
    set d [down x1]
    check "C1.f the fixture: the bench edited (its autosave file written), one level down in a clean block" \
        [list $d [xschem get modified] [baks] [bakhas V1]] [list {1 blk.sch} 0 tb~.sch 0]
    check "C1 autosave on: the window holds unsaved edits (xschem get hierarchy_modified)" \
        [xschem get hierarchy_modified] 1
    set ::autosave_backup 0
    check "C2 autosave switched off inside the block: the window still holds unsaved edits" \
        [xschem get hierarchy_modified] 1
    if {$GUI} {
        set ::autosave_backup 1
        set n [press_close cancel]
        set on [words]
        check "C3 autosave on, the window's close button, Cancel: asked once, about the bench, with `Ask Save` as Quit asks (issue 1997), the editor not ended" \
            [list $n $on $::EXITED] [list 1 {Schematic "tb.sch" has unsaved changes.  Save changes before quitting?} 0]
        set ::autosave_backup 0
        set n [press_close cancel]
        check "C4 autosave off, the window's close button, Cancel: the same question, word for word, the editor not ended" \
            [list $n [words] $::EXITED] [list 1 $on 0]
        check "C5 after Cancel everything is as it was: the level, the block clean, the file with the edit" \
            [list [at] [xschem get modified] [baks] [bakhas V1] [winfo exists .drw]] \
            [list {1 blk.sch} 0 tb~.sch 0 1]
        xschem go_back 1
        check "C6 and the way up gives the bench with its edit and its mark" \
            [list [at] [has V1] [xschem get modified]] [list {0 tb.sch} 0 1]
        # OK drops what the question named, as it does with the autosave on
        fresh ; del V1 ; down x1
        set ::autosave_backup 0
        set n [asked ok {set ::r [xschem ask_unsaved]}]
        check "C7 autosave off, the question answered OK (`xschem ask_unsaved`): asked once, the answer 1, and the\
               autosave file of the bench it named is removed, as with the autosave on" \
            [list $n [words] $::r [baks]] [list 1 {tb.sch: UNSAVED data: want to exit?} 1 {}]
        # the neighbour: both levels edited
        fresh ; del V1 ; down x1
        xschem set readonly 0 ; del R1
        set ::autosave_backup 0
        set n [press_close {no cancel}]
        check "C8 autosave off, the bench and the block both edited: one question for each, the one on screen first; Cancel at the second, the editor not ended" \
            [list $n [words 0] [words 1] $::EXITED] \
            [list 2 {Schematic "blk.sch" has unsaved changes.  Save changes before quitting?} {Schematic "tb.sch" has unsaved changes.  Save changes before quitting?} 0]
        # a door that stays as it was asks with the engine's ONE question, which names both
        set n [asked cancel {xschem exit}]
        check "C8b the same state at File > `Close schematic`, a door that stays as it was (issue 1997): one question that names both sheets, the one on screen first; Cancel keeps the window in the block with its edit" \
            [list $n [words] [at] [xschem get modified]] [list 1 {blk.sch, tb.sch: UNSAVED data: want to exit?} {1 blk.sch} 1]
        # the neighbour: nothing edited, nothing asked
        fresh ; down x1
        set ::autosave_backup 0
        check "C9 autosave off, nothing edited: `xschem ask_unsaved` asks nothing" \
            [list [asked cancel {set ::r [xschem ask_unsaved]}] $::r] [list 0 1]
    } else {
        check "C4n no display: `xschem ask_unsaved` asks nothing and answers 1" \
            [list [asked cancel {set ::r [xschem ask_unsaved]}] $::r] [list 0 1]
        check "C5n and the autosave file of the bench stays" [list [baks] [bakhas V1]] [list tb~.sch 0]
    }
    set ::autosave_backup 1
}

# =====================================================================================
# O -- the offer of a newer autosave file
# =====================================================================================
group O {
    # which file counts
    fresh ; earlier
    check "O1 a file newer than the bench's, not written here: no window holds its edits (`xschem backup mine`)" \
        [list [catch {xschem backup mine} r] $r] [list 0 0]
    fresh ; del V1
    check "O2 the file this window wrote for the edit it shows: a window holds its edits" \
        [list [catch {xschem backup mine} r] $r] [list 0 1]

    # a script is never asked, with or without a display
    fresh $OTHER ; earlier
    set n [asked yes {xschem load $TB}]
    check "O3 `xschem load` as script text: nothing asked, the bench as saved, the file kept" \
        [list $n [at] [has V1] [xschem get modified] [baks]] [list 0 {0 tb.sch} 1 0 tb~.sch]
    fresh $OTHER ; earlier
    set n [asked yes {xschem load_new_window $TB}]
    check "O4 `xschem load_new_window` as script text: nothing asked, the file kept" \
        [list $n [baks]] [list 0 tb~.sch]
    fresh ; earlier
    set n [asked yes {set ::r [catch {backup_offer_at_launch} e]}]
    check "O5 the start line of a session a script drives (--pipe): nothing asked, the file kept" \
        [list $n $::r [baks]] [list 0 0 tb~.sch]

    if {$GUI} {
        # File > Open in the user's form: the open makes a tab or window
        fresh $OTHER ; earlier
        set n [asked yes {by_hand {xschem load -gui $TB}}]
        check "O6 File > Open (`by_hand {xschem load -gui}`, as the file chooser asks; another sheet in front): the offer is made, once" \
            [list $n [offered]] [list 1 1]
        check "O7 its words name the file, say it is newer, name the other session, and what each answer does" \
            [list [string match "*$TBB*" [words]] [string match {*newer*} [words]] \
                  [string match {*another session*} [words]] [string match {*Yes:*No:*Cancel:*} [words]]] \
            [list 1 1 1 1]
        check "O8 Yes: the bench with the edits of the earlier session, marked unsaved, under its own name" \
            [list [at] [has V1] [has R1] [xschem get modified]] [list {0 tb.sch} 0 1 1]
        check "O9 and the bench's file on the disk is as it was" [expr {[rbin $TB] eq $::FILE0}] 1
        # the cure the box names, followed: File > Save keeps them
        set rc [catch {xschem save} r]
        check "O9b File > Save after Yes: saved; the bench's file holds the edits of the earlier session (no V1),\
               the mark is gone and so is the autosave file" \
            [list $rc [regexp {name=V1\M} [rbin $TB]] [regexp {name=R1\M} [rbin $TB]] [xschem get modified] [baks]] \
            [list 0 0 1 0 {}]
        fresh $OTHER ; earlier
        set n [asked no {by_hand {xschem load -gui $TB}}]
        check "O10 No: asked once, the bench as saved, unmarked, and the file removed" \
            [list $n [at] [has V1] [xschem get modified] [baks]] [list 1 {0 tb.sch} 1 0 {}]
        fresh $OTHER ; earlier
        set n [asked cancel {by_hand {xschem load -gui $TB}}]
        check "O11 Cancel: asked once, the bench as saved, unmarked, and the file left as it was" \
            [list $n [at] [has V1] [xschem get modified] [baks] [expr {[rbin $TBB] eq $::EARLIER}]] \
            [list 1 {0 tb.sch} 1 0 tb~.sch 1]
        # the same open as script text (ASE-L's own open of the design window comes this way)
        fresh $OTHER ; earlier
        set n [asked yes {xschem load -gui $TB}]
        check "O11b `xschem load -gui` as script text, another sheet in front (the open makes a tab): nothing asked,\
               the bench as saved, the file kept" \
            [list $n [at] [has V1] [xschem get modified] [baks]] [list 0 {0 tb.sch} 1 0 tb~.sch]
        # a door a hand uses that goes through `xschem load_new_window`
        fresh $OTHER ; earlier
        set n [asked yes {hand_mark_push ; catch {xschem load_new_window $TB} ; hand_mark_pop}]
        check "O12 a door a hand uses through `xschem load_new_window`: the offer is made; Yes gives the edits" \
            [list $n [offered] [at] [has V1] [xschem get modified]] [list 1 1 {0 tb.sch} 0 1]
        # the start line
        fresh ; earlier
        set n [asked yes {backup_offer_launch_note ; backup_offer_launch_now}]
        check "O13 the sheet of the start line: the offer is made; Yes gives the edits and the mark" \
            [list $n [offered] [at] [has V1] [xschem get modified]] [list 1 1 {0 tb.sch} 0 1]
        # two sheets on the start line: the one that is not in front
        fresh $OTHER ; earlier
        xschem load_new_window $TB
        catch {xschem new_schematic switch .drw {} 0}
        set pre [list [xschem get current_win_path] [file tail [xschem get schname]]]
        set n [asked cancel {backup_offer_launch_note ; backup_offer_launch_now}]
        check "O13b two sheets opened by the start line, the file beside the one NOT in front: the offer is made once,\
               about that sheet; afterwards the window that was in front is in front again; Cancel left the file\
               (fixture, the window in front: $pre)" \
            [list $n [offered] [string match "*$TBB*" [words]] [xschem get current_win_path] \
                  [file tail [xschem get schname]] [baks]] [list 1 1 1 .drw other.sch tb~.sch]
        # what does not count
        fresh $OTHER ; earlier -50
        set n [asked yes {by_hand {xschem load -gui $TB}}]
        check "O14 a file OLDER than the bench's: nothing asked, the bench as saved, the file not removed" \
            [list $n [has V1] [xschem get modified] [baks]] [list 0 1 0 tb~.sch]
        fresh ; del R1
        set n [asked yes {backup_offer_launch_note ; backup_offer_launch_now}]
        check "O15 the file this window wrote for its own edit: nothing asked, the edit and the file kept" \
            [list $n [has R1] [has V1] [xschem get modified] [baks]] [list 0 0 1 1 tb~.sch]
        # the autosave off: `off` reads no file nobody vouches for
        fresh $OTHER ; earlier
        set ::autosave_backup 0
        set n [asked yes {by_hand {xschem load -gui $TB}}]
        set ::autosave_backup 1
        check "O16 the autosave off: nothing asked, the bench as saved, the file kept" \
            [list $n [has V1] [xschem get modified] [baks]] [list 0 1 0 tb~.sch]
    } else {
        fresh $OTHER ; earlier
        set n [asked yes {catch {by_hand {xschem load -gui $TB}}}]
        check "O6n no display: `xschem load -gui` asks nothing, the bench as saved, the file kept" \
            [list $n [has V1] [xschem get modified] [baks]] [list 0 1 0 tb~.sch]
        fresh ; earlier
        set n [asked yes {set ::r [catch {backup_offer_launch_note ; backup_offer_launch_now} e]}]
        check "O13n no display: the start line's offer asks nothing and does not raise, the file kept" \
            [list $n $::r [baks]] [list 0 0 tb~.sch]
    }
}

# =====================================================================================
# H -- the doors of File > Open, and the road by Alt-2 (second pass)
# =====================================================================================
group H {
    # what a window holds, both arms
    fresh ; del V1 ; down x1
    check "H1 the bench edited and left by the way down: a window holds it, on its way up" \
        [list [catch {xschem new_schematic switch .drw {} 0}] [expr {[xschem get currsch] == 1}]] {0 1}
    # what Alt-2 sends from inside the block: the block's symbol into this window, at the top
    catch {xschem load -gui -inplace -readonly [file join $scratch blk.sym]}
    check "H2.f the road Delete, Ctrl-x, Alt-2: the window shows the block's symbol at the top level, the bench is\
           in no window, its edit only in the file" [list [at] [baks] [bakhas V1]] [list {0 blk.sym} tb~.sch 0]
    if {$GUI} {
        # File > Open recent > the bench: the entry's own command
        set n [asked yes {by_hand {xschem load -gui -readonly $TB}}]
        check "H2 then File > Open recent > the bench: the offer is made although a window of this session wrote\
               the file; Yes gives the bench without V1, marked" \
            [list $n [offered] [at] [has V1] [xschem get modified]] [list 1 1 {0 tb.sch} 0 1]
        # the window that wrote the file once is cleared: the file the new tab took stays
        set cur [xschem get current_win_path]
        catch {xschem new_schematic switch .drw {} 0}
        xschem clear force
        catch {xschem new_schematic switch $cur {} 0}
        check "H3 the first window, which wrote that file once, is cleared: the file the new tab took is still\
               there with the edit, and the tab keeps its sheet and its mark" \
            [list [baks] [bakhas V1] [at] [has V1] [xschem get modified]] [list tb~.sch 0 {0 tb.sch} 0 1]
        # a file whose sheet a window holds is never offered
        fresh ; del V1
        set n [asked ok {hand_mark_push ; catch {xschem load_new_window $TB} ; hand_mark_pop}]
        check "H4 the bench on screen with its edit in one tab, opened by hand in a second: the `Already open`\
               question only, no offer; the file with the edit is as it was" \
            [list $n [string match {*already open*} [words 0]] [baks] [bakhas V1]] [list 1 1 tb~.sch 0]
        fresh ; del V1 ; down x1
        set n [asked ok {hand_mark_push ; catch {xschem load_new_window $TB} ; hand_mark_pop}]
        check "H5 the bench on a window's way up with its edit, opened by hand in a second tab: the `Already open`\
               question only, no offer; the file with the edit is as it was" \
            [list $n [string match {*already open*} [words 0]] [baks] [bakhas V1]] [list 1 1 tb~.sch 0]

        # THE MENU'S OPEN, the dialog filled: open_in_new_window off (the default, the user's)
        set ::open_in_new_window 0
        fresh $OTHER ; earlier
        set n [door_open menu yes]
        check "H6 FILE > OPEN (the menu's entry, the dialog filled), another sheet in front, open_in_new_window off:\
               the offer is made once; Yes gives the bench without V1, marked, in the window in front" \
            [list $n [offered] [at] [has V1] [has R1] [xschem get modified] [llength [xschem windows]]] \
            [list 1 1 {0 tb.sch} 0 1 1 1]
        del R1
        check "H7 then Delete R1: the autosave file holds the earlier session's edit AND this one (no V1, no R1)" \
            [list [baks] [bakhas V1] [bakhas R1]] [list tb~.sch 0 0]
        fresh $OTHER ; earlier
        set n [door_open key cancel]
        check "H8 CTRL-O (the dialog filled), Cancel at the offer: asked once, the bench as saved, the file left as\
               it was" [list $n [offered] [at] [has V1] [xschem get modified] [expr {[rbin $TBB] eq $::EARLIER}]] \
            [list 1 1 {0 tb.sch} 1 0 1]
        del R1
        check "H9 then Delete R1: the first edit replaces the file, as the box says (V1 in it, R1 not)" \
            [list [bakhas V1] [bakhas R1]] [list 1 0]
        fresh $OTHER ; earlier
        set n [door_open menu no]
        check "H10 FILE > OPEN, No: asked once, the bench as saved, the file removed" \
            [list $n [at] [has V1] [xschem get modified] [baks]] [list 1 {0 tb.sch} 1 0 {}]
        set tbo [xschem get top_path].toolbar.bFileOpen
        if {[winfo exists $tbo]} {
            fresh $OTHER ; earlier
            set n [door_open toolbar yes]
            check "H11 THE TOOLBAR'S OPEN: the offer; Yes gives the edits" \
                [list $n [offered] [at] [has V1] [xschem get modified]] [list 1 1 {0 tb.sch} 0 1]
        } else {
            puts "skip: H11 the toolbar's Open button (no toolbar in this window)"
        }
        # a tab made with `+`, File > Open there
        fresh $OTHER ; earlier
        catch {.tabs.add invoke}
        update
        set tabs [llength [xschem windows]]
        set n [door_open menu yes]
        check "H12 A TAB MADE WITH `+`, FILE > OPEN THERE: the offer; Yes gives the edits in that tab\
               (tabs before the open: $tabs)" \
            [list $n [offered] [at] [has V1] [xschem get modified]] [list 1 1 {0 tb.sch} 0 1]
        # open_in_new_window on: the menu's Open makes a tab
        set ::open_in_new_window 1
        fresh $OTHER ; earlier
        set n [door_open menu yes]
        check "H13 FILE > OPEN WITH open_in_new_window ON (the open makes a tab): the offer; Yes gives the edits" \
            [list $n [offered] [at] [has V1] [xschem get modified] [llength [xschem windows]]] \
            [list 1 1 {0 tb.sch} 0 1 2]
        del R1
        check "H14 then Delete R1: the autosave file holds both edits" [list [bakhas V1] [bakhas R1]] [list 0 0]
        set ::open_in_new_window 0
        # the neighbour: nothing beside the bench, nothing asked
        fresh $OTHER
        set n [door_open menu yes]
        check "H15 FILE > OPEN with no autosave file beside the bench: nothing asked, the bench as saved" \
            [list $n [at] [has V1] [xschem get modified]] [list 0 {0 tb.sch} 1 0]
        # THE PRODUCT'S OWN BOX, with the Library Manager standing over the window that asks
        fresh $OTHER ; earlier
        if {[llength [info commands ::fd_real_box]]} {
            rename ::tk_messageBox ::fd_standin_box ; rename ::fd_real_box ::tk_messageBox
            catch {xschem library_manager} ; update
            set lm [winfo exists .libmgr]
            if {$lm} { wm geometry .libmgr +[winfo rootx .]+[winfo rooty .] ; update ; raise .libmgr ; update }
            set ::SEEN {box-never-seen}
            proc see_box {n} {
                set w {}
                foreach c [winfo children .] { if {[string match *__tk__messagebox $c]} { set w $c } }
                if {$w ne {} && [winfo viewable $w]} {
                    # seen: the product brings it in view; read after that, then press Cancel
                    if {$n < 1000} { after 700 [list see_box 1000] ; return }
                    set order [wm stackorder .]
                    set in [expr {[winfo rootx $w] >= 0 && [winfo rooty $w] >= 0
                                  && [winfo rootx $w] + [winfo width $w] <= [winfo screenwidth .]
                                  && [winfo rooty $w] + [winfo height $w] <= [winfo screenheight .]}]
                    set ::SEEN [list [expr {[lindex $order end] eq $w}] \
                                     [expr {[lsearch -exact $order .libmgr] >= 0}] $in]
                    catch {$w.cancel invoke}
                    return
                }
                if {$n < 300} { after 50 [list see_box [expr {$n + 1}]] }
            }
            after 50 {see_box 0}
            catch {by_hand {xschem load -gui -inplace $TB}}
            rename ::tk_messageBox ::fd_real_box ; rename ::fd_standin_box ::tk_messageBox
            check "H16 THE BOX ITSELF, THE LIBRARY MANAGER STANDING OVER THE WINDOW THAT ASKS: the box is the topmost of\
                   our windows, the Library Manager among them, and inside the screen ({on top; the Library Manager\
                   up; inside}; the Library Manager came up: $lm)" $::SEEN {1 1 1}
            catch {destroy .libmgr}
            update
        } else {
            puts "skip: H16 the box itself above the Library Manager (no tk_messageBox to put back)"
        }
    } else {
        puts "skip: H2 to H16 the doors of the window (the File menu's Open, Ctrl-o, the toolbar, tabs: no display on this arm)"
    }
}

# =====================================================================================
# M -- the start line's offer is for a hand (second pass)
# =====================================================================================
group M {
    if {$GUI} {
        fresh ; earlier
        check "M1 a start line with --command: nothing is scheduled" \
            [as_hand_launch {backup_offer_at_launch 1}] 0
        check "M2 a start line with --pipe: nothing is scheduled" \
            [as_hand_launch {set ::cli_opt_pipe 1 ; backup_offer_at_launch 0}] 0
        check "M3 a start line that names a Tcl file in place of the sheet: nothing is scheduled" \
            [as_hand_launch {set ::cli_opt_filename [file join $::scratch x.tcl] ; backup_offer_at_launch 0}] 0
        # -q: the session ends in Tcl_AppInit before the offer's call (read from the source)
        set fd [open [file join $repo src xinit.c]] ; set xi [read $fd] ; close $fd
        set q [string last {if(cli_opt_quit)} $xi]
        check "M3b a start line with -q: the session is ended before the offer is called (the order in Tcl_AppInit)" \
            [expr {$q >= 0 && [string first {backup_offer_at_launch $backup_offer_launch_command} $xi] > $q}] 1
        # --script <a two-line Tcl file> <sheet>: offered, at the timer
        wfile [file join $scratch two.tcl] "set ::two_lines 1\nset ::two_lines 2"
        set ::BOXES {} ; set ::ANSWER cancel
        unset -nocomplain ::backup_offer_launch_done
        set r [as_hand_launch {set ::cli_opt_script [file join $::scratch two.tcl] ; backup_offer_at_launch 0}]
        launch_wait
        check "M4 a start line with --script <a two-line Tcl file> <sheet>: the question comes at the timer, once;\
               Cancel leaves the file" \
            [list $r $::backup_offer_launch_done [llength $::BOXES] [offered] [baks]] [list 1 1 1 1 tb~.sch]
        # --nolog <sheet>: offered
        fresh ; earlier
        set ::BOXES {} ; set ::ANSWER yes
        unset -nocomplain ::backup_offer_launch_done
        set r [as_hand_launch {set ::cli_opt_nolog 1 ; backup_offer_at_launch 0}]
        launch_wait
        check "M4b a start line with --nolog <sheet>: the question comes; Yes gives the edits and the mark" \
            [list $r [llength $::BOXES] [offered] [has V1] [xschem get modified]] [list 1 1 1 0 1]
        # the script of the start line (--script) edits at 100 ms, before the question
        fresh ; earlier
        set ::BOXES {} ; set ::ANSWER yes
        unset -nocomplain ::backup_offer_launch_done
        set r [as_hand_launch {set ::cli_opt_script [file join $::scratch two.tcl] ; backup_offer_at_launch 0}]
        after 100 {catch {del R1}}
        launch_wait
        check "M5 a --script that edits the sheet at 100 ms, before the timer: nothing is asked, the sheet has that\
               edit only" \
            [list $r [llength $::BOXES] [has V1] [has R1] [xschem get modified]] [list 1 0 1 0 1]
        # a script that loads another sheet at 100 ms
        fresh ; earlier
        set ::BOXES {} ; set ::ANSWER yes
        unset -nocomplain ::backup_offer_launch_done
        set r [as_hand_launch {backup_offer_at_launch 0}]
        after 100 {catch {xschem load $::OTHER ; xschem load $::TB}}
        launch_wait
        set first [list $r [llength $::BOXES]]
        fresh ; earlier
        set ::BOXES {} ; set ::ANSWER yes
        unset -nocomplain ::backup_offer_launch_done
        set r [as_hand_launch {set ::cli_opt_script [file join $::scratch two.tcl] ; backup_offer_at_launch 0}]
        after 100 {catch {xschem load $::OTHER}}
        launch_wait
        check "M6 another sheet loaded into the window at 100 ms: nothing is asked about a sheet the start line did\
               not put there, the file kept (the bench loaded again by the script is asked about: $first)" \
            [list $r [llength $::BOXES] [file tail [xschem get schname]] [baks]] [list 1 0 other.sch tb~.sch]
        # an edit under the box: the file no longer holds what was offered
        fresh $OTHER ; earlier
        rename ::tk_messageBox ::fd_plain_box
        proc ::tk_messageBox {args} { lappend ::BOXES under ; catch {del R1} ; return yes }
        set ::BOXES {} ; set ::backup_offer_changed_said {}
        set r [catch {by_hand {xschem load -gui -inplace $TB}} e]
        rename ::tk_messageBox {} ; rename ::fd_plain_box ::tk_messageBox
        check "M7 the sheet edited while the box stood, then Yes: nothing is loaded (V1 still on the sheet, the edit\
               made under the box kept), and it is said" \
            [list $r [llength $::BOXES] [has V1] [has R1] [xschem get modified] \
                  [string match {'tb.sch' was edited while the question*Nothing was loaded*} $::backup_offer_changed_said]] \
            [list 0 1 1 0 1 1]
        puts "note: the sentence as the product says it: $::backup_offer_changed_said"
        # another session writes the file while the box stands (the sheet here not edited)
        fresh $OTHER ; earlier
        regsub {\nC \{devices/res\}[^\n]*} $::EARLIER {} ::LATER
        rename ::tk_messageBox ::fd_plain_box
        proc ::tk_messageBox {args} { lappend ::BOXES under ; wbin $::TBB $::LATER ; return yes }
        set ::BOXES {} ; set ::backup_offer_changed_said {}
        set r [catch {by_hand {xschem load -gui -inplace $TB}} e]
        rename ::tk_messageBox {} ; rename ::fd_plain_box ::tk_messageBox
        check "M8 the file written by another session while the box stood, then Yes: nothing is loaded, the file is\
               left as that session wrote it, and it is said with the way to be asked again" \
            [list $r [llength $::BOXES] [has V1] [has R1] [xschem get modified] [expr {[rbin $TBB] eq $::LATER}] \
                  [string match {*Nothing was loaded and nothing was removed*File > Open*} $::backup_offer_changed_said]] \
            [list 0 1 1 1 0 1 1]
        puts "note: the sentence as the product says it: $::backup_offer_changed_said"
        # the way out it names, followed: File > Open again
        set n [door_open menu yes]
        check "M9 that way followed (File > Open again): asked again; Yes gives the file as it is now (no V1, no R1)" \
            [list $n [offered] [at] [has V1] [has R1] [xschem get modified]] [list 1 1 {0 tb.sch} 0 0 1]
    } else {
        fresh ; earlier
        check "M1n no display: the start line's offer schedules nothing" \
            [as_hand_launch {backup_offer_at_launch 0}] 0
    }
}

# =====================================================================================
# T -- the tip of the day waits for the box (after the landing)
# =====================================================================================
group T {
    if {$GUI && [llength [info commands ::startup_quiz::at_launch]] && [llength [info commands ::fd_real_box]]} {
        set had_quiz [info exists ::startup_quiz]
        if {$had_quiz} { set was_quiz $::startup_quiz }
        set was_tries $::startup_quiz::launch_tries
        # the start as Tcl_AppInit makes it: the tip's call, then the offer's, the tip switched ON
        # (the suites run as --pipe sessions, in which the tip declines: a hand's start here)
        proc start_both {} {
            set ::startup_quiz 1
            catch {destroy .startup_quiz}
            unset -nocomplain ::backup_offer_launch_done
            set ::WAITED {box-never-seen}
            set ::T0 [clock milliseconds]
            return [as_hand_launch {list [lindex [startup_quiz::at_launch] 0] [backup_offer_at_launch 0]}]
        }
        # the product's own box, read after it has waited $hold ms, then answered:
        # {the tip is on screen; the box is the topmost of our windows; the box, its question,
        # its text and its three buttons are whole on the screen}
        proc box_then {answer hold n} {
            set w {}
            foreach c [winfo children .] { if {[string match *__tk__messagebox $c]} { set w $c } }
            if {$w ne {} && [winfo viewable $w]} {
                if {$n < 100000} { after $hold [list box_then $answer $hold 100000] ; return }
                update idletasks
                set sw [winfo screenwidth .] ; set sh [winfo screenheight .]
                set in 1
                foreach x [list $w $w.msg $w.dtl $w.yes $w.no $w.cancel] {
                    if {![winfo exists $x] || [winfo rootx $x] < 0 || [winfo rooty $x] < 0
                        || [winfo rootx $x] + [winfo width $x] > $sw
                        || [winfo rooty $x] + [winfo height $x] > $sh} { set in 0 }
                }
                set tip [expr {[winfo exists .startup_quiz] && [winfo viewable .startup_quiz]}]
                set ::WAITED [list $tip [expr {[lindex [wm stackorder .] end] eq $w}] $in]
                catch {$w.$answer invoke}
                return
            }
            if {$n < 400} { after 50 [list box_then $answer $hold [expr {$n + 1}]] }
        }
        # the tip on screen, waited for with a bound: the ms since the start, or -1
        proc tip_wait {ms} {
            set t0 [clock milliseconds]
            while {[clock milliseconds] - $t0 < $ms} {
                if {[winfo exists .startup_quiz] && [winfo viewable .startup_quiz]} {
                    return [expr {[clock milliseconds] - $::T0}]
                }
                after 50 ; update
            }
            return -1
        }
        rename ::tk_messageBox ::fd_standin_box ; rename ::fd_real_box ::tk_messageBox

        # no autosave file: the tip comes as before
        fresh
        set r [start_both]
        set due [expr {[llength [info commands backup_offer_launch_pending]] && [backup_offer_launch_pending]}]
        set t [tip_wait 8000]
        puts "note: T1 no autosave file: the tip was on screen $t ms after the start"
        check "T1 A START WITH NO AUTOSAVE FILE, THE TIP SWITCHED ON: nothing holds the tip back and it comes ({both\
               scheduled; the offer has nothing due; the tip came})" [list $r $due [expr {$t >= 0}]] [list {1 1} 0 1]
        catch {destroy .startup_quiz}

        # a newer autosave file: the box waits longer than the tip used to wait for a grab
        fresh ; earlier
        set r [start_both]
        after 50 [list box_then cancel 6500 0]
        launch_wait
        set t [tip_wait 8000]
        check "T2 A START WITH A NEWER AUTOSAVE FILE, THE TIP SWITCHED ON, THE BOX LEFT WAITING 6.5 s: while it waits\
               the tip is not on screen, the box is on top and whole on screen with its question and its three\
               buttons; after Cancel the tip comes, the file is left ({both scheduled; {tip up; box on top; box\
               whole}; the tip came afterwards; the file})" \
            [list $r $::WAITED [expr {$t >= 0}] [baks]] [list {1 1} {0 1 1} 1 tb~.sch]
        catch {destroy .startup_quiz}

        # Yes and No, with the tip's patience cut short (so that these two need no long wait)
        set ::startup_quiz::launch_tries 4
        fresh ; earlier
        set r [start_both]
        after 50 [list box_then yes 2500 0]
        launch_wait
        set t [tip_wait 8000]
        check "T3 the same, answered Yes after 2.5 s (the tip's old patience cut to 0.8 s): the tip not on screen\
               while the box waits; after Yes the bench has the edits and its mark, and the tip comes" \
            [list $r $::WAITED [has V1] [xschem get modified] [expr {$t >= 0}]] [list {1 1} {0 1 1} 0 1 1]
        catch {destroy .startup_quiz}
        fresh ; earlier
        set r [start_both]
        after 50 [list box_then no 2500 0]
        launch_wait
        set t [tip_wait 8000]
        check "T4 the same, answered No: the tip not on screen while the box waits; after No the bench is as saved,\
               the file is removed, and the tip comes" \
            [list $r $::WAITED [has V1] [xschem get modified] [baks] [expr {$t >= 0}]] [list {1 1} {0 1 1} 1 0 {} 1]
        catch {destroy .startup_quiz}

        # a box of another door (File > Open's offer), the tip due while it waits
        fresh $OTHER ; earlier
        set ::startup_quiz 1 ; set ::WAITED {box-never-seen}
        after 50 [list box_then cancel 2500 0]
        after 300 {startup_quiz::launch_show 0}
        catch {by_hand {xschem load -gui -inplace $TB}}
        set ::T0 [clock milliseconds]
        set t [tip_wait 8000]
        check "T5 THE OFFER AT FILE > OPEN, THE TIP DUE WHILE THAT BOX WAITS: the tip is not on screen while the box\
               waits, and comes after the answer" [list $::WAITED [expr {$t >= 0}]] [list {0 1 1} 1]
        catch {destroy .startup_quiz}

        rename ::tk_messageBox ::fd_real_box ; rename ::fd_standin_box ::tk_messageBox
        set ::startup_quiz::launch_tries $was_tries
        if {$had_quiz} { set ::startup_quiz $was_quiz } else { unset -nocomplain ::startup_quiz }
    } else {
        puts "skip: T1 to T5 the tip of the day and the box (no display on this arm, or no tip in this build)"
    }
}

fresh
check "E1 no autosave file stands in the scratch folder" [baks] {}
rename ::tk_messageBox {}
if {[llength [info commands ::fd_real_box]]} { rename ::fd_real_box ::tk_messageBox }

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
