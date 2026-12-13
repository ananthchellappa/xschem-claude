# test_delete_gives_up_a_placement_2260.tcl -- issue 2260: Delete with a text or a symbol being
# placed gives the placement up, as Escape does (doc/claude/issues/2260-*.md; the card
# `delete-with-a-text-or-a-symbol-being-placed-leaves-the-placement-up-and-the-next-click-is-swallowed`).
#
# The user's steps: `t` and a text typed (it hangs on the pointer), then the Delete key. The
# text went, but as a DELETE: the title got its `*`, `u` put the text on the sheet, the
# session log held `xschem delete`, and the placement's state stayed up with nothing in hand,
# so that the next click did nothing. Now the key is the give-up and nothing else
# (paste_in_hand_given_up(), src/callback.c), at the doors of the rule for a paste (the
# Delete key, Ctrl-x, `xschem delete`, `xschem cut`, the context menu's Cut) and at the
# context menu's Delete.
#
#   D*  the Delete key with a text by `t`, a text and a symbol asked by their commands
#   X*  the other doors: Ctrl-x, `xschem cut`, `xschem delete`, the context menu; the clipboard
#   S*  what was selected before the `t`
#   N*  a paste in hand (as before, and at the context menu's Delete); nothing in hand
#   L*  the session log (with --logdir): the lines given again end as the session did
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R14-E-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name delete_gives_up_a_placement_2260
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]
source [file join [file dirname [info script]] door_in_hand_lib_2113.tcl]

if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}

