# test_unreadable_file_is_not_loaded_1995.tcl -- issue 1995: an open or a reload whose file cannot
# be read says so and leaves the window as it was (doc/claude/issues/1995-*.md).
#
# The user's steps: File > Open, a name typed that does not exist; or File > Reload answered Yes
# on a sheet whose own file is gone, cannot be read, holds nothing, or was never saved. The
# alert `Unable to open file` came and then the window was EMPTY under that name; the sheet and
# its edits were in no window, and the first device placed in the empty one replaced their
# autosave file.
#
#   O*  File > Open of a name that cannot be read: in the window, in a new tab, from inside a
#       block, typed; what a script's load of a new name still does
#   L*  the reloads: File > Reload, the toolbar's, the reload key, `xschem reload`; the file
#       gone, unreadable, of 0 bytes, never saved; a file that is there still reloads
#   X*  the product's own alert answered with a generated click, and `xschem reload` typed in
#       the Command window (the rows above stand in for the boxes)
#
# Rows read what a user has after the refusal and after the NEXT action: the sheet (are the
# devices on it), the mark, the undo list (u), and the FILES beside the cell from disk.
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
set scratch [test_scratch unreadable_1995]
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
    if {[llength [info commands ::$p]]} { rename ::$p ::d1995_real_$p }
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
proc reset {} { set ::ASKS {} ; set ::QTEXT {} ; set ::BOXES {} ; set ::ALERTS {} ; set ::load_refused_said {} }
# the sentence of the refusal as the product said it (in an alert with a display, on the terminal
# without one; in the Command window in both)
proc said {} { return [string map [list \n { }] $::load_refused_said] }
# how many alerts came: the refusal's own is put only with a display
proc alerts {with_display} { return [expr {$::GUI ? $with_display : $with_display - 1}] }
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
    foreach p {ask_save alert_ tk_messageBox} { rename ::$p ::standin_$p ; rename ::d1995_real_$p ::$p }
    set had [info exists ::cli_opt_pipe] ; if {$had} { set p0 $::cli_opt_pipe }
    set ::cli_opt_pipe 0
    set rc [catch {uplevel 1 $script} r o]
    if {$had} { set ::cli_opt_pipe $p0 } else { unset -nocomplain ::cli_opt_pipe }
    foreach p {ask_save alert_ tk_messageBox} { rename ::$p ::d1995_real_$p ; rename ::standin_$p ::$p }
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


proc bakhas {nm} { if {![file exists $::TBB]} { return nofile } ; return [regexp "name=$nm\\M" [rbin $::TBB]] }
proc flat {s} { return [string map [list \n { }] $s] }
set NOSUCH [file join $scratch nosuch_1995.sch]

