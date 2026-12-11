# test_file_dialog_tilde_names_2191.tcl -- issue 2191 (doc/claude/issues/2191-*.md):
#
#   A FILE WHOSE NAME STARTS WITH `~` NO LONGER KEEPS THE FILE DIALOG AWAY. A folder in view
#   that holds `~x`, or the lock file Word leaves beside an open document (`~$name.docx`):
#   File > Open, Save as and every export dialog raised `user "x" doesn't exist` and no
#   dialog came (the list's names went through `file tail`, which reads `~` as a home
#   folder). The dialog now reads a name of the folder's list as a plain name; a name the
#   designer TYPES with `~` in front is still their home folder (issue 2157).
#
#   T*  the list's names, without a dialog (both arms)
#   D*  the dialogs come up in such a folder, and a name picked from the list is plain.
#       Each dialog is asked as its door asks it: File > Open lists by ending
#       (`*.{sch,sym,tcl}`), Save as and Merge list every file (`*`), an export lists its
#       own ending (`*.png`). So Word's lock file took Save as and Merge away, and a `~`
#       file with a listed ending (`~x.sch`, `~n.png`) took Open and the export's dialog.
#   H*  a name typed with `~` in front is the home folder, as before
#   F*  the Fuzzy and the Search field in such a folder
#
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R12-M-fix.md.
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

set no_recent_files 1
set scratch [test_scratch dialog_tilde_2191]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
set HOME {} ; catch {set HOME [file normalize $::env(HOME)]}
set THROWAWAY [regexp {^xschem-test-home\.} [file tail $HOME]]

# the folder in view: names that start with `~` beside plain ones
set tdir [file join $scratch view]
file mkdir $tdir
set SCH "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}
C {devices/res.sym} 0 0 0 0 {name=R1 value=1k}"
set WORD "~\$name.docx"   ;# the lock file Word leaves beside an open document
proc put {name text} { set f [open [file join $::tdir ./$name] w] ; puts $f $text ; close $f }
put plain.sch $SCH
put plain.png png
put ~x.sch $SCH
put ~x text
put $WORD lock
put ~root $SCH            ;# `~` and the name of a user that is there
put ~ $SCH                ;# a file called `~`
put cell~.sch $SCH        ;# an autosave file: never listed
put ~n.png png
file mkdir [file join $tdir ./~dir]
set f [open [file join $tdir ./~dir in.sch] w] ; puts $f $SCH ; close $f
# a folder with a Word document open in it: the lock file and one more `~` file, plain names beside
set wdir [file join $scratch word] ; file mkdir $wdir
foreach {n t} [list plain.sch $SCH plain.png png $WORD lock ~x text] {
    set f [open [file join $wdir ./$n] w] ; puts $f $t ; close $f
}
set ROOT [expr {![catch {exec id -u} uid] && $uid == 0}]
set udir [file join $scratch dark]   ;# a folder that cannot be read (made by row T5)
proc in_view {name} { return "[string trimright $::tdir /]/$name" }
proc short {a} {
    foreach d [list $::tdir $::wdir] {
        if {[string trimright $a /] eq $d} { return {<in view>} }
        if {[string first $d/ $a] == 0} { return "<in view>/[string range $a [string length $d/] end]" }
    }
    return $a
}

