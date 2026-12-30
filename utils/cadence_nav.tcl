# Cadence-style hierarchy navigation helpers for XSchem.
# Loaded from cadence_style_rc. Pure Tcl, no C changes. See
# doc/claude/specs/cadence_bindkey_plan.md.

namespace eval cadence {
  variable last_loc       ;# per-window: last_loc(<win_path>) = {inst1 inst2 ...}
  array set last_loc {}
}

# --- helpers --------------------------------------------------------------

# 1 iff exactly one instance (ELEMENT == type 8) is selected.
#
# ISSUE 0259. This used to ask `xschem get first_sel`, which is a STICKY MEMO, not a live read:
# set_first_sel() (select.c) stores only into an EMPTY slot and the slot is emptied only by
# unselect_all / delete. So select a wire, then an instance, then deselect the wire, and the
# selection really is exactly one instance -- lastsel 1, selected_set {x1} -- while first_sel
# still reports the WIRE. The gate answered 0, Ctrl-X did nothing and said nothing, and
# `xschem descend` on the very same selection returned 1. Measured 2026-08-10.
#
# The live question instead: exactly one object selected, and it is an ELEMENT. `xschem selection`
# is the generic enumerator (scheduler.c, rebuilt on every call) and emits one
# `{type index col id}` row per selected object, so with lastsel already pinned at 1 the single
# row's type word IS the answer. (`xschem selection`, NOT `xschem get selection` -- the latter is
# an unknown `get` key and answers EMPTY with rc 0, silently gating everything to 0; issue 0392.) The accept/reject set is unchanged on every case
# doc/claude/specs/cadence_descend_newwin_ro.md enumerates: nothing selected -> lastsel 0 -> 0;
# instance + wire -> lastsel 2 -> 0; one text/wire -> row type is not `instance` -> 0. Only the
# false refusal changes.
#
# NOT `[llength [xschem selected_set]]`: selected_set hand-wraps each instname in braces with no
# quoting, so an instance whose name= holds an unbalanced brace makes it an INVALID Tcl list and
# llength THROWS -- turning a working Ctrl-X into a propagated Tcl error. Measured, and filed as
# issue 0388. `xschem get selection` carries indices, never user text, so it cannot be poisoned.
#
# `xschem get first_sel` itself is NOT touched: its exact output is pinned string-for-string by
# tests/stable_handles/test_body.tcl and inst_body.tcl. cadence::selkind reads the same stale memo
# for five NON-descend verbs and is filed separately as issue 0382.
proc cadence::one_instance_selected {} {
  if {[xschem get lastsel] != 1} { return 0 }
  return [expr {[lindex [xschem selection] 0 0] eq {instance}}]
}

# Current location as a list of instance names, top -> here.
# sch_path looks like ".Xamp.Xstage1." ; top level is ".".
proc cadence::hier_instnames {} {
  set names {}
  foreach c [split [xschem get sch_path] .] {
    if {$c ne ""} { lappend names $c }
  }
  return $names
}

# --- text-note parsing (pure; unit-testable) ------------------------------
# See doc/claude/specs/cadence_note_nav.md. Charset is \w ([A-Za-z0-9_]); bracketed
# vector instance names are a documented non-match.

# First "library/cell" token anywhere in $text -> {lib cell}, or {} if none.
# Used by Ctrl-Alt-S (locate) and Ctrl-Shift-N (open read-only).
proc cadence::first_libcell {text} {
  if {[regexp {(\w+)/(\w+)} $text -> lib cell]} { return [list $lib $cell] }
  return {}
}

# If $text STARTS WITH a multi-component instance path (word/word/...), return it as a
# list of names; else {}. Used by Ctrl-Alt-D to read a deep location from a note.
proc cadence::deeppath_from_text {text} {
  if {[regexp {^\s*(\w+(?:/\w+)+)} $text -> path]} { return [split $path /] }
  return {}
}

