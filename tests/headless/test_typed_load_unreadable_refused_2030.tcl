# test_typed_load_unreadable_refused_2030.tcl -- issue 2030: a typed load of a file that is
# there and cannot be read gave an empty sheet under its name
# (doc/claude/issues/2030-*.md).
#
#   L*  a load a person typed (`-inplace` in the Command window, a plain load in the Execute
#       TCL dialog, a helper typed by name) of a file that is there and cannot be read: refused
#       with the sentence of File > Open, before any question; the sheet, its edits, its undo
#       list and its autosave file stay. A new name (a link that leads nowhere included) still
#       starts a cell; a script's load and a session started with --pipe are as they were
#   G*  `xschem load -gui` of a name that cannot be opened (a recent-file entry, a plain load
#       typed in the Command window): the same sentence in the place of `Unable to open file`
#   X*  the product's own alert answered with a generated click
#
# Rows read what a user has after the refusal and after the NEXT action: the sheet (is the
# device on it), the mark, the FILES beside the cell from disk.
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R10-B-fix.md.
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
set no_recent_files 1 ; set ::update_recent_files 0
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch typed_load_unreadable_2030]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
set ::litter0 [file exists [file join [test_startup_dir] untitled~.sch]]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
proc wbin {p t} { set f [open $p w]; fconfigure $f -translation binary; puts -nonewline $f $t; close $f }

# THE FIXTURE, in the scratch folder: tb (V1, R1, x1 of blk), blk (R1), other (R7), a folder
# under a sheet's name, a link that leads nowhere.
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
wfile [file join $scratch tb.sch] "$head
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/res} 200 0 0 0 {name=R1 value=1k}
C {colib/blk.sym} 500 0 0 0 {name=x1}"
file mkdir [file join $scratch adir.sch]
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
set TB     [file join $scratch tb.sch]
set OTHER  [file join $scratch other.sch]
set ADIR   [file join $scratch adir.sch]
set NOSUCH [file join $scratch nosuch_2030.sch]
set DANGLE [file join $scratch dangling_2030.sch]
# a link that leads nowhere: made to a file that is then taken away
catch {
    wfile [file join $scratch nowhere_2030.sch] x
    file link -symbolic $DANGLE [file join $scratch nowhere_2030.sch]
    file delete -force [file join $scratch nowhere_2030.sch]
}
set ::FILE0 [rbin $TB] ; set ::OTHER0 [rbin $OTHER]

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
    xschem set_modify 0
    xschem clear force
    catch {file attributes $::OTHER -permissions 0644}
    catch {file attributes $::ND -permissions 0755}
    foreach f [glob -nocomplain -directory $::scratch *~*] { file delete -force $f }
    file delete -force $::NOSUCH
    wbin $::TB $::FILE0 ; wbin $::OTHER $::OTHER0
    file mtime $::TB [expr {[clock seconds] - 100}]
    set ::autosave_backup 1
    if {$sheet eq {}} { set sheet $::TB }
    xschem load $sheet
    xschem unselect_all
    return [at]
}
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc down {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem descend ; xschem unselect_all ; return [at] }
proc state {nm} { list [at] has=[has $nm] mod=[xschem get modified] files=[baks] }

# THE STAND-INS FOR THE BOXES: `save file?` (answers in turn from ::SAVES: yes, no, {} for
# Cancel), alert_ (its text is noted), the file dialog, tk_messageBox: each notes that it was asked.
set ::ASKS {} ; set ::SAVES {} ; set ::BOXES {} ; set ::ANSWER cancel ; set ::ALERTS {} ; set ::PICK {}
foreach p {ask_save alert_ load_file_dialog tk_messageBox} {
    if {[llength [info commands ::$p]]} { rename ::$p ::d2030_real_$p }
}
proc ask_save {args} {
    lappend ::ASKS save
    set a [lindex $::SAVES 0]
    set ::SAVES [lrange $::SAVES 1 end]
    return $a
}
proc alert_ {args} { lappend ::ALERTS [lindex $args 0] ; return 1 }
proc load_file_dialog {args} { lappend ::ASKS dialog ; return $::PICK }
proc tk_messageBox {args} {
    set m {} ; catch { set m [dict get $args -message] }
    lappend ::ASKS box ; lappend ::BOXES $m
    return $::ANSWER
}
proc reset {} { set ::ASKS {} ; set ::BOXES {} ; set ::ALERTS {} ; set ::load_refused_said {} }
# the one alert's text, on one line
proc alert1 {} { string map [list "\n\n" { } "\n" { }] [lindex $::ALERTS 0] }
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
# can this user be kept from reading a file (root reads it all the same)
proc can_lock {} {
    file attributes $::OTHER -permissions 0000
    set r [expr {![file readable $::OTHER]}]
    file attributes $::OTHER -permissions 0644
    return $r
}
proc lock {} { file attributes $::OTHER -permissions 0000 }
proc ::helper_2030 {f} { xschem load $f }
proc unread {f} { return "Open: the file cannot be read: $f Nothing was opened. The sheet in the window is as it was.\
 To open it: make the file and the folders of its path readable (their permissions), then open it again." }
