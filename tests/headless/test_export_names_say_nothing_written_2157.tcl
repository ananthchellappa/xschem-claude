# test_export_names_say_nothing_written_2157.tcl -- issue 2157 (doc/claude/issues/2157-*.md):
#
#   THE NAMES AND DOORS AT WHICH AN EXPORT STILL WROTE NOTHING WITHOUT A WORD SAY SO, AND `~`
#   IS THE HOME FOLDER. Issue 2060 made File > Image export say `Nothing was written` for a
#   folder that is not there. Left: a name typed with `~` and the file dialog's OK button was
#   read as a folder called `~` under the folder in view; a PNG export onto a link whose
#   target lies in a folder that is not there wrote nothing and said nothing; so did a PDF or
#   PostScript export whose name holds a brace; and the start line's print (`--pdf --plotfile
#   <file>`) with a window said its sentence in the window alone, which `-q` closes at once.
#
#   H*  `~` in the file dialog
#   K*  a name that is a link
#   B*  a brace in the name of a PDF or PostScript export
#   C*  the start line's print
#   S*  what a script is answered, and a PDF onto a link: as before (not this issue's)
#
# Rows read what the Command window, the status line and the standard error were given, and
# the files. Seen red on the code before the cure:
# doc/claude/left_1915_batch/receipts/R11-Y-fix.md.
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
set scratch [test_scratch export_names_2157]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
set ROOT [expr {![catch {exec id -u} uid] && $uid == 0}]
# the home folder is a throwaway one (the armed drivers): only then is anything written in it
set HOME {} ; catch {set HOME [file normalize $::env(HOME)]}
set THROWAWAY [regexp {^xschem-test-home\.} [file tail $HOME]]

set fx [file join $scratch fx.sch]
set f [open $fx w]
puts $f "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}
C {devices/res.sym} -200 0 0 0 {name=R1 value=1k}
C {devices/res.sym} 0 0 0 0 {name=R2 value=2k}"
close $f
xschem load $fx