# Classify the current selection for the note-aware shortcuts:
#   none | {inst <n>} | {text <n> <string>} | multi | other
proc cadence::selkind {} {
  set ns [xschem get lastsel]
  if {$ns == 0} { return none }
  if {$ns != 1} { return multi }
  lassign [xschem get first_sel] type n col     ;# ELEMENT==8, xTEXT==16
  if {$type == 8}  { return [list inst $n] }
  if {$type == 16} { return [list text $n [xschem text_string $n]] }
  return other
}

# Walk up to the top. `go_back 1` asks to save when a level is modified; if the
# user cancels, currsch stops decreasing and we abort. 1 = reached top, 0 = stopped.
proc cadence::ascend_to_top {} {
  while {[xschem get currsch] > 0} {
    set before [xschem get currsch]
    xschem go_back 1
    if {[xschem get currsch] >= $before} { return 0 }
  }
  return 1
}

# --- cross-window descend chain (issue 0053) ------------------------------
# A descend into a NEW window/tab links the child to the window it was opened
# from. hi_descend_newwin records ::descend_parent_win()/::descend_entry_level()
# keyed by the child's win_path; these helpers read them so a "return" can walk
# back to the PARENT window instead of ascending the child in place.

# The window this one was descended from ("" if it is not a descend-child).
proc cadence::parent_window {win} {
  if {[info exists ::descend_parent_win($win)]} { return $::descend_parent_win($win) }
  return {}
}
# The level this window was born at (0 if it is not a descend-child). Acts as the
# floor for in-place ascend: at this level the next return steps out to the parent.
proc cadence::entry_level {win} {
  if {[info exists ::descend_entry_level($win)]} { return $::descend_entry_level($win) }
  return 0
}
# Drop a (now stale) link, e.g. when the parent window was closed.
proc cadence::forget_window {win} {
  catch {unset ::descend_parent_win($win)}
  catch {unset ::descend_entry_level($win)}
}
# Is win_path still a live tab/window?
proc cadence::win_live {win} {
  foreach w [xschem windows] { if {[lindex $w 0] eq $win} { return 1 } }
  return 0
}
# Make win the active context AND bring the user's pointer/focus to it. The engine
# context is switched synchronously (so return_to_top's loop sees it); then the pointer
# is WARPED into the target canvas.
#
# Why the warp (issue 0054): with mouse_follows_focus on (the default) the engine
# context follows the POINTER and only switches on EnterNotify. Switching the context
# to $win while the pointer is still over the OLD window desyncs them -- the old
# window's clicks/hover keep acting on $win's context, and hover highlighting in the
# old window stops, until the pointer next crosses a window boundary. Warping the
# pointer into $win makes pointer, Tk focus and context all agree immediately, which is
# the honest meaning of "this window is now active" under focus-follows-mouse. (The WM
# title-bar "active" tint is the window manager's own call -- on WSLg it only updates on
# a click -- so that cosmetic may lag; the schematic itself is fully live.)
proc cadence::focus_window {win} {
  set cur [xschem get current_win_path]
  if {$win eq $cur} return
  xschem new_schematic switch $win
  # Replayable: the Cadence Ctrl-E parent-window hop (issue 0053) was silent, so a
  # replayed session drifted to the wrong window and every later edit landed in the
  # wrong context. Log the switch here at the entry seam, NOT in the C core: the core
  # `new_schematic switch` is shared by tab-strip clicks, alt2 toggle and window-open
  # (all machinery, no-draw), so a core log would flood every tab redraw. focus_window
  # is reached ONLY by the cadence return chain (return_one_level / return_to_top), so
  # this covers exactly the real user hops. The referent is the Tk win_path -- the form
  # `new_schematic switch` resolves natively; in the ordered whole-log replay it is as
  # stable as the monotonic window number (both encode creation order) and the common
  # parent `.drw` is rock-solid. Logged AFTER the same-window early-out above so a no-op
  # switch records nothing. (cf. new_blank_window's create_window log, issue 0055.)
  # Issue 2232: the line carries the sheet the window shows, as every tab's line does
  # (tab_line_log, xschem.tcl): given again where that window holds another sheet, the
  # bare line let the save after it write that sheet's file.
  tab_line_log
  catch {
    set top [winfo toplevel $win]
    set curtop {}
    if {[winfo exists $cur]} { set curtop [winfo toplevel $cur] }
    # Bring the target's TOP-LEVEL to the front via the shared helper (raises reliably on
    # WSLg without the creep the old re-map caused -- issue 0054). Only when the target is a
    # DIFFERENT OS window (no point raising the window we are already on).
    if {[winfo exists $top] && $top ne $curtop} {
      raise_activate_toplevel $top
      update idletasks
    }
    if {[winfo exists $win]} {
      # mouse_follows_focus (default) ties the engine context to the POINTER, switching
      # only on EnterNotify; warp the pointer into the target canvas so pointer, Tk focus
      # and context agree (else the old window's clicks/hover keep acting on the new
      # context, and the old window's hover stops, until the pointer crosses a boundary).
      # When the windows overlap (the "under another window" case) the raise above already
      # slides the now-top canvas under the stationary pointer, firing a real EnterNotify;
      # the warp additionally covers side-by-side / multi-monitor layouts.
      event generate $win <Motion> -warp 1 \
        -x [expr {[winfo width $win] / 2}] -y [expr {[winfo height $win] / 2}]
      focus -force $win
    }
  }
}