set UNREAD [unread $OTHER]
set ISDIR "Open: this is a folder, not a sheet: $ADIR Nothing was opened. The sheet in the window is as it was."
# a sheet inside a folder that cannot be searched
set ND [file join $scratch nd_2030] ; set NDF [file join $ND in.sch]
file mkdir $ND ; wfile $NDF "$head\nC {devices/res} 100 0 0 0 {name=R9 value=9k}"
set NOFILE "Open: there is no such file: $NOSUCH Nothing was opened. The sheet in the window is as it was.\
 To make a new cell: File > Clear Schematic, then File > Save as."

# ---------------------------------------------------------------------------
# L -- a load a person typed
# ---------------------------------------------------------------------------
if {$GUI && [can_lock]} {
group L {
    fresh ; del R1 ; lock
    set asked [typed [list xschem load -inplace $OTHER] no]
    check "L1 `xschem load -inplace <file>` TYPED over the edited bench, the file there and not readable: REFUSED\
           before any question, ONE alert, and the bench, its edit, its mark and its autosave file are as they\
           were (asked `save file?`, and after No an empty sheet under the file's name came, with no alert)" \
        [list $asked alerts=[llength $::ALERTS] {*}[state R1]] [list {} alerts=1 {0 tb.sch} has=0 mod=1 files=tb~.sch]
    check "L2 the sentence is File > Open's, with the cure of the case" [alert1] $UNREAD
    xschem undo
    check "L3 THE NEXT ACTION, u: the deleted device is back (the undo list is as it was)" [has R1] 1
    fresh ; del R1 ; lock
    set asked [typed [list xschem load $OTHER] no]
    check "L4 a plain `xschem load <file>` typed (the Execute TCL dialog): refused in the same way" \
        [list $asked [expr {[alert1] eq $UNREAD}] {*}[state R1]] [list {} 1 {0 tb.sch} has=0 mod=1 files=tb~.sch]
    set asked [typed [list helper_2030 $OTHER] no]
    check "L5 a helper typed by name that loads the file: refused in the same way" \
        [list $asked alerts=[llength $::ALERTS] {*}[state R1]] [list {} alerts=1 {0 tb.sch} has=0 mod=1 files=tb~.sch]
    fresh ; lock
    set asked [typed [list xschem load -inplace $OTHER] {}]
    check "L6 over a bench with no edit: refused, and the bench is still in the window" \
        [list $asked alerts=[llength $::ALERTS] [at] has=[has R1]] [list {} alerts=1 {0 tb.sch} has=1]
    fresh ; del R1
    set asked [typed [list xschem load -inplace $ADIR] no]
    check "L7 a FOLDER under the name: refused, with a sentence of its own (it said that the file cannot be read and\
           named its permissions)" \
        [list $asked alerts=[llength $::ALERTS] [alert1] {*}[state R1]] \
        [list {} alerts=1 $ISDIR {0 tb.sch} has=0 mod=1 files=tb~.sch]
    fresh ; del R1
    file attributes $ND -permissions 0000
    if {[file exists $NDF]} {
        puts "skip: L7b a sheet in a folder that cannot be searched (this user reaches it all the same)"
    } else {
        set asked [typed [list xschem load -inplace $NDF] no]
        check "L7b A SHEET IN A FOLDER THAT CANNOT BE SEARCHED is there and cannot be read: refused before any question,\
               with the sentence (it was asked `save file?` and then gave an empty sheet under the name, nothing said)" \
            [list $asked alerts=[llength $::ALERTS] [expr {[alert1] eq [unread $NDF]}] {*}[state R1]] \
            [list {} alerts=1 1 {0 tb.sch} has=0 mod=1 files=tb~.sch]
        file attributes $ND -permissions 0755
        set asked [typed [list xschem load -inplace $NDF] no]
        check "L7c THE CURE THE SENTENCE NAMES, followed: the folder made readable, the same line typed again: `save file?`\
               (No), and the sheet opens" \
            [list $asked alerts=[llength $::ALERTS] [at] has-R9=[has R9]] [list save alerts=0 {0 in.sch} has-R9=1]
    }
    file attributes $ND -permissions 0755
    fresh ; del R1 ; down x1 ; lock
    set asked [typed [list xschem load -inplace $OTHER] {no no}]
    check "L8 inside a block below the edited bench: refused before the questions about the bench; the window is\
           still in the block and the bench's autosave file is there" \
        [list $asked alerts=[llength $::ALERTS] [at] files=[baks]] [list {} alerts=1 {1 blk.sch} files=tb~.sch]
    # what still starts a cell, and what is as it was
    fresh ; del R1
    set asked [typed [list xschem load -inplace $NOSUCH] no]
    check "L9 a typed load of a NEW NAME still starts a cell: asked `save file?` (No), an empty sheet under the\
           name, no alert; the bench's autosave file stays (no sheet was loaded)" \
        [list $asked alerts=[llength $::ALERTS] [at] instances=[xschem get instances] files=[baks]] \
        [list save alerts=0 {0 nosuch_2030.sch} instances=0 files=tb~.sch]
    if {![catch {file type $DANGLE} ty] && $ty eq {link} && ![file exists $DANGLE]} {
        fresh ; del R1
        set asked [typed [list xschem load -inplace $DANGLE] no]
        check "L10 a LINK THAT LEADS NOWHERE is a new name: an empty sheet under it, no alert, as before" \
            [list $asked alerts=[llength $::ALERTS] [at] instances=[xschem get instances]] \
            [list save alerts=0 {0 dangling_2030.sch} instances=0]
    } else {
        puts "skip: L10 no symbolic link could be made in the scratch folder"
    }
    fresh ; del R1
    set asked [typed [list xschem load -inplace $OTHER] no]
    check "L11 (guard) a file that CAN be read loads as it did: asked `save file?`, then the sheet" \
        [list $asked alerts=[llength $::ALERTS] [at] has-R7=[has R7]] [list save alerts=0 {0 other.sch} has-R7=1]
    fresh ; lock
    set asked [typed [list xschem load $OTHER] {} 1]
    check "L12 typed in a session started with --pipe: as a script's, an empty sheet under the name, no alert" \
        [list $asked alerts=[llength $::ALERTS] [at] instances=[xschem get instances]] [list {} alerts=0 {0 other.sch} instances=0]
}
} else {
    puts "skip: L1-L12 a typed load is told from a script only with a display, and the file must be kept from this user"
}
if {[can_lock]} {
group Ls {
    fresh ; lock
    reset
    xschem load $OTHER
    check "L13 a SCRIPT's `xschem load` of a file that is there and cannot be read is as it was: an empty sheet under\
           its name, no alert" \
        [list alerts=[llength $::ALERTS] [at] instances=[xschem get instances]] [list alerts=0 {0 other.sch} instances=0]
    if {!$GUI} {
        fresh ; lock
        set ::ALERTS {}
        set m [typed_mark_on]
        catch {xschem load $OTHER}
        typed_mark_off $m
        check "L14n with no display a load under the typed mark is as a script's" \
            [list alerts=[llength $::ALERTS] [at] instances=[xschem get instances]] [list alerts=0 {0 other.sch} instances=0]
    }
}
} else {
    puts "skip: L13 the file cannot be kept from this user"
}