# ---------------------------------------------------------------------------
# O -- File > Open of a name that cannot be read
# ---------------------------------------------------------------------------
if {$GUI} {
group O {
    fresh ; del R1
    set asked [file_open no $NOSUCH]
    check "O1 File > Open over the edited bench, No at `save file?`, then a name that does not exist: ONE alert,\
           and the bench, its edit, its mark and its autosave file are as they were (the window was EMPTY\
           under the typed name)" \
        [list $asked alerts=[llength $::ALERTS] {*}[state R1] has-V1=[has V1]] \
        [list {save dialog} alerts=1 {0 tb.sch} has=0 mod=1 files=tb~.sch has-V1=1]
    set m [flat [lindex $::ALERTS 0]]
    check "O2 the sentence: no such file, the path, nothing was opened, and what to do for a new cell" \
        [list [string match {Open: there is no such file:*} $m] [string match "*$NOSUCH*" $m] \
              [string match {*Nothing was opened. The sheet in the window is as it was.*} $m] \
              [string match {*File > Clear Schematic, then File > Save as.*} $m]] {1 1 1 1}
    xschem undo
    check "O3 THE NEXT ACTION, u: the deleted device is back (the undo list is as it was)" [has R1] 1
    xschem redo
    del V1
    check "O4 THE NEXT EDIT: the autosave file holds the BENCH with both edits (it held one device and nothing\
           of the bench when the window had been emptied)" \
        [list files=[baks] file-has-x1=[bakhas x1] file-has-R1=[bakhas R1] file-has-V1=[bakhas V1]] \
        [list files=tb~.sch file-has-x1=1 file-has-R1=0 file-has-V1=0]
    fresh
    set n0 [xschem get instances]
    set asked [file_open {} $NOSUCH]
    check "O5 the same on a bench with no edit: the alert, and the bench is still in the window" \
        [list $asked alerts=[llength $::ALERTS] [at] same-devices=[expr {[xschem get instances] == $n0}] mod=[xschem get modified]] \
        [list dialog alerts=1 {0 tb.sch} same-devices=1 mod=0]
    one_window ; xschem set_modify 0 ; xschem clear force
    set was [file tail [xschem get schname]]
    set asked [file_open {} $NOSUCH]
    check "O6 in an empty untitled window too: the alert, and no empty sheet is made under the typed name" \
        [list $asked alerts=[llength $::ALERTS] same-name=[expr {[file tail [xschem get schname]] eq $was}]] \
        [list dialog alerts=1 same-name=1]
    fresh
    file attributes $OTHER -permissions 0000
    if {[file readable $OTHER]} {
        puts "skip: O7 a file made unreadable (this user reads it all the same)"
    } else {
        set asked [file_open {} $OTHER]
        check "O7 a file that is there and cannot be READ: refused in the same way, with its own words" \
            [list $asked [at] [string match {Open: the file cannot be read:*} [flat [lindex $::ALERTS 0]]]] \
            [list dialog {0 tb.sch} 1]
    }
    file attributes $OTHER -permissions 0644
    fresh
    set ::open_in_new_window 1
    set nw [llength [xschem windows]]
    set asked [file_open {} $NOSUCH]
    set ::open_in_new_window 0
    check "O8 with `open in new window` on: the alert, and NO tab or window is made for the name" \
        [list $asked alerts=[llength $::ALERTS] made=[expr {[llength [xschem windows]] - $nw}] [at]] \
        [list dialog alerts=1 made=0 {0 tb.sch}]
    one_window
    fresh ; del R1 ; down x1
    set asked [file_open no $NOSUCH]
    check "O9 inside a block below the edited bench, No for the bench, then a name that does not exist: nothing\
           was carried out: the window is still in the block and the bench's autosave file is there" \
        [list $asked alerts=[llength $::ALERTS] [at] files=[baks]] [list {save dialog} alerts=1 {1 blk.sch} files=tb~.sch]
    fresh ; del R1
    set asked [typed [list xschem load $NOSUCH] no]
    check "O10 a TYPED `xschem load <new name>` over the edited bench is asked `save file?` (issue 1994) and then,\
           answered No, gives what a script's load gives, as before: an empty sheet under the name, no alert;\
           the bench's autosave file stays (no sheet was loaded)" \
        [list $asked alerts=[llength $::ALERTS] [at] instances=[xschem get instances] files=[baks]] \
        [list save alerts=0 {0 nosuch_1995.sch} instances=0 files=tb~.sch]
    fresh
    file attributes $OTHER -permissions 0000
    if {[file readable $OTHER]} {
        puts "skip: O10b a typed load of a file made unreadable (this user reads it all the same)"
    } else {
        set asked [typed [list xschem load $OTHER] {}]
        check "O10b a typed `xschem load` of a file that is there and cannot be read is refused with the sentence\
               (since issue 2030; it gave the empty sheet under its name, with no alert): the bench stays" \
            [list $asked alerts=[llength $::ALERTS] [at] has-R1=[has R1]] \
            [list {} alerts=1 {0 tb.sch} has-R1=1]
    }
    file attributes $OTHER -permissions 0644
    # File > Open in new window (Alt+O): the hand's door refuses, the command given a name does not
    fresh
    set nw [llength [xschem windows]]
    set ::PICK {}
    set asked [file_menu {Open in new window} {}]
    check "O13 (guard) File > Open in new window, the file dialog cancelled: nothing is made" \
        [list $asked made=[expr {[llength [xschem windows]] - $nw}]] [list dialog made=0]
    reset ; set ::PICK $NOSUCH
    set m [xschem get top_path].menubar.file
    catch {$m invoke [$m index {Open in new window}]}
    check "O14 File > Open in new window, a name that does not exist: ONE alert with the sentence, and NO tab or\
           window is made for the name (an empty sheet under the name came up in a new tab, with nothing said)" \
        [list $::ASKS alerts=[llength $::ALERTS] [string match {Open: there is no such file:*} [said]] \
              made=[expr {[llength [xschem windows]] - $nw}] [at]] \
        [list dialog alerts=1 1 made=0 {0 tb.sch}]
    reset ; set ::PICK $OTHER
    catch {$m invoke [$m index {Open in new window}]}
    check "O15 File > Open in new window, a file that can be read: a tab is made for it, as before" \
        [list $::ASKS alerts=[llength $::ALERTS] made=[expr {[llength [xschem windows]] - $nw}] [at]] \
        [list dialog alerts=0 made=1 {0 other.sch}]
    one_window
    fresh
    set nw [llength [xschem windows]]
    reset
    xschem load_new_window $NOSUCH
    check "O16 `xschem load_new_window <new name>` given the name (typed, or by a script) is as it was: a tab with\
           an empty sheet under the name, no alert" \
        [list alerts=[llength $::ALERTS] made=[expr {[llength [xschem windows]] - $nw}] [at] instances=[xschem get instances]] \
        [list alerts=0 made=1 {0 nosuch_1995.sch} instances=0]
    one_window
    fresh ; del R1
    set asked [file_open no $OTHER]
    check "O11 a file that CAN be read opens as it did" [list $asked [at] has-R7=[has R7]] [list {save dialog} {0 other.sch} has-R7=1]
}
} else {
    puts "skip: O1-O11 File > Open loads only with a display (ask_new_file() returns at once without one)"
}
group Os {
    fresh
    reset
    xschem load $NOSUCH
    check "O12 a SCRIPT's `xschem load <new name>` still gives an empty sheet under that name, with no alert, as\
           it always did (the road a script uses to start a new cell)" \
        [list alerts=[llength $::ALERTS] [at] instances=[xschem get instances]] [list alerts=0 {0 nosuch_1995.sch} instances=0]
}

