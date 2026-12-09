# test_doors_ask_before_sheet_goes_1994.tcl -- issue 1994: three doors that put another sheet in
# the window dropped unsaved edits with no question (doc/claude/issues/1994-*.md).
#
#   T*  a plain `xschem load <file>` typed by a person over an edited sheet: asked `save file?`
#       first, as at File > Open; a script's load, a typed load in a session started with
#       --pipe and a typed load over a sheet with no edit are not asked
#   R*  a sheet edited and then made read-only: File > Open, File > Clear Schematic and a typed
#       load ask (the box says read-only and names File > Save as); the cure the box names is
#       followed
#   B*  one level down below an edited bench: File > Open asks about the bench above too, with
#       the close's question; Cancel leaves all as it was; a script's load asks nothing more
#   C*  File > Clear Schematic, Ctrl-n and File > Clear Symbol inside a block, one level down
#       and two: the sheets above are asked about before anything is cleared or removed; a
#       scripted `xschem clear` and `xschem clear force` ask what they asked; a typed one is
#       asked since issue 2029 (tests/headless/test_typed_reload_and_clear_ask_2029.tcl)
#   X*  the product's own boxes answered with generated clicks, and a load typed in the
#       Command window (the rows above stand in for the boxes and set the typed mark by hand)
#   D*  the door's words (the join with the close's questions): the question about a sheet
#       above, the sentence of a walk that stops and the cure it names read for the door that
#       asks (an open, a clear), not for a close; the product's own box is inside the screen
#   N*  the walk up from inside a key's handler keeps the window marked busy: while a box of
#       the walk waits, a click on another tab and a typed `xschem go_back` do nothing, and
#       afterwards no tab holds a stale mark
#
# Rows read what a user has after the answer and after the NEXT action: the sheet (is the
# device on it), the level, the modified mark, the FILES beside the cells from disk.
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
set scratch [test_scratch doors_1994]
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
# two levels: tb2 (V1, R1, xm of mid), mid (R2, x1 of blk)
wfile [file join $scratch mid.sym] $t
set MIDTEXT "$head
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R2 value=2k}
C {colib/blk.sym} 300 0 0 0 {name=x1}"
wfile [file join $scratch mid.sch] $MIDTEXT
set TB2TEXT "$head
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/res} 200 0 0 0 {name=R1 value=1k}
C {colib/mid.sym} 500 0 0 0 {name=xm}"
wfile [file join $scratch tb2.sch] $TB2TEXT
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
set TB2   [file join $scratch tb2.sch]
set MID   [file join $scratch mid.sch]
set ::FILE0 [rbin $TB]
set ::BLK0 [rbin $BLK]
set ::TB20 [rbin $TB2]
set ::MID0 [rbin $MID]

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
    wbin $::TB2 $::TB20
    wbin $::MID $::MID0
    file mtime $::TB2 [expr {[clock seconds] - 100}]
    file mtime $::MID [expr {[clock seconds] - 100}]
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
    if {[llength [info commands ::$p]]} { rename ::$p ::d1994_real_$p }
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
# what the Command window is told (ciw_echo), noted for the length of `script`
proc said_in {script} {
    set ::SAID {}
    set had [llength [info commands ::ciw_echo]]
    if {$had} { rename ::ciw_echo ::d1994_real_ciw_echo }
    proc ::ciw_echo {args} { lappend ::SAID [lindex $args 0] ; return }
    set rc [catch {uplevel 1 $script} r o]
    rename ::ciw_echo {}
    if {$had} { rename ::d1994_real_ciw_echo ::ciw_echo }
    return -options $o $r
}
proc qtext {i} { return [string map [list \n { }] [lindex $::QTEXT $i]] }
# is a box, with every button of it, inside the screen
proc box_in_view {w} {
    set sw [winfo screenwidth $w] ; set sh [winfo screenheight $w]
    foreach c [concat [list $w] [buttons_of $w]] {
        set x [winfo rootx $c] ; set y [winfo rooty $c]
        if {$x < 0 || $y < 0 || $x + [winfo width $c] > $sw || $y + [winfo height $c] > $sh} { return 0 }
    }
    return 1
}