# ---- T: the list's names, without a dialog ---------------------------------------------------
group T {
    set r {}
    foreach n [list ~x $WORD ~x.sch ~root ~ plain.sch cell~.sch a/b~.sym /abs/c~.sch ~u~.sch] {
        lappend r [expr {[catch {is_backup_file $n} a] ? "raised: $a" : $a}]
    }
    check "T1 is_backup_file answers for a name that starts with `~` (`~x`, Word's lock file, `~x.sch`, `~root`, `~`) as for any name, and an autosave name is still one" \
        $r {0 0 0 0 0 0 1 1 1 1}
    check "T2 filter_backup_files keeps the names that start with `~` and drops the autosave name" \
        [expr {[catch {filter_backup_files [list ~x cell~.sch plain.sch $WORD]} a] ? "raised: $a" : $a}] [list ~x plain.sch $WORD]
    set ::file_dialog_globfilter *
    set a [expr {[catch {setglob $tdir} e] ? "raised: $e" : [lsort $::file_dialog_files2]}]
    check "T3 the folder's list (setglob) is made in a folder that holds such files: every name is there, the autosave file is not" \
        $a [lsort [list . .. ~dir plain.sch plain.png ~x.sch ~x $WORD ~root ~ ~n.png]]
    # the Fuzzy field's list, asked without a dialog: a cell, its two autosave files, one more sheet
    set fdir [file join $scratch fuzzy] ; file mkdir $fdir
    foreach n {cell.sch cell~.sch cell~.sym other.sch} { set f [open [file join $fdir $n] w] ; puts $f $SCH ; close $f }
    set ::file_dialog_dir1 $fdir ; set ::file_dialog_ext *
    check "T4 the Fuzzy field's list leaves an autosave file out, as the plain list does (`cel` finds the cell alone)" \
        [expr {[catch {fuzzy_filter_files2 cel} e] ? "raised: $e" : [lsort $::file_dialog_files2]}] {cell.sch}
    if {!$ROOT} {
        file mkdir $udir ; file attributes $udir -permissions 0000
        set ::T_said {}
        set had [llength [info commands ::ciw_echo]]
        if {$had} { rename ::ciw_echo ::t2191_real_ciw_echo }
        proc ::ciw_echo {args} { lappend ::T_said [lindex $args 0] }
        set ::file_dialog_globfilter *
        set a [expr {[catch {setglob $udir} e] ? "raised: $e" : $::file_dialog_files2}]
        # the list made again while the same folder stands (a key in `Search:`): no second sentence
        catch {setglob $udir} ; catch {setglob $udir}
        set said1 $::T_said
        # another folder, then this one again: it is met anew and said anew
        catch {setglob $tdir} ; catch {setglob $udir}
        set said2 [llength $::T_said]
        rename ::ciw_echo {} ; if {$had} { rename ::t2191_real_ciw_echo ::ciw_echo }
        check "T5 the list of a folder that cannot be read is empty, nothing is raised, and one sentence says it in the Command window: once while that folder stands (the list made again twice), and again when the folder is met again" \
            [list $a $said1 $said2] [list {} [list "The folder $udir cannot be read: its list is empty. Choose another folder (file dialog)"] 2]
    } else {
        puts "skip: T5 a folder without the right to read stops nobody who runs as root"
    }
}