# Ctrl-E: return one level. Inside a window, ascend in place until it is back at the
# level it was descended-into-new-window at (its entry level); then the next return
# moves focus to the PARENT window (the child stays open). A window with no descend
# link ascends in place, exactly like the default xschem go_back. (issue 0053)
proc cadence::return_one_level {} {
  set win    [xschem get current_win_path]
  set cur    [xschem get currsch]
  set entry  [cadence::entry_level $win]
  set parent [cadence::parent_window $win]
  if {$cur > $entry} {
    xschem go_back            ;# unwind in-place descents made within this window
    return
  }
  if {$parent ne {} && [cadence::win_live $parent]} {
    cadence::focus_window $parent   ;# step out to the parent window; leave this child open
    # issue 0201 D7: a live command mode (ASE Direct Plot) follows the user across the
    # hop instead of being left seized on a canvas she is no longer looking at. This is
    # a re-home, not a suspend: the command was never interrupted, so the queue, the
    # count and the prompt carry over untouched. A no-op when nothing is armed, and a
    # no-op while a descend's own suspend is in flight.
    catch {cmdmode::rehome [xschem get current_win_path]}
    return
  }
  if {$parent ne {}} { cadence::forget_window $win }   ;# stale link: parent gone -> fall back
  if {$cur > 0} {
    xschem go_back            ;# root / plain window: ascend in place
  } else {
    ciw_echo "already at top level"
    # issue 2348: said short where the designer looks too (xschem::short_say, issue 2321);
    # the proc answers nothing, as it did when the sentence was its last command
    catch {xschem::short_say "Already at the top level"}
    return
  }
}

# --- actions --------------------------------------------------------------

