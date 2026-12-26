## File: ciw.tcl
##
## CIW (Command Interpreter Window, after Virtuoso's) -- a standalone toplevel
## with a live view of the action log plus a command entry evaluated by the
## xschem Tcl interpreter (starts at one line; dragging the sash grows it).
## Spec: doc/claude/specs/action_logging.md section 3.
##
## Sourced from xschem.tcl at startup; ciw_create is called automatically for
## interactive sessions (spec decision 8). The C action-log sink (log_action()
## in util.c) mirrors every line it writes to Xschem.log into the upper pane
## by calling ciw_echo. Commands typed in the lower entry are echoed here
## (input tag), recorded in Xschem.log via `xschem log_action -noecho`, and
## evaluated at global scope; their result or error is shown in the pane only,
## never written to the file, so the file stays source-able (decision 7).

# =============================================================================
# xschem::notify -- THE ONE NOTIFICATION CHANNEL (issue 0650, rulings R-0653-a
# .. R-0653-d, doc/claude/issues/0650-*.md and 0653-*.md)
# =============================================================================
# MEASURED 2026-08-23 on the user's own configuration: with the CIW closed, a
# gate-off netlist reached ZERO visible sinks. `.statusbar.12` was {} before AND
# after the notice, `.statusbar.1` was unchanged, no popup appeared, and the only
# surviving trace was one `#! ` line in a log file nobody was reading. That is
# issue 0648's report from the outside -- "I ticked the box, re-ran, and still
# get no OP info" -- with no mention of any message, because there was none.
#
# ⚠ 0650's AND 0653's OWN MECHANISM SENTENCE IS FALSE, AND IT CHANGES THE FIX.
# 0650's sink table says ciw_echo "No-ops silently when shut
# (src/ciw.tcl:450)"; 0653 says "The CIW is a closable toplevel. Closed ->
# silent no-op." Both are wrong. `wm protocol .ciw WM_DELETE_WINDOW
# {wm withdraw .ciw}` (in ciw_create below) means a close WITHDRAWS: `.ciw` and
# `.ciw.l.t` still EXIST, `winfo ismapped .ciw` is 0, and ciw_echo happily writes
# into the invisible widget (measured: the pane text GREW). A fallback whose
# condition is `winfo exists` is therefore dead code in EXACTLY the user's
# situation, and it passes review. The predicate is `winfo ismapped` --
# xschem::notify_ciw_visible below, pinned by PS17 in
# tests/headless/test_ase_log_seam_0207.tcl.
#
# WHY THIS FILE (decision D1, ladder rung L2). ciw.tcl already owns two of the
# four sinks (ciw_echo, and ciw_exec -- the entry field a printed remedy is
# pasted into), it is already in the src/Makefile.in install list, and it is
# sourced unconditionally in every mode including --nogui. A new src/notify.tcl
# would force src/Makefile.in + ./configure + a rebuild on an otherwise pure-Tcl
# step, and issue 0424 is the recorded startup SEGFAULT from getting that
# ceremony wrong. REJECTED for the same reason: src/ase.tcl (the channel must
# not live inside its first consumer).
#
# ⚠ CONSEQUENCE OF LIVING HERE: this file is sourced at src/xschem.tcl:14854,
# AFTER ase.tcl (:14802), ase_window.tcl (:14804) and wave_viewer.tcl (:14806).
# A SOURCE-TIME notify call from any of those files would fail. Runtime calls are
# fine, which is all any consumer makes. (No Tcl home would help an xschemrc
# either -- the rc is read before all of these; see the note at xschem.tcl:14795.)
#
# ⚠ AND THAT CONSEQUENCE HAD A SHARPER EDGE THAN THIS PARAGRAPH ADMITTED
# (issue 0658): if THIS FILE fails to load, every consumer above loses the
# channel entirely -- the durable log line included, which before 0650 was
# inline in ase::echo and had no cross-file dependency at all. src/xschem.tcl
# now defines a deliberately degraded BOOTSTRAP channel before :14796 (and
# CATCHES the source at :14854, which used to be bare and SEGFAULTED startup),
# so a dead ciw.tcl costs the visible sinks and nothing else. The durable-log
# writer itself lives there too, as xschem::notify_log, and sink 2 below CALLS
# it: one builder, two consumers (invariant I1).
#
# ⚠ DO NOT TEE INSIDE ciw_echo. It has ~190 direct call sites (wave_viewer 129,
# xschem.tcl 35, ciw.tcl 13, ase.tcl 11, alt2_toggle_view 5, property_form 3,
# cmdmode 2, calculator 1, action_registry 1) and it is also the sink the C
# action-log mirror calls for lines ALREADY in the file. Teeing there would route
# every one of them to the statusbar and DOUBLE every asserted notice count
# (test_ase_locked_wire_pick_0160:175 and test_sod_pick_no_select_0204:138/295
# assert `llength $::notices == 1`). Add a sink; do not reroute.

namespace eval xschem {
  ## the last notice, as a dict {tag msg line short menu command sinks}. THE
  ## HEADLESS WITNESS: `sinks` lists only the sinks that ACTUALLY succeeded, so
  ## "the statusbar was skipped" is a value rather than an absence of evidence.
  ## Deliberately left UNSET until the first notice (the tests read
  ## `info exists ::xschem::notify_last`).
  variable notify_last
  ## the generalised R-0653-c suppression latch: dict keyed on {subject state}.
  variable notify_latch [dict create]
}

# R-0653-a: `ciw` (the shipped default) or `popup` (opt-in). `set_ne` so a user
# rc that set it BEFORE this file was sourced still wins, and it is read at CALL
# time (invariant I5) so setting it from the CIW entry field takes effect on the
# very next notice with no restart.
set_ne notify_style {ciw}

# Is the CIW pane actually IN FRONT OF THE USER? Not `winfo exists` -- see the
# refutation above. Under --nogui `winfo` itself is undefined; under --nolog
# ciw_create is never called (xschem.tcl:16705), so `.ciw` does not exist.
proc xschem::notify_ciw_visible {} {
  if {![llength [info commands winfo]]} { return 0 }
  if {![winfo exists .ciw]} { return 0 }
  if {[catch {winfo ismapped .ciw} m]} { return 0 }
  return [expr {$m ? 1 : 0}]
}

# THE SHORT-FORM BUDGET, one builder, two consumers (invariant I1: the sink and
# the test that proves the budget).
#
# ⚠ `.statusbar.12` CLIPS SILENTLY. Measured twice on this box at
# `wm geometry . 1000x800` with a live mouse readout in `.statusbar.1`: the
# widget is allotted 199px and first clips at char 30, or 314px and first clips
# at char 42, depending on what else is in the bar. Tk warns about NOTHING. 28 is
# the floor of the two measurements. This is issue 0639's defect class (an
# unbudgeted line into a fixed field) in a field an order of magnitude smaller;
# the wall itself is recorded as issue 0654.
#
# An explicit -short wins when it fits. Newlines and tabs are collapsed to
# spaces: a Tk label renders an embedded newline as a box glyph, not a break.
proc xschem::notify_short {short msg} {
  set s [expr {$short ne {} ? $short : $msg}]
  set s [string map [list "\n" { } "\r" { } "\t" { }] $s]
  if {[string length $s] <= 28} { return $s }
  return "[string range $s 0 24]..."
}

