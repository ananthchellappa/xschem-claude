proc place_libmgr_selection {} {
  # Asked first, as the key of the no-connect asks (cadence::place_noconn, issue 2410): in a
  # symbol view and on a read-only sheet nothing is placed, and the notices of the key `i`
  # say so. Before, the engine's refusal was raised inside the key's command and came up as
  # Tk's own error dialog (read-only), or nothing was said at all (a symbol view).
  set shown [expr {[info exists ::has_x] && $::has_x}]
  if {$shown && [string match {*.sym} [xschem get schname]]} { symbol_view_notice ; return }
  if {$shown && [xschem get readonly]} { readonly_notice ; return }
  set sel [libmgr::selection]
  if {[llength $sel] < 2} {
    ciw_echo "select at least a cell in the Library Manager" error
    catch {xschem::short_say "Place: select a cell in the Library Manager first"} ; return
  }
  lassign $sel lib cell view
  if {$view eq ""} { set view symbol }      ;# default to the symbol view
  set f [xschem cellview_path "$lib/$cell" $view]
  if {$f eq "" || ![string match *.sym $f]} {
    ciw_echo "no symbol view for $lib/$cell" error
    catch {xschem::short_say "Place: no symbol view for $lib/$cell"} ; return
  }
  ciform::set_fields [list $lib $cell $view]  ;# remember it for the Create Instance form
  xschem place_symbol $f                      ;# cursor preview; click to drop
}

# Ctrl-Alt-S: locate a cell in the Library Manager (which is raised). Branches on the
# selection (see doc/claude/specs/cadence_note_nav.md):
#   - one instance  -> its master (xschem get_inst_lcv);
#   - nothing        -> the cell currently being viewed (schematic_cellview);
#   - one text note  -> the first "lib/cell" token in the note.
#
# EVERY PRESS ENDS WITH THE LIBRARY MANAGER IN FRONT, HOLDING THE KEYBOARD
# (issue 1738). When there is a cell to locate, `xschem library_manager <cell>`
# raises the window, gives it the keyboard and selects the cell, as it always
# has. When there is none -- the schematic is an untitled one or is in no
# registered library, the selected instance or note names no library cell, or
# the selection is something else -- the same command without a cell brings the
# window forward the same way (and opens it when it is closed), and one line in
# the CIW says why nothing is located. The user's case was the first: the key
# pressed on untitled.sch to get a Library Manager that was behind other
# windows. Before, those four cases wrote the line and raised nothing.
# The reading time of a line that locate_selected_in_libmgr puts into the Library Manager's
# status row, in milliseconds: the status line's own (STATUSMSG_HOLD_MS of src/scheduler.c;
# a row of the suite of issue 2348 holds the two equal).
set ::locate_row_ms 5000
# Takes such a line down from that row (issue 2348): only where the Library Manager is still
# there and its row still SHOWS the line. The row's own text is asked, not what
# libmgr::status last noted: a door of the Library Manager that wrote the row since (a click
# on a library writes it without that note) keeps its line. With no line given, any line of
# this helper that the row shows comes down.
proc locate_row_down {{line {}}} {
  if {![llength [info commands winfo]] || ![winfo exists .libmgr.status]} { return }
  set now [.libmgr.status cget -text]
  if {$line eq {} ? [string match {Locate: *} $now] : $now eq $line} { catch {libmgr::status {}} }
  return
}
proc locate_selected_in_libmgr {} {
  # a line this key left in the Library Manager's status row at an earlier refusal comes down
  # (issue 2348): the key used to get the window writes no line there, and the old one would
  # stand as if it were said now
  catch {locate_row_down}
  set k [cadence::selkind]
  set tag error
  set short {}
  switch -- [lindex $k 0] {
    inst {
      if {![catch {xschem get_inst_lcv} lcv] && $lcv ne {}} { xschem library_manager $lcv ; return }
      set why "cannot resolve the selected instance's cell ($lcv)"
      set short "the selected instance's cell is not found"
    }
    text {
      set lc [cadence::first_libcell [lindex $k 2]]
      if {$lc ne {}} { xschem library_manager $lc ; return }
      set why "no library/cell (lib/cell) in the selected note"
      set short "the selected note names no lib/cell"
    }
    none {
      set lcv [schematic_cellview [xschem get schname]]
      if {$lcv ne {}} { xschem library_manager [lrange $lcv 0 1] ; return }
      # not a mistake of the user's: this is how the key is used to get the window
      set why "current cell is not in a registered library"
      set tag result
    }
    default {
      set why "select one instance, one lib/cell text note, or nothing (for the current cell)"
      set short "select one instance, one lib/cell note or nothing first"
    }
  }
  xschem library_manager
  ciw_echo "$why: Library Manager raised, nothing located" $tag
  # issue 2348: a refusal is also said short in the status line of the schematic window; the
  # case that is no mistake (the key used to get the window) says no short line. The Library
  # Manager that the key just raised can lie over that status line and has the keyboard, so
  # the same line is put in its own status row too
  if {$short ne {}} {
    catch {xschem::short_say "Locate: $short"}
    set line "Locate: $short"
    if {![catch {winfo exists .ciw.l.t} e] && $e} { append line "; see the Command window" }
    catch {libmgr::status $line}
    # that row has no reading time of its own: this line gets the status line's, and comes
    # down then if the row still shows it (one timer; a second refusal starts it anew)
    catch {after cancel $::locate_row_timer}
    set ::locate_row_timer [after $::locate_row_ms [list locate_row_down $line]]
  }
  return
}