# Ctrl-Shift-N: schematic of selected instance, new window, read-only, always fresh.
# issue 2359: THE DOOR IS TWO LINES OF THE SESSION LOG, AND ONLY WHERE IT MADE A WINDOW. The
# engine's open writes no line for the window (`xschem schematic_in_new_window force window`
# for a block; `xschem load_new_window -window <file>` for a note's cell, which writes its
# line on the file chooser's road only). The block arm wrote none at all: every line written
# after the key belongs to the new window, and a log given again carried those lines out in
# the window the key was pressed in. The note arm wrote `xschem set readonly 1` alone: given
# again, no window came and the PARENT was made read-only. Both arms now end here
# (cadence::new_window_readonly; `before`: the windows that were there before the open).
# Where a window came that was not there before, its line is written first: the open the
# engine makes for a block (schematic_in_new_window(), src/actions.c: `create_window noalert
# <the sheet>`, a real window, no `Already open` question), with the sheet the new window
# shows; then that window is made read-only and that line is written. The new window is
# found by its path, not by being in front: after the engine's `Already open` question
# (a note whose cell is open elsewhere, answered OK) the window the key was pressed in may be
# in front again when the open is back, and the read-only switch then fell on IT. The window
# that was in front is left in front. Where no window came (every place taken, the question
# left, no display to ask it on) nothing is made read-only and no line is written: the note
# arm made the window the key was pressed in read-only there. Answers the new window's path,
# or nothing.
proc cadence::window_paths {} {
  set o {}
  catch { foreach e [xschem windows] { lappend o [lindex $e 0] } }
  return $o
}
proc cadence::new_window_readonly {before} {
  set new {}
  foreach w [cadence::window_paths] { if {$w ni $before} { set new $w } }
  if {$new eq {}} { return {} }
  set front [xschem get current_win_path]
  if {$front ne $new} { xschem new_schematic switch $new }
  xschem log_action [list xschem new_schematic create_window noalert [xschem get schname]]
  xschem set readonly 1
  xschem log_action "xschem set readonly 1"
  if {$front ne $new} { xschem new_schematic switch $front }
  return $new
}
# Open file $f read-only in a NEW top-level OS window (the libmgr::open_view_ro recipe):
# load into a real window, force read-only, and defer a repaint for WSLg (issue 0052).
# Answers the new window's path, or nothing where none came (cadence::new_window_readonly).
proc cadence::open_file_readonly_newwin {f} {
  set before [cadence::window_paths]
  xschem load_new_window -window $f
  set new [cadence::new_window_readonly $before]
  if {$new ne {}} { after 120 [list force_window_repaint $new 0] }
  return $new
}

# Ctrl-Shift-N: open a schematic view read-only in a NEW top-level window. Acts on:
#   - the one selected instance's schematic (force a real window even in tabbed mode), or
#   - the first "lib/cell" token in a selected text note (see cadence_note_nav.md).
proc cadence::open_inst_sch_readonly {} {
  set k [cadence::selkind]
  switch -- [lindex $k 0] {
    inst {
      # 'force' => open even if already loaded; 'window' => real top-level OS window.
      set before [cadence::window_paths]
      if {[xschem schematic_in_new_window force window] == 0} {
        ciw_echo "selected instance has no schematic view" error
        catch {xschem::short_say "Open read-only: the selected instance has no schematic view"} ; return
      }
      cadence::new_window_readonly $before
      ciw_echo "opened [xschem get schname] (read-only) in [xschem get current_win_path]"
    }
    text {
      set lc [cadence::first_libcell [lindex $k 2]]
      if {$lc eq {}} {
         ciw_echo "no library/cell (lib/cell) in the selected note" error
         catch {xschem::short_say "Open read-only: the selected note names no lib/cell"} ; return
       }
      lassign $lc lib cell
      set f [xschem cellview_path "$lib/$cell" schematic]
      if {$f eq {}} {
        ciw_echo "no schematic view for $lib/$cell" error
        catch {xschem::short_say "Open read-only: no schematic view for $lib/$cell"} ; return
      }
      # where no window came the engine has said why (every place taken, `Already open` left)
      set new [cadence::open_file_readonly_newwin $f]
      if {$new eq {}} { return }
      ciw_echo "opened $lib/$cell (read-only) in $new"
    }
    default {
      ciw_echo "select one instance, or a lib/cell text note, to open its schematic (read-only)" error
      catch {xschem::short_say "Open read-only: select one instance or one lib/cell note first"}
      return
    }
  }
}

# Ctrl-N: open a NEW blank editor window (a fresh untitled.sch scratchpad) WITHOUT touching
# the schematic the user is in. 'create_window' forces a real top-level window even under the
# tabbed interface; the empty filename gives a blank untitled schematic; create_new_window
# clones the .drw (cadence) bindings into it. See doc/claude/specs/cadence_new_blank_window.md.
proc cadence::new_blank_window {} {
  xschem new_schematic create_window {}
  xschem log_action "xschem new_schematic create_window {}"   ;# replayable (cf. issue 0055)
  ciw_echo "new blank window: [xschem get current_win_path]"
}