# SINK 3, the can't-miss fallback: the drawing window's shared red status field.
#
# ⚠ ADDRESSED AS `[xschem get top_path].statusbar.12`, NEVER BARE. Both C writers
# prefix xctx->top_path (hilight.c:2201 writes *BUSY* here; hilight.c:2305 CLEARS
# it to {} unconditionally at the end of propagate_logic(), so a parked notice is
# wiped by any digital propagation -- recorded in issue 0654). A bare
# `.statusbar.12` posts to the MAIN window while the user works in `.x1`;
# src/xschem.tcl:14146 already ships that bug for `.statusbar.7`. `xschem get
# topwindow` returns "." and would build "..statusbar.12"; top_path is "" for the
# main window, which is exactly what the C side prefixes.
#
# Returns 1 only when the text really landed, so notify's `sinks` cannot claim a
# sink that was not there.
proc xschem::notify_statusbar {short tag} {
  if {![llength [info commands winfo]]} { return 0 }
  if {[catch {xschem get top_path} tp]} { return 0 }
  set w "$tp.statusbar.12"
  if {![winfo exists $w]} { return 0 }
  if {[catch {$w configure -text $short}]} { return 0 }
  return 1
}

# ISSUE 1970 -- A SENTENCE SAID IN THE COMMAND WINDOW ALONE IS SAID IN THE SCHEMATIC
# WINDOW'S OWN STATUS LINE TOO. In the user's layout the Command window is a
# window of its own under the schematic window, so a sentence a menu entry or a
# key of the schematic window answered with was said where nothing was seen
# (issue 0659: `winfo ismapped` is 1 for a Command window that is covered). The
# user's ruling of 7 December 2026: "The schematic window's own status field
# says it too. The Command window keeps the line as the record."
#
# xschem::field_say <short> puts a SHORT FORM (the way out first: the status
# line is one label that cuts what does not fit at its end) into the status
# line of the window the editor is on, the line File > Save on a read-only
# sheet and the refused way down already use (`xschem statusmsg -hold`). The
# caller says the whole sentence through xschem::notify as before; this adds
# nothing to the Command window and is no sink of xschem::notify (its count of
# lines and its `sinks` are as they were). The editor's own rule takes the line
# down: it is held for a moment against the coordinate readout, the next click
# releases it, and what the editor says next stands in its place. Said once
# per call, never at a redraw. Answers 1 when the line was given to the status
# line, else 0 (no text, no window context). Never raises.
proc xschem::field_say {short} {
  set s [string trim [string map [list "\n" { } "\r" { } "\t" { }] $short]]
  if {$s eq {}} { return 0 }
  if {[catch {xschem statusmsg -hold $s}]} { return 0 }
  return 1
}

# ISSUE 2321 -- A SENTENCE SAID IN THE COMMAND WINDOW ALONE IS ALSO SAID, SHORT, WHERE THE
# DESIGNER LOOKS. In the layout the workarea's start line gives, the Command window lies
# under the schematic window: a door that answers there alone (the flat netlist's warning,
# a log that was not replayed or left requests not carried out, the Waveforms window's
# word of a curve it cannot draw, a key of the sheet that needs an ASE-L session where
# there is none, a Quit that stopped, a way down with no view) answered where nothing was
# seen. Issue 1970 cured that for the doors it names (xschem::field_say); this is the one
# proc for a door whose whole sentence stays the Command window's and that points there.
#
# xschem::short_say <short> ?-win <window>? ?-viewer <session>? ?-tail <words>?
#   The short form `<short>; see the Command window` (with -tail, those words behind it:
#   a name that a narrow place may cut, so that the message is not), said once, in ONE place, WHETHER OR
#   NOT THE COMMAND WINDOW IS IN VIEW (as xschem::field_say does: the program cannot tell
#   a pane that hangs over the screen's edge, lies under another program's window or is
#   on another workspace):
#   * with -viewer, on the status row of that session's Waveforms window where it is up
#     (wviewer::status_note, held for wviewer::status_hold_ms against the pointer's
#     readout);
#   * else in the status line of the schematic window or tab `-win` names (a path of
#     `xschem windows`; default: the window the editor is on), as the editor's held line.
#     Where that window is a Waveforms window the line goes on its status row.
#   WHAT KEEPS THE LINE OUT of a schematic window's status line: a line of another door
#   that the window still holds in its reading time (in the window the editor is on, a
#   held short form of this proc gives way: the newer one is about the press just made;
#   in a window the editor is not on it stands, by the polite rule below); and, in the
#   window the editor is on,
#   a move, a copy (a stretch is a move) or a placement (a symbol, a text, a pin or a
#   label, a paste) under way there: the status line is that gesture's readout. A tool
#   that is only armed, and a wire or a shape in hand, do not keep it out (where the tool
#   stays in hand after every wire, that is the state of a designer who has just wired).
#   For a window the editor is NOT on, the editor's own polite rule decides (`xschem
#   statusmsg -hold -polite -win`: nothing is written while anything is in hand there),
#   and a tab that is not in view gets the line when it comes in front.
#   The caller has said the whole sentence in the Command window; this adds no line
#   there, raises no window and makes none. NOTHING IS SAID where there is no display,
#   and where there is no Command window at all (a start with --nolog: the sentence was
#   not said there either, and the door's own older way stands). The line goes by its
#   place's own rule: in a schematic window it stands through its reading time, and after
#   that what the editor says next has the line (the pointer's readout, when the pointer
#   next moves in the sheet); on the Waveforms window's row it goes at the row's next
#   word and at the next edit that takes an undo point. Answers the place the line was
#   written to (`status`, `viewer`), or {}. Never raises.
proc xschem::short_say {short args} {
  if {![llength [info commands winfo]]} { return {} }
  if {[catch {winfo exists .ciw.l.t} e] || !$e} { return {} }
  set s [string trim [string map [list "\n" { } "\r" { } "\t" { }] $short]]
  if {$s eq {}} { return {} }
  set text "$s; see the Command window"
  set win {} ; set viewer {}
  foreach {o v} $args {
    switch -exact -- $o {
      -win    { set win $v }
      -viewer { set viewer $v }
      -tail   {
        ## issue 2377: words that stand BEHIND `; see the Command window` (a sheet's name):
        ## where the line is too long for its place the cut falls in them
        set v [string trim [string map [list "\n" { } "\r" { } "\t" { }] $v]]
        if {$v ne {}} { append text " $v" }
      }
      default { return {} }
    }
  }
  set here {}
  catch {set here [xschem get current_win_path]}
  if {$viewer eq {}} {
    if {$win eq {}} { set win $here }
    if {$win eq {}} { return {} }
    catch {set viewer [wviewer::token_for_canvas $win]}
  }
  if {$viewer ne {}} {
    set top {}
    catch {set top [wviewer::window_for $viewer]}
    if {$top eq {}} { return {} }
    if {[catch {wviewer::status_note $viewer $text [wviewer::status_hold_ms]}]} { return {} }
    return viewer
  }
  set r 0
  catch {
    if {$win eq $here} {
      ## the bits of a move, a copy, a paste, a text, a symbol and a pin or label being
      ## placed (STARTMOVE, STARTCOPY, STARTMERGE, PLACE_TEXT, PLACE_SYMBOL, START_SYMPIN
      ## of src/xschem.h)
      set busy [expr {[xschem get ui_state] & (32 | 64 | 256 | 1024 | 8192 | 16384)}]
      ## (a held line that is itself a short form of this proc gives way to the next one)
      set other [expr {[xschem get statusmsg_hold] && ![string match {*; see the Command window*} [xschem get statusmsg]]}]
      if {!$busy && !$other} { set r [xschem statusmsg -hold -win $win $text] }
    } else {
      set r [xschem statusmsg -hold -polite -win $win $text]
    }
  }
  return [expr {$r eq {1} ? {status} : {}}]
}