# what the Command window, the status line and the standard error are given
set ::told {} ; set ::errs {}
rename ::ciw_echo ::e2157_real_echo
proc ::ciw_echo {line {tag {}}} { lappend ::told [list $tag $line] ; catch {::e2157_real_echo $line $tag} ; return }
rename ::puts ::e2157_real_puts
proc ::puts {args} {
    if {[llength $args] == 2 && [lindex $args 0] eq {stderr}} { lappend ::errs [lindex $args 1] ; return }
    uplevel 1 [linsert $args 0 ::e2157_real_puts]
}
# what the entry `label` of File > Image export runs
proc entry_cmd {label} {
    if {$::GUI && [winfo exists .menubar.file.im_exp]} {
        if {[catch {.menubar.file.im_exp index $label} i] || $i eq {none}} { return {} }
        set c [.menubar.file.im_exp entrycget $i -command]
    } else {
        set c {}
        foreach row $::action_table {
            if {[dict get $row menu] eq {file.im_exp} && [dict get $row label] eq $label} {
                set c [dict get $row command]
            }
        }
    }
    if {![catch {llength $c} n] && $n == 2 && [lindex $c 0] eq {menu_action_logged}} { set c [lindex $c 1] }
    return [string trim $c]
}
# press the entry, the file dialog answered with `file`: {outcome told status errs}
proc press {label file} {
    set c [entry_cmd $label]
    if {$c eq {}} { return "no entry '$label'" }
    set ::told {} ; set ::errs {}
    catch {xschem statusmsg { }}
    set r ok
    if {[catch {uplevel #0 [concat $c [list $file]]} e]} { set r "raised: $e" }
    return [list $r $::told [xschem get statusmsg] $::errs]
}
# press the entry and answer the file dialog as a hand does: the name typed in its File
# field, then its OK button. {outcome told status}; the outcome says so when no dialog came
proc press_dialog {label name} {
    set c [entry_cmd $label]
    if {$c eq {}} { return "no entry '$label'" }
    set ::told {} ; set ::errs {}
    catch {xschem statusmsg { }}
    set ::dlg_n 0 ; set ::dlg_seen 0 ; set ::dlg_state waiting
    after 100 [list dialog_poll $name]
    set r ok
    if {[catch {uplevel #0 $c} e]} { set r "raised: $e" }
    if {$::dlg_state ne {answered}} { set r "the file dialog: $::dlg_state" }
    set ::dlg_state over
    return [list $r $::told [xschem get statusmsg]]
}
proc dialog_poll {name} {
    if {$::dlg_state ne {waiting}} { return }
    # the dialog is up and waits: the last thing it does before it waits is to give the
    # keyboard to its search field. A poll that comes while the dialog is still being built
    # must not press its OK. (After 5 s with the fields there, it is taken as up.)
    if {[winfo exists .load.buttons_bot.entry] && [winfo exists .load.buttons_bot.ok] &&
        ([focus -lastfor .load] eq {.load.buttons_bot.src} || [incr ::dlg_seen] > 100)} {
        set ::dlg_state answered
        .load.buttons_bot.entry delete 0 end
        .load.buttons_bot.entry insert 0 $name
        .load.buttons_bot.ok invoke
        return
    }
    if {[incr ::dlg_n] < 600} { after 50 [list dialog_poll $name] ; return }
    set ::dlg_state {did not come up}
    catch {destroy .load}
}
# the real file dialog (`save` or `open`), a name typed in its File field and `OK` pressed:
# {stays|closed, the folder it shows if it stays, the questions it asked, what it answers}.
# A dialog that stays is closed with its Cancel. An answer that is the folder in view plus
# the typed name reads `<in view>/<name>`. The questions are answered No.
proc dialog_ok {kind name} {
    set ::dlg_n 0 ; set ::dlg_seen 0 ; set ::dlg_state waiting ; set ::dlg_res {} ; set ::asked {}
    set ::S2157_DIR $::scratch
    after 100 [list dialog_poll_ok $name]
    if {[catch {
        if {$kind eq {save}} { set a [save_file_dialog {Save file} * S2157_DIR] } else { set a [load_file_dialog {Open file} * S2157_DIR] }
    } e]} { set ::dlg_state over ; return "raised: $e" }
    if {$::dlg_state ne {answered}} { return "the file dialog: $::dlg_state" }
    set ::dlg_state over
    lassign $::dlg_res stays shown dir0
    if {$a eq "[string trimright $dir0 /]/$name"} { set a "<in view>/$name" }
    return [list $stays $shown $::asked $a]
}
proc dialog_poll_ok {name} {
    if {$::dlg_state ne {waiting}} { return }
    if {[winfo exists .load.buttons_bot.entry] && [winfo exists .load.buttons_bot.ok] &&
        ([focus -lastfor .load] in {.load.buttons_bot.src .load.buttons_bot.entry} || [incr ::dlg_seen] > 100)} {
        set ::dlg_state answered
        set dir0 $::file_dialog_dir1
        .load.buttons_bot.entry delete 0 end
        .load.buttons_bot.entry insert 0 $name
        .load.buttons_bot.ok invoke
        if {[winfo exists .load]} {
            set ::dlg_res [list stays $::file_dialog_dir1 $dir0]
            .load.buttons_bot.cancel invoke
        } else {
            set ::dlg_res [list closed {} $dir0]
        }
        return
    }
    if {[incr ::dlg_n] < 600} { after 50 [list dialog_poll_ok $name] ; return }
    set ::dlg_state {did not come up}
    catch {destroy .load}
}
proc say_loop {name} { return "Nothing was written: $name is a link that leads back to itself or through too many links. Export again and choose another name (export)" }
set SHORT_LOOP "Nothing was written: the name is a link that leads nowhere (export)"
proc say {dir} { return "Nothing was written: the folder $dir is not there. Export again and choose another folder (export)" }
set SHORT "Nothing was written: the folder is not there (export)"
proc say_link {name to dir} { return "Nothing was written: $name is a link to $to, and the folder $dir is not there. Export again and choose another name (export)" }
set SHORT_LINK "Nothing was written: the name is a link into a folder that is not there (export)"
proc say_link_ro {name to} { return "Nothing was written: $name is a link to $to, which cannot be written. Export again and choose another name (export)" }
set SHORT_LINK_RO "Nothing was written: the name is a link to a file that cannot be written (export)"
proc say_brace {name} { return "Nothing was written: the name $name holds a brace or a backslash that a PDF or PostScript export cannot write. Export again and choose a name without them (export)" }
set SHORT_BRACE "Nothing was written: the name holds a brace or a backslash (export)"
proc errs_want {s} { return [expr {$::GUI ? {} : [list $s]}] }
proc pnginfo {p} {
    if {![file exists $p]} { return none }
    set fd [open $p rb]; set t [read $fd 32]; close $fd
    if {[binary scan [string range $t 16 23] II w h] != 2} { return unreadable }
    return [expr {$w > 0 && $h > 0 ? {a picture} : {empty}}]
}
proc written {p} { return [expr {[file exists $p] && [file size $p] > 100}] }
proc listing {d} { return [lsort [glob -nocomplain -tails -directory $d *]] }
proc kind {p} { if {[catch {file type $p} t]} { return none } ; return $t }
# a link `name` to `target`, which need not be there
proc mklink {name target} { exec ln -s $target $name }
set nodir [file join $scratch no_such_folder]

# ---- H: `~` in the file dialog --------------------------------------------------------------
group H {
    # the dialog's own reading of the typed name, at its OK button (file_dialog_getresult)
    set ::file_dialog_dir1 $scratch
    set out {}
    foreach typed {~/s2157_none/t.png ~ a~b.png sub/~x.png /abs/~/t.png} {
        set ::file_dialog_retval $typed
        lappend out [file_dialog_getresult 0 0]
    }
    check "H1 the file dialog's reading of the typed name: `~` at its start is the home folder (a folder is no file: nothing is answered); a `~` anywhere else, and a whole path, are read as before" \
        $out [list [file join $HOME s2157_none t.png] {} $scratch/a~b.png $scratch/sub/~x.png /abs/~/t.png]
    if {$GUI && $THROWAWAY} {
        set pics [file join $HOME s2157_pics]
        file mkdir $pics
        set r [press_dialog {PNG Export} ~/s2157_pics/t.png]
        check "H2 File > Image export > `PNG Export`, the name `~/s2157_pics/t.png` typed and `OK` pressed: the picture is written in that folder of the home folder, and nothing is said" \
            [list [lindex $r 0] [pnginfo [file join $pics t.png]] [lindex $r 1]] {ok {a picture} {}}
        set r [press_dialog {PNG Export} ~/s2157_no_such/t.png]
        check "H3 the same with a folder of the home folder that is not there: the sentence names that folder" \
            [list [lindex $r 0] [lindex $r 1] [lindex $r 2]] \
            [list ok [list [list error [say [file join $HOME s2157_no_such]]]] $SHORT]
        set r [press_dialog {PDF/PS Export} ~/s2157_pics/t.ps]
        check "H4 `PDF/PS Export` with `~/s2157_pics/t.ps`: written there" \
            [list [lindex $r 0] [written [file join $pics t.ps]] [lindex $r 1]] {ok 1 {}}
        # `~`, `~/` and `~/<a folder>` at OK: into the folder, as at Return; the dialog stays
        set hdir [file join $HOME s2157_dir] ; file mkdir $hdir
        rename ::alert_ ::s2157_real_alert
        proc ::alert_ {args} { lappend ::asked [lindex $args 0] ; return 0 }
        foreach kind {save open} {
            set out {}
            foreach typed [list ~ ~/ ~/s2157_dir] { lappend out [dialog_ok $kind $typed] }
            check "H5.$kind a $kind dialog, `~`, `~/` and `~/s2157_dir` typed and `OK` pressed: the dialog stays and shows that folder, as at Return; nothing is asked and nothing is answered" \
                $out [list [list stays $HOME {} {}] [list stays $HOME {} {}] [list stays $hdir {} {}]]
            set out {}
            foreach typed {~s2157_nosuchuser/x ~s2157_nouser.sch} { lappend out [dialog_ok $kind $typed] }
            check "H6.$kind `~s2157_nosuchuser/x` and a new name `~s2157_nouser.sch` (no such user): the dialog closes and answers the name under the folder in view, as before" \
                $out [list [list closed {} {} <in\ view>/~s2157_nosuchuser/x] [list closed {} {} <in\ view>/~s2157_nouser.sch]]
        }
        rename ::alert_ {} ; rename ::s2157_real_alert ::alert_
        file delete -force $hdir
        file delete -force $pics
    } else {
        puts "skip: H2 H3 H4 H5 H6 the file dialog needs a display, and the rows write in the home folder only when it is a throwaway one"
    }
}

# ---- K: a name that is a link ---------------------------------------------------------------
if {$GUI} {
    group K {
        set dang [file join $scratch dang.png]
        set gone [file join $scratch nowhere gone.png]
        mklink $dang $gone
        set l0 [listing $scratch]
        set r [press {PNG Export} $dang]
        check "K1 `PNG Export` onto a link whose target lies in a folder that is not there: nothing is written, the link is as it was, and it is said once: what the name is, the folder that is not there, the way on; and on the status line" \
            [list [lindex $r 0] [expr {[listing $scratch] eq $l0}] [kind $dang] [file exists [file dirname $gone]] [lindex $r 1] [lindex $r 2]] \
            [list ok 1 link 0 [list [list error [say_link dang.png $gone [file dirname $gone]]]] $SHORT_LINK]
        set r [press {PNG Export} [file join $scratch other.png]]
        check "K2 the way on, followed: the same entry with another name writes the picture and says nothing" \
            [list [lindex $r 0] [pnginfo [file join $scratch other.png]] [lindex $r 1]] {ok {a picture} {}}
        # a link whose target can be written: the picture goes through the link, as before
        set good [file join $scratch good.png]
        mklink $good tgt.png
        set r [press {PNG Export} $good]
        check "K3 a link whose target's folder is there: the picture is written through the link, as before, and nothing is said" \
            [list [lindex $r 0] [kind $good] [pnginfo [file join $scratch tgt.png]] [lindex $r 1]] {ok link {a picture} {}}
        if {$ROOT} {
            puts "skip: K4 the administrator can write any file"
        } else {
            set locked [file join $scratch locked_t.png]
            set fd [open $locked w] ; puts -nonewline $fd old ; close $fd
            file attributes $locked -permissions 0444
            set lk [file join $scratch tolocked.png]
            mklink $lk $locked
            set r [press {PNG Export} $lk]
            file attributes $locked -permissions 0644
            check "K4 a link to a file that cannot be written: the file is as it was, and it is said" \
                [list [lindex $r 0] [file size $locked] [lindex $r 1] [lindex $r 2]] \
                [list ok 3 [list [list error [say_link_ro tolocked.png $locked]]] $SHORT_LINK_RO]
        }
        xschem unselect_all ; xschem select instance R2
        set ::told {}
        set a [export_selection png $dang]
        check "K6 `PNG Selection Export` onto the link of K1: the engine is not asked, it is said once, and the device selected before is still selected" \
            [list $a $::told [xschem selected_set] [kind $dang]] [list 0 [list [list error [say_link dang.png $gone [file dirname $gone]]]] {{R2}} link]
        xschem unselect_all
        # SVG Export onto the same kind of link: the writer could not open its file and said the
        # folder's sentence of the link's own folder; it says what the name is
        set dsvg [file join $scratch dang.svg]
        mklink $dsvg [file join $scratch nowhere gone.svg]
        set r [press {SVG Export} $dsvg]
        check "K5 `SVG Export` onto such a link says the same sentence" \
            [list [lindex $r 0] [kind $dsvg] [lindex $r 1] [lindex $r 2]] \
            [list ok link [list [list error [say_link dang.svg [file join $scratch nowhere gone.svg] [file join $scratch nowhere]]]] $SHORT_LINK]
        # a link that leads nowhere: a pair, a link to itself, 42 links in a row (more than
        # the system follows); and 34 in a row into a folder that is not there, which is
        # followed to its end and said with its true cause
        foreach e {png svg} {
            mklink [file join $scratch loopa.$e] loopb.$e ; mklink [file join $scratch loopb.$e] loopa.$e
            mklink [file join $scratch self.$e] self.$e
            for {set i 0} {$i < 42} {incr i} { mklink [file join $scratch m$i.$e] m[expr {$i+1}].$e }
        }
        for {set i 0} {$i < 33} {incr i} { mklink [file join $scratch q$i.png] q[expr {$i+1}].png }
        mklink [file join $scratch q33.png] [file join nowhere x.png]
        set l0 [listing $scratch]
        foreach {e label} {png {PNG Export} svg {SVG Export}} {
            set out {} ; set exp {}
            foreach n [list loopa.$e self.$e m0.$e] {
                set r [press $label [file join $scratch $n]]
                lappend out [list [lindex $r 0] [lindex $r 1] [lindex $r 2]]
                lappend exp [list ok [list [list error [say_loop $n]]] $SHORT_LOOP]
            }
            check "K7.$e `$label` onto a link that leads back to itself (a pair, a link to itself) or through too many links (42): nothing is written, and it is said once, with the way on" \
                [list $out [expr {[listing $scratch] eq $l0}]] [list $exp 1]
        }
        set r [press {PNG Export} [file join $scratch q0.png]]
        check "K7b 34 links in a row into a folder that is not there: followed to the end, and said with the folder that is not there" \
            [list [lindex $r 0] [lindex $r 1] [lindex $r 2] [expr {[listing $scratch] eq $l0}]] \
            [list ok [list [list error [say_link q0.png [file join $scratch nowhere x.png] [file join $scratch nowhere]]]] $SHORT_LINK 1]
        xschem unselect_all ; xschem select instance R2
        set ::told {}
        set a [export_selection png [file join $scratch loopa.png]]
        check "K8 `PNG Selection Export` onto the pair: the engine is not asked, it is said once, and the device selected before is still selected" \
            [list $a $::told [xschem selected_set]] [list 0 [list [list error [say_loop loopa.png]]] {{R2}}]
        xschem unselect_all
    }
} else {
    puts "skip: K1-K8 a PNG picture is drawn through the display"
}

# ---- B: a brace in the name of a PDF or PostScript export -----------------------------------
group B {
    foreach {tag name} [list open "a\{b.ps" close "a\}b.ps" pdf "a\{b.pdf" backslash "ab.ps\\"] {
        set l0 [listing $scratch]
        set r [press {PDF/PS Export} [file join $scratch $name]]
        check "B1.$tag `PDF/PS Export` with the name `$name`, in a folder that is there: nothing is written, and it is said once: what the name holds, the way on; and on the status line" \
            [list [lindex $r 0] [expr {[listing $scratch] eq $l0}] [lindex $r 1] [lindex $r 2] [lindex $r 3]] \
            [list ok 1 [list [list error [say_brace $name]]] $SHORT_BRACE [errs_want [say_brace $name]]]
    }
    set r [press {PDF/PS Export} [file join $scratch ab.ps]]
    check "B2 the way on, followed: the same entry with a name without them writes the file and says nothing" \
        [list [lindex $r 0] [written [file join $scratch ab.ps]] [lindex $r 1] [lindex $r 3]] {ok 1 {} {}}
    set r [press {PDF/PS Export} [file join $scratch "a\{b\}c.ps"]]
    check "B3 a name with a pair of braces (`a{b}c.ps`) is written, as before, and nothing is said" \
        [list [lindex $r 0] [written [file join $scratch "a\{b\}c.ps"]] [lindex $r 1]] {ok 1 {}}
    set r [press {PDF/PS Export} [file join $scratch {a b$c[d].ps}]]
    check "B3b so is a name with a space, a dollar and brackets" \
        [list [lindex $r 0] [written [file join $scratch {a b$c[d].ps}]] [lindex $r 1]] {ok 1 {}}
    if {$GUI} {
        set r [press {PNG Export} [file join $scratch "a\{b.png"]]
        check "B4 `PNG Export` with a brace in the name writes the picture, as before" \
            [list [lindex $r 0] [pnginfo [file join $scratch "a\{b.png"]] [lindex $r 1]] {ok {a picture} {}}
    } else {
        puts "skip: B4 a PNG picture is drawn through the display"
    }
    xschem unselect_all ; xschem select instance R2
    set ::told {} ; set ::errs {}
    set a [export_selection pdf [file join $scratch "s\{.pdf"]]
    check "B6 `PDF Selection Export` with such a name: the engine is not asked, it is said once, and the device selected before is still selected" \
        [list $a $::told [xschem selected_set]] [list 0 [list [list error [say_brace "s\{.pdf"]]] {{R2}}]
    xschem unselect_all
    set ::told {} ; set ::errs {}
    set a [list [catch {xschem print pdf [file join $scratch "t\{.pdf"]} e] $e]
    check "B5 the typed `xschem print pdf` with such a name says it too" \
        [list $a $::told] [list {0 {}} [list [list error [say_brace "t\{.pdf"]]]]
}

# ---- C: the start line's print --------------------------------------------------------------
# a second xschem, started as the start line starts it (with --pipe: its standard error is
# then kept where it is not started from a terminal). {exit code, the lines of its standard
# error that say `Nothing was written`}
proc startline {args} {
    set out [file join $::scratch sl.out] ; set err [file join $::scratch sl.err]
    set rc 0
    if {[catch {exec timeout 60 [info nameofexecutable] {*}$args < /dev/null > $out 2> $err} e opts]} {
        set ec [dict get $opts -errorcode]
        set rc [expr {[lindex $ec 0] eq {CHILDSTATUS} ? [lindex $ec 2] : "raised: $e"}]
    }
    set said {}
    if {[file exists $err]} {
        set fd [open $err r]
        foreach l [split [read $fd] \n] { if {[string match {Nothing was written*} $l]} { lappend said $l } }
        close $fd
    }
    return [list $rc $said]
}
group C {
    set r [startline --nogui --pipe -q --norecent --nolog --pdf --plotfile [file join $nodir x.pdf] $fx]
    # since issue 2190 a print of the start line that wrote nothing ends with 1 (it was 0)
    check "C1 the start line's print with no window (`--nogui -q --pdf --plotfile <a folder that is not there>/x.pdf`): the sentence is printed on the terminal, nothing is written, and the exit code is 1 (issue 2190)" \
        [list $r [file exists $nodir]] [list [list 1 [list [say $nodir]]] 0]
    set r [startline --nogui --pipe -q --norecent --nolog --pdf --plotfile [file join $scratch sl.ps] $fx]
    check "C1b into a folder that is there: the file is written and nothing is said" \
        [list $r [written [file join $scratch sl.ps]]] {{0 {}} 1}
    if {$GUI} {
        set r [startline --pipe -q --norecent --nolog --pdf --plotfile [file join $nodir x.pdf] $fx]
        check "C2 the same with a window (no `--nogui`): the sentence is printed on the terminal too, once (exit code 1: issue 2190)" \
            [list $r [file exists $nodir]] [list [list 1 [list [say $nodir]]] 0]
    } else {
        puts "skip: C2 the start line's print with a window needs a display"
    }
}

# ---- S: as before (measured, not changed by this issue) -------------------------------------
group S {
    set ::told {} ; set ::errs {}
    set a1 [list [catch {xschem print ps [file join $nodir s.ps]} e] $e]
    set a2 [list [catch {xschem print ps [file join $scratch s.ps]} e] $e]
    check "S1 the typed `xschem print` answers a script the same, empty, when nothing was written as when the file was (as before)" \
        [list $a1 $a2 [written [file join $scratch s.ps]]] {{0 {}} {0 {}} 1}
    set lk [file join $scratch onto.ps]
    mklink $lk onto_target.ps
    set r [press {PDF/PS Export} $lk]
    check "S2 a PostScript export onto a link puts a file in the link's place and leaves the link's target as it was (as before); nothing is said, a file was written" \
        [list [lindex $r 0] [kind $lk] [written $lk] [file exists [file join $scratch onto_target.ps]] [lindex $r 1]] {ok file 1 0 {}}
    set lp [file join $scratch pair_a.ps]
    mklink $lp pair_b.ps ; mklink [file join $scratch pair_b.ps] pair_a.ps
    set r [press {PDF/PS Export} $lp]
    check "S3 and onto a link that leads back to itself: the file takes the link's place too (as before); nothing is said, a file was written" \
        [list [lindex $r 0] [kind $lp] [written $lp] [lindex $r 1]] {ok file 1 {}}
}

rename ::puts {} ; rename ::e2157_real_puts ::puts
rename ::ciw_echo {} ; rename ::e2157_real_echo ::ciw_echo
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