# Ctrl-Alt-Shift-N: the no-connect symbol of the devices library in hand (issue 2410). An
# output left open on purpose gets a no-connect, and a bussed no-connect as wide as the bus
# covers a bus. The symbol is the one the Create Instance form resolves for devices / noconn /
# symbol (the registry of this session), else the one the search path gives for
# devices/noconn.sym; it is put in hand by `xschem place_symbol`, as the Library Manager's
# selection is by Ctrl-Alt-N: the preview follows the pointer, a press puts it down, Esc gives
# it up. Refused where Create Instance is: in a symbol view and on a read-only sheet, with
# the same box and sentence (with no display `xschem place_symbol` raises its own error).
# The file of the no-connect symbol, or {} where this session has none.
proc cadence::noconn_symbol {} {
  set f {}
  catch {set f [xschem cellview_path devices/noconn symbol]}
  if {$f ne {} && [string match {*.sym} $f] && [file isfile $f]} { return $f }
  set f {}
  catch {set f [abs_sym_path devices/noconn.sym]}
  if {$f ne {} && [file isfile $f]} { return $f }
  return {}
}
proc cadence::place_noconn {} {
  set shown [expr {[info exists ::has_x] && $::has_x}]
  if {$shown && [string match {*.sym} [xschem get schname]]} { symbol_view_notice ; return }
  if {$shown && [xschem get readonly]} { readonly_notice ; return }
  set f [cadence::noconn_symbol]
  if {$f eq {}} {
    ciw_echo "no no-connect symbol: the libraries of this session hold no devices/noconn" error
    catch {xschem::short_say "Place no-connect: no devices/noconn in this session's libraries"}
    return
  }
  xschem place_symbol $f
}

# Ctrl-X: descend into selected instance's schematic; no-op if no instance selected.
# With descend_readonly set (the cadence default) this opens the child read-only.
proc cadence::descend_into_inst {} {
  if {![cadence::one_instance_selected]} { return }
  # -fallback, issue 0979: Ctrl-X is a control a person presses. Without it, a copy
  # whose "schematic" setting names a file that is not there put the person one
  # level down on a blank, EDITABLE page named after the missing file -- inside the
  # mode whose whole purpose is looking without touching.
  xschem descend -fallback
}

# "Descend schematic (edit)": descend, then force the child editable regardless of
# the read-only-by-default. Bindable to a key; NOT wired to the canvas context menu (the
# comment claiming so was stale -- issue 0259: this proc has no caller in the tree today).
proc cadence::descend_into_inst_edit {} {
  if {![cadence::one_instance_selected]} { return }
  xschem descend -fallback
  cadence::make_editable
}

# Ctrl-Shift-X: descend into the ONE selected instance's schematic view in a NEW
# top-level window, read-only -- the exact flow of E -> [x] New Window -> OK (the
# hi_descend dialog's new-window destination, read-only mode default). No-op unless
# exactly one instance is selected. Unlike Ctrl-Shift-N (open_inst_sch_readonly),
# which opens the child as a fresh top-level, this is a REAL descend: hi_descend_newwin
# preserves the parent hierarchy path (copy_hierarchy), links the child back to its
# parent window for the Ctrl-E/Alt-E return chain (issue 0053), and copies highlights.
# See doc/claude/specs/cadence_descend_newwin_ro.md.
proc cadence::descend_into_inst_newwin_ro {} {
  if {![cadence::one_instance_selected]} { return }
  hi_descend target=new_window mode=readonly
}