# SINK 4, opt-in (::notify_style popup): ONE reusable, NON-BLOCKING toplevel that
# APPENDS and raises.
#
# ⚠ alert_ (src/xschem.tcl:11954) IS THE WRONG PRECEDENT. It uses a FIXED
# `.alert` path and `tkwait window .alert`. ase::op_cards_capture emits up to SIX
# notices inside ase::netlist inside Netlist-and-Run, so a modal would STALL THE
# RUN and the second notice would raise `window name .alert already exists`. The
# user asked for "dismissed with OK button or ESC button" -- never for blocking.
proc xschem::notify_popup {line tag} {
  if {![llength [info commands winfo]]} { return 0 }
  if {[catch {
    if {![winfo exists .xschem_notify]} {
      toplevel .xschem_notify
      wm title .xschem_notify {xschem notices}
      text .xschem_notify.t -width 76 -height 8 -wrap word -state disabled \
        -yscrollcommand {.xschem_notify.y set}
      scrollbar .xschem_notify.y -command {.xschem_notify.t yview}
      .xschem_notify.t tag configure error -foreground red
      button .xschem_notify.ok -text OK -command {destroy .xschem_notify}
      pack .xschem_notify.ok -side bottom -pady 4
      pack .xschem_notify.y -side right -fill y
      pack .xschem_notify.t -side top -fill both -expand yes
      bind .xschem_notify <Escape> {destroy .xschem_notify}
      wm protocol .xschem_notify WM_DELETE_WINDOW {destroy .xschem_notify}
    } else {
      catch {raise .xschem_notify}
    }
    .xschem_notify.t configure -state normal
    .xschem_notify.t insert end "$line\n" $tag
    .xschem_notify.t configure -state disabled
    .xschem_notify.t see end
  }]} { return 0 }
  return 1
}

# --- R-0653-c: the generalised suppression latch -----------------------------
# "Suppress an identical notice while the underlying state is unchanged; re-arm
# when it changes." 0648's latch (ase::op_cards_nudge_ok) was keyed on the design
# cellview; the ruling says GENERALISE it, do not write a second one, so the
# STORAGE lives here and ase::op_cards_nudge_{ok,rearm,reset} became thin
# wrappers over subject `opcards` -- keeping their names, their `::ase_op_card_nudge`
# off switch and `op_cards_nudge_reset` as the test seam.
#
# Keyed on {subject state}, not on subject alone: a per-subject key would let
# cellview A's nudge permanently eat cellview B's (F19n in test_ase_final).

# 1 iff this (subject, state) may speak NOW -- and if so the turn is CONSUMED.
proc xschem::notify_latch_ok {subject {state {}}} {
  variable notify_latch
  set k [list $subject $state]
  if {[dict exists $notify_latch $k]} { return 0 }
  dict set notify_latch $k 1
  return 1
}

# Give exactly ONE (subject, state) its turn back. Idempotent, never raises, and
# it is NOT notify_latch_reset -- an unconditional clear is 0636's
# three-identical-lines-per-session defect.
proc xschem::notify_latch_rearm {subject {state {}}} {
  variable notify_latch
  catch { dict unset notify_latch [list $subject $state] }
  return
}

# Forget every state held for ONE subject. Subject-scoped deliberately: a reset
# that freed every subject would let one subsystem's re-arm unsilence another's.
proc xschem::notify_latch_reset {subject} {
  variable notify_latch
  foreach k [dict keys $notify_latch] {
    if {[lindex $k 0] eq $subject} { dict unset notify_latch $k }
  }
  return
}

# The witness. Called on every notice that was not suppressed.
proc xschem::notify_record {tag msg line short menu command sinks} {
  variable notify_last
  set notify_last [dict create tag $tag msg $msg line $line short $short \
                               menu $menu command $command sinks $sinks]
  return
}