# ---------------------------------------------------------------------------
# L -- the reloads
# ---------------------------------------------------------------------------
proc bench_state {} { list [at] has-R1=[has R1] has-V1=[has V1] has-x1=[has x1] mod=[xschem get modified] files=[baks] }
set EDITED [list {0 tb.sch} has-R1=0 has-V1=1 has-x1=1 mod=1 files=tb~.sch]
group L {
    fresh ; del R1
    file delete -force $TB
    reset
    action_reload
    check "L1 File > Reload answered Yes, the bench's own file GONE from the disk: the question and ONE alert,\
           and the bench, its edit, its mark and its autosave file are as they were (the window was EMPTY)" \
        [list alerts=[llength $::ALERTS] {*}[bench_state]] [list alerts=[alerts 2] {*}$EDITED]
    set m [said]
    check "L2 the sentence: the cell has no file, nothing was reloaded, and what to do" \
        [list [string match {Reload: 'tb.sch' has no file on the disk (it was never saved, or its file is gone):*} $m] \
              [string match {*Nothing was reloaded. The sheet in the window, its unsaved edits and its undo list are as they were.*} $m] \
              [string match {*To put the sheet on the disk: File > Save as.} $m]] {1 1 1}
    xschem undo
    check "L3 THE NEXT ACTION, u: the deleted device is back (the undo list is as it was)" [has R1] 1
    xschem redo
    del V1
    check "L4 THE NEXT EDIT: the autosave file holds the BENCH with both edits" \
        [list files=[baks] file-has-x1=[bakhas x1] file-has-R1=[bakhas R1] file-has-V1=[bakhas V1]] \
        [list files=tb~.sch file-has-x1=1 file-has-R1=0 file-has-V1=0]
    # the cure the sentence names, followed right after the refusal
    xschem saveas $TB schematic
    check "L5 THE CURE THE SENTENCE NAMES, File > Save as under the bench's name: the file is on the disk again\
           with the sheet and its edits, the mark is off, no autosave file is left" \
        [list [file exists $TB] has-x1=[saved_has $TB x1] has-R1=[saved_has $TB R1] mod=[xschem get modified] files=[baks]] \
        [list 1 has-x1=1 has-R1=0 mod=0 files=]
    fresh ; del R1
    file delete -force $TB
    reset
    reload_discard_backup
    check "L6 the toolbar's Reload answered Yes, the file gone: the same" \
        [list alerts=[llength $::ALERTS] {*}[bench_state]] [list alerts=[alerts 1] {*}$EDITED]
    fresh ; del R1
    file attributes $TB -permissions 0000
    if {[file readable $TB]} {
        puts "skip: L7 the bench's file made unreadable (this user reads it all the same)"
    } else {
        reset
        action_reload
        check "L7 File > Reload answered Yes, the bench's own file cannot be READ: the same, with its own words" \
            [list {*}[bench_state] [string match {Reload: the file of 'tb.sch' cannot be read:*} [said]]] \
            [list {*}$EDITED 1]
    }
    file attributes $TB -permissions 0644
    fresh ; del R1
    set fd [open $TB w] ; close $fd
    reset
    action_reload
    check "L8 File > Reload answered Yes, the bench's own file on the disk with 0 bytes (what a save that failed\
           can leave): the same, with its own words" \
        [list {*}[bench_state] [string match {Reload: the file of 'tb.sch' is empty (a save that failed can leave an empty file):*} [said]]] \
        [list {*}$EDITED 1]
    fresh ; del R1
    wfile $TB "Dear reader,\nthis file is a letter and no schematic.\nYours"
    reset
    action_reload
    check "L8b File > Reload answered Yes, the bench's own file holds something that is no sheet (a letter): the\
           same, and the words do not call the file empty" \
        [list {*}[bench_state] [string match {Reload: the file of 'tb.sch' does not read as a schematic or symbol:*} [said]] \
              says-empty=[string match {*empty*} [said]]] \
        [list {*}$EDITED 1 says-empty=0]
    fresh ; del R1
    file delete -force $TB
    reset
    xschem reload
    check "L9 a SCRIPT's `xschem reload`, the file gone: refused too and said, the bench and its edit stay" \
        [list {*}[bench_state] said=[string match {Reload: 'tb.sch' has no file on the disk*} [said]]] [list {*}$EDITED said=1]
    fresh ; del R1
    reset
    action_reload
    check "L10 a file that IS there reloads as it did: the bench as saved, the autosave file of the edits gone" \
        [bench_state] [list {0 tb.sch} has-R1=1 has-V1=1 has-x1=1 mod=0 files=]
    # a sheet that was never saved: the autosave is switched off around it, so that nothing is
    # written into the folder xschem was started in
    one_window ; xschem set_modify 0 ; xschem clear force
    set ::autosave_backup 0
    xschem instance devices/res.sym 100 100 0 0 {name=R5 value=5k}
    xschem unselect_all
    reset
    action_reload
    check "L11 File > Reload answered Yes on a sheet that was NEVER SAVED: the device placed on it is still\
           there (the window was emptied)" \
        [list has-R5=[has R5] mod=[xschem get modified] refused=[string match {Reload: *has no file on the disk*} [said]]] \
        [list has-R5=1 mod=1 refused=1]
    xschem set_modify 0 ; xschem clear force
    set ::autosave_backup 1
    if {$GUI} {
        fresh ; del R1
        file delete -force $TB
        reset ; set ::ANSWER ok
        xschem callback .drw 2 400 300 115 0 0 8
        check "L12 the reload key answered OK, the file gone: the same" \
            [list boxes=[llength $::BOXES] alerts=[llength $::ALERTS] {*}[bench_state]] [list boxes=1 alerts=1 {*}$EDITED]
    } else {
        puts "skip: L12 the reload key's box needs a display"
    }
}