# ---------------------------------------------------------------------------
# G -- `xschem load -gui` of a name that cannot be opened: a recent-file entry, a plain load
#      typed in the Command window
# ---------------------------------------------------------------------------
if {$GUI} {
group G {
    fresh ; del R1
    set nw [llength [xschem windows]]
    if {[can_lock]} {
        lock
        reset
        set had_rf [info exists tctx::recentfile] ; if {$had_rf} { set rf0 $tctx::recentfile }
        set tctx::recentfile [list $OTHER]
        setup_recent_menu [xschem get top_path]
        set m [xschem get top_path].menubar.file.recent
        catch {$m invoke 0}
        if {$had_rf} { set tctx::recentfile $rf0 } else { unset -nocomplain tctx::recentfile }
        catch {setup_recent_menu [xschem get top_path]}
        check "G1 A RECENT-FILE ENTRY whose file is there and cannot be read: ONE alert with the sentence of File >\
               Open (it said `Unable to open file: <path>`, which names no cure); no tab is made, the bench and its\
               edit are as they were" \
            [list alerts=[llength $::ALERTS] [alert1] made=[expr {[llength [xschem windows]] - $nw}] {*}[state R1]] \
            [list alerts=1 $UNREAD made=0 {0 tb.sch} has=0 mod=1 files=tb~.sch]
        file attributes $OTHER -permissions 0644
    } else {
        puts "skip: G1 the file cannot be kept from this user"
    }
    reset
    xschem load -gui $NOSUCH
    check "G2 `xschem load -gui <name>` (what a plain load typed in the Command window runs) of a name that is not\
           there: the sentence, with the way to a new cell; no tab is made, the bench is as it was" \
        [list alerts=[llength $::ALERTS] [alert1] made=[expr {[llength [xschem windows]] - $nw}] {*}[state R1]] \
        [list alerts=1 $NOFILE made=0 {0 tb.sch} has=0 mod=1 files=tb~.sch]
    reset
    xschem load -gui $OTHER
    check "G3 (guard) `xschem load -gui` of a file that can be read opens it in a new tab, as before" \
        [list alerts=[llength $::ALERTS] made=[expr {[llength [xschem windows]] - $nw}] [at] has-R7=[has R7]] \
        [list alerts=0 made=1 {0 other.sch} has-R7=1]
    one_window
    if {[can_lock]} {
        fresh ; lock
        set nw [llength [xschem windows]]
        reset
        xschem load_new_window $OTHER
        check "G4 `xschem load_new_window <file>` given a file that cannot be read is as it was: it takes no window's\
               sheet; a tab with an empty sheet under the name, no alert" \
            [list alerts=[llength $::ALERTS] made=[expr {[llength [xschem windows]] - $nw}] [at] instances=[xschem get instances]] \
            [list alerts=0 made=1 {0 other.sch} instances=0]
        one_window
        fresh ; xschem set_modify 0 ; xschem clear force ; lock
        set nw [llength [xschem windows]]
        set asked [typed [list xschem load_new_window $OTHER] {}]
        check "G5 `xschem load_new_window <file>` TYPED in an empty untitled window (it loads there through the plain\
               load): refused with the sentence; the window is still the empty untitled sheet, no tab is made" \
            [list $asked [expr {[alert1] eq $UNREAD}] made=[expr {[llength [xschem windows]] - $nw}] \
                  untitled=[string match untitled* [file tail [xschem get schname]]] instances=[xschem get instances]] \
            [list {} 1 made=0 untitled=1 instances=0]
    }
}
} else {
    puts "skip: G1-G5 `xschem load -gui` routes to a tab and alerts only with a display"
}