# the text dialog is answered by a stand-in: a text typed, OK
rename enter_text enter_text_2260
proc enter_text {args} { set ::tctx::retval HANDTEXT ; set ::props {} ; return }
proc tidy {} { esc ; esc ; xschem unselect_all ; xschem set_modify 0 }
proc delkey {} { key 65535 }
# what is in hand: the bits of a text (1024), a symbol (8192), a paste (256), the move's (32)
proc hand {} { expr {[xschem get ui_state] & (1024 | 8192 | 256 | 32)} }
# a line typed in the Command window: through its own entry and ciw_exec on a display, by
# ciw_exec's own sequence without one (as the suite of issue 2193)
proc typed {cmd} {
    if {$::GUI && [winfo exists .ciw.c.e]} {
        .ciw.c.e delete 1.0 end ; .ciw.c.e insert 1.0 $cmd ; ciw_exec
    } else {
        xschem log_action -reset ; xschem log_action -suppressecho 1
        set ::ciw_out_pending {}
        set code [catch {uplevel #0 $cmd} res]
        xschem log_action -suppressecho 0 ; ciw_log_outcome $code $cmd $res
    }
    update idletasks
}
# the three ways a thing comes in hand here, with the bit it raises
set THINGS {
    t-key        {hover 300 250 ; key 116 ; hover 300 300 ; hover 320 320}                              1024
    place_text   {hover 300 250 ; typed {xschem place_text} ; hover 300 300 ; hover 320 320}            1024
    place_symbol {hover 300 250 ; typed {xschem place_symbol colib/blk.sym} ; hover 300 300 ; hover 320 320} 8192
}
proc clipfile {} { file join $::USER_CONF_DIR .clipboard.sch }

group D {
    foreach {tag take bitn} $THINGS {
        begin_case
        set s0 [seen]
        edit
        set s1 [seen]
        eval $take
        set was [list [bit $bitn] [llength [selnames]]]
        delkey
        check "D-$tag.1 an edit, a thing taken in hand ($tag), the Delete key: the thing was in hand; now nothing is in hand, nothing is selected, and the sheet is the one with the edit (no thing on it, the title as the edit left it)" \
            [list $was [hand] [selnames] [expr {[seen] eq $s1}]] {{1 1} 0 {} 1}
        hover 340 340
        clickat 350 0
        set sel [selnames]
        check "D-$tag.2 then a click on RD: it is NOT swallowed, RD alone is selected" $sel RD
        ukey
        set after_u [expr {[lrange [seen] 0 2] eq [lrange $s0 0 2] ? {before} : [lrange [seen] 0 2] eq [lrange $s1 0 2] ? {edit} : {OTHER}}]
        Ukey
        set after_U [expr {[lrange [seen] 0 2] eq [lrange $s0 0 2] ? {before} : [lrange [seen] 0 2] eq [lrange $s1 0 2] ? {edit} : {OTHER}}]
        check "D-$tag.3 then `u` and `U` against a hand list: `u` takes the edit made before (the give-up left no step: no thing comes back onto the sheet), `U` brings the edit back" \
            [list $after_u $after_U [xschem get texts] [has x2]] {before edit 0 0}
        tidy
    }
    # the key acts on what is selected AFTER the give-up
    begin_case
    set i0 [xschem get instances]
    hover 300 250 ; key 116 ; hover 300 300
    delkey
    clickat 350 0
    delkey
    check "D4 `t`, the Delete key, a click on RD, the Delete key again: the second Delete deletes RD, the device that click selected, and nothing else" \
        [list [has RD] [expr {$i0 - [xschem get instances]}] [xschem get texts] [hand]] {0 1 0 0}
    tidy
}

group X {
    foreach {tag how prof} {
        cut-typed    {typed {xschem cut}}    user
        delete-typed {typed {xschem delete}} user
        ctrl-x       {key 120 4}             other
        ctx-cut      {ctx 7}                 user
        ctx-delete   {ctx 18}                user
    } {
        begin_case
        if {$prof eq {other}} { set ::cadence_compat 0 }
        # RD is in the clipboard: a cut of the thing in hand would write over it
        clickat 350 0 ; key 99 4 ; clickat 620 300
        set clip0 [rbin [clipfile]]
        set s0 [seen]
        hover 300 250 ; key 116 ; hover 300 300 ; hover 320 320
        set was [bit 1024]
        if {[lindex $how 0] eq {ctx}} {
            # the right button raises the context menu with the text in hand; a stand-in picks
            rename context_menu context_menu_2260
            proc context_menu {args} [list return [lindex $how 1]]
            lassign [scr 320 320] sx sy ; set ::LAST [list $sx $sy]
            xschem callback .drw 4 $sx $sy 0 3 0 0
            xschem callback .drw 5 $sx $sy 0 3 0 1024
            update idletasks
            rename context_menu {} ; rename context_menu_2260 context_menu
        } else {
            eval $how
        }
        set mid [list [hand] [selnames] [expr {[seen] eq $s0}] [expr {[rbin [clipfile]] eq $clip0}]]
        hover 340 340 ; clickat 350 0
        check "X-$tag RD copied (the clipboard holds it), `t` (a text in hand), then the door `$tag`: the text was in hand; now nothing is in hand, nothing is selected, the sheet and its title are as loaded, the clipboard file is byte for byte what it was; the next click selects RD" \
            [list $was $mid [selnames]] {1 {0 {} 1 1} RD}
        tidy
    }
}

# what was selected before the `t` is dropped by `t` (issue 2006): the Delete key after it
# gives the text up and deletes nothing of the user's
group S {
    begin_case
    set i0 [xschem get instances]
    clickat 350 0
    hover 300 250 ; key 116 ; hover 300 300
    delkey
    check "S1 RD selected, `t`, the Delete key: the text goes, RD stays on the sheet (no device less), nothing is in hand" \
        [list [has RD] [expr {$i0 - [xschem get instances]}] [xschem get texts] [hand]] {1 0 0 0}
    tidy
}

group N {
    # a paste in hand: the rule of issue 2005, unchanged
    begin_case
    set s0 [seen]
    copy_paste
    set was [bit 256]
    delkey
    check "N1 (as before, issue 2005) RD copied and pasted (the copy in hand), the Delete key: the copy is given up, the sheet and the title are as loaded" \
        [list $was [hand] [expr {[seen] eq $s0}]] {1 0 1}
    tidy
    # nothing in hand: Delete deletes what is selected
    begin_case
    set i0 [xschem get instances]
    clickat 350 0
    delkey
    check "N2 (as before) nothing in hand, RD clicked, the Delete key: RD is deleted, the title has its `*`" \
        [list [has RD] [expr {$i0 - [xschem get instances]}] [xschem get modified]] {0 1 1}
    tidy
    # the context menu's Delete with a paste in hand: the door the paste's rule had missed
    begin_case
    set s0 [seen]
    copy_paste
    set was [bit 256]
    rename context_menu context_menu_2260
    proc context_menu {args} { return 18 }
    lassign [scr 380 60] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 4 $sx $sy 0 3 0 0
    xschem callback .drw 5 $sx $sy 0 3 0 1024
    update idletasks
    rename context_menu {} ; rename context_menu_2260 context_menu
    check "N3 RD copied and pasted (the copy in hand), the right button and the context menu's Delete: the copy is given up, the sheet and the title are as loaded (it was deleted as an edit: the `*`, a step)" \
        [list $was [hand] [expr {[seen] eq $s0}]] {1 0 1}
    tidy
}

group L {
    if {[logfile] eq {}} {
        puts "skip: E2260-L rows, the lines of the session log -- the log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
    } else {
        proc again {lines} {
            set lf [file join $::scratch replay_2260.log]
            set f [open $lf w] ; puts $f [join $lines \n] ; close $f
            begin_case
            set rc [replay_action_log_run $lf]
            update idletasks
            file delete -force $lf
            return $rc
        }
        # a thing asked in the Command window (its start is a line), given up by the Delete key
        foreach {tag cmd} {L1 {xschem place_text} L2 {xschem place_symbol colib/blk.sym}} {
            begin_case
            set n0 [logsize]
            typed {xschem wire 2000 2000 2100 2000}
            hover 300 250 ; typed $cmd ; hover 300 300 ; hover 320 320
            delkey
            clickat 350 0
            set sess [list [seen] [selnames] [hand]]
            xschem log_action {# end of the steps}
            set lines [loggained $n0]
            tidy
            set rc [again $lines]
            set rep [list [seen] [selnames] [hand]]
            esc ; esc
            check "$tag a wire typed, `$cmd` typed (the thing in hand), the Delete key, a click on RD: the log holds the thing's start, `xschem abort_operation 1` after it and NO `xschem delete`; the lines given again through the replay door end as the session did: the same sheet, RD selected, nothing in hand (the lines: $lines)" \
                [list [expr {[lsearch -exact $lines $cmd] >= 0}] [llength [lsearch -all -exact $lines {xschem abort_operation 1}]] [llength [lsearch -all -glob $lines {xschem delete*}]] $rc [expr {$rep eq $sess}] [lindex $sess 1] [lindex $sess 2]] {1 1 0 1 1 RD 0}
            xschem unselect_all ; xschem set_modify 0
        }
        # a text taken by its key has no line for its start, and the Delete key writes none
        begin_case
        set n0 [logsize]
        typed {xschem wire 2000 2000 2100 2000}
        hover 300 250 ; key 116 ; hover 300 300 ; hover 320 320
        delkey
        set sess [list [seen] [hand]]
        xschem log_action {# end of the steps}
        set lines [loggained $n0]
        tidy
        set rc [again $lines]
        set rep [list [seen] [hand]]
        esc ; esc
        check "L3 a wire typed, `t` (a text in hand), the Delete key: no `xschem delete` and no `xschem abort_operation` in the log; the lines given again end on the session's sheet (the wire is there) with nothing in hand (the lines: $lines)" \
            [list [llength [lsearch -all -glob $lines {xschem delete*}]] [llength [lsearch -all -glob $lines {xschem abort_operation*}]] $rc [expr {$rep eq $sess}]] {0 0 1 1}
        xschem unselect_all ; xschem set_modify 0
        rename again {}
    }
}

rename enter_text {} ; rename enter_text_2260 enter_text
door_lib_end
finish