# --- THE CHANNEL --------------------------------------------------------------
#
#   xschem::notify <msg> ?-tag {}|error? ?-short S? ?-menu M? ?-command C?
#                        ?-once SUBJECT? ?-state KEY?
#
# Returns 1 when the notice was delivered, 0 when the latch suppressed it.
#
# THE FIRST TWO SINKS ARE ase::echo's BODY, MOVED VERBATIM, and that is
# load-bearing in four separate ways (all four were measured, all four have rows):
#   * the pane half runs FIRST and UNCONDITIONALLY, so an EMPTY message still
#     echoes a blank line (the tests that capture ASE notices rename ::ciw_echo,
#     and ase.tcl's own comment says the blank line is a contract);
#   * an empty message logs NOTHING -- `xschem log_action -result` with a missing
#     value fell through the dispatcher's argc gates and wrote the literal line
#     `-result` into Xschem.log, aborting a replay `source`;
#   * the trailing-backslash pad goes on the LOGGED copy ONLY (a `#= foo\` line
#     continues onto the next one and swallows it on replay). The pane copy stays
#     byte-identical to the argument;
#   * ONE notify produces EXACTLY ONE ::ciw_echo call. A short form AND a long
#     form to the pane would redden test_ase_locked_wire_pick_0160:175 and
#     test_sod_pick_no_select_0204:138/295 from a distance.
#
# R-0653-d: -menu and -command are DISTINCT FIELDS, not prose baked into the
# message. The rendered line carries both (the user reads one sentence) while the
# witness keeps them separable, so a test can EXECUTE the command without parsing
# the sentence -- which is the whole point, because `ciw_exec` runs
# `uplevel #0 $cmd` and the printed string IS the contract.
#
# SUPPRESSION IS TOTAL, the log included. That contradicts 0650's sink table
# ("log: always") and is deliberate (decision D7): it is byte-identical to
# shipped behaviour -- op_cards_capture consults the latch BEFORE echoing
# anything at all -- and the alternative would make `grep` on Xschem.log disagree
# with what the user was told.
proc xschem::notify {msg args} {
  ## THE FIRST STATEMENT, and it must stay first (issues 0664/0665). `sinks` was
  ## a LOCAL and died with any raise, so xschem::notify_safe had no way to know
  ## what this call had already delivered and re-made the whole notice -- a
  ## second durable line, and a "notices are LOG-ONLY from here on" claim
  ## asserted while every sink below was alive. The record is
  ## ::xschem::notify_progress, a NAMESPACE variable declared in src/xschem.tcl
  ## (never here: the degraded state it serves is the one where this file is
  ## absent), and `sinks` is now nothing but its snapshot -- ONE account of one
  ## fact, invariant I1.
  ##
  ## ⚠ NOT DOWN WHERE `set sinks {}` USED TO SIT, after option parsing and after
  ## the notify_latch_ok gate. A raise in EITHER of those would then leave the
  ## PREVIOUS call's record standing, and notify_safe -- reading `log` from a
  ## notice that succeeded minutes ago -- would skip a durable write that never
  ## happened. That is a G1 regression wearing a 0665 fix (test_ase_core NT23).
  set sinks [xschem::notify_mark_reset]
  set tag {} ; set short {} ; set menu {} ; set command {}
  set once {} ; set state {}
  foreach {o v} $args {
    switch -exact -- $o {
      -tag     { set tag $v }
      -short   { set short $v }
      -menu    { set menu $v }
      -command { set command $v }
      -once    { set once $v }
      -state   { set state $v }
      default  { return -code error "xschem::notify: unknown option '$o'" }
    }
  }
  if {$once ne {}} {
    if {![xschem::notify_latch_ok $once $state]} { return 0 }
  }

  ## the rendered sentence: message, then the remedy, in that order
  set line $msg
  if {$msg ne {}} {
    if {$menu ne {}}    { append line " Fix: $menu." }
    if {$command ne {}} { append line " CIW command: $command" }
  }

  ## SINK 1 -- the CIW pane. First, unconditional, catch'd, and resolved by NAME
  ## at call time (that is the rename-able spy point every ASE suite stubs).
  if {[info commands ::ciw_echo] ne {}} {
    if {![catch {::ciw_echo $line $tag}]} { set sinks [xschem::notify_mark ciw] }
  }

  if {$msg eq {}} {
    xschem::notify_record $tag $msg $line {} $menu $command $sinks
    return 1
  }

  ## SINK 2 -- the action log FILE.
  ##
  ## ⚠ THE BODY NO LONGER LIVES HERE (issue 0658). It is `xschem::notify_log`,
  ## defined in src/xschem.tcl BEFORE this file is sourced, because the degraded
  ## bootstrap channel there must write the SAME durable line and invariant I1
  ## forbids two builders of it: the trimright, the trailing-backslash pad, the
  ## empty-message guard and 0657's actionlog_filename honesty gate would
  ## otherwise exist twice, in two files, drifting silently. ONE builder, TWO
  ## consumers -- this sink and the bootstrap. Everything the old comment here
  ## recorded (the `#= `/`#! ` comment form, the replay landmines, why a closed
  ## log cannot be detected from the return of `xschem log_action`) is on
  ## notify_log itself.
  if {[xschem::notify_log $line $tag]} { set sinks [xschem::notify_mark log] }

  ## SINK 3/4 -- style-selected, and the style is read HERE, at call time (I5).
  ##
  ## ⚠ A WHITESPACE-ONLY MESSAGE STOPS HERE. ase::echo returned TWICE: once on
  ## an empty argument and again AFTER `string trimright`. Moving the body here
  ## kept the first return and narrowed the second to the log sink, so a message
  ## that renders as nothing still reached sinks 3/4 -- and `configure -text` is
  ## a REPLACE, not an append. Measured on :99: a parked notice, then
  ## `xschem::notify "\n\n"`, left `.statusbar.12` reading '  '. The same hole
  ## blanks a live *BUSY* (hilight.c:2201). Restore the second return for the Tk
  ## sinks, which is what the moved body did. (Write-up pass, issue 0656.)
  set style ciw
  if {[info exists ::notify_style]} { set style $::notify_style }
  set shortform [xschem::notify_short $short $msg]
  if {[string trim $line] eq {}} {
    xschem::notify_record $tag $msg $line $shortform $menu $command $sinks
    return 1
  }
  if {$style eq {popup}} {
    if {[xschem::notify_popup $line $tag]} { set sinks [xschem::notify_mark popup] }
  } elseif {![xschem::notify_ciw_visible]} {
    ## the CIW is not in front of the user -- withdrawn, iconified, never
    ## created (--nolog), or absent (--nogui). Fall back to the drawing window's
    ## status field. ⚠ THAT IS THE HONEST SCOPE OF "cannot be invisible": those
    ## four states, and NOT occlusion (issue 0659). When the CIW IS mapped the
    ## statusbar is left ALONE: it is shared with *BUSY* (hilight.c:2201) and
    ## must not become ASE's private field.
    ##
    ## ⚠ STILL OPEN, and NOT fixed here: `winfo ismapped` is 1 for a CIW that
    ## is open but STACKED BEHIND the design window, so that ordinary
    ## arrangement still reaches zero visible sinks (issue 0659); the short form
    ## carries no remedy and the field is last-writer-wins (issue 0660).
    if {[xschem::notify_statusbar $shortform $tag]} { set sinks [xschem::notify_mark statusbar] }
  }

  xschem::notify_record $tag $msg $line $shortform $menu $command $sinks
  return 1
}

## Command history state (Up/Down in the entry). hist_pos == llength(history)
## means "on the live line"; the draft typed there is stashed in hist_pending
## by the first Up and restored when Down walks past the newest entry.
set ::ciw_history {}
set ::ciw_hist_pos 0
set ::ciw_hist_pending {}

## Tab-completion: the `xschem` subcommand vocabulary, loaded lazily from the
## build-generated xschem_subcommands.txt (see doc/claude/specs/ciw_autocomplete.md). Empty
## until the first Tab, and stays empty (gracefully) if the file is absent, in
## which case only command/var/path completion work.
set ::ciw_subcommands {}

## Build (or re-show) the CIW. The two panes sit in a vertical panedwindow so
## the split is user-adjustable by dragging the sash (spec decision 9); the
## entry pane starts at its natural one-line height and stays fixed on window
## resize (the log pane takes the extra space).
# ---------------------------------------------------------------------------
# CIW text size.
#
# Both panes -- the log display and the command entry -- share ONE named Tk font,
# and they share it for a timing reason, not a tidiness one: `ciw_create` runs from
# xschem.tcl during startup, which is BEFORE a `--script` rc (cadence_style_rc and
# friends) gets a chance to run. A size read out of a variable at build time would
# therefore always be read too late for an rc to influence, and a literal
# `{Monospace 10}` baked into the widget cannot be changed afterwards at all.
# A NAMED font can: `font configure CiwFont -size N` reaches every widget using it,
# whenever it happens.
#
# $::ciw_font_size (set_ne 10 in xschem.tcl) is the declared default; ciw_set_font_size
# is the setter and works whether or not the CIW has been built yet.
proc ciw_font {} {
  if {![llength [info commands font]]} { return {Monospace 10} }
  if {[lsearch -exact [font names] CiwFont] < 0} {
    set sz 10
    if {[info exists ::ciw_font_size]} { set sz $::ciw_font_size }
    if {[catch {font create CiwFont -family Monospace -size $sz}]} { return {Monospace 10} }
  }
  return CiwFont
}

# Set the CIW text size for both panes. Order-independent: an rc may call this before
# OR after ciw_create, so it records the value AND reconfigures a font that already
# exists. Returns 1 if the size was accepted. Out-of-range values are REFUSED rather
# than clamped -- a CIW rendered at size 1 or 300 is an unusable window, and silently
# "fixing" a typo hides which value the rc actually asked for.
proc ciw_set_font_size {size} {
  if {![string is integer -strict $size] || $size < 4 || $size > 72} { return 0 }
  set ::ciw_font_size $size
  if {[llength [info commands font]] && [lsearch -exact [font names] CiwFont] >= 0} {
    catch {font configure CiwFont -size $size}
  }
  return 1
}