# Ctrl-2 / Ctrl-Shift-2: flip the CURRENT view's edit mode (Cadence "Make Editable"
# / "Make Read Only"). A read-only view becomes editable even if its file is
# write-protected (in-memory edits; saving may still be blocked). The action is
# logged so it replays, and echoed to the CIW.
proc cadence::make_editable {} {
  # issue 2348: a key that had nothing to do says so where the designer looks, in two words
  if {![xschem get readonly]} { ciw_echo "[xschem get current_name]: already editable" ; catch {xschem::short_say "Already editable"} ; return }
  xschem set readonly 0
  xschem log_action "xschem set readonly 0"
  ciw_echo "[xschem get current_name]: now EDITABLE"
}
proc cadence::make_readonly {} {
  if {[xschem get readonly]} { ciw_echo "[xschem get current_name]: already read-only" ; catch {xschem::short_say "Already read-only"} ; return }
  xschem set readonly 1
  xschem log_action "xschem set readonly 1"
  ciw_echo "[xschem get current_name]: now READ-ONLY"
}

# Alt-E: return to the TOP of the descend chain. Repeatedly return one level --
# unwinding in-place descents within a window, then hopping to its parent window --
# until the ROOT window (no live parent) is at its top, and leave focus there. The
# intermediate child windows stay open (return is a focus move, not a close, issue
# 0053). Remembers the deepest location for Alt-X (descend_to_last) on the root window.
proc cadence::return_to_top {} {
  set start [xschem get current_win_path]
  if {[xschem get currsch] == 0 && [cadence::parent_window $start] eq {}} {
    ciw_echo "already at top level" error
    catch {xschem::short_say "Already at the top level"}   ;# issue 2348, as cadence::return_one_level
    return
  }
  # the deepest window carries the full top->here hierarchy path (copy_hierarchy),
  # so capture it here for Alt-X before we start walking back up.
  set loc [cadence::hier_instnames]
  set guard 0
  while {1} {
    set win [xschem get current_win_path]
    set cur [xschem get currsch]
    set parent [cadence::parent_window $win]
    set live [expr {$parent ne {} && [cadence::win_live $parent]}]
    if {!$live && $cur == 0} break               ;# root window at its top -> done
    if {[incr guard] > 500} break                ;# safety net
    cadence::return_one_level
    # nothing moved (e.g. a save prompt was cancelled in go_back) -> stop
    if {[xschem get current_win_path] eq $win && [xschem get currsch] == $cur} break
  }
  set root [xschem get current_win_path]
  if {[xschem get currsch] != 0} {
    ciw_echo "return-to-top stopped at [xschem get sch_path] (unsaved edits)" error
    catch {xschem::short_say "Return to top: stopped at [xschem get sch_path], unsaved edits there"}   ;# issue 2348
    return
  }
  set cadence::last_loc($root) $loc
  ciw_echo "at top in $root; remembered: $loc  (Alt-X to return)"
}

# Descend engine: from the current window, ascend to top and then descend through the
# given top-relative list of instance names, level by level (select-by-name + descend).
# Shared by Alt-X (descend_to_last) and Ctrl-Alt-D (deeploc_note, descend-from-note).
# Returns 1 on reaching the leaf, 0 (with a ciw_echo) on the first failure.
proc cadence::descend_instnames {names} {
  if {![cadence::ascend_to_top]} {
    ciw_echo "cannot return to top to begin descent" error
    catch {xschem::short_say "Descend: could not return to the top to begin"}   ;# issue 2348, and the two below
    return 0
  }
  foreach name $names {
    # issue 2278: `own`, a deselect xschem makes for the way down (the file of the session
    # log gets the line, the Command window is not told)
    xschem unselect_all own
    if {[xschem select instance $name] == 0} {
      ciw_echo "instance '$name' not found while descending to $names" error
      catch {xschem::short_say "Descend: instance '$name' is not found on the way down"} ; return 0
    }
    # -fallback, issue 0979: Alt-X and Ctrl-Alt-D walk a remembered path back down.
    # A copy whose bound schematic file is missing used to break the walk AND strand
    # the person part-way down it.
    if {[xschem descend -fallback] == 0} {
      ciw_echo "cannot descend into '$name'" error
      catch {xschem::short_say "Descend: cannot descend into '$name'"} ; return 0
    }
  }
  return 1
}