# THE PRODUCT'S OWN BOXES. `real_boxes` puts ask_save, alert_ and tk_messageBox back for the
# length of `script`; `press` answers the boxes that come up, in turn, with generated clicks
# on the button of that text (polled with a bound; what was pressed is noted with the box's
# title). `ciw_type` enters a line in the Command window and presses Return there.
proc real_boxes {script} {
    foreach p {ask_save alert_ tk_messageBox} { rename ::$p ::standin_$p ; rename ::d1994_real_$p ::$p }
    set had [info exists ::cli_opt_pipe] ; if {$had} { set p0 $::cli_opt_pipe }
    set ::cli_opt_pipe 0
    set rc [catch {uplevel 1 $script} r o]
    if {$had} { set ::cli_opt_pipe $p0 } else { unset -nocomplain ::cli_opt_pipe }
    foreach p {ask_save alert_ tk_messageBox} { rename ::$p ::d1994_real_$p ; rename ::standin_$p ::$p }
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
        # not answers: things a hand does while the box waits
        # Their record takes its place in ::PRESSED when the thing STARTS, and is filled in when it
        # comes back: the click ends in an `update`, and on a loaded machine the next poll answers
        # the box inside that `update`, before the click has returned. A record made at the return
        # then stood AFTER the answer's, and row N1 read the answer where it looks for the click
        # (the second full regression of 8 December 2026; the product's state was right in both
        # orders, and the rows below hold it to that in both).
        if {$want eq {!tab}} {
            set ::press_left [lrange $::press_left 1 end]
            set i [llength $::PRESSED] ; set t [wm title $w]
            lappend ::PRESSED "$t:click-on-the-other-tab=begun"
            set r [other_tab_click]
            catch {lset ::PRESSED $i "$t:click-on-the-other-tab=$r"}
            return
        }
        if {$want eq {!goback}} {
            set ::press_left [lrange $::press_left 1 end]
            set i [llength $::PRESSED] ; set t [wm title $w]
            lappend ::PRESSED "$t:go_back-typed:begun"
            set l0 [xschem get currsch]
            catch {uplevel #0 {xschem go_back}}
            catch {lset ::PRESSED $i "$t:go_back-typed:level-$l0-to-[xschem get currsch]"}
            return
        }
        foreach b [buttons_of $w] {
            if {[catch {$b cget -text} t] || $t ne $want} continue
            lappend ::PRESSED "[wm title $w]:$want"
            lappend ::BOXSAID [join [labels_of $w] { }]
            lappend ::BOXVIEW [box_in_view $w]
            set ::press_left [lrange $::press_left 1 end]
            event generate $b <Enter>
            event generate $b <ButtonPress-1> -x 5 -y 5
            event generate $b <ButtonRelease-1> -x 5 -y 5
            return
        }
    }
}
proc press {answers} {
    set ::PRESSED {} ; set ::BOXSAID {} ; set ::BOXVIEW {} ; set ::press_left $answers ; set ::press_n 0
    after 100 press_poll
}
# the tab of the window that is not in front is pressed
proc other_tab_click {} {
    set me [xschem get current_win_path]
    foreach wn [xschem windows] {
        set p [lindex $wn 0]
        if {$p eq $me} continue
        set b {}
        if {[regexp {^\.(x[0-9]+)\.drw$} $p -> t] && [winfo exists .tabs.$t]} { set b .tabs.$t }
        if {$p eq {.drw} && [winfo exists .tabs.x0]} { set b .tabs.x0 }
        if {$b eq {}} { catch {xschem new_schematic switch $p} ; return its-command }
        # the tab button's own command, which is what a click on it runs (a generated press and
        # release also start the tab bar's drag-to-reorder handlers, which need a real pointer)
        if {[catch {$b invoke}]} { catch {xschem new_schematic switch $p} ; return its-command }
        catch {update}
        return clicked
    }
    return no-other-tab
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

# ---------------------------------------------------------------------------
# T -- a plain `xschem load <file>` typed by a person
# ---------------------------------------------------------------------------
if {$GUI} {
group T {
    fresh ; del R1
    check "T0 an edit on the bench writes its autosave file (the rows below stand on it)" \
        [state R1] [list {0 tb.sch} has=0 mod=1 files=tb~.sch]
    set asked [typed [list xschem load $OTHER] {{}}]
    check "T1 `xschem load <other>` typed over the edited bench, Cancel at `save file?`: the question came,\
           and the bench, its edit, its mark and its autosave file are as they were" \
        [list $asked {*}[state R1]] [list save {0 tb.sch} has=0 mod=1 files=tb~.sch]
    check "T1b the question is File > Open's: `save file?`" [lindex $::QTEXT 0] {save file?}
    xschem undo
    check "T1c THE NEXT ACTION after Cancel, u: the device is back (the undo list is as it was)" [has R1] 1
    xschem redo
    set asked [typed [list xschem load $OTHER] no]
    check "T2 the same answered No: the other sheet is in the window, and the autosave file of the edits\
           thrown away is gone, as at File > Open" \
        [list $asked [at] mod=[xschem get modified] files=[baks]] [list save {0 other.sch} mod=0 files=]
    set ::ANSWER cancel
    set asked [file_open {} $TB]
    check "T3 THE NEXT ACTION, File > Open of the bench: the bench as saved, nothing asked or offered" \
        [list $asked {*}[state R1]] [list dialog {0 tb.sch} has=1 mod=0 files=]
    fresh ; del R1
    set asked [typed [list xschem load $OTHER] yes]
    check "T4 answered Yes: the bench is saved without R1, the other sheet comes, no autosave file is left" \
        [list $asked [at] files=[baks] saved-has-R1=[saved_has $TB R1]] [list save {0 other.sch} files= saved-has-R1=0]
    fresh ; del R1
    set ::WHILE_ASKED {del V1}
    set asked [typed [list xschem load $OTHER] yes]
    check "T5 an edit made while the question is up, then Yes: the save holds both edits" \
        [list $asked [at] saved-has-R1=[saved_has $TB R1] saved-has-V1=[saved_has $TB V1]] \
        [list save {0 other.sch} saved-has-R1=0 saved-has-V1=0]
    fresh ; del R1
    file attributes $TB -permissions 0444
    file attributes $scratch -permissions 0555
    if {[file writable $scratch] || [file writable $TB]} {
        puts "skip: T6 a Yes whose save cannot be written (this user writes the folder all the same)"
    } else {
        set asked [typed [list xschem load $OTHER] yes]
        check "T6 Yes at `save file?` and the save FAILS (the folder cannot be written): nothing is loaded, the\
               bench and its edit stay in the window, the file on the disk is as it was" \
            [list $asked [at] has=[has R1] mod=[xschem get modified] file-as-it-was=[expr {[rbin $TB] eq $::FILE0}]] \
            [list save {0 tb.sch} has=0 mod=1 file-as-it-was=1]
    }
    file attributes $scratch -permissions 0755
    fresh ; del R1
    reset
    xschem load $OTHER
    check "T7 a SCRIPT's `xschem load <other>` over the edited bench is not asked and loads, as it always did" \
        [list $::ASKS [at]] [list {} {0 other.sch}]
    fresh ; del R1
    set asked [typed [list xschem load $OTHER] {{}} 1]
    check "T8 a typed load in a session started with --pipe (a driver that feeds commands) is not asked" \
        [list $asked [at]] [list {} {0 other.sch}]
    fresh
    set asked [typed [list xschem load $OTHER] {{}}]
    check "T9 a typed load over a sheet with no edit asks nothing" [list $asked [at]] [list {} {0 other.sch}]
    fresh ; del R1
    set asked [typed [list source [file join $scratch loads.tcl]] {{}}]
    check "T10 a file a person reads with a typed `source` is script text again: its load is not asked" \
        [list $asked [at]] [list {} {0 other.sch}]
}
} else {
    group Tn {
        fresh ; del R1
        set asked [typed [list xschem load $OTHER] {{}}]
        check "Tn1 without a display nothing can be asked: the typed load loads, as before" \
            [list $asked [at]] [list {} {0 other.sch}]
    }
    puts "skip: T0-T10 `save file?` is asked only with a display"
}

# ---------------------------------------------------------------------------
# R -- a sheet edited and then made read-only
# ---------------------------------------------------------------------------
if {$GUI} {
group R {
    fresh ; del R1
    xschem set readonly 1
    check "R0 the bench edited and then made read-only (the rows below stand on it)" \
        [list ro=[xschem get readonly] {*}[state R1]] [list ro=1 {0 tb.sch} has=0 mod=1 files=tb~.sch]
    set ::ANSWER cancel
    set asked [file_open {} $OTHER]
    check "R1 File > Open on it: ONE box, no `save file?` (Yes could not write the sheet); Cancel: no file\
           dialog, and the bench, its edit, its mark and its autosave file are as they were" \
        [list $asked ro=[xschem get readonly] {*}[state R1]] [list box ro=1 {0 tb.sch} has=0 mod=1 files=tb~.sch]
    set m [lindex $::BOXES 0]
    check "R2 the box says the sheet is read-only, that it holds unsaved edits, and names File > Save as" \
        [list [string match {*tb.sch*read-only*} $m] [string match {*unsaved edits*} $m] [string match {*File > Save as*} $m]] \
        {1 1 1}
    # the cure the box names, followed right after the Cancel
    set kept [file join $scratch kept_1994.sch]
    xschem saveas $kept schematic
    check "R3 THE CURE THE BOX NAMES, after Cancel: File > Save as under another name writes the edits (no R1,\
           V1 there), the window is on the new cell and can be edited, the bench's file is as it was" \
        [list [file exists $kept] has-R1=[saved_has $kept R1] has-V1=[saved_has $kept V1] [at] ro=[xschem get readonly] \
              mod=[xschem get modified] bench-as-it-was=[expr {[rbin $TB] eq $::FILE0}]] \
        [list 1 has-R1=0 has-V1=1 {0 kept_1994.sch} ro=0 mod=0 bench-as-it-was=1]
    fresh ; del R1 ; xschem set readonly 1
    set ::ANSWER ok
    set asked [file_open {} $OTHER]
    check "R4 the box answered OK: the file dialog comes, the other sheet is in the window, and the autosave\
           file of the edits the answer dropped is gone" \
        [list $asked [at] files=[baks] bench-as-it-was=[expr {[rbin $TB] eq $::FILE0}]] \
        [list {box dialog} {0 other.sch} files= bench-as-it-was=1]
    fresh ; del R1 ; xschem set readonly 1
    set ::ANSWER cancel
    reset
    xschem clear schematic
    check "R5 File > Clear Schematic on it: the box; Cancel: nothing is cleared" \
        [list $::ASKS {*}[state R1]] [list box {0 tb.sch} has=0 mod=1 files=tb~.sch]
    set asked [typed [list xschem load $OTHER] {}]
    check "R6 a typed `xschem load <other>` on it: the box; Cancel: nothing is loaded" \
        [list $asked {*}[state R1]] [list box {0 tb.sch} has=0 mod=1 files=tb~.sch]
    reset
    xschem load $OTHER
    check "R7 a script's load on it is not asked, as before" [list $::ASKS [at]] [list {} {0 other.sch}]
    fresh ; xschem set readonly 1
    set asked [file_open {} $OTHER]
    check "R8 a read-only sheet with NO edit: nothing is asked, the dialog comes at once" \
        [list $asked [at]] [list dialog {0 other.sch}]
}
} else {
    group Rn {
        fresh ; del R1 ; xschem set readonly 1
        reset
        xschem load -gui $OTHER
        check "Rn1 without a display nothing can be asked about the read-only sheet: the load loads, as before" \
            [list $::ASKS [at]] [list {} {0 other.sch}]
    }
    puts "skip: R0-R8 the box about a read-only sheet with edits is put only with a display"
}

# ---------------------------------------------------------------------------
# B -- one level down below an edited bench
# ---------------------------------------------------------------------------
if {$GUI} {
group B {
    fresh ; del R1 ; down x1
    check "B0 the bench edited (R1 deleted), then down into the block: the bench's edits are in its autosave\
           file (the rows below stand on it)" \
        [list [at] mod=[xschem get modified] files=[baks]] [list {1 blk.sch} mod=0 files=tb~.sch]
    set asked [file_open {{}} $OTHER]
    check "B1 File > Open inside the block: ONE question, about the bench above; Cancel: no file dialog, the\
           window is still in the block, the bench's autosave file is there" \
        [list $asked [at] files=[baks]] [list save {1 blk.sch} files=tb~.sch]
    check "B2 the question names the bench and reads for THIS door: nothing is being closed" \
        [qtext 0] {Schematic "tb.sch" has unsaved changes.  Save changes before another sheet is opened in this window?}
    xschem go_back 0
    check "B3 THE NEXT ACTION after Cancel, back up (Ctrl-e): the bench with its edit and its mark" \
        [state R1] [list {0 tb.sch} has=0 mod=1 files=tb~.sch]
    down x1
    set asked [file_open no $OTHER]
    check "B4 answered No: the file dialog comes, the other sheet is in the window at the top level, and the\
           autosave file of the bench's edits the answer dropped is gone; the bench's file is as it was" \
        [list $asked [at] files=[baks] bench-as-it-was=[expr {[rbin $TB] eq $::FILE0}]] \
        [list {save dialog} {0 other.sch} files= bench-as-it-was=1]
    set ::ANSWER cancel
    set asked [file_open {} $TB]
    check "B5 THE NEXT ACTION, File > Open of the bench: the bench as saved, nothing asked or offered" \
        [list $asked {*}[state R1]] [list dialog {0 tb.sch} has=1 mod=0 files=]
    down x1
    reset ; set ::SAVES {{}}
    set r [hierarchy_ask quit]
    check "B5b and down into the block again: the bench that was answered No is not counted as a sheet with\
           unsaved edits any more (its autosave file was removed by this xschem itself): a Quit asks nothing" \
        [list $::ASKS [xschem get hierarchy_modified] [xschem get unsaved_levels] [at]] [list {} 0 {} {1 blk.sch}]
    fresh ; del R1 ; down x1
    set asked [file_open yes $OTHER]
    check "B6 answered Yes: the bench is saved without R1, the other sheet is in the window, no autosave file" \
        [list $asked [at] files=[baks] saved-has-R1=[saved_has $TB R1] saved-has-V1=[saved_has $TB V1]] \
        [list {save dialog} {0 other.sch} files= saved-has-R1=0 saved-has-V1=1]
    fresh ; del R1 ; down x1
    set asked [file_open no {}]
    check "B7 answered No, then the file dialog CANCELLED: nothing was carried out, the window is still in the\
           block and the bench's autosave file is there" \
        [list $asked [at] files=[baks]] [list {save dialog} {1 blk.sch} files=tb~.sch]
    xschem go_back 0
    check "B8 THE NEXT ACTION, back up: the bench with its edit" [state R1] [list {0 tb.sch} has=0 mod=1 files=tb~.sch]
    fresh ; del R1 ; down x1 ; del R1
    set asked [file_open {no {}} $OTHER]
    check "B9 the block edited too: the bench's question FIRST (No), then `save file?` for the block (Cancel):\
           all as it was, the block with its edit and both autosave files" \
        [list $asked [string match {Schematic "tb.sch"*} [lindex $::QTEXT 0]] [lindex $::QTEXT 1] {*}[state R1]] \
        [list {save save} 1 {save file?} {1 blk.sch} has=0 mod=1 "files=blk~.sch tb~.sch"]
    set asked [file_open {yes {}} $OTHER]
    check "B18 the bench answered Yes, then Cancel at `save file?` for the block: NOTHING was saved or dropped:\
           both files on the disk as they were, both autosave files, the window still in the block" \
        [list $asked {*}[state R1] bench-as-it-was=[expr {[rbin $TB] eq $::FILE0}] block-as-it-was=[expr {[rbin $BLK] eq $::BLK0}]] \
        [list {save save} {1 blk.sch} has=0 mod=1 "files=blk~.sch tb~.sch" bench-as-it-was=1 block-as-it-was=1]
    set asked [file_open {{} yes} $OTHER]
    check "B19 Cancel at the bench's question: the block is not asked about and not saved" \
        [list $asked {*}[state R1] block-as-it-was=[expr {[rbin $BLK] eq $::BLK0}]] \
        [list save {1 blk.sch} has=0 mod=1 "files=blk~.sch tb~.sch" block-as-it-was=1]
    set asked [file_open {no no} $OTHER]
    check "B10 both answered No: the other sheet comes, both autosave files are gone, both files as they were" \
        [list $asked [at] files=[baks] [expr {[rbin $TB] eq $::FILE0}] [expr {[rbin $BLK] eq $::BLK0}]] \
        [list {save save dialog} {0 other.sch} files= 1 1]
    fresh ; del R1 ; down x1
    reset ; set ::SAVES {{}}
    xschem load $OTHER
    check "B11 a SCRIPT's `xschem load <other>` inside the block is not asked and loads, as it always did (the\
           bench's autosave file stays: no answer was given)" \
        [list $::ASKS [at] files=[baks]] [list {} {0 other.sch} files=tb~.sch]
    fresh ; del R1 ; down x1
    set asked [typed [list xschem load $OTHER] {{}}]
    check "B12 a typed `xschem load <other>` inside the block: the bench's question; Cancel: all as it was" \
        [list $asked [at] files=[baks]] [list save {1 blk.sch} files=tb~.sch]
    fresh ; down x1
    set asked [file_open {} $OTHER]
    check "B13 inside the block with no edit above: nothing is asked, the dialog comes at once" \
        [list $asked [at]] [list dialog {0 other.sch}]
    fresh ; del R1 ; down x1 ; del R1
    set asked [file_open {yes no} $OTHER]
    check "B17 the bench answered Yes and the block No: the bench is saved with its edit, the block's file is as\
           it was, the other sheet comes and no autosave file is left" \
        [list $asked [at] files=[baks] bench-saved-has-R1=[saved_has $TB R1] block-as-it-was=[expr {[rbin $BLK] eq $::BLK0}]] \
        [list {save save dialog} {0 other.sch} files= bench-saved-has-R1=0 block-as-it-was=1]
    # the key: Ctrl-o reaches the same door from inside the key's own handler
    fresh ; del R1 ; down x1
    reset ; set ::SAVES no ; set ::PICK $OTHER
    xschem callback .drw 2 400 300 111 0 0 4
    check "B15 Ctrl-o inside the block, the bench's question answered No: the walk up is made from inside the\
           key's handler too: the other sheet is in the window at the top level, the bench's autosave file is gone" \
        [list $::ASKS [at] files=[baks] bench-as-it-was=[expr {[rbin $TB] eq $::FILE0}]] \
        [list {save dialog} {0 other.sch} files= bench-as-it-was=1]
    fresh ; del R1 ; down x1
    reset ; set ::SAVES yes ; set ::PICK $OTHER
    xschem callback .drw 2 400 300 111 0 0 4
    check "B16 Ctrl-o inside the block, answered Yes: the bench is saved without R1, the other sheet comes" \
        [list $::ASKS [at] files=[baks] saved-has-R1=[saved_has $TB R1]] [list {save dialog} {0 other.sch} files= saved-has-R1=0]
    fresh ; del R1 ; down x1
    file attributes $TB -permissions 0444
    file attributes $scratch -permissions 0555
    if {[file writable $scratch] || [file writable $TB]} {
        puts "skip: B14 a Yes for the bench whose save cannot be written (this user writes the folder all the same)"
    } else {
        set asked [file_open yes $OTHER]
        check "B14 Yes for the bench and its file cannot be written: stopped before anything was moved or\
               dropped; nothing is loaded, the window is in the block, the bench's autosave file is there" \
            [list [at] files=[baks] bench-as-it-was=[expr {[rbin $TB] eq $::FILE0}]] \
            [list {1 blk.sch} files=tb~.sch bench-as-it-was=1]
    }
    file attributes $scratch -permissions 0755
}
} else {
    group Bn {
        fresh ; del R1 ; down x1
        reset ; set ::SAVES {{}}
        xschem load -gui -inplace $OTHER
        check "Bn1 without a display nothing can be asked about the bench above: the load loads, as before" \
            [list $::ASKS [at]] [list {} {0 other.sch}]
    }
    puts "skip: B0-B14 File > Open asks only with a display (ask_new_file() returns at once without one)"
}

# ---------------------------------------------------------------------------
# C -- File > Clear Schematic, Ctrl-n, File > Clear Symbol inside a block
# ---------------------------------------------------------------------------
proc two_down {} {
    fresh $::TB2 ; del R1 ; down xm ; del R2 ; down x1
    return [list [at] mod=[xschem get modified] files=[baks]]
}
if {$GUI} {
group C {
    fresh ; del R1 ; down x1
    check "C0 the bench edited, then down into the block (the rows below stand on it)" \
        [list [at] mod=[xschem get modified] files=[baks]] [list {1 blk.sch} mod=0 files=tb~.sch]
    set asked [file_menu {Clear Schematic} {{}}]
    check "C1 File > Clear Schematic inside the block: ONE question, about the bench above; Cancel: nothing is\
           cleared, the window is still in the block and the bench's autosave file is there (it was removed\
           with nothing asked, and the bench's edit was in no window and no file)" \
        [list $asked [string match {Schematic "tb.sch"*unsaved changes*} [lindex $::QTEXT 0]] [at] inst=[xschem get instances] files=[baks]] \
        [list save 1 {1 blk.sch} inst=3 files=tb~.sch]
    xschem go_back 0
    check "C2 THE NEXT ACTION after Cancel, back up (Ctrl-e): the bench with its edit and its mark" \
        [state R1] [list {0 tb.sch} has=0 mod=1 files=tb~.sch]
    down x1
    set asked [file_menu {Clear Schematic} no]
    check "C3 answered No: an empty untitled sheet at the top level; the bench's edits were dropped by the\
           answer and their autosave file is gone; the bench's file is as it was" \
        [list $asked untitled=[untitled] level=[xschem get currsch] inst=[xschem get instances] files=[baks] \
              bench-as-it-was=[expr {[rbin $TB] eq $::FILE0}]] \
        [list save untitled=1 level=0 inst=0 files= bench-as-it-was=1]
    set ::ANSWER cancel
    set asked [file_open {} $TB]
    check "C4 THE NEXT ACTION, File > Open of the bench: the bench as saved, nothing asked or offered" \
        [list $asked boxes=[llength $::BOXES] {*}[state R1]] [list dialog boxes=0 {0 tb.sch} has=1 mod=0 files=]
    down x1
    reset ; set ::SAVES {{}}
    set r [hierarchy_ask quit]
    check "C4b and down into the block again: nothing of the bench that the clear's No dropped is counted: a Quit\
           asks nothing" \
        [list $::ASKS [xschem get hierarchy_modified] [xschem get unsaved_levels] [at]] [list {} 0 {} {1 blk.sch}]
    fresh ; del R1 ; down x1
    set asked [file_menu {Clear Schematic} yes]
    check "C5 answered Yes: the bench is saved without R1 (V1 there), then the empty sheet; no autosave file" \
        [list $asked untitled=[untitled] files=[baks] saved-has-R1=[saved_has $TB R1] saved-has-V1=[saved_has $TB V1]] \
        [list save untitled=1 files= saved-has-R1=0 saved-has-V1=1]
    fresh ; del R1 ; down x1
    set asked [ctrl_key 110 {{}}]
    check "C6 Ctrl-n inside the block, Cancel at the bench's question: all as it was" \
        [list $asked [at] files=[baks]] [list save {1 blk.sch} files=tb~.sch]
    set asked [ctrl_key 110 no]
    check "C7 Ctrl-n answered No: the empty sheet, the bench's autosave file gone, its file as it was" \
        [list $asked untitled=[untitled] files=[baks] bench-as-it-was=[expr {[rbin $TB] eq $::FILE0}]] \
        [list save untitled=1 files= bench-as-it-was=1]
    fresh ; del R1 ; down x1
    set asked [file_menu {Clear Symbol} {{}}]
    check "C8 File > Clear Symbol inside the block, Cancel at the bench's question: all as it was" \
        [list $asked [at] files=[baks]] [list save {1 blk.sch} files=tb~.sch]
    # the block edited too: the bench's question first, then `save file?`
    fresh ; del R1 ; down x1 ; del R1
    set asked [file_menu {Clear Schematic} {no {}}]
    check "C9 the block edited too: the bench's question (No), then `save file?` for the block (Cancel): nothing\
           is cleared, saved or removed" \
        [list $asked [lindex $::QTEXT 1] {*}[state R1] bench-as-it-was=[expr {[rbin $TB] eq $::FILE0}]] \
        [list {save save} {save file?} {1 blk.sch} has=0 mod=1 "files=blk~.sch tb~.sch" bench-as-it-was=1]
    xschem undo
    check "C9b THE NEXT ACTION after that Cancel, u: the device deleted in the block is back (the undo list of\
           the sheet on screen is as it was)" [list [at] has=[has R1]] [list {1 blk.sch} has=1]
    # two levels down
    check "C10 two levels down, the bench and the block between edited (the rows below stand on it)" \
        [two_down] [list {2 blk.sch} mod=0 "files=mid~.sch tb2~.sch"]
    set asked [file_menu {Clear Schematic} {no {}}]
    check "C11 File > Clear Schematic two levels down: a question for each edited sheet above, the nearer one\
           first; No, then Cancel: nothing is cleared, the window is where it was, both autosave files are there" \
        [list $asked [string match {Schematic "mid.sch"*} [lindex $::QTEXT 0]] [string match {Schematic "tb2.sch"*} [lindex $::QTEXT 1]] \
              [at] files=[baks]] \
        [list {save save} 1 1 {2 blk.sch} "files=mid~.sch tb2~.sch"]
    set asked [file_menu {Clear Schematic} {yes no}]
    check "C12 the same answered Yes for the block between and No for the bench: the block between is saved with\
           its edit, the bench's file is as it was, the empty sheet comes, no autosave file is left" \
        [list $asked untitled=[untitled] level=[xschem get currsch] files=[baks] mid-saved-has-R2=[saved_has $MID R2] \
              bench-as-it-was=[expr {[rbin $TB2] eq $::TB20}]] \
        [list {save save} untitled=1 level=0 files= mid-saved-has-R2=0 bench-as-it-was=1]
    two_down
    set asked [ctrl_key 110 {{}}]
    check "C13 Ctrl-n two levels down, Cancel at the first question: all as it was" \
        [list $asked [at] files=[baks]] [list save {2 blk.sch} "files=mid~.sch tb2~.sch"]
    set asked [ctrl_key 110 {no no}]
    check "C14 Ctrl-n two levels down, No and No: the empty sheet, both autosave files gone, both files as they were" \
        [list $asked untitled=[untitled] files=[baks] [expr {[rbin $TB2] eq $::TB20}] [expr {[rbin $MID] eq $::MID0}]] \
        [list {save save} untitled=1 files= 1 1]
    # what asks nothing more, as before
    fresh ; del R1 ; down x1
    reset ; set ::SAVES {{}}
    xschem clear schematic
    check "C15 a SCRIPT's `xschem clear schematic` inside the block asks nothing, as it always did" \
        [list $::ASKS untitled=[untitled]] [list {} untitled=1]
    fresh ; del R1 ; down x1
    set asked [typed [list xschem clear schematic] {{}}]
    check "C16 a typed `xschem clear schematic` inside the block is asked about the bench above, as the menu entry\
           is (since issue 2029; it asked nothing); Cancel: nothing is cleared" \
        [list $asked untitled=[untitled] [at] files=[baks]] [list save untitled=0 {1 blk.sch} files=tb~.sch]
    fresh ; del R1 ; down x1
    reset ; set ::SAVES {{}}
    xschem clear force
    check "C17 `xschem clear force` asks nothing" [list $::ASKS untitled=[untitled]] [list {} untitled=1]
    # the key with the answer that makes the walk save
    fresh ; del R1 ; down x1
    set asked [ctrl_key 110 yes]
    check "C21 Ctrl-n inside the block answered Yes: the walk from inside the key's handler saves the bench\
           (without R1) and the empty sheet comes; the window is not left marked busy" \
        [list $asked untitled=[untitled] files=[baks] saved-has-R1=[saved_has $TB R1] busy=[xschem get semaphore]] \
        [list save untitled=1 files= saved-has-R1=0 busy=0]
    two_down
    set asked [ctrl_key 110 {yes yes}]
    check "C22 Ctrl-n two levels down, Yes and Yes: both sheets above are saved with their edits" \
        [list $asked untitled=[untitled] files=[baks] mid-saved-has-R2=[saved_has $MID R2] bench-saved-has-R1=[saved_has $TB2 R1] \
              busy=[xschem get semaphore]] \
        [list {save save} untitled=1 files= mid-saved-has-R2=0 bench-saved-has-R1=0 busy=0]
    fresh ; del R1
    set asked [file_menu {Clear Schematic} {{}}]
    check "C18 at the top level File > Clear Schematic asks `save file?` once, as before; Cancel clears nothing" \
        [list $asked [lindex $::QTEXT 0] {*}[state R1]] [list save {save file?} {0 tb.sch} has=0 mod=1 files=tb~.sch]
    # Highlight > Swap compare schematics loads over the window too
    proc menu_entry {label} {
        set mb [xschem get top_path].menubar
        foreach m [winfo children $mb] {
            if {[winfo class $m] ne {Menu}} continue
            if {![catch {$m index $label} i] && $i ne {none} && ![catch {$m entrycget $i -label} l] && $l eq $label} { return [list $m $i] }
        }
        return {}
    }
    fresh ; del R1 ; down x1
    xschem compare_schematics $OTHER
    set e [menu_entry {Swap compare schematics}]
    reset ; set ::SAVES {{}}
    if {$e ne {}} { catch {[lindex $e 0] invoke [lindex $e 1]} }
    check "C20 Highlight > Swap compare schematics inside the block below the edited bench: the bench's question;\
           Cancel: nothing is loaded, the window is still in the block, the bench's autosave file is there" \
        [list found=[expr {$e ne {}}] $::ASKS [at] files=[baks]] [list found=1 save {1 blk.sch} files=tb~.sch]
    catch {xschem compare_schematics {}}
    fresh ; down x1
    set asked [file_menu {Clear Schematic} {{}}]
    check "C19 inside the block with no edit above: nothing is asked, the empty sheet comes" \
        [list $asked untitled=[untitled]] [list {} untitled=1]
}
} else {
    puts "skip: C0-C19 the questions before a clear are asked only with a display"
}

# ---------------------------------------------------------------------------
# X -- the product's own boxes, and a line typed in the Command window
# ---------------------------------------------------------------------------
if {$GUI} {
group X {
    fresh ; del R1
    press Cancel
    real_boxes { set how [ciw_type "xschem load -inplace $OTHER"] }
    check "X1 `xschem load -inplace <other>` TYPED IN THE COMMAND WINDOW over the edited bench: the product's own\
           `save file?` box comes; Cancel pressed with a click: the bench, its edit and its file are as they were" \
        [list [string match typed* $how] $::PRESSED [lindex $::BOXSAID 0] {*}[state R1]] \
        [list 1 {{Ask Save:Cancel}} {save file?} {0 tb.sch} has=0 mod=1 files=tb~.sch]
    press No
    real_boxes { set how [ciw_type "xschem load -inplace $OTHER"] }
    check "X2 the same, No pressed: the other sheet is in the window and the autosave file of the edits is gone" \
        [list $::PRESSED [at] files=[baks]] [list {{Ask Save:No}} {0 other.sch} files=]
    fresh ; del R1 ; xschem set readonly 1
    press Cancel
    set ::PICK $OTHER
    real_boxes { set m [xschem get top_path].menubar.file ; catch {$m invoke [$m index Open]} }
    check "X3 the product's own box on a read-only sheet with edits at File > Open: its title and its words, Cancel\
           pressed with a click: all as it was" \
        [list $::PRESSED [string match {'tb.sch' is read-only in this window and holds unsaved edits.*File > Save as*} [lindex $::BOXSAID 0]] \
              ro=[xschem get readonly] {*}[state R1]] \
        [list {{Read-only sheet with edits:Cancel}} 1 ro=1 {0 tb.sch} has=0 mod=1 files=tb~.sch]
    xschem set readonly 0
    fresh ; del R1 ; down x1
    press Cancel
    real_boxes { set m [xschem get top_path].menubar.file ; catch {$m invoke [$m index {Clear Schematic}]} }
    check "X4 the product's own question about the bench at File > Clear Schematic inside the block, Cancel pressed\
           with a click: all as it was" \
        [list $::PRESSED [string match {Schematic "tb.sch" has unsaved changes.*} [lindex $::BOXSAID 0]] [at] files=[baks]] \
        [list {{Ask Save:Cancel}} 1 {1 blk.sch} files=tb~.sch]
}
} else {
    puts "skip: X1-X4 the product's own boxes and the Command window need a display"
}

# ---------------------------------------------------------------------------
# D -- the door's words
# ---------------------------------------------------------------------------
set OPENQ {Schematic "tb.sch" has unsaved changes.  Save changes before another sheet is opened in this window?}
set CLEARQ {Schematic "tb.sch" has unsaved changes.  Save changes before the window is cleared?}
set STOPTAIL { 'tb.sch', a sheet above the one on screen, was answered Yes and its file cannot be written. Go up to it (Ctrl-e), then File > Save as; or answer No for it.}
if {$GUI} {
group D {
    fresh ; del R1 ; down x1
    file_menu {Clear Schematic} {{}}
    check "D1 File > Clear Schematic inside the block: the question about the bench reads for a clear" [qtext 0] $CLEARQ
    ctrl_key 110 {{}}
    check "D2 Ctrl-n: the same words" [qtext 0] $CLEARQ
    file_menu {Clear Symbol} {{}}
    check "D3 File > Clear Symbol: the same words" [qtext 0] $CLEARQ
    typed [list xschem load $OTHER] {{}}
    check "D4 a typed `xschem load <other>`: the open's words" [qtext 0] $OPENQ
    reset ; set ::SAVES {{}} ; set ::PICK $OTHER
    xschem callback .drw 2 400 300 111 0 0 4
    check "D5 Ctrl-o: the open's words" [qtext 0] $OPENQ
    xschem compare_schematics $OTHER
    set e [menu_entry {Swap compare schematics}]
    reset ; set ::SAVES {{}}
    if {$e ne {}} { catch {[lindex $e 0] invoke [lindex $e 1]} }
    check "D6 Highlight > Swap compare schematics: the open's words" [qtext 0] $OPENQ
    catch {xschem compare_schematics {}}
    check "D7 and after all those Cancels everything is as it was" [list [at] files=[baks]] [list {1 blk.sch} files=tb~.sch]
    # a close of this tab still reads as a close (the close's own callers hand `close`)
    reset ; set ::SAVES {{}}
    set r [hierarchy_ask close]
    check "D8 the close's own question is as it was" [list $r [qtext 0]] \
        [list cancel {Schematic "tb.sch" has unsaved changes.  Save changes before closing?}]
    reset ; set ::SAVES {{}}
    set r [hierarchy_ask quit]
    check "D9 and Quit's" [list $r [qtext 0]] [list cancel {Schematic "tb.sch" has unsaved changes.  Save changes before quitting?}]
    # a walk that stops says which door stopped, and the cure it names works
    file attributes $TB -permissions 0444
    file attributes $scratch -permissions 0555
    if {[file writable $scratch] || [file writable $TB]} {
        puts "skip: D10-D15 a Yes for the bench whose save cannot be written (this user writes the folder all the same)"
    } else {
        said_in { set asked [file_open yes $OTHER] }
        check "D10 File > Open, Yes for a bench that cannot be written: the Command window says that the OPEN\
               stopped and that nothing was opened; nothing is loaded, the window is in the block" \
            [list [lindex $::SAID 0] [at] files=[baks]] \
            [list "Open: stopped before anything was opened or dropped.$STOPTAIL" {1 blk.sch} files=tb~.sch]
        said_in { set asked [file_menu {Clear Schematic} yes] }
        check "D11 File > Clear Schematic, the same: the CLEAR stopped, nothing was cleared" \
            [list [lindex $::SAID 0] [at] inst=[xschem get instances] files=[baks]] \
            [list "Clear: stopped before anything was cleared or dropped.$STOPTAIL" {1 blk.sch} inst=3 files=tb~.sch]
        said_in { set asked [ctrl_key 110 yes] }
        check "D12 Ctrl-n, the same; the window is not left marked busy" \
            [list [lindex $::SAID 0] [at] busy=[xschem get semaphore]] \
            [list "Clear: stopped before anything was cleared or dropped.$STOPTAIL" {1 blk.sch} busy=0]
        said_in { hierarchy_carry close [dict create 0 yes file,0 $TB] }
        check "D13 the close's own stop sentence is as it was" [lindex $::SAID 0] \
            "Close: stopped before anything was closed or dropped.$STOPTAIL"
        # THE CURE THE SENTENCE NAMES, followed: up to the bench, then Save as (into a folder that
        # can be written)
        xschem go_back 0
        set kept [file join $::netlist_dir kept_bench.sch]
        file delete -force $kept
        catch {xschem saveas $kept schematic}
        check "D14 the cure followed, `Go up to it (Ctrl-e), then File > Save as`: the bench with its edit is on\
               the disk under the new name (without R1, with V1)" \
            [list [file exists $kept] has-R1=[expr {[file exists $kept] && [saved_has $kept R1]}] \
                  has-V1=[expr {[file exists $kept] && [saved_has $kept V1]}]] [list 1 has-R1=0 has-V1=1]
        file delete -force $kept
        file attributes $scratch -permissions 0755 ; file attributes $TB -permissions 0644
        fresh ; del R1 ; down x1
        file attributes $TB -permissions 0444
        file attributes $scratch -permissions 0555
        set asked [file_open no $OTHER]
        check "D15 the other cure, `or answer No for it`: File > Open again, No: the other sheet is in the window,\
               the bench's file as it was" \
            [list $asked [at] bench-as-it-was=[expr {[rbin $TB] eq $::FILE0}]] [list {save dialog} {0 other.sch} bench-as-it-was=1]
    }
    catch {file attributes $scratch -permissions 0755} ; catch {file attributes $TB -permissions 0644}
    catch {xschem set semaphore 0}
    # the product's own box, with the pointer where the menu entry is pressed
    fresh ; del R1 ; down x1
    set ::PICK $OTHER
    press Cancel
    real_boxes { set m [xschem get top_path].menubar.file ; catch {$m invoke [$m index Open]} }
    check "D16 the product's own question at File > Open inside the block: the open's words, whole, the box and\
           its three buttons inside the screen; Cancel pressed with a click: all as it was" \
        [list $::PRESSED [lindex $::BOXSAID 0] in-view=[lindex $::BOXVIEW 0] [at] files=[baks]] \
        [list {{Ask Save:Cancel}} $OPENQ in-view=1 {1 blk.sch} files=tb~.sch]
    press Cancel
    real_boxes { set m [xschem get top_path].menubar.file ; catch {$m invoke [$m index {Clear Schematic}]} }
    check "D17 the product's own question at File > Clear Schematic: the clear's words, whole, inside the screen" \
        [list $::PRESSED [lindex $::BOXSAID 0] in-view=[lindex $::BOXVIEW 0] [at] files=[baks]] \
        [list {{Ask Save:Cancel}} $CLEARQ in-view=1 {1 blk.sch} files=tb~.sch]
}
} else {
    puts "skip: D1-D17 the doors' questions are asked only with a display"
}

# ---------------------------------------------------------------------------
# N -- the walk from inside a key's handler keeps the window marked busy
# ---------------------------------------------------------------------------
# every tab: can it be brought in front, is it marked busy, does a key reach it (w: the wire command)
proc tabs_alive {} {
    set o {}
    foreach wn [xschem windows] {
        set p [lindex $wn 0]
        catch {xschem new_schematic switch $p}
        set front [expr {[xschem get current_win_path] eq $p}]
        set busy [xschem get semaphore]
        catch {xschem callback $p 6 300 300 0 0 0 0}
        catch {xschem callback $p 2 300 300 119 0 0 0}
        set key [expr {[xschem get last_command] != 0 || ([xschem get ui_state] & 1) != 0}]
        catch {xschem abort_operation} ; catch {xschem abort_operation}
        lappend o "front=$front busy=$busy key=$key"
    }
    return $o
}
proc two_tabs_in_block {} {
    fresh ; del R1
    set ::W0 [xschem get current_win_path]
    reset
    catch {xschem new_schematic create {} $::OTHER}
    catch {xschem new_schematic switch $::W0}
    down x1
    return [list nwin=[llength [xschem windows]] [at]]
}
if {$GUI} {
group N {
    check "N0 the bench edited, a second tab on another sheet, the first tab down in the block (the rows below\
           stand on it)" [two_tabs_in_block] [list nwin=2 {1 blk.sch}]
    file attributes $TB -permissions 0444
    file attributes $scratch -permissions 0555
    if {[file writable $scratch] || [file writable $TB]} {
        puts "skip: N1-N4 a bench that cannot be written (this user writes it all the same)"
    } else {
        press {Yes !tab OK}
        real_boxes { catch {xschem callback .drw 2 400 300 110 0 0 4} }
        set pressed $::PRESSED
        file attributes $scratch -permissions 0755 ; file attributes $TB -permissions 0644
        set alive [tabs_alive]
        check "N1 Ctrl-n in the block, Yes for a bench that cannot be written; while the alert of the save that\
               cannot happen waits (it has no grab) a CLICK ON THE OTHER TAB; then OK. Afterwards NO tab holds a\
               busy mark, each can be brought in front and a key reaches each (the first tab kept its mark for\
               good: no key reached it and it could not be switched to)" \
            [list [lindex $pressed 0] [string match {Alert:click-on-the-other-tab=*} [lindex $pressed 1]] \
                  ok-pressed=[expr {[lsearch -exact $pressed Alert:OK] >= 0}] $alive] \
            [list {Ask Save:Yes} 1 ok-pressed=1 {{front=1 busy=0 key=1} {front=1 busy=0 key=1}}]
        catch {xschem new_schematic switch $::W0}
        check "N2 and nothing was cleared or lost: the first tab is still in the block, the bench's autosave file\
               is there, the bench's file is as it was" \
            [list [at] files=[baks] bench-as-it-was=[expr {[rbin $TB] eq $::FILE0}]] \
            [list {1 blk.sch} files=tb~.sch bench-as-it-was=1]
        catch {xschem set semaphore 0}
        two_tabs_in_block
        file attributes $TB -permissions 0444
        file attributes $scratch -permissions 0555
        press {Yes !goback OK}
        real_boxes { catch {xschem callback .drw 2 400 300 110 0 0 4} }
        set pressed $::PRESSED
        file attributes $scratch -permissions 0755 ; file attributes $TB -permissions 0644
        check "N3 the same, and while the alert waits `xschem go_back` run from the event loop (as a typed line\
               is): REFUSED, the window does not move; only the walk's own way up passes under the mark" \
            [list [lindex $pressed 1] [at] busy=[xschem get semaphore]] \
            [list {Alert:go_back-typed:level-1-to-1} {1 blk.sch} busy=0]
        catch {xschem set semaphore 0}
        two_tabs_in_block
        press {!tab Cancel}
        real_boxes { catch {xschem callback .drw 2 400 300 110 0 0 4} }
        check "N4 a click on the other tab while the QUESTION waits (it has a grab), then Cancel: all as it was,\
               no tab marked busy" \
            [list [at] files=[baks] [tabs_alive]] \
            [list {1 blk.sch} files=tb~.sch {{front=1 busy=0 key=1} {front=1 busy=0 key=1}}]
    }
    catch {file attributes $scratch -permissions 0755} ; catch {file attributes $TB -permissions 0644}
    catch {xschem set semaphore 0}
}
} else {
    puts "skip: N0-N4 tabs, keys and the product's own boxes need a display"
}

fresh
foreach p {ask_save alert_ load_file_dialog tk_messageBox} {
    catch {rename ::$p {}}
    if {[llength [info commands ::d1994_real_$p]]} { rename ::d1994_real_$p ::$p }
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