proc ciw_create {} {
  if {[winfo exists .ciw]} {
    ## a bare `raise` is a no-op under Weston/WSLg (issue 0054): use the shared
    ## withdraw+deiconify+activate helper that the Library Manager uses, then put
    ## the keyboard focus on the command entry so the user can type immediately.
    raise_activate_toplevel .ciw
    catch {focus -force .ciw.c.e}
    return
  }
  toplevel .ciw
  ## title shows the full path of the action-log file being displayed (e.g.
  ## /tmp/Xschem.log.38), so the user always knows which file the pane mirrors.
  set _log [xschem get actionlog_filename]
  if {$_log ne {}} {
    wm title .ciw "xschem CIW - [file normalize $_log]"
  } else {
    wm title .ciw {xschem CIW}
  }
  ## closing the CIW must not exit xschem: withdraw, keeping the accumulated
  ## log so a later ciw_create just re-shows it
  wm protocol .ciw WM_DELETE_WINDOW {wm withdraw .ciw}

  ## fat raised sash: the default is a near-invisible few-pixel strip that is
  ## both undiscoverable and a poor drag target (8px was still too thin on a
  ## HiDPI display -- user feedback). Darker background makes the sash band
  ## read as a control, and the cursor signals draggability on hover.
  panedwindow .ciw.p -orient vertical -sashwidth 14 -sashrelief raised \
    -background gray55 -sashcursor sb_v_double_arrow

  # upper pane: read-only log display, fed by ciw_echo
  frame .ciw.l
  text .ciw.l.t -width 80 -height 14 -font [ciw_font] -state disabled \
    -yscrollcommand {.ciw.l.yscroll set}
  scrollbar .ciw.l.yscroll -command {.ciw.l.t yview}
  .ciw.l.t tag configure input  -foreground blue
  .ciw.l.t tag configure result -foreground gray30
  .ciw.l.t tag configure error  -foreground red
  # `note` is a result the user must NOTICE without it being an error: today the
  # only producer is the co-simulation resolver telling the user that the scope
  # recorded by the netlister is not the one its signals actually live in
  # (RULING 5f-1, doc/claude/specs/mixed_signal_signal_browser.md). Without this
  # line the tag is undefined and Tk renders the notice exactly like any other
  # result line, i.e. the visibility the ruling asserts does not exist.
  #
  # ⚠ `dark orange` WAS PRACTICALLY INVISIBLE HERE, and it took a user
  # reading a real notice to say so ("orange on beige... practically
  # unreadable"). MEASURED 2026-09-08 on this widget, WCAG contrast against its
  # own `grey80` ground -- the tag colours are read back off the live text
  # widget, not assumed:
  #
  #     tag      colour        contrast   (4.5 is the usual floor for body text)
  #     input    blue            5.35
  #     result   gray30          5.26
  #     error    red             2.49     <- also failing, see below
  #     note     dark orange     1.45     <- the reported line
  #     note     dark red        6.23     <- what it is now
  #
  # THE DARK SCHEME IS NOT A REASON TO PICK A DIFFERENT RED, and that was worth
  # checking rather than assuming: no red passes on both grounds (dark red is
  # 1.26 on `grey20`, plain red is 2.49/3.16, i.e. failing on both). But this
  # file never branches on `dark_gui_colorscheme` at all, and on `grey20` the
  # tags already here measure blue 1.47, gray30 1.49 and the default black 1.66
  # -- so the CIW is a light-scheme widget throughout, and `dark orange` was the
  # ONE tag that happened to read on dark and fail on the light scheme that
  # ships by default. Making it a light-scheme colour like its four neighbours
  # is consistency, not a new dark-scheme regression; the dark CIW is a separate
  # and larger problem than one tag.
  #
  # ⚠ `error` IS STILL 2.49 AND IS NOW THE SAME HUE. Both facts are real and
  # neither is this change's to settle: a notice is now more legible than an
  # error, which is backwards, and brightness is all that separates them. It is
  # one more line whenever the user wants it.
  #
  # ONE DECISION, TWO WINDOWS: `rdw::_notefg` (src/rdw.tcl) exists to mirror
  # this tag and says so in its own header, so it moved with it.
  .ciw.l.t tag configure note   -foreground {dark red}
  pack .ciw.l.yscroll -side right -fill y
  pack .ciw.l.t -side top -fill both -expand yes

  # lower pane: command entry. A text widget (not an entry) so its height
  # actually FOLLOWS the sash: dragging the sash up gives a taller entry area
  # where long commands wrap visibly. It still starts at one line (decision 9)
  # and Return executes instead of inserting a newline ('break' stops the
  # class binding that would).
  frame .ciw.c
  text .ciw.c.e -height 1 -font [ciw_font] -wrap char -undo 1
  bind .ciw.c.e <Return>   {ciw_exec; break}
  bind .ciw.c.e <KP_Enter> {ciw_exec; break}
  ## shell-style line editing. 'break' everywhere: the Text class bindings
  ## would otherwise also delete one char / move the cursor a display line.
  bind .ciw.c.e <Control-BackSpace> {ciw_delete_word; break}
  bind .ciw.c.e <Up>   {ciw_hist_move -1; break}
  bind .ciw.c.e <Down> {ciw_hist_move  1; break}
  ## Tab completes the token under the cursor (readline/bash style). 'break' is
  ## load-bearing: without it Tk also runs the default <Tab> binding and moves
  ## keyboard focus out of the entry.
  bind .ciw.c.e <Tab> {ciw_complete; break}
  pack .ciw.c.e -side top -fill both -expand yes -padx 3 -pady 5

  .ciw.p add .ciw.l .ciw.c
  ## -stretch needs Tk >= 8.5; without it the default (last pane stretches)
  ## merely makes resizes grow the entry pane instead of the log pane.
  ## -minsize keeps either pane from being collapsed to nothing by the sash.
  catch {
    .ciw.p paneconfigure .ciw.l -stretch always -minsize 60
    .ciw.p paneconfigure .ciw.c -stretch never  -minsize 34
  }
  pack .ciw.p -side top -fill both -expand yes

  ## Window-activation logging (doc/claude/specs/window_numbering.md): the CIW is
  ## window 1. Fire on FocusIn to the toplevel or any of its descendants; the '+'
  ## keeps any other binding and notify_window_active dedupes the repeats.
  bind .ciw <FocusIn> {+notify_window_active 1 CIW}
}

## Append one line to the CIW log pane. 'tag' selects the style: {} for
## mirrored action-log lines, input/result/error for CIW command traffic.
## Called from C (the log_action mirror) and from ciw_exec; safe no-op when
## the CIW does not exist.
proc ciw_echo {line {tag {}}} {
  # headless-safe: under --nogui there is no Tk, so `winfo` itself is undefined
  if {![llength [info commands winfo]] || ![winfo exists .ciw.l.t]} return
  .ciw.l.t configure -state normal
  .ciw.l.t insert end $line\n $tag
  .ciw.l.t configure -state disabled
  .ciw.l.t see end
}