# Alt-X: descend back into the location remembered by the last Alt-E for this window.
proc cadence::descend_to_last {} {
  set win [xschem get current_win_path]
  if {![info exists cadence::last_loc($win)] || $cadence::last_loc($win) eq ""} {
    ciw_echo "no remembered location for this window (use Alt-E first)" error
    catch {xschem::short_say "Go back down: no place is remembered for this window, use Alt-E first"} ; return
  }
  set loc $cadence::last_loc($win)
  if {[cadence::descend_instnames $loc]} { ciw_echo "descended back to: $loc" }
}

# --- Ctrl-Alt-D: deep-location <-> text-note round trip -------------------
# See doc/claude/specs/cadence_note_nav.md.

# The deep location remembered by the last Alt-E for $win, "/"-joined (e.g. "Xamp/Xstage1"),
# or "" if none. Testable seam for the write path.
proc cadence::remembered_path {win} {
  if {![info exists cadence::last_loc($win)] || $cadence::last_loc($win) eq {}} { return {} }
  return [join $cadence::last_loc($win) /]
}

# Create a text note pre-filled with $txt and hand it to interactive placement. Mirrors
# place_text() (actions.c) but KEEPS the seed: place_text clears tctx::retval, so it cannot
# be pre-filled through it. enter_text pre-fills its entry from tctx::retval; the user may
# edit, then click to drop the note (xschem move_objects = cursor-follow placement).
proc cadence::place_note_prefilled {txt} {
  # issue 2349: this is a door of the text form too. While a form with the text form's own Tk
  # name is up the text form cannot come up (Tk raised its error box here): the door asks the
  # one question of the other doors first, says their sentence and leaves with nothing done
  if {![catch {text_door_form_up_say} up] && $up} { return 0 }
  set ::tctx::retval $txt
  if {![info exists ::tctx::hsize] || $::tctx::hsize eq {}} { set ::tctx::hsize 0.4 }
  if {![info exists ::tctx::vsize] || $::tctx::vsize eq {}} { set ::tctx::vsize 0.4 }
  set ::props {}
  enter_text {text:} normal
  set t $::tctx::retval
  if {$t eq {}} { return 0 }
  set x [xschem get mousex_snap] ; set y [xschem get mousey_snap]
  xschem text $x $y 0 0 $t $::props $::tctx::hsize 1      ;# create + draw (vsize=hsize)
  xschem select text [expr {[xschem get texts] - 1}]
  xschem move_objects                                     ;# cursor-follow; click to place
  return 1
}

# Ctrl-Alt-D: round-trip a deep hierarchy location through a text note.
#   - nothing selected -> WRITE the location remembered by the last Alt-E as a "/"-joined
#     note, placed by the user.
#   - a text note that STARTS WITH a "word/word/..." instance path -> READ it and descend
#     there using the Alt-X engine (cadence::descend_instnames).
proc cadence::deeploc_note {} {
  set k [cadence::selkind]
  switch -- [lindex $k 0] {
    none {
      set path [cadence::remembered_path [xschem get current_win_path]]
      if {$path eq {}} {
        ciw_echo "no remembered location (use Alt-E from a deep view first)" error
        catch {xschem::short_say "Deep location: none is remembered, use Alt-E from a deep view first"} ; return
      }
      cadence::place_note_prefilled $path
    }
    text {
      set names [cadence::deeppath_from_text [lindex $k 2]]
      if {$names eq {}} {
        ciw_echo "selected note is not a deep location (word/word/...)" error
        catch {xschem::short_say "Deep location: the selected note is no word/word/... path"} ; return
      }
      if {[cadence::descend_instnames $names]} { ciw_echo "descended to: [join $names /]" }
    }
    default {
      ciw_echo "Ctrl-Alt-D: select nothing (save Alt-E location) or a word/word/... note (descend)" error
      catch {xschem::short_say "Deep location: select nothing or one word/word/... note first"}
      return
    }
  }
}