# ---- the dialog, driven as a hand does -------------------------------------------------------
# dlg <kind> <a name the list must hold before the hand acts> <what the hand does> [folder]:
# {outcome, what the dialog answered, the notes of the hand}. The dialog is asked with the
# title and the list's pattern its door gives it (open: ask_new_file(), actions.c; merge:
# merge_file(), paste.c; save: saveas(); png: print_image(), draw.c). The hand acts once the
# dialog waits with its list filled; a dialog that stays after it is noted and closed with
# Cancel.
proc dlg {kind sentinel body {dir {}}} {
    set ::D_state waiting ; set ::D_n 0 ; set ::D_seen 0 ; set ::D_note {} ; set ::asked {}
    set ::S2191_DIR [expr {$dir eq {} ? $::tdir : $dir}]
    # each call has its own hand: the poll of a dialog that never came (the code before the
    # cure raises before the event loop turns) must not act in a later dialog
    set tok [incr ::D_tok]
    after 50 [list dlg_poll $tok $sentinel $body]
    set a {}
    set rc [catch {
        switch -- $kind {
            open  { set a [load_file_dialog {Load file} {*.{sch,sym,tcl}} S2191_DIR] }
            merge { set a [load_file_dialog {Merge file} {*} S2191_DIR] }
            save  { set a [save_file_dialog {Save file} * S2191_DIR] }
            png   { set a [save_file_dialog {Select destination file} *.png S2191_DIR [file join $::S2191_DIR fx.png]] }
        }
    } e]
    set st $::D_state ; set ::D_state over
    if {$rc} {
        # the code before the cure leaves the half-made dialog behind
        catch {xschem preview_window destroy .load.l.paneright.draw {}}
        catch {destroy .load}
        return [list "raised: $e" {} $::D_note]
    }
    if {$st ne {acted}} { return [list "the dialog: $st" {} $::D_note] }
    return [list ok [short $a] $::D_note]
}
proc dlg_poll {tok sentinel body} {
    if {$tok != $::D_tok || $::D_state ne {waiting}} { return }
    if {[winfo exists .load.buttons_bot.ok] && [winfo exists .load.l.paneright.f.list] &&
        [winfo viewable .load.l.paneright.f.list] &&
        [info exists ::file_dialog_files2] && [lsearch -exact $::file_dialog_files2 $sentinel] >= 0 &&
        ([focus -lastfor .load] in {.load.buttons_bot.src .load.buttons_bot.entry} || [incr ::D_seen] > 100)} {
        set ::D_state acted
        if {[catch {uplevel #0 $body} e]} { lappend ::D_note "the hand raised: $e" }
        if {[winfo exists .load]} {
            lappend ::D_note "stays in [short $::file_dialog_dir1]"
            catch {.load.buttons_bot.cancel invoke}
            catch {destroy .load}
        }
        return
    }
    if {[incr ::D_n] < 600} { after 50 [list dlg_poll $tok $sentinel $body] ; return }
    set ::D_state {did not come up}
    catch {destroy .load}
}
# a click on the name `name` of the folder's list, as the mouse makes it
set ::T_ms 1000 ; set ::D_tok 0
proc pick {name} {
    set lb .load.l.paneright.f.list
    set i [lsearch -exact [$lb get 0 end] $name]
    if {$i < 0} { error "the list does not hold $name" }
    $lb see $i ; update idletasks
    lassign [$lb bbox $i] x y w h
    set x [expr {$x + 3}] ; set y [expr {$y + $h / 2}]
    event generate $lb <ButtonPress-1> -x $x -y $y -time [incr ::T_ms 2000]
    event generate $lb <ButtonRelease-1> -x $x -y $y -time [incr ::T_ms 50]
}
# a double click on the name, as the mouse makes it (the dialog may go at the second press)
proc dpick {name} {
    set lb .load.l.paneright.f.list
    set i [lsearch -exact [$lb get 0 end] $name]
    if {$i < 0} { error "the list does not hold $name" }
    $lb see $i ; update idletasks
    lassign [$lb bbox $i] x y w h
    set x [expr {$x + 3}] ; set y [expr {$y + $h / 2}]
    event generate $lb <ButtonPress-1> -x $x -y $y -time [incr ::T_ms 2000]
    event generate $lb <ButtonRelease-1> -x $x -y $y -time [incr ::T_ms 50]
    event generate $lb <ButtonPress-1> -x $x -y $y -time [incr ::T_ms 50]
    catch {event generate $lb <ButtonRelease-1> -x $x -y $y -time [incr ::T_ms 50]}
}
proc field {} { return [.load.buttons_bot.entry get] }
proc type {name} { .load.buttons_bot.entry delete 0 end ; .load.buttons_bot.entry insert 0 $name }
proc ok {} { .load.buttons_bot.ok invoke }

if {$GUI} {
    # a question of the dialog (`Overwrite ...?`) is noted and answered No
    rename ::alert_ ::t2191_real_alert
    proc ::alert_ {args} { lappend ::asked [lindex $args 0] ; return 0 }
    # ---- D: the dialogs come up, and a name picked from the list is plain --------------------
    group D {
        set lst { lappend ::D_note [lsort [.load.l.paneright.f.list get 0 end]] }
        set r [dlg save plain.sch $lst $wdir]
        check "D1 the Save as dialog comes up in a folder with a Word document open in it (the lock file `~\$name.docx`): the list shows every file" \
            $r [list ok {} [list [lsort [list . .. plain.sch plain.png $WORD ~x]] {stays in <in view>}]]
        set r [dlg merge plain.sch $lst $wdir]
        check "D1b the dialog of File > Merge comes up there too" \
            $r [list ok {} [list [lsort [list . .. plain.sch plain.png $WORD ~x]] {stays in <in view>}]]
        set r [dlg open plain.sch $lst $wdir]
        check "D1c File > Open's dialog there, as before: it lists by ending, Word's file is not in its list" \
            $r [list ok {} [list [lsort [list . .. plain.sch]] {stays in <in view>}]]
        set r [dlg open plain.sch $lst]
        check "D2 File > Open's dialog comes up in a folder that holds `~x.sch`: the list shows it (and not the autosave file `cell~.sch`)" \
            $r [list ok {} [list [lsort [list . .. ~dir plain.sch ~x.sch]] {stays in <in view>}]]
        set r [dlg png plain.png $lst]
        check "D3 an export's dialog (`PNG Export`: the names that end in .png) comes up in a folder that holds `~n.png`" \
            $r [list ok {} [list [lsort [list . .. ~dir plain.png ~n.png]] {stays in <in view>}]]
        set r [dlg merge plain.sch $lst]
        check "D3b Merge in the folder that holds `~x`, Word's lock file, `~root` and `~`: every name is listed" \
            $r [list ok {} [list [lsort [list . .. ~dir plain.sch plain.png ~x.sch ~x $WORD ~root ~ ~n.png]] {stays in <in view>}]]
        set r [dlg open plain.sch { pick ~x.sch ; lappend ::D_note [field] ; ok }]
        check "D4 File > Open: a click on `~x.sch` in the list puts that name in the File field, and OK opens that file of the folder in view" \
            $r [list ok {<in view>/~x.sch} {~x.sch}]
        set r [dlg merge plain.sch { pick ~root ; lappend ::D_note [field] ; ok }]
        check "D5 a click on the file `~root` (`~` and the name of a user that is there) and OK: that file of the folder in view, not the user's home folder" \
            $r [list ok {<in view>/~root} {~root}]
        set r [dlg merge plain.sch { pick ~ ; lappend ::D_note [field] ; ok }]
        check "D6 a click on the file called `~` and OK: that file, not the home folder" \
            $r [list ok {<in view>/~} {~}]
        set r [dlg open plain.sch { pick ~x.sch ; .load.buttons_bot.entry icursor end ; file_dialog_entry_enter }]
        check "D7 Return in the File field after such a click opens the file too" \
            $r [list ok {<in view>/~x.sch} {}]
        set r [dlg open plain.sch { dpick ~x.sch }]
        check "D7b and so does a double click on it" $r [list ok {<in view>/~x.sch} {}]
        set ::file_dialog_others {}
        set r [dlg merge plain.sch {
            pick plain.sch
            set lb .load.l.paneright.f.list
            $lb selection set [lsearch -exact [$lb get 0 end] ~root]
            file_dialog_right_listboxselect 1
            lappend ::D_note [lmap f $::file_dialog_others {short $f}]
            ok
        }]
        check "D8 two names selected, the second one `~root`: the second file is the one of the folder in view" \
            $r [list ok {<in view>/plain.sch} [list [list {<in view>/~root}]]]
        set ::file_dialog_others {}
        set r [dlg save plain.sch { pick ~x ; lappend ::D_note [field] ; ok }]
        check "D9 Save as: a click on `~x` and OK asks about that file of the folder in view (the question is answered No: nothing is answered)" \
            [list $r $::asked] [list [list ok {} {~x}] [list "Overwrite $tdir/~x?"]]
    }

    # ---- H: a name typed with `~` in front is the home folder, as before ---------------------
    group H {
        if {$THROWAWAY} {
            set r [dlg save plain.sch { type ~/sub2191/t.png ; ok }]
            check "H1 `~/sub2191/t.png` typed and OK in such a folder: the file under the home folder, as before (issue 2157)" \
                $r [list ok [file join $HOME sub2191 t.png] {}]
            set r [dlg merge plain.sch { type ~ ; ok ; lappend ::D_note [expr {[winfo exists .load] ? $::file_dialog_dir1 : {closed}}] }]
            check "H2 `~` typed and OK, in a folder that holds a file called `~`: the dialog goes into the home folder and stays, as before" \
                $r [list ok {} [list $HOME "stays in $HOME"]]
            set r [dlg merge plain.sch {
                pick ~ ; .load.buttons.up invoke ; type ~ ; ok
                lappend ::D_note [expr {[winfo exists .load] ? $::file_dialog_dir1 : {closed}}]
            }]
            check "H3 after a click on the file `~` the list is made again (Up): `~` typed then is the home folder" \
                $r [list ok {} [list $HOME "stays in $HOME"]]
        } else {
            puts "skip: H1 H2 H3 a name typed with `~` reads the home folder: asked only in a throwaway home"
        }
        if {![catch {file normalize ~root} rh]} {
            set r [dlg save plain.sch { type ~root/t2191.png ; ok }]
            check "H4 `~root/t2191.png` typed and OK, in a folder that holds a file `~root`: a file under that user's home folder, as before" \
                $r [list ok [file join $rh t2191.png] {}]
        } else {
            puts "skip: H4 this system has no user root"
        }
    }

    # ---- F: the Fuzzy field ---------------------------------------------------------------------
    group F {
        set r [dlg png plain.png {
            .load.buttons_bot.fzf insert 0 n
            lappend ::D_note [expr {[catch {fuzzy_filter_files2 [.load.buttons_bot.fzf get]} e] ? "raised: $e" : [lsort $::file_dialog_files2]}]
        }]
        check "F1 a letter typed in the Fuzzy field of an export's dialog in such a folder: the list holds the names that match, `~n.png` among them" \
            $r [list ok {} [list [lsort [list plain.png ~n.png]] {stays in <in view>}]]
        set r [dlg open plain.sch {
            .load.buttons_bot.fzf insert 0 in
            lappend ::D_note [expr {[catch {fuzzy_filter_files2 [.load.buttons_bot.fzf get]} e] ? "raised: $e" : [lsort $::file_dialog_files2]}]
        }]
        check "F2 a file inside a folder called `~dir` is found by the Fuzzy field under that folder's name" \
            [list [lindex $r 0] [expr {[lsearch -exact [lindex $r 2 0] ~dir/in.sch] >= 0}]] {ok 1}
        # the Search field emptied: what the key's release runs
        set r [dlg open plain.sch {
            .load.buttons_bot.src delete 0 end
            uplevel #0 [bind .load.buttons_bot.src <KeyRelease>]
            lappend ::D_note [lsort [.load.l.paneright.f.list get 0 end]]
        } $wdir]
        check "F3 the Search field emptied in File > Open's dialog, in the folder with Word's lock file: the list shows every file" \
            $r [list ok {} [list [lsort [list . .. plain.sch plain.png $WORD ~x]] {stays in <in view>}]]
    }
    # ---- U: a folder that cannot be read ----------------------------------------------------------
    group U {
        if {!$ROOT} {
            set r [dlg open plain.sch { type $::udir ; file_dialog_entry_enter ; lappend ::D_note [.load.l.paneright.f.list get 0 end] }]
            check "U1 a folder that cannot be read, typed in the File field and Return: the dialog goes there with an empty list and no error box" \
                $r [list ok {} [list {} "stays in $udir"]]
        } else {
            puts "skip: U1 a folder without the right to read stops nobody who runs as root"
        }
    }
    rename ::alert_ {} ; rename ::t2191_real_alert ::alert_
} else {
    puts "skip: D1 to D9, H1 to H4, F1 to F3, U1 the file dialog needs a display"
}
catch {file attributes $udir -permissions 0755}

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