## Cadence-style window-activation log: print "window N activated: <cell>" to the CIW
## when a window becomes the active one. The CIW is window 1, the Library Manager is
## window 2, and editor contexts are 3,4,5,... For an editor window the caller omits
## 'name' and it is filled in from the active schematic's cell. Deduped on
## ::last_active_window so repeated FocusIn events (and WSLg focus thrash) log only on an
## actual change of the active window. Safe no-op when the CIW was never created
## (ciw_echo no-ops); when the CIW is CLOSED it is only withdrawn (its WM_DELETE_WINDOW
## script in ciw_create), so the line still lands in the pane and is there when it is
## reopened. Spec: doc/claude/specs/window_numbering.md.
proc notify_window_active {num {name {}}} {
  global last_active_window
  if {[info exists last_active_window] && $last_active_window eq $num} return
  set last_active_window $num
  ## issue 2123: the Waveforms window is named as its title names it. It is an
  ## editor window with a sheet of no name, so the line read `untitled.sch`,
  ## a sheet nobody made. Asked of the viewer's own record of its canvas
  ## (wviewer::token_for_canvas), at every door that activates the window.
  if {$name eq {}} {
    catch {
      set tok [wviewer::token_for_canvas [xschem get current_win_path]]
      ## (a Waveforms window that is being made is not in that record yet:
      ## wviewer::open names its session, and the window it was asked from,
      ## for the length of the statement that makes the window)
      if {$tok eq {} && [info exists ::wviewer::making]
          && [xschem get current_win_path] ne [lindex $::wviewer::making 1]} {
        set tok [lindex $::wviewer::making 0]
      }
      if {$tok ne {}} { set name [wviewer::title_for $tok] }
    }
  }
  if {$name eq {}} { catch {set name [file tail [xschem get schname]]} }
  ciw_echo "window $num activated: $name" result
}

## Run the command in the entry: echo it (visually distinct), evaluate at
## global scope, show the result or error in the pane, and record it in the
## action log file. Recording happens AFTER evaluation so the file stays
## source-able: a command that errored is written as a '# failed:' comment
## (replaying it would abort the source), a successful one is written raw.
## Delete the word before the cursor, shell-style: skip any whitespace
## immediately behind the cursor first, then eat to the start of the word.
proc ciw_delete_word {} {
  set w .ciw.c.e
  set i [$w index insert]
  while {[$w compare $i > 1.0] && [string is space -strict [$w get "$i -1c"]]} {
    set i [$w index "$i -1c"]
  }
  if {[$w compare $i > 1.0]} { set i [$w index "$i -1c wordstart"] }
  $w delete $i insert
}

## Walk the command history (dir -1 = older, +1 = newer) into the entry.
## History-always semantics (terminal/Virtuoso style): Up recalls even when
## the cursor sits inside a tall wrapped command.
proc ciw_hist_move {dir} {
  set w .ciw.c.e
  set n [llength $::ciw_history]
  if {!$n} return
  set pos [expr {$::ciw_hist_pos + $dir}]
  if {$pos < 0 || $pos > $n} return
  if {$::ciw_hist_pos == $n} { set ::ciw_hist_pending [$w get 1.0 end-1c] }
  set ::ciw_hist_pos $pos
  $w delete 1.0 end
  if {$pos == $n} { $w insert end $::ciw_hist_pending } \
  else           { $w insert end [lindex $::ciw_history $pos] }
}

## Route a captured `puts` (its raw arg list) to the CIW log pane: a stdout write (`puts STRING`
## or `puts stdout STRING`) uses the `result` tag, a `puts stderr STRING` uses the `error` (red)
## tag, and any OTHER channel (a file/socket) or a malformed call is delegated VERBATIM to the real
## puts (saved as ::ciw_saved_puts while capture is active). `-nonewline` is accepted and ignored
## for the console channels (the log pane is line-oriented), but preserved when delegating. Only
## installed for the dynamic extent of a CIW command -- see ciw_exec. Spec: doc/claude/specs/ciw_puts_capture.md.
proc ciw_capture_puts {argl} {
  set a $argl
  if {[lindex $a 0] eq "-nonewline"} {set a [lrange $a 1 end]}
  set n [llength $a]
  ## Bug B (issue 0129): mirror console puts to the action-log FILE too -- but BUFFER it in
  ## ::ciw_out_pending instead of writing now, so ciw_exec can emit it AFTER the command line
  ## (0129 ordering follow-up: output must FOLLOW its command in the transcript, not precede it).
  ## ciw_echo still updates the pane immediately. Only the console forms are buffered; a channel
  ## puts (else) writes to a file, not the console, and must NOT be recorded.
  if {$n == 1} {
    ciw_echo [lindex $a 0] result
    lappend ::ciw_out_pending result [lindex $a 0]
  } elseif {$n == 2 && [lindex $a 0] eq "stdout"} {
    ciw_echo [lindex $a 1] result
    lappend ::ciw_out_pending result [lindex $a 1]
  } elseif {$n == 2 && [lindex $a 0] eq "stderr"} {
    ciw_echo [lindex $a 1] error
    lappend ::ciw_out_pending error [lindex $a 1]
  } else {
    eval [linsert $argl 0 ::ciw_saved_puts]   ;# 8.4-safe form of: ::ciw_saved_puts {*}$argl
  }
  return {}   ;# the real puts returns "" -- keep that (else `lappend`'s value would become the
              ;# result of a command ending in puts, minting a spurious "#= " result line -- 0129)
}

## A command TYPED here by a human is an interactive open, so a bare
## `xschem load <file>` should behave like File>Open: reuse the current window
## only if it is a pristine empty untitled scratch, otherwise open a new window
## (doc/claude/specs/load_window_routing.md). The scheduler routes only when the
## `-gui` flag is present, so inject it. Menu/keybinding opens already pass -gui;
## scripts, --script files and action-log replays do NOT go through here, so they
## keep the in-place behavior the regression suite relies on.
## Only a plain `xschem load ...` is rewritten -- never load_new_window /
## load_backup (no space after "load"), and never when the user already gave a
## routing/scripted flag. The regsub touches only the "xschem load" prefix, so
## braces / spaces / backslashes in the file path are untouched.
proc ciw_interactive_load {cmd} {
  if {[regexp {^xschem[ \t]+load[ \t]} $cmd] &&
      ![regexp -- {[ \t](-gui|-inplace|-window|-nodraw|-keep_symbols|-nofullzoom|-noundoreset|-nosymbols)([ \t]|$)} $cmd]} {
    regsub {^(xschem[ \t]+load)[ \t]} $cmd {\1 -gui } cmd
  }
  return $cmd
}