# ---------------------------------------------------------------------------
# X -- the product's own alert
# ---------------------------------------------------------------------------
proc real_boxes {script} {
    foreach p {ask_save alert_ tk_messageBox} { rename ::$p ::standin_$p ; rename ::d2030_real_$p ::$p }
    set had [info exists ::cli_opt_pipe] ; if {$had} { set p0 $::cli_opt_pipe }
    set ::cli_opt_pipe 0
    set rc [catch {uplevel 1 $script} r o]
    if {$had} { set ::cli_opt_pipe $p0 } else { unset -nocomplain ::cli_opt_pipe }
    foreach p {ask_save alert_ tk_messageBox} { rename ::$p ::d2030_real_$p ; rename ::standin_$p ::$p }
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
            lappend o [string trim [string map [list "\n\n" { } "\n" { }] $t]]
        }
        set o [concat $o [labels_of $c]]
    }
    return $o
}
proc box_in_view {w} {
    set sw [winfo screenwidth $w] ; set sh [winfo screenheight $w]
    foreach c [concat [list $w] [buttons_of $w]] {
        set x [winfo rootx $c] ; set y [winfo rooty $c]
        if {$x < 0 || $y < 0 || $x + [winfo width $c] > $sw || $y + [winfo height $c] > $sh} { return 0 }
    }
    return 1
}
set ::PRESSED {} ; set ::BOXSAID {} ; set ::BOXVIEW {} ; set ::press_left {} ; set ::press_n 0
set ::press_gen 0 ; set ::press_miss 0
proc press_poll {gen} {
    if {$gen != $::press_gen || [incr ::press_n] > 600} return
    after 100 [list press_poll $gen]
    foreach w {.dialog .alert .__tk__messagebox} {
        if {![winfo exists $w] || ![winfo viewable $w]} continue
        set want [lindex $::press_left 0]
        foreach b [buttons_of $w] {
            if {[catch {$b cget -text} t] || $t ne $want} continue
            lappend ::PRESSED "[wm title $w]:$want"
            lappend ::BOXSAID [join [labels_of $w] { }]
            lappend ::BOXVIEW [box_in_view $w]
            set ::press_left [lrange $::press_left 1 end]
            set ::press_miss 0
            event generate $b <Enter>
            event generate $b <ButtonPress-1> -x 5 -y 5
            event generate $b <ButtonRelease-1> -x 5 -y 5
            return
        }
        # a box the row did not expect: after 3 seconds it is noted and given up by its corner
        # (Cancel, or No), so that the row fails with a name and the suite goes on
        if {[incr ::press_miss] > 30} {
            set ::press_miss 0
            lappend ::PRESSED "[wm title $w]:unexpected"
            set cmd [wm protocol $w WM_DELETE_WINDOW]
            if {$cmd eq {}} { destroy $w } else { uplevel #0 $cmd }
        }
        return
    }
}
proc press {answers} {
    set ::PRESSED {} ; set ::BOXSAID {} ; set ::BOXVIEW {} ; set ::press_left $answers ; set ::press_n 0
    set ::press_miss 0
    after 100 [list press_poll [incr ::press_gen]]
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
if {$GUI && [can_lock]} {
group X {
    fresh ; del R1 ; lock
    press OK
    real_boxes { set how [ciw_type "xschem load -inplace {$OTHER}"] }
    check "X1 `xschem load -inplace <file>` TYPED IN THE COMMAND WINDOW, the file there and not readable: the product's\
           own alert with the sentence, inside the screen; OK pressed with a click: the bench, its edit and its\
           autosave file are as they were" \
        [list [string match typed* $how] $::PRESSED [expr {[lindex $::BOXSAID 0] eq $UNREAD}] $::BOXVIEW {*}[state R1]] \
        [list 1 {Alert:OK} 1 1 {0 tb.sch} has=0 mod=1 files=tb~.sch]
    set nw [llength [xschem windows]]
    press OK
    real_boxes { set how [ciw_type "xschem load {$OTHER}"] }
    check "X2 a plain `xschem load <file>` TYPED IN THE COMMAND WINDOW (run there as `load -gui`): the same alert, no\
           tab is made, the bench is as it was" \
        [list [string match typed* $how] $::PRESSED [expr {[lindex $::BOXSAID 0] eq $UNREAD}] made=[expr {[llength [xschem windows]] - $nw}] {*}[state R1]] \
        [list 1 {Alert:OK} 1 made=0 {0 tb.sch} has=0 mod=1 files=tb~.sch]
    incr ::press_gen
}
} else {
    puts "skip: X1-X2 the product's own alert and the Command window need a display"
}

fresh
xschem set_modify 0 ; xschem clear force
foreach p {ask_save alert_ load_file_dialog tk_messageBox} {
    catch {rename ::$p {}}
    if {[llength [info commands ::d2030_real_$p]]} { rename ::d2030_real_$p ::$p }
}
foreach f [glob -nocomplain -directory $scratch *~*] { file delete -force $f }
check "Z1 THIS SUITE LEAVES NO AUTOSAVE FILE OF AN UNTITLED SHEET IN ITS STARTUP FOLDER (one that stood there before is not its own)" \
    [expr {$::litter0 || ![file exists [file join [test_startup_dir] untitled~.sch]]}] 1

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