# ---------------------------------------------------------------------------
# X -- the product's own alert, and a line typed in the Command window
# ---------------------------------------------------------------------------
if {$GUI} {
group X {
    fresh ; del R1
    reset ; set ::SAVES no ; set ::PICK $NOSUCH
    press OK
    real_boxes {
        rename ::ask_save ::real_ask_save_x ; rename ::standin_ask_save ::ask_save
        set m [xschem get top_path].menubar.file ; catch {$m invoke [$m index Open]}
        rename ::ask_save ::standin_ask_save ; rename ::real_ask_save_x ::ask_save
    }
    check "X1 File > Open, No at `save file?`, a name that does not exist: the product's own alert comes with the\
           sentence; OK pressed with a click: the bench, its edit and its autosave file are as they were" \
        [list $::PRESSED [string match {Open: there is no such file:*Nothing was opened.*File > Clear Schematic, then File > Save as.} [lindex $::BOXSAID 0]] \
              {*}[state R1]] \
        [list {Alert:OK} 1 {0 tb.sch} has=0 mod=1 files=tb~.sch]
    fresh ; del R1
    file delete -force $TB
    press OK
    real_boxes { set how [ciw_type "xschem reload"] }
    check "X2 `xschem reload` TYPED IN THE COMMAND WINDOW, the bench's file gone: the product's own alert with the\
           sentence; OK pressed with a click: the bench and its edit are as they were" \
        [list [string match typed* $how] $::PRESSED [string match {Reload: 'tb.sch' has no file on the disk*File > Save as.} [lindex $::BOXSAID 0]] \
              {*}[bench_state]] \
        [list 1 {Alert:OK} 1 {*}$EDITED]
}
} else {
    puts "skip: X1-X2 the product's own alert and the Command window need a display"
}

fresh
foreach p {ask_save alert_ load_file_dialog tk_messageBox} {
    catch {rename ::$p {}}
    if {[llength [info commands ::d1995_real_$p]]} { rename ::d1995_real_$p ::$p }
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