## Issue 2379: WHERE A TYPED LINE STARTED, SAID AT THE END OF ITS ECHO, AND WHERE IT ENDED,
## SAID AFTER IT. A line typed here acts on the current window, and that is the window whose
## drawing area the pointer went into last: with a second schematic window open, a pointer
## that crossed the other sheet on its way here sent `xschem netlist` or `xschem save` to
## that sheet, and the echo said nothing of it. ciw_line_target answers the words the echo
## ends with, in brackets after three spaces (`> xschem netlist   [sheetB.sch]`), and the
## empty word where the line could go nowhere else:
##   * nothing, while every sheet the editor holds is in ONE window (`xschem windows`, the
##     toplevel of each row: the tabs of one window share theirs), so with one window, tabs
##     or not, the echo is what it always was;
##   * else the file name of the sheet the current window shows, at the level the window is
##     at; a Waveforms window is named `Waveforms <cell>` (ciw_waves_name: its title bar's
##     words without the state's name, which made the echo long);
##   * where another window or tab that is open goes by the same words, the window's number
##     stands before them (`window 4, sheetB.sch`), the number the title bar shows in
##     brackets and the line `window 4 activated:` says. Two Waveforms windows of one cell
##     are told apart by their title bars' own words instead, the state's name and all
##     (`Waveforms <cell> (<state>)`: a Waveforms window's title shows no number), and by
##     the number only where the two titles are the same too.
## The echo's words are asked once, where the echo is written: before the line is evaluated.
## They name the sheet the line STARTED on. A line of several commands can move the place
## itself and act afterwards (`xschem load <file>; xschem netlist`, a way down or up, a
## switch to another window, a typed load that opens its sheet as a tab of the main window):
## what it did after the move was done on another sheet than the echo names. So ciw_exec
## keeps the place the line started on (ciw_line_place: the window's number, the level and
## the file, compared as they are, not by the words) and, when the line has come back and
## the place is another one, writes one more tag after what the line printed and after the
## lines the session log shows here for the line, so that it is the pane's last line, with
## an arrow: `   [-> sheetC.sch]`, the sheet the line ENDED on, in the same words (asked as
## `ciw_line_target end`, which names the place however many windows are left: a line that
## closed its own window is followed by the sheet of the window that is current after it).
## That tag is written only where the echo carried the first one, a line that raised an
## error gets it too, and it goes to this window's pane alone: the history and the session
## log hold the line as it was typed.
proc ciw_waves_name {ctx {title 0}} {
  set tok {} ; catch {set tok [wviewer::token_for_canvas $ctx]}
  if {$tok eq {}} { return {} }
  if {$title} { set t {} ; catch {set t [wviewer::title_for $tok]} ; return $t }
  set cell {} ; catch {set cell [dict get [ase::session_state $tok] design cell]}
  if {$cell eq {}} { set cell [lindex [split $tok /] 1] }
  return [string trim "Waveforms $cell"]
}

proc ciw_line_place {} {
  set place {}
  foreach what {window_number currsch schname} {
    set v {} ; catch {set v [xschem get $what]}
    lappend place $v
  }
  return $place
}

proc ciw_line_target {{at start}} {
  if {[catch {xschem windows} rows]} { return {} }
  if {$at eq {start}} {
    set tops {}
    foreach e $rows { if {[lsearch -exact $tops [lindex $e 1]] < 0} { lappend tops [lindex $e 1] } }
    if {[llength $tops] < 2} { return {} }
  }
  set cur {} ; catch {set cur [xschem get current_win_path]}
  set name [ciw_waves_name $cur]
  if {$name eq {}} { catch {set name [file tail [xschem get schname]]} }
  set twin 0
  foreach e $rows {
    if {[lindex $e 0] eq $cur} { continue }
    ## (a Waveforms window keeps a sheet of no name that nobody made: it goes by its own words)
    set other [ciw_waves_name [lindex $e 0]]
    if {$other eq {}} { set other [file tail [lindex $e 4]] }
    if {$other eq $name} { set twin 1 }
  }
  ## two Waveforms windows of one cell: each by its title bar's own words, unless those are
  ## the same too
  set title [ciw_waves_name $cur 1]
  if {$twin && $title ne {}} {
    set same 0
    foreach e $rows {
      if {[lindex $e 0] ne $cur && [ciw_waves_name [lindex $e 0] 1] eq $title} { set same 1 }
    }
    if {!$same} { set name $title ; set twin 0 }
  }
  set num {} ; catch {set num [xschem get window_number]}
  if {($twin || $name eq {}) && $num ne {}} { set name [string trim "window $num, $name" {, }] }
  if {$at ne {start}} { set name "-> $name" }
  return "   \[$name\]"
}

proc ciw_exec {} {
  set cmd [string trim [.ciw.c.e get 1.0 end-1c]]
  if {$cmd eq {}} return
  ## Issue 2240 (found at its rehearsal): ONE LINE AT A TIME. While a line is under way (its
  ## evaluation below has not come back, for instance because a box it raised waits for an
  ## answer and, by issue 2227's rule, left the keyboard in this line), a second Return here
  ## entered this proc again: the second text was taken out of the line and put into the
  ## history (where door_press_wrapper reads "the typed line" of the first), and the
  ## `rename ::puts` below then failed with Tk's `Application Error` box. Now a second Return
  ## carries out nothing and changes nothing (not `puts`, the history, the session log or the
  ## flags of the first call), the text stays in the line, and one sentence says so.
  if {[info exists ::ciw_exec_under_way] && $::ciw_exec_under_way} {
    ciw_echo "A command is still under way (a box may be waiting for its answer): answer it first. This line was not carried out." error
    return
  }
  ## Issue 2372: ONE PRESS AT A TIME ACROSS THE TWO TYPED DOORS (the note above
  ## tclcmd_log_begin, xschem.tcl). While a text of Tools > `Execute TCL command` is under
  ## way, a line entered here is refused the same way: nothing is carried out, nothing is
  ## written, the text stays in the line and the notes of the text that waits stay as they are.
  if {[info exists ::tclcmd_eval_under_way] && $::tclcmd_eval_under_way} {
    ciw_echo "A text of Tools > Execute TCL command is still under way: let it end, or answer or close the form it waits at, then enter this line again; it was not carried out." error
    return
  }
  set cmd [ciw_interactive_load $cmd]
  ## record into history (failed commands too, bash-style; consecutive
  ## duplicates collapse) and reset the cursor to the live line
  if {$cmd ne [lindex $::ciw_history end]} { lappend ::ciw_history $cmd }
  set ::ciw_hist_pos [llength $::ciw_history]
  set ::ciw_hist_pending {}
  .ciw.c.e delete 1.0 end
  ## issue 2379: with a second window open the echo ends with the sheet the line starts on
  set where_ {} ; catch {set where_ [ciw_line_target]}
  set from_ {} ; if {$where_ ne {}} { catch {set from_ [ciw_line_place]} }
  ciw_echo "> $cmd$where_" input
  ## Capture the command's stdout/stderr `puts` into the log pane, scoped to exactly this command
  ## (spec: ciw_puts_capture.md). Redefine puts around the eval and restore it right after; the
  ## rename pair is balanced and the catch keeps an error from skipping the restore. puts still
  ## returns "" so the result-echo below does not print captured text a second time.
  ## Dedup + echo-suppress (self-log-at-core): reset the flag, and while the command runs tell a
  ## core self-log to write the FILE but skip the CIW mirror (we already echoed the input line).
  xschem log_action -reset
  xschem log_action -suppressecho 1
  set ::ciw_out_pending {} ;# 0129: captured console puts buffers here; emitted after the command
  rename ::puts ::ciw_saved_puts
  proc ::puts {args} {ciw_capture_puts $args}
  ## Bug A (issue 0129): a command that ends the process (exit/quit) never returns to
  ## the post-eval log-write at the tail of this proc, so record it NOW. The action-log
  ## stream is line-buffered, so the newline flushes it to disk before Tcl's exit runs.
  ## This also sets the cmd_logged flag, so the tail below will not duplicate the line.
  if {[regexp {^(exit|quit)(\s|$)} $cmd]} { xschem log_action -noecho $cmd }
  ## issue 1930: what is evaluated here was typed by hand, whatever file may
  ## be sitting in the event loop meanwhile (typed_mark_on in xschem.tcl); the
  ## mark comes off on every way out of the evaluation, an error included
  set typed_ [typed_mark_on]
  unset -nocomplain ::typed_line_declined   ;# issue 2029: set while this line is evaluated, read in ciw_log_outcome
  unset -nocomplain ::door_typed_rest       ;# issue 2232: the same, the commands typed after a door (door_typed_first)
  set ::ciw_exec_under_way 1   ;# issue 2240: down again on every way out of the evaluation, an error included
  set code [catch {uplevel #0 $cmd} res]
  set ::ciw_exec_under_way 0
  typed_mark_off $typed_
  rename ::puts {}
  rename ::ciw_saved_puts ::puts
  xschem log_action -suppressecho 0
  if {$code} {
    ciw_echo $res error
  } elseif {$res ne {}} {
    ciw_echo $res result
  }
  ciw_log_outcome $code $cmd $res
  ## issue 2379: a line that moved the place itself is followed by the sheet it ended on,
  ## after the lines the session log shows here for the line, so that it is the last word
  if {$where_ ne {}} {
    catch {
      if {[ciw_line_place] ne $from_} {
        set end_ [ciw_line_target end]
        if {$end_ ne {}} { ciw_echo $end_ input }
      }
    }
  }
}

## Emit the action-log transcript for a just-run CIW command in console order (issue 0129):
## the COMMAND line first, then its captured console output (::ciw_out_pending, filled by
## ciw_capture_puts), then its result -- so the file reads top-to-bottom like the pane. The
## command line is written only HERE (post-eval), so a FAILED command stays a "# failed:"
## comment rather than a live line that would abort a replay `source`. The `-emitted` guard
## skips our command line when the core already self-logged it (self-log-at-core dedup); the
## buffered output then correctly trails that core line too. Split out of ciw_exec so the
## ordering is unit-testable without the Tk CIW widget.
proc ciw_log_outcome {code cmd res} {
  ## The line of the typed text is written by the one writer of a typed text's line, which
  ## Tools > `Execute TCL command` calls too (typed_outcome_line, xschem.tcl: the comment of
  ## a line that raised, issue 2371; of a line whose question was answered No or Cancel,
  ## issue 2029; the commands typed after a door, issues 2232 and 2296). What the line
  ## printed follows it, then the line of its error or of its result, as before.
  typed_outcome_line $code $cmd
  foreach {kind txt} $::ciw_out_pending { xschem log_action -$kind $txt }
  if {$code} {
    xschem log_action -error $res   ;# D1 (issue 0070): error output as a source-able comment
  } elseif {$res ne {}} { xschem log_action -result $res }
  set ::ciw_out_pending {}
  unset -nocomplain ::door_typed_rest
}

## --- Tab completion ---------------------------------------------------------
## Readline/bash-style completion of the token under the cursor. Spec:
## doc/claude/specs/ciw_autocomplete.md.

## Load the xschem-subcommand vocabulary once, on the first Tab. The file is
## build-generated from scheduler.c (see the Makefile rule) and shipped to
## XSHAREDIR alongside ciw.tcl. A missing file is not an error: the list simply
## stays empty and subcommand completion is a no-op while the other sources work.
proc ciw_load_subcommands {} {
  if {[llength $::ciw_subcommands]} return
  global XSCHEM_SHAREDIR
  set f [file join $XSCHEM_SHAREDIR xschem_subcommands.txt]
  if {[catch {open $f r} fh]} return
  set ::ciw_subcommands [split [string trim [read $fh]] \n]
  close $fh
}

## Longest common prefix of a non-empty list of strings (case-sensitive). Used
## to advance an ambiguous token as far as is unambiguous before listing.
proc ciw_lcp {strings} {
  set pfx [lindex $strings 0]
  foreach s [lrange $strings 1 end] {
    while {![string equal -length [string length $pfx] $pfx $s]} {
      set pfx [string range $pfx 0 end-1]
      if {$pfx eq {}} return {}
    }
  }
  return $pfx
}

## Filesystem candidates for a path token (the fallback source: arguments to
## load/save/instance/... without having to know which subcommands take a path).
## Directories come back with a trailing '/' so a single match descends instead
## of terminating the token. glob expands a leading '~'.
proc ciw_path_candidates {tok} {
  set out {}
  foreach p [glob -nocomplain ${tok}*] {
    if {[file isdirectory $p]} { append p / }
    lappend out $p
  }
  return $out
}

## Candidate list for the token at position 'idx' (tok), given all tokens to the
## left of the cursor. Sources, most-specific first: $variable, xschem
## subcommand (2nd token), Tcl command/proc (1st token), else file path.
proc ciw_candidates {toks idx tok} {
  if {[string index $tok 0] eq "\$"} {
    set pfx [string range $tok 1 end]
    set out {}
    foreach v [info globals ${pfx}*] { lappend out "\$$v" }
    return $out
  }
  if {$idx == 1 && [lindex $toks 0] eq {xschem}} {
    ciw_load_subcommands
    set out {}
    foreach c $::ciw_subcommands {
      if {[string match ${tok}* $c]} { lappend out $c }
    }
    return $out
  }
  if {$idx == 0} {
    return [lsort -unique [info commands ${tok}*]]
  }
  return [ciw_path_candidates $tok]
}

## Replace the current token (its last [string length tok] chars before the
## cursor) with 'full'. A unique, non-directory completion (addspace) gets a
## trailing space so the next token can be typed straight away; a directory
## (ends in '/') and longest-common-prefix insertions never do.
proc ciw_insert_completion {tok full addspace} {
  set w .ciw.c.e
  set n [string length $tok]
  if {$n} { $w delete "insert - $n chars" insert }
  $w insert insert $full
  if {$addspace && [string index $full end] ne "/"} { $w insert insert { } }
}

## The <Tab> handler. The current token is the trailing run of non-whitespace
## before the cursor (empty when the cursor follows a space or the line is
## empty -- then Tab lists everything valid in that position).
proc ciw_complete {} {
  set line [.ciw.c.e get 1.0 insert]
  set toks [regexp -all -inline {\S+} $line]
  if {$line eq {} || [regexp {\s$} $line]} {
    set tok {}
    set idx [llength $toks]
  } else {
    set tok [lindex $toks end]
    set idx [expr {[llength $toks] - 1}]
  }
  set cands [ciw_candidates $toks $idx $tok]
  if {![llength $cands]} { bell; return }
  if {[llength $cands] == 1} {
    ciw_insert_completion $tok [lindex $cands 0] 1
  } else {
    set lcp [ciw_lcp $cands]
    if {[string length $lcp] > [string length $tok]} {
      ciw_insert_completion $tok $lcp 0
    } else {
      ciw_echo [join [lsort $cands] {  }] result
    }
  }
}
