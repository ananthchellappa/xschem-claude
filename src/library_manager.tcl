# library_manager.tcl — a Cadence-style Library Manager (library-manager Phase 7).
#
# Layout follows the Cadence Library Manager: three always-visible columns,
# left to right, in a resizable paned window:
#
#     +-----------+-----------+-----------+
#     | Library   | Cell      | View      |
#     |  devices  |  res      |  schematic|
#     |  examples |  nmos4    |  symbol   |
#     |  logic    |  ...      |           |
#     +-----------+-----------+-----------+
#
# Selecting a library fills the Cell column; selecting a cell fills the View
# column. Double-click a view (or use the buttons) to open the schematic or
# place the symbol. (A Category column, as in Cadence, can slot between Library
# and Cell once xschem grows a category model; it is intentionally omitted now.)
#
# Built entirely on the read-only query commands:
#   xschem libraries / lib_cells <lib> / cell_views <lib> <cell>
# and the resolver `xschem cellview_path <lib/cell> <view>` (flat- and
# lib/cell/view-aware). Open with:  library_manager   (or Tools -> Library Manager)

namespace eval libmgr {
  variable sel_lib  "" ;# currently selected library name
  variable sel_cell "" ;# currently selected cell name
  variable suppress_select 0 ;# 1 while refresh_after drives the panes programmatically:
                             ;# the bound <<TreeviewSelect>> handlers are no-op'd so the
                             ;# deferred select events don't re-clear the Cell/View panes
                             ;# we just populated (see refresh_after / locate).
  variable suppress_after {} ;# pending `after idle` id that re-enables the handlers;
                             ;# cancelled+rescheduled per refresh_after so two cascades
                             ;# in one event-loop turn share a single reset that fires
                             ;# only after BOTH have populated (issue 0024).
  variable new_window 1 ;# open schematics in a new window/tab (vs the current one)
  variable hist_counter 0 ;# unique-id source for History dialog windows
  variable hist_msg       ;# array: history-window path -> dict(hash -> message)
  array set hist_msg {}
  variable last_status "" ;# the last sentence put on the status line, kept so a
                          ;# dialog can re-show the SAME sentence rather than
                          ;# word a second one (D5-4; issue 0799).
}

# Bring the (existing) Library Manager window to the front AND give it the
# keyboard focus. Plain `focus` cannot move focus across toplevels, so when
# another window (e.g. the CIW) is the active one it would be ignored -- we use
# `focus -force`. It is re-asserted at idle so this also works for a window that
# was just created and is not yet mapped. See doc/claude/specs/library_manager_launch.md.
proc libmgr::raise_to_front {} {
  set w .libmgr
  if {![winfo exists $w]} return
  # Bring it to the front via the shared helper (raises without the North-West creep
  # that the old re-map caused on every CTRL-ALT-S, issue 0054); then focus the list.
  raise_activate_toplevel $w
  catch {focus -force $w.pw.lib.lb}
  after idle [list libmgr::refocus $w]
}
proc libmgr::refocus {w} {
  if {[winfo exists $w]} { catch {focus -force $w.pw.lib.lb} }
}

# --- every modal prompt's way out ------------------------------------------
# Issues 0998 and 0999. Every prompt in this file parks in
# `vwait libmgr::dlg_done`, which comes back only when something WRITES that
# variable. OK, Cancel, Return and Escape all write it. The window manager's
# close button writes nothing on its own, and neither does the prompt being
# destroyed from underneath -- which is what happens when the Library Manager
# itself is closed over an open prompt. The toplevel goes away and the wait
# stays, so the press that opened it goes on waiting for an answer that can
# never arrive, invisibly, until the user quits.
#
# Both now mean exactly what Cancel means: 0 is already the only non-accepting
# value every prompt in this file reads (`if {$ok == 1}` is the accepting arm
# everywhere), so a user who closes the window gets what they asked for.
#
# NO TIMEOUT IS ARMED HERE, deliberately: a window that closes itself while
# somebody is typing in it is a worse defect than the one being fixed.
#
# dlg_vanished exists because <Destroy> fires for every CHILD widget too, and
# an entry being torn down must not be read as the user cancelling -- only the
# toplevel itself counts.
proc libmgr::dlg_vanished {w d} {
  variable dlg_done
  if {$w eq $d} { set dlg_done 0 }
}
proc libmgr::dlg_way_out {d} {
  wm protocol $d WM_DELETE_WINDOW [list set libmgr::dlg_done 0]
  bind $d <Destroy> [list libmgr::dlg_vanished %W $d]
}

# The optional argument is a list: a single element is a library name; a
# {lib cell} or {lib cell view} list pre-selects and scrolls to that entry
# (e.g. `xschem library_manager [xschem get_inst_lcv]`). With no arg this is the
# plain open/raise.
proc libmgr::open {{lcv {}}} {
  set w .libmgr
  if {[winfo exists $w]} {
    # single window: bring the existing one forward and focus it rather than
    # building a second one. See doc/claude/specs/library_manager_launch.md.
    libmgr::raise_to_front
    # Raised with no cell to go to (Tools > Library Manager, or Ctrl-Alt-S with
    # nothing to locate, issue 1738): what is selected here stays selected.
    # The refresh empties the Cell and View panes, so it is put back after it.
    if {$lcv eq {}} { set lcv [libmgr::selection] }
    libmgr::refresh
    libmgr::locate $lcv
    return
  }
  toplevel $w
  wm title $w "Library Manager"
  wm geometry $w 760x460

  ## Window-activation logging (doc/claude/specs/window_numbering.md): the Library
  ## Manager is window 2. Fire on FocusIn to the toplevel or any descendant; the '+'
  ## preserves any other binding and notify_window_active dedupes the repeats.
  bind $w <FocusIn> {+notify_window_active 2 {Library Manager}}

  ttk::panedwindow $w.pw -orient horizontal
  # NOTE: $w.pw is packed LAST (after the bottom status/button bars below) — the
  # treeview's -height 20 makes the pane request more than the 460px window, so if
  # it were packed first with -expand it would claim the whole cavity and clip the
  # Open/Place/Refresh/Close bar off the bottom (fixed bottom bars must be packed
  # before the expanding central widget).

  # a bold font for git-tracked rows (doc/claude/specs/library_git.md §4.3). Derived from the
  # treeview's default font so it matches; created once.
  if {[lsearch -exact [font names] LibMgrBold] < 0} {
    catch {font create LibMgrBold {*}[font actual TkDefaultFont] -weight bold}
  }
  # one column = header label + treeview + scrollbar, in a frame added to the
  # pane. ttk::treeview (not listbox) so each row can carry a per-row font: a
  # revision-controlled library/cell/view renders bold. The treeview ROW ID is
  # the item name, so [$lb children {}] is the ordered name list and selection /
  # lookup are by name.
  foreach {col title} {lib Library cell Cell view View} {
    set f [ttk::frame $w.pw.$col]
    ttk::label $f.h -text $title -anchor w -padding {4 2}
    ttk::treeview $f.lb -show tree -selectmode browse -height 20 \
            -yscrollcommand "$f.sb set"
    $f.lb column #0 -width 150
    $f.lb tag configure tracked -font LibMgrBold
    ttk::scrollbar $f.sb -orient vertical -command "$f.lb yview"
    grid $f.h  -row 0 -column 0 -columnspan 2 -sticky we
    grid $f.lb -row 1 -column 0 -sticky nsew
    grid $f.sb -row 1 -column 1 -sticky ns
    grid rowconfigure $f 1 -weight 1
    grid columnconfigure $f 0 -weight 1
    $w.pw add $f -weight 1
  }

  ttk::label $w.status -anchor w -relief sunken -padding {4 2} -text "select a library"
  pack $w.status -side bottom -fill x

  ttk::frame $w.b
  ttk::button $w.b.open  -text "Open" -command libmgr::open_view
  ttk::button $w.b.place -text "Place symbol"   -command libmgr::place_symbol
  ttk::checkbutton $w.b.neww -text "New window" -variable libmgr::new_window
  ttk::button $w.b.ref   -text "Refresh"        -command libmgr::refresh
  ttk::button $w.b.close -text "Close"          -command "destroy $w"
  pack $w.b.open $w.b.place $w.b.neww $w.b.ref -side left -padx 4 -pady 4
  pack $w.b.close -side right -padx 4 -pady 4
  pack $w.b -side bottom -fill x

  # expanding 3-pane area fills whatever is left ABOVE the status + button bars
  pack $w.pw -side top -fill both -expand 1

  # guard against the deferred-select clobber: a programmatic `selection set` (in
  # refresh_after/locate) queues a <<TreeviewSelect>> that would re-run on_lib and
  # wipe the Cell/View panes after we filled them. Skip the handler while suppressed.
  bind $w.pw.lib.lb  <<TreeviewSelect>> {if {!$libmgr::suppress_select} libmgr::on_lib}
  bind $w.pw.cell.lb <<TreeviewSelect>> {if {!$libmgr::suppress_select} libmgr::on_cell}
  bind $w.pw.view.lb <<TreeviewSelect>> {if {!$libmgr::suppress_select} libmgr::on_view}
  bind $w.pw.cell.lb <Double-1>         libmgr::open_view
  bind $w.pw.view.lb <Double-1>         libmgr::open_view

  libmgr::build_menus $w
  libmgr::build_menubar $w
  bind $w.pw.lib.lb  <Button-3> {libmgr::ctx_post lib  %x %y %X %Y}
  bind $w.pw.cell.lb <Button-3> {libmgr::ctx_post cell %x %y %X %Y}
  bind $w.pw.view.lb <Button-3> {libmgr::ctx_post view %x %y %X %Y}

  libmgr::populate_libs
  # a freshly created window should also come up focused, even if another
  # toplevel (the CIW, the main window) was active when it was launched.
  libmgr::raise_to_front
  libmgr::locate $lcv
}

# Pre-select and scroll to a {lib cell view} entry across the three panes (a
# single list argument, like libmgr::open: cell/view optional, e.g.
# `libmgr::locate [libmgr::selection]`). Reuses refresh_after for the actual
# selection wiring, then scrolls each chosen row into view; reports the first
# missing piece on the status bar. A no-op for an empty list or no window.
proc libmgr::locate {lcv} {
  lassign $lcv lib cell view
  if {![winfo exists .libmgr] || $lib eq ""} return
  # refresh_after selects lib -> cell -> view across the three panes and scrolls
  # each into view (treeview `see`). It is the single source of truth for the
  # cascade; the old per-pane listbox lookups here errored on the ttk::treeview.
  libmgr::refresh_after $lib $cell $view
}

# Per-column right-click menus, built once and re-targeted on each click.
proc libmgr::build_menus {w} {
  catch {destroy $w.mlib $w.mcell $w.mview}

  menu $w.mlib -tearoff 0
  $w.mlib add command -label "New cell…"    -command libmgr::ctx_new_cell
  $w.mlib add command -label "New library…" -command libmgr::ctx_new_library
  $w.mlib add separator
  $w.mlib add command -label "Show Checkouts" -command libmgr::ctx_show_checkouts
  $w.mlib add command -label "Check in…"      -command libmgr::ctx_checkin_lib
  $w.mlib add command -label "History"        -command libmgr::ctx_history_lib
  $w.mlib add separator
  $w.mlib add command -label "Remove from list" -command libmgr::ctx_unregister_lib
  $w.mlib add separator
  $w.mlib add command -label "Refresh" -command libmgr::refresh

  menu $w.mcell -tearoff 0
  $w.mcell add command -label "Open"             -command libmgr::open_view
  $w.mcell add command -label "Open (read-only)" -command libmgr::open_view_ro
  $w.mcell add separator
  $w.mcell add command -label "Check out"        -command libmgr::ctx_checkout_cell
  $w.mcell add command -label "Check in…"        -command libmgr::ctx_checkin_cell
  $w.mcell add command -label "Cancel checkout"  -command libmgr::ctx_cancel_checkout_cell
  $w.mcell add command -label "History"          -command libmgr::ctx_history_cell
  $w.mcell add separator
  $w.mcell add command -label "Copy…"   -command libmgr::ctx_copy_cell
  $w.mcell add command -label "Rename…" -command libmgr::ctx_rename_cell
  $w.mcell add command -label "Delete"       -command libmgr::ctx_delete_cell
  $w.mcell add separator
  $w.mcell add command -label "New cell…" -command libmgr::ctx_new_cell
  $w.mcell add command -label "New view…" -command libmgr::ctx_new_view

  menu $w.mview -tearoff 0
  $w.mview add command -label "Open"             -command libmgr::open_view
  $w.mview add command -label "Open (read-only)" -command libmgr::open_view_ro
  $w.mview add command -label "Compile and Check" -command libmgr::ctx_compile_check ;# issue 2443
  $w.mview add separator
  $w.mview add command -label "Check out"        -command libmgr::ctx_checkout_view
  $w.mview add command -label "Check in…"        -command libmgr::ctx_checkin_view
  $w.mview add command -label "Cancel checkout"  -command libmgr::ctx_cancel_checkout_view
  $w.mview add command -label "History"          -command libmgr::ctx_history_view
  $w.mview add separator
  $w.mview add command -label "Copy…"   -command libmgr::ctx_copy_view
  $w.mview add command -label "Rename…" -command libmgr::ctx_rename_view
  $w.mview add command -label "New view…" -command libmgr::ctx_new_view
  $w.mview add separator
  $w.mview add command -label "Delete view" -command libmgr::ctx_delete_view
}

# The window's real menubar (the panes also have right-click popups). The
# Maintain cascade hosts the git revision-control reports (doc/claude/specs/library_git.md).
proc libmgr::build_menubar {w} {
  set mb $w.menubar
  catch {destroy $mb}
  menu $mb -tearoff 0
  $w configure -menu $mb
  menu $mb.maintain -tearoff 0
  $mb add cascade -label Maintain -menu $mb.maintain
  $mb.maintain add command -label "Show Status…" -command libmgr::show_status
  $mb.maintain add command -label "History…"     -command libmgr::show_history
}

# Modal multi-select library picker shared by the Maintain reports. Ctrl/Shift-
# click extends the selection (selectmode extended). Returns the chosen library
# names, or {} on Cancel / empty selection.
proc libmgr::maintain_picker {title} {
  variable dlg_done
  set d .libmgr.mp
  catch {destroy $d}
  toplevel $d
  wm title $d $title
  wm transient $d .libmgr
  ttk::label $d.l -text "Select one or more libraries (Ctrl/Shift-click):" -anchor w
  listbox $d.lb -selectmode extended -exportselection 0 \
          -yscrollcommand "$d.sb set" -width 32 -height 14
  ttk::scrollbar $d.sb -orient vertical -command "$d.lb yview"
  foreach name [libmgr::lib_names] { $d.lb insert end $name }
  ttk::frame $d.b
  ttk::button $d.b.ok     -text OK     -command {set libmgr::dlg_done 1}
  ttk::button $d.b.cancel -text Cancel -command {set libmgr::dlg_done 0}
  pack $d.b.ok $d.b.cancel -side left -padx 4
  grid $d.l  -row 0 -column 0 -columnspan 2 -sticky we  -padx 6 -pady {6 2}
  grid $d.lb -row 1 -column 0 -sticky nsew -padx {6 0} -pady 2
  grid $d.sb -row 1 -column 1 -sticky ns   -padx {0 6} -pady 2
  grid $d.b  -row 2 -column 0 -columnspan 2 -pady 6
  grid rowconfigure $d 1 -weight 1
  grid columnconfigure $d 0 -weight 1
  bind $d <Escape> {set libmgr::dlg_done 0}
  libmgr::dlg_way_out $d
  set dlg_done -1
  catch {grab $d}; focus $d.lb
  vwait libmgr::dlg_done
  set res {}
  if {$dlg_done == 1} { foreach i [$d.lb curselection] { lappend res [$d.lb get $i] } }
  catch {destroy $d}
  return $res
}

# Maintain → Show Status: pick libraries, render their untracked / pending
# cellviews in the read-only viewdata text window.
proc libmgr::show_status {} {
  set libs [libmgr::maintain_picker "Show Status — pick libraries"]
  if {![llength $libs]} return
  viewdata [lib_git_status_report $libs] ro
}

# Maintain → History: pick libraries, render their git log in viewdata.
proc libmgr::show_history {} {
  set libs [libmgr::maintain_picker "History — pick libraries"]
  if {![llength $libs]} return
  viewdata [lib_git_history_report $libs] ro
}

# Right-click at widget coords ($x,$y) in column $col: select the row under the
# pointer, sync the panes, then post that column's menu. `identify item x y`
# needs BOTH coordinates (a single arg misparses as the legacy `identify x y`).
proc libmgr::ctx_post {col x y rootx rooty} {
  set lb .libmgr.pw.$col.lb
  set id ""
  catch {$lb identify item $x $y} id
  if {$id ne ""} {
    $lb selection set $id; $lb focus $id
    switch -- $col { lib {libmgr::on_lib} cell {libmgr::on_cell} view {libmgr::on_view} }
  }
  if {$col eq {view}} { libmgr::compile_check_state }
  catch {tk_popup .libmgr.m$col $rootx $rooty}
}

# Compile and Check is for a Verilog-A view (issue 2443); greyed on another one.
proc libmgr::compile_check_state {} {
  set lcv [libmgr::current_view]
  set is [expr {[llength $lcv] && [veriloga_view_file {*}$lcv] ne {}}]
  catch {.libmgr.mview entryconfigure "Compile and Check" -state [expr {$is ? {normal} : {disabled}}]}
}

# helper: the selected item NAME in a pane treeview, or "" if none. The row id is
# the item name, so the selection is already the name.
proc libmgr::cursel {lb} {
  set s [$lb selection]
  if {$s eq {}} { return "" }
  return [lindex $s 0]
}

# Fill pane $col's treeview with $names (clearing first); rows whose name is a key
# of the $tracked dict (used as a set) get the bold `tracked` tag. Row id == name.
proc libmgr::pane_fill {col names {tracked {}}} {
  set t .libmgr.pw.$col.lb
  $t delete [$t children {}]
  foreach n $names {
    $t insert {} end -id $n -text $n
    if {[dict exists $tracked $n]} { $t item $n -tags tracked }
  }
}
proc libmgr::pane_clear {col} {
  set t .libmgr.pw.$col.lb
  $t delete [$t children {}]
}

# --- git-tracked sets driving the bold tag (doc/claude/specs/library_git.md §4.3) --------
# Each returns a dict used as a set; empty (nothing bold) when the library is not
# under git or git is absent (lib_git_tracked_set degrades to {}). A library is
# bold if it holds any tracked datafile; a cell if any of its views are tracked;
# a view if its own datafile is tracked.
proc libmgr::tracked_libs {} {
  set out [dict create]
  foreach pair [xschem libraries] {
    if {[dict size [lib_git_tracked_set [lindex $pair 1]]] > 0} { dict set out [lindex $pair 0] 1 }
  }
  return $out
}
proc libmgr::tracked_cells {lib} {
  set out [dict create]
  set path [library_resolve $lib]
  if {$path eq ""} { return $out }
  dict for {cv v} [lib_git_tracked_set $path] { dict set out [lindex [split $cv /] 0] 1 }
  return $out
}
proc libmgr::tracked_views {lib cell} {
  set out [dict create]
  set path [library_resolve $lib]
  if {$path eq ""} { return $out }
  dict for {cv v} [lib_git_tracked_set $path] {
    lassign [split $cv /] c view
    if {$c eq $cell} { dict set out $view 1 }
  }
  return $out
}

proc libmgr::populate_libs {} {
  variable sel_lib; variable sel_cell
  set names {}
  foreach pair [xschem libraries] { lappend names [lindex $pair 0] }
  libmgr::pane_fill lib $names [libmgr::tracked_libs]
  libmgr::pane_clear cell
  libmgr::pane_clear view
  set sel_lib ""; set sel_cell ""
}

proc libmgr::refresh {} {
  if {[winfo exists .libmgr]} { libmgr::populate_libs }
}

# library selected -> fill the Cell column, clear the View column
proc libmgr::on_lib {args} {
  variable sel_lib; variable sel_cell
  set sel_lib [libmgr::cursel .libmgr.pw.lib.lb]
  set sel_cell ""
  libmgr::pane_clear cell
  libmgr::pane_clear view
  if {$sel_lib ne ""} {
    libmgr::pane_fill cell [xschem lib_cells $sel_lib] [libmgr::tracked_cells $sel_lib]
  }
  .libmgr.status configure -text "library: $sel_lib"
}

# cell selected -> fill the View column
proc libmgr::on_cell {args} {
  variable sel_lib; variable sel_cell
  set sel_cell [libmgr::cursel .libmgr.pw.cell.lb]
  libmgr::pane_clear view
  if {$sel_lib ne "" && $sel_cell ne ""} {
    libmgr::pane_fill view [xschem cell_views $sel_lib $sel_cell] [libmgr::tracked_views $sel_lib $sel_cell]
  }
  .libmgr.status configure -text "$sel_lib / $sel_cell"
}

proc libmgr::on_view {args} {
  variable sel_lib; variable sel_cell
  set v [libmgr::cursel .libmgr.pw.view.lb]
  .libmgr.status configure -text "$sel_lib / $sel_cell / $v"
}

# the {lib cell} currently selected, or {} if incomplete
proc libmgr::current_cell {} {
  variable sel_lib; variable sel_cell
  if {$sel_lib eq "" || $sel_cell eq ""} { return {} }
  return [list $sel_lib $sel_cell]
}

# the {lib cell view} to open: the selected view, or (if only a cell is chosen)
# its schematic if present else its first view. {} if nothing usable.
proc libmgr::current_view {} {
  variable sel_lib; variable sel_cell
  if {$sel_lib eq "" || $sel_cell eq ""} { return {} }
  set v [libmgr::cursel .libmgr.pw.view.lb]
  if {$v eq ""} {
    set views [xschem cell_views $sel_lib $sel_cell]
    if {[lsearch $views schematic] >= 0} { set v schematic } \
    elseif {[llength $views] > 0} { set v [lindex $views 0] } \
    else { return {} }
  }
  return [list $sel_lib $sel_cell $v]
}

# Report exactly what is currently selected in the panes, as a list graded by
# how deep the selection goes (the inverse of libmgr::locate /
# `xschem library_manager <lcv>`):
#   nothing selected      -> {}                        (empty)
#   only a library        -> {libName}                 (1-element list)
#   library + cell        -> {libName cellName}
#   library + cell + view -> {libName cellName viewName}
# Unlike current_view, this does NOT infer a default view -- it reports the view
# only when one is actually selected. Returns {} if the window is not open.
proc libmgr::selection {} {
  variable sel_lib; variable sel_cell
  if {![winfo exists .libmgr] || $sel_lib eq ""} { return {} }
  set out [list $sel_lib]
  if {$sel_cell eq ""} { return $out }
  lappend out $sel_cell
  set view [libmgr::cursel .libmgr.pw.view.lb]
  if {$view ne ""} { lappend out $view }
  return $out
}

# View-type dispatch table (the item-02/03 ASE dispatch seam,
# doc/claude/specs/ase_l.md): which handler opens a view. When the resolved
# datafile $path is given its EXTENSION is authoritative (codebase doctrine: a
# view's editor type comes from its <cell>.<ext> datafile, not its label —
# library_defs.tcl cellview_resolve), which makes both mismatch directions
# safe: a view named 'mystate' holding a .state never reaches `xschem load`,
# and a view named 'ngspice_state1' holding a .sch still opens in the editor.
# Without a path the view NAME decides (a *_state* name -> ASE, `verilog` /
# `veriloga` -> text). Returns a handler proc (called as
# `<handler> $lib $cell $view`) or the token `editor` (status-quo load arms).
#
# `editor` means `xschem load`, and `xschem load` on a NON-SCHEMATIC text file
# does not fail: it skips every line and leaves an empty schematic whose
# schname is that file, marked unmodified — so the next save writes an empty
# .sch over the source. That is why .v/.va must divert here and not merely
# "look nicer in the tree". Measured against
# xschem_libraries_oa/ngspice_verilog_cosim_ase/counter/verilog/counter.v; see
# the §B preamble of doc/claude/specs/mixed_signal_signal_browser.md.
proc libmgr::view_handler {view {path {}}} {
  # extension wins when we have a datafile, view name is the fallback — the one
  # table in library_defs.tcl decides both.
  set type [expr {$path ne {} ? [view_type_of_ext [file extension $path]] : $view}]
  switch -- [view_type_opener $type] {
    ase     { return ase::open_state }
    text    { return libmgr::open_text_view }
    default { return editor }
  }
}

# Handler for every view whose opener is `text` — source code (verilog,
# veriloga) and prose (text: a cell's README, doc/claude/specs/text_view_type.md).
# Hand the datafile to the configured text editor. edit_file already falls back
# to the internal text window when $editor is not executable
# (editor-missing-fallback), so this needs no display check of its own.
#
# Logs NO action line, like the ASE arm: `edit_file` spawns an external process,
# which is not a replayable xschem operation — a replay must not fork gvim.
# The $ro flag is accepted for handler-signature parity with ase::open_state and
# reported honestly: an external editor is not ours to make read-only.
proc libmgr::open_text_view {lib cell view {ro 0}} {
  set path [xschem cellview_path "$lib/$cell" $view]
  if {$path eq {}} { libmgr::status "no $view view for $lib/$cell"; return 0 }
  ## (a Verilog-A view that is opened to be read is not checked when it is closed: issue 2447)
  ## (the view is named here: a library whose folder is a link is not found from the path)
  set closing {}
  if {[view_type_of_ext [file extension $path]] eq {veriloga}} { set closing [expr {$ro ? {none} : [list $lib/$cell $view]}] }
  edit_file $path 0 $closing
  set note [expr {$ro ? " (an external editor cannot be forced read-only)" : ""}]
  libmgr::status "opened $lib/$cell/$view in the text editor$note"
  return 1
}

# --- compile and check (issue 2443) -----------------------------------------
# The right-click entry of a Verilog-A view. veriloga_check_begin and _end
# (library_defs.tcl) do the work, this file runs the compiler between them
# from the event loop and shows the answer in ONE window, .vacheck, that the
# next check fills again. One check at a time: a press while one runs brings
# its window up and starts nothing.
#   vacheck(run)   1 while a compiler runs
#   vacheck(ref) vacheck(view)   what the window is about
#   vacheck(rref) vacheck(rview) vacheck(quiet)   what is checked now; 1: an editor was closed,
#                    nobody pressed anything (issue 2447)
#   vacheck(queue)   {ref view quiet} each: checked after the one that runs
#   vacheck(before)  the answers with errors that the window showed since the queue began
#   vacheck(ctx) vacheck(chan) vacheck(said) vacheck(timer)   the run
#   vacheck(first)   {file line} the Open button opens; line 0: none known
proc libmgr::ctx_compile_check {} {
  set lcv [libmgr::current_view]
  if {$lcv eq {}} return
  lassign $lcv lib cell view
  libmgr::compile_check $lib/$cell $view
}

# Answers 1 where a check was started (or done), 0 where none was.
# $quiet 1 (issue 2447): an editor on the view was closed. The window comes up where there are
# errors or warnings, and never takes the keyboard; else one line in the Command window says it.
proc libmgr::compile_check {ref view {quiet 0}} {
  variable vacheck
  foreach {k v} {run 0 queue {} before {} quiet 0} { if {![info exists vacheck($k)]} { set vacheck($k) $v } }
  if {$vacheck(run)} {
    set same [expr {$ref eq $vacheck(rref) && $view eq $vacheck(rview)}]
    if {$quiet} { libmgr::vacheck_add $ref $view 1 ; return 0 }
    if {!$same} {
      if {$vacheck(quiet)} {
        ## the check that runs is one nobody asked for: this one is asked for, and comes next
        libmgr::vacheck_add $ref $view 0
        libmgr::status "$ref $view is checked after $vacheck(rref) $vacheck(rview)"
        return 0
      }
      libmgr::status "one check at a time: $vacheck(rref) $vacheck(rview) is still being compiled"
    }
    ## (this check began at a close and is not in the log: the press puts it there)
    if {$same && $vacheck(quiet)} { xschem log_action [list veriloga_check $ref $view] }
    set vacheck(quiet) 0
    set vacheck(ref) $vacheck(rref)
    set vacheck(view) $vacheck(rview)
    set vacheck(first) [list [dict get $vacheck(ctx) path] 0]
    libmgr::vacheck_window
    libmgr::vacheck_running   ;# (the window may be a new one: closed meanwhile)
    raise_activate_toplevel .vacheck
    return 0
  }
  if {[catch {veriloga_check_begin $ref $view [expr {$quiet ? 2 : 1}]} ctx]} {
    libmgr::status "compile and check: $ctx"
    if {[libmgr::vacheck_there] && $ref eq $vacheck(ref) && $view eq $vacheck(view)} { libmgr::vacheck_stopped $ctx }
    libmgr::vacheck_next
    return 0
  }
  ## what a replay runs: the check without a window, which waits for its compiler. A check that
  ## an editor's close began is not in the log: the replay closes no editor (issue 2447)
  if {!$quiet} { xschem log_action [list veriloga_check $ref $view] }
  set vacheck(rref) $ref
  set vacheck(rview) $view
  set vacheck(quiet) $quiet
  set vacheck(ctx) $ctx
  set vacheck(said) [expr {[dict exists $ctx said] ? [dict get $ctx said] : {}}]
  set vacheck(cut) 0
  if {!$quiet} {
    set vacheck(before) {}
    set vacheck(ref) $ref
    set vacheck(view) $view
    set vacheck(first) [list [dict get $ctx path] 0]
    libmgr::vacheck_window
    raise_activate_toplevel .vacheck
  }
  if {[dict exists $ctx answer]} { libmgr::vacheck_show [dict get $ctx answer] ; return 1 }
  set job [dict get $ctx job]
  if {[catch {::open "|[dict get $job cmd] 2>@1" r} ch]} { ;# (`open` alone is libmgr::open)
    set vacheck(said) $ch
    libmgr::vacheck_show [veriloga_compile_end $job 1 $ch {}]
    return 1
  }
  set vacheck(run) 1
  set vacheck(chan) $ch
  fconfigure $ch -blocking 0
  fileevent $ch readable libmgr::vacheck_read
  ## `timeout` ends the compiler; this one is for a machine without it, and for a compiler that
  ## does not go when it is told to
  set vacheck(timer) {}
  set limit $::veriloga_compile_timeout
  if {$limit > 0} { set vacheck(timer) [after [expr {$limit * 1000 + 3000}] libmgr::vacheck_late] }
  libmgr::vacheck_running
  return 1
}

# issue 2447: a check for later: one entry for a view, loud where one of its askers pressed for it.
proc libmgr::vacheck_add {ref view quiet} {
  variable vacheck
  set q {}
  foreach e $vacheck(queue) {
    lassign $e r v qu
    if {$r eq $ref && $v eq $view} { set quiet [expr {$quiet && $qu}] } else { lappend q $e }
  }
  set vacheck(queue) [lappend q [list $ref $view $quiet]]
}
# The next one, from the event loop: the answer before it is painted first.
proc libmgr::vacheck_next {} {
  variable vacheck
  if {[llength $vacheck(queue)]} { after 1 libmgr::vacheck_take } else { set vacheck(before) {} }
}
proc libmgr::vacheck_take {} {
  variable vacheck
  if {$vacheck(run) || ![llength $vacheck(queue)]} return
  set e [lindex $vacheck(queue) 0]
  set vacheck(queue) [lrange $vacheck(queue) 1 end]
  libmgr::compile_check {*}$e
}
# Is the window there? (0 with no display, where `winfo` is not.)
proc libmgr::vacheck_there {} { return [expr {[llength [info commands ::winfo]] && [winfo exists .vacheck]}] }
# Is it there, and about what is checked now?
proc libmgr::vacheck_mine {} {
  variable vacheck
  return [expr {[libmgr::vacheck_there] && $vacheck(ref) eq $vacheck(rref) && $vacheck(view) eq $vacheck(rview)}]
}

# The window while the compiler works.
proc libmgr::vacheck_running {} {
  variable vacheck
  if {![libmgr::vacheck_mine]} return
  set limit $::veriloga_compile_timeout
  libmgr::vacheck_fill "Compiling…" [list [list {} [dict get $vacheck(ctx) path]] \
    [list {} "$::veriloga_compiler is at work[expr {$limit > 0 ? ", for at most $limit s" : {}}]. The program can be used meanwhile."]]
  .vacheck.b.open configure -text "Open in Editor"
  .vacheck.b.again configure -state disabled
  libmgr::vacheck_least
}

proc libmgr::vacheck_read {} {
  variable vacheck
  set ch $vacheck(chan)
  if {[catch {read $ch 65536} got]} { set got {} }
  ## (what a compiler run wild writes is read and dropped)
  if {[string length $vacheck(said)] < 1000000} { append vacheck(said) $got } elseif {$got ne {}} { set vacheck(cut) 1 }
  if {![eof $ch]} return
  fconfigure $ch -blocking 1
  set rc [catch {close $ch} e]
  libmgr::vacheck_ended $rc $::errorCode
}

proc libmgr::vacheck_late {} {
  variable vacheck
  fileevent $vacheck(chan) readable {}
  catch {close $vacheck(chan)}   ;# not blocking: nothing is waited for
  dict set vacheck(ctx) job bounded 1
  libmgr::vacheck_ended 1 {CHILDSTATUS 0 124}
}

proc libmgr::vacheck_ended {rc code} {
  variable vacheck
  after cancel $vacheck(timer)
  set vacheck(run) 0
  libmgr::vacheck_show [veriloga_compile_end [dict get $vacheck(ctx) job] $rc $vacheck(said) $code]
}

# xschem ends while a compiler runs: what that one would leave in the netlist folder goes.
proc libmgr::vacheck_quit {} {
  variable vacheck
  if {![info exists vacheck(run)] || !$vacheck(run)} return
  foreach d [list [file dirname [dict get $vacheck(ctx) job tmp]] [dict get $vacheck(ctx) tmpdir]] {
    if {$d ne {}} { catch {file delete -force -- $d} }
  }
}

# The answer, in the window and in one line of the Library Manager's status bar.
proc libmgr::vacheck_show {answer} {
  variable vacheck
  if {[catch {veriloga_check_end $vacheck(ctx) $answer $vacheck(said)} res]} {
    set res [dict create head "The check could not be finished: $res" items {} notes {} errors 1 warnings 0 \
               first [list [dict get $vacheck(ctx) path] 0] path [dict get $vacheck(ctx) path]]
  }
  ## issue 2447: an editor on the view was closed while it was compiled. Where the text moved, this
  ## answer is of an older one, and the next check has the one that counts. Where it did not (the
  ## compile's end has just compared), this IS the answer of that close too, warnings and all
  set path [dict get $res path]
  set k -1
  foreach e $vacheck(queue) {
    incr k
    if {[lindex $e 0] ne $vacheck(rref) || [lindex $e 1] ne $vacheck(rview)} continue
    if {[lindex $answer 0] eq {changed} || ![lindex $e 2]} { libmgr::vacheck_next ; return }
    set vacheck(queue) [lreplace $vacheck(queue) $k $k]
    ## said as a close's is: the window of a press may be gone by now
    set vacheck(quiet) 1
    break
  }
  if {$vacheck(quiet) && [lindex $answer 0] eq {changed}} {
    if {![info exists vacheck(again)]} { set vacheck(again) 0 }
    if {[veriloga_editors_on $path]} {
      if {[libmgr::vacheck_mine]} { libmgr::vacheck_stopped "[file tail $path] is open in an editor: it is checked when that is closed." }
      libmgr::vacheck_next
      return
    }
    ## (a text that never comes to rest: the fifth answer is shown as it is)
    if {[incr vacheck(again)] < 5} {
      libmgr::vacheck_add $vacheck(rref) $vacheck(rview) 1
      libmgr::vacheck_next
      return
    }
  }
  set vacheck(again) 0
  set head "[dict get $vacheck(ctx) label]: [dict get $res head]"
  libmgr::status $head
  if {$vacheck(quiet)} {
    set nocc [expr {[lindex $answer 0] eq {nocompiler}}]
    if {$nocc} { set head "[dict get $vacheck(ctx) label]: not checked: the compiler '$::veriloga_compiler' was not found on PATH" }
    set bad [expr {!$nocc && [dict get $res errors] + [dict get $res warnings] > 0}]
    if {!$bad && !$nocc && [dict exists $vacheck(ctx) answer]} { append head " (nothing changed since it was compiled)" }
    libmgr::vacheck_say $head [expr {$bad || $nocc ? {error} : {}}]
    if {$bad && [llength [info commands ::winfo]]} {
      if {[libmgr::vacheck_there] && ![libmgr::vacheck_mine] && $vacheck(shown) ne {}} { lappend vacheck(before) $vacheck(shown) }
      set vacheck(ref) $vacheck(rref)
      set vacheck(view) $vacheck(rview)
      libmgr::vacheck_quietly
    } elseif {$nocc || ![libmgr::vacheck_mine]} {
      if {$nocc && [libmgr::vacheck_mine]} { .vacheck.b.again configure -state normal }
      libmgr::vacheck_next
      return
    }
  }
  set vacheck(first) [dict get $res first]
  if {![libmgr::vacheck_mine]} { libmgr::vacheck_next ; return }
  set vacheck(shown) [expr {[dict get $res errors] + [dict get $res warnings] > 0 ? $head : {}}]
  set lines {} ; set n 0
  foreach it [dict get $res items] {
    if {[incr n] > 200} { lappend lines [list item "… and [expr {[llength [dict get $res items]] - 200}] more that are not shown."] ; break }
    lappend lines [list item [veriloga_item_line $it [dict get $res path]]]
    foreach d [lindex $it 5] { lappend lines [list code $d] }
    lappend lines {{} {}}
  }
  if {$vacheck(cut)} { lappend lines [list item "The compiler wrote more than a million characters: the rest was dropped, and errors in it are neither shown nor counted."] }
  foreach l [dict get $res notes] { lappend lines [list {} $l] }
  foreach l $vacheck(before) { lappend lines [list item "Before this one, $l."] }
  libmgr::vacheck_fill [dict get $res head] $lines
  lassign $vacheck(first) f ln
  set txt "Open in Editor"
  if {$ln > 0 && [llength [editor_line_args $f $ln]] > 1} {
    set txt "Open at Line $ln"
  }
  .vacheck.b.open configure -text $txt
  .vacheck.b.again configure -state normal
  libmgr::vacheck_least
  libmgr::vacheck_next
}

# The window about a check that has no answer: one sentence, and it can check again.
proc libmgr::vacheck_stopped {msg} {
  libmgr::vacheck_fill $msg {}
  .vacheck.b.open configure -text "Open in Editor"
  .vacheck.b.again configure -state normal
}

# issue 2447: one line in the Command window (on stderr where there is none).
proc libmgr::vacheck_say {line {tag {}}} { catch {::xschem::notify_safe $line $tag} }

# The window up, or up again from an icon, without the keyboard: whoever types goes on typing
# where they are. A window that says `active` is given no keyboard by the window manager when it
# is mapped; once it is up it is an ordinary window again (a click in it gives it the keyboard).
proc libmgr::vacheck_quietly {} {
  set w .vacheck
  if {![winfo exists $w]} { libmgr::vacheck_window ; set up 0 } else { set up [winfo ismapped $w] }
  if {!$up} {
    wm focusmodel $w active
    if {[wm state $w] in {iconic withdrawn}} { wm deiconify $w }
    update idletasks
    after 1000 {if {[winfo exists .vacheck]} { wm focusmodel .vacheck passive }}
  }
  catch {raise $w}
}

# The window is never narrower than its row of buttons, nor lower than that row, the sentence
# above and a few lines between: asked of the widgets, whose size goes with the font.
proc libmgr::vacheck_least {} {
  set w .vacheck
  update idletasks
  if {![winfo exists $w]} return
  set wd [expr {min([winfo reqwidth $w.b] + 8, [winfo screenwidth $w])}]
  set ht [expr {min([winfo reqheight $w.b] + 12 + 3 * [winfo reqheight $w.b.close], [winfo screenheight $w] - 60)}]
  wm minsize $w $wd $ht
  if {![regexp {^([0-9]+)x([0-9]+)} [wm geometry $w] -> gw gh] || $gw <= 1} { set gw $::libmgr::vacheck(w) ; set gh $::libmgr::vacheck(h) }
  if {$gw < $wd || $gh < $ht} { wm geometry $w [expr {max($gw, $wd)}]x[expr {max($gh, $ht)}] }
}

# $lines: {tag text} each
proc libmgr::vacheck_fill {head lines} {
  variable vacheck
  if {![winfo exists .vacheck]} return
  .vacheck.head configure -text $head
  set t .vacheck.f.t
  $t configure -state normal
  $t delete 1.0 end
  foreach l $lines { $t insert end [lindex $l 1]\n [lindex $l 0] }
  $t configure -state disabled
  $t yview moveto 0
  wm title .vacheck "Compile and Check: $vacheck(ref) $vacheck(view)"
}

# (the file may be one the view includes: at the editor's close the view is checked, issue 2447)
proc libmgr::vacheck_open {} {
  variable vacheck
  edit_file {*}$vacheck(first) [list $vacheck(ref) $vacheck(view)]
}

# The window: a sentence, the text (wrapped, never scrolled sideways), the buttons. The
# buttons are packed first, so that they stay in view in a window dragged small.
proc libmgr::vacheck_window {} {
  set w .vacheck
  if {[winfo exists $w]} return
  set ::libmgr::vacheck(shown) {}
  toplevel $w
  set wd [expr {min(820, [winfo screenwidth $w] - 60)}]
  set ht [expr {min(420, [winfo screenheight $w] - 120)}]
  wm geometry $w ${wd}x$ht
  set ::libmgr::vacheck(w) $wd
  set ::libmgr::vacheck(h) $ht
  ttk::frame $w.b
  ttk::button $w.b.open  -text "Open in Editor" -command libmgr::vacheck_open
  ttk::button $w.b.again -text "Check Again" \
    -command {libmgr::compile_check $libmgr::vacheck(ref) $libmgr::vacheck(view)}
  ttk::button $w.b.close -text Close -command [list destroy $w]
  pack $w.b.open $w.b.again -side left -padx 4
  pack $w.b.close -side right -padx 4
  pack $w.b -side bottom -fill x -padx 4 -pady 6
  font create libmgr_vacheck_bold {*}[font actual TkDefaultFont] -weight bold
  ttk::label $w.head -font libmgr_vacheck_bold -anchor w -justify left
  bind $w.head <Configure> {%W configure -wraplength [expr {max(100, %w - 4)}]}
  pack $w.head -side top -fill x -padx 8 -pady {8 4}
  ttk::frame $w.f
  text $w.f.t -wrap word -width 20 -height 4 -font TkTextFont -state disabled -yscrollcommand "$w.f.sb set"
  ttk::scrollbar $w.f.sb -orient vertical -command "$w.f.t yview"
  $w.f.t tag configure item -font libmgr_vacheck_bold
  $w.f.t tag configure code -font TkFixedFont
  pack $w.f.sb -side right -fill y
  pack $w.f.t -side left -fill both -expand 1
  pack $w.f -side top -fill both -expand 1 -padx 8
  bind $w <Escape> [list destroy $w]
  bind $w.head <Destroy> {catch {font delete libmgr_vacheck_bold}}
}

# open the selected view in its editor (schematic OR symbol), in a new window or
# the current one per the "New window" checkbox. Non-editor views (ASE
# simulation states) divert to their view_handler instead.
proc libmgr::open_view {args} {
  variable new_window
  set lcv [libmgr::current_view]
  if {$lcv eq {}} { return 0 }
  lassign $lcv lib cell view
  set f [xschem cellview_path "$lib/$cell" $view]
  if {$f eq {}} { .libmgr.status configure -text "no $view view for $lib/$cell"; return 0 }
  # ASE dispatch: a non-editor view never reaches `xschem load`. Its arm logs
  # NO action line (read-only viewer — same allowlist doctrine as do_history*/
  # do_show_checkouts) and skips the deferred force_window_repaint below (no
  # editor window was touched).
  set handler [libmgr::view_handler $view $f]
  if {$handler ne {editor}} { return [$handler $lib $cell $view] }
  set made_ 1   ;# issue 2252: 0 where the door was given up or refused (nothing was opened)
  # action-log: record the replayable open, DEDUP-GATED (reset + -emitted, the
  # menu_action_logged pattern). The C side already logs some arms itself -- the
  # `load -gui` pristine-window arm records `xschem load {f}` at the scheduler's
  # -gui hook -- so an unconditional line here double-logged the open (and the
  # `-gui` copy would replay interactively). The gated fallback still covers the
  # arms C leaves silent (load_new_window -window; the routed new-window load).
  if {$new_window} {
    # -window forces a real top-level OS window (draggable to another monitor),
    # not just a tab, even when the tabbed interface is on
    # (doc/claude/specs/multi_window_detach.md).
    ## issue 2252: the line by what came of the press (tab_door_log, xschem.tcl): `Already
    ## open` answered Cancel, or a full house, made nothing and is the comment; this proc
    ## then answers 0, so that `Open (read-only)` (libmgr::open_view_ro) does not make the
    ## sheet that stayed in front read-only and write that into the log
    xschem log_action -reset
    set st_ [tab_door_state]
    by_hand {xschem load_new_window -window $f}
    if {![xschem log_action -emitted]} {
      set made_ [tab_door_log "xschem load_new_window -window {$f}" $st_]
    }
  } else {
    # -gui: interactive open. Reuse THIS window only if it is a pristine empty
    # untitled scratch; if it already holds a cellview (or has objects), open a
    # new window instead of clobbering it (doc/claude/specs/load_window_routing.md).
    xschem log_action -reset
    set st_ [tab_door_state]   ;# issue 2252, as above
    by_hand {xschem load -gui $f}
    if {![xschem log_action -emitted]} {
      set made_ [tab_door_log "xschem load -gui {$f}" $st_]
    }
  }
  # WSLg leaves the target window blank (and its renamed tab stale) when a load is
  # driven from this persistent dialog: the window never gets the focus/expose that
  # would flush the paint. Force a deferred repaint of it. No-op on a normal X server
  # / when the window already painted (issue 0052).
  after 120 [list force_window_repaint [xschem get current_win_path] 0]
  return $made_
}

proc libmgr::place_symbol {} {
  set lc [libmgr::current_cell]
  if {$lc eq {}} return
  set ref "[lindex $lc 0]/[lindex $lc 1]"
  if {[xschem cellview_path $ref symbol] eq {}} {
    .libmgr.status configure -text "no symbol view for $ref"
    return
  }
  xschem place_symbol $ref
  ## issue 2448: the symbol goes to the window that is current, which is the one the pointer
  ## crossed last on its way here: the line names its sheet
  if {[xschem get ui_state] & 8192} {
    set in_ [formplace::sheet [xschem get current_win_path]]
    catch {.libmgr.status configure -text "placing $ref in '$in_' -- click its canvas to place, Esc to finish"}
  }
}

# --- context-menu actions --------------------------------------------------
# Each ctx_* gathers input (confirm box / dialog) then delegates to a do_*
# worker that takes explicit args, calls the library_defs.tcl backend, refreshes
# the panes and reports via the status bar. The do_* layer is the testable seam
# (no modal dialogs), returning 1 on success and 0 on a caught backend error.
#
# ACTION LOG (issue 0064 / 0071 atom 7): every MUTATING do_* worker records its
# own call line on the success arm only — log_action of the [list]-built
# `libmgr::do_<op> <args>` call, just before `return 1` — so every ctx_* dialog
# Cancel (all divert
# BEFORE reaching do_*) and every caught backend error leave no line. These are
# Tcl-only mutations (no C core to self-log); the do_* seam is the single
# logging site. Do NOT log in the library_defs.tcl / library_git.tcl backends:
# they are shared sub-steps (lib_git_restore is cancel-checkout's internal
# step; library_copy_cell+library_delete_cell compose a cross-library rename)
# and logging there double-counts. [list] keeps brace/backslash/newline args
# (free-text commit messages) source-able; a multiline message spans log lines
# inside balanced braces — same accepted class as the TCP multi-line records.
# Replay caveats (faithful-to-the-op, accepted): do_checkin_lib re-sweeps
# whatever is pending under the library at REPLAY time; do_cancel_checkout
# discards replay-time uncommitted edits (it is destructive by contract);
# do_new_library logs the path the user gave — an empty {} re-resolves the
# default (beside library.defs) at replay. Read-only viewers (do_history*,
# do_show_checkouts) stay unlogged. test_selflog_grep_guard locks this twice:
# an S1 row pins the site count and the S1b closure scan enumerates every
# `proc libmgr::do_*` -- a NEW mutating worker that does not log its own name
# (or join the read-only allowlist there) fails the guard closed.
# Test: tests/headless/test_libmgr_mutation_log.tcl.

# The status line, plus the one copy of what it last said. libmgr::last_status
# is what lets a refused "New library" press re-open its window carrying the
# SAME sentence library_new minted instead of a second wording of it (issue
# 0799; D5-4, a user-facing sentence is minted in one place and rendered by
# callers). The `catch` keeps this a no-op in a --nogui session where Tk is not
# loaded -- but last_status is recorded there too, which is what makes the
# caller-side checks runnable on the headless arm.
proc libmgr::status {msg} {
  variable last_status
  set last_status $msg
  catch {.libmgr.status configure -text $msg}
}

proc libmgr::lib_names {} {
  set out {}
  foreach pair [xschem libraries] { lappend out [lindex $pair 0] }
  return $out
}

# Rebuild the Library pane, then restore the given lib (and cell/view) selection
# so the panes reflect a just-completed mutation. Selection is by name (the
# treeview row id), so a missing target simply leaves the deeper panes empty.
proc libmgr::refresh_after {{lib {}} {cell {}} {view {}}} {
  variable sel_lib; variable sel_cell; variable suppress_select; variable suppress_after
  # headless guard: in a --nogui / display-less session Tk is not loaded, so a
  # bare `winfo` here is an ERROR, not a false -- and it fires AFTER the do_*
  # backend has already mutated disk, so a logged libmgr::do_* line would
  # abort its own recording and abort a log replay mid-file (atom-7 review).
  if {[info commands winfo] eq {} || ![winfo exists .libmgr]} return
  # Drive the panes programmatically with the bound select-handlers suppressed, so
  # the deferred <<TreeviewSelect>> events queued by our `selection set` calls fire
  # as no-ops (they run before the after-idle reset below) instead of re-clearing
  # the Cell/View panes we are about to populate. Scheduled up front so early
  # returns still re-enable the handlers. Cancel any pending reset first so two
  # refresh_after calls in one event-loop turn collapse to a single reset that runs
  # only after the LAST cascade's deferred events drain (issue 0024).
  set suppress_select 1
  if {$suppress_after ne {}} { after cancel $suppress_after }
  set suppress_after [after idle {set libmgr::suppress_select 0; set libmgr::suppress_after {}}]
  libmgr::populate_libs
  if {$lib eq {}} return
  set ll .libmgr.pw.lib.lb
  if {![$ll exists $lib]} return
  $ll selection set $lib; $ll focus $lib; $ll see $lib
  libmgr::on_lib
  if {$cell eq {}} return
  set cl .libmgr.pw.cell.lb
  if {![$cl exists $cell]} return
  $cl selection set $cell; $cl focus $cell; $cl see $cell
  libmgr::on_cell
  if {$view eq {}} return
  set vl .libmgr.pw.view.lb
  if {![$vl exists $view]} return
  $vl selection set $view; $vl focus $view; $vl see $view
  libmgr::on_view
}

# Open (read-only): open the view, then force the opened window into read-only
# (file-protected) mode. A plain Open already falls back to read-only on its own
# when the file is not writable; this forces it even for writable files.
proc libmgr::open_view_ro {} {
  set lcv [libmgr::current_view]
  if {$lcv eq {}} return
  lassign $lcv lib cell view
  # Non-editor views (ASE simulation states, source-code views): dispatch
  # DIRECTLY, through the resolved handler, with the read-only flag (the
  # handlers' trailing arg — for ase::open_state, item 07 D7: it records the
  # session attr `readonly` that gates the ASE Save-As overwrite confirmation).
  # Routing through libmgr::open_view would drop the flag, and the `xschem set
  # readonly 1` below would wrongly mark the CURRENT schematic window read-only
  # instead. Like the plain-open non-editor arms this logs NO action line
  # (read-only viewer allowlist doctrine). Dispatch is via $handler and not a
  # hardcoded ase::open_state: with .v/.va views the non-editor set is no
  # longer ASE-only, and calling ase::open_state on a Verilog file would report
  # a bogus unloadable-state error.
  set handler [libmgr::view_handler $view [xschem cellview_path "$lib/$cell" $view]]
  if {$handler ne {editor}} {
    if {![$handler $lib $cell $view 1]} return
    libmgr::status "opened $lib/$cell/$view read-only"
    return
  }
  if {![libmgr::open_view]} return
  xschem set readonly 1
  xschem log_action "xschem set readonly 1"
  libmgr::status "opened $lib/$cell/$view read-only"
}

# --- delete ---
proc libmgr::ctx_delete_cell {} {
  set lc [libmgr::current_cell]
  if {$lc eq {}} return
  lassign $lc lib cell
  set ans [tk_messageBox -parent .libmgr -type yesno -icon warning -title "Delete cell" \
    -message "Delete cell '$lib/$cell'?\n\nIt is moved to the library trash (.xschem_trash) and can be restored."]
  if {$ans eq "yes"} { libmgr::do_delete_cell $lib $cell }
}
proc libmgr::do_delete_cell {lib cell} {
  if {[catch {library_delete_cell $lib $cell} e]} { libmgr::status "delete failed: $e"; return 0 }
  libmgr::refresh_after $lib
  libmgr::status "deleted $lib/$cell (recoverable in .xschem_trash)"
  xschem log_action [list libmgr::do_delete_cell $lib $cell]
  return 1
}

proc libmgr::ctx_delete_view {} {
  variable sel_lib; variable sel_cell
  set v [libmgr::cursel .libmgr.pw.view.lb]
  if {$sel_lib eq {} || $sel_cell eq {} || $v eq {}} return
  set ans [tk_messageBox -parent .libmgr -type yesno -icon warning -title "Delete view" \
    -message "Delete the '$v' view of '$sel_lib/$sel_cell'?\n\nIt is moved to the library trash and can be restored."]
  if {$ans eq "yes"} { libmgr::do_delete_view $sel_lib $sel_cell $v }
}
proc libmgr::do_delete_view {lib cell view} {
  if {[catch {library_delete_view $lib $cell $view} e]} { libmgr::status "delete failed: $e"; return 0 }
  libmgr::refresh_after $lib $cell
  libmgr::status "deleted view $lib/$cell/$view (recoverable in .xschem_trash)"
  xschem log_action [list libmgr::do_delete_view $lib $cell $view]
  return 1
}

# --- git revision control (doc/claude/specs/library_git.md §4.2) ------------------------
# The do_* workers here are the dialog-free seam: explicit args, call the
# library_git.tcl backend, refresh the panes, report via the status bar, return
# 1 on success and 0 on a caught backend error (e.g. nothing to commit).

# "<lib>/<cell>" or "<lib>/<cell>/<view>" for status messages.
proc libmgr::cv_label {lib cell {view {}}} {
  set s "$lib/$cell"; if {$view ne {}} { append s "/$view" }; return $s
}
# The datafile path(s) for a target: one view -> its datafile; a whole cell ->
# every view's datafile. Resolved via the same path rules as Open.
proc libmgr::cellview_files {lib cell {view {}}} {
  set out {}
  if {$view ne {}} {
    set f [xschem cellview_path "$lib/$cell" $view]
    if {$f ne {}} { lappend out $f }
  } else {
    foreach v [xschem cell_views $lib $cell] {
      set f [xschem cellview_path "$lib/$cell" $v]
      if {$f ne {}} { lappend out $f }
    }
  }
  return $out
}
# {root pathspecs} for a target (all its files share one repo root). Throws if
# the target has no datafile or is not under git.
proc libmgr::git_target {lib cell {view {}}} {
  set files [libmgr::cellview_files $lib $cell $view]
  if {![llength $files]} { error "no datafile for [libmgr::cv_label $lib $cell $view]" }
  set ctx [lib_git_context [lindex $files 0]]
  if {$ctx eq {}} { error "[libmgr::cv_label $lib $cell] is not under git revision control" }
  lassign $ctx root x
  set ps {}
  foreach f $files { lappend ps [lib_git_relpath $root $f] }
  return [list $root $ps]
}

proc libmgr::do_checkout {lib cell {view {}}} {
  if {[catch {
    foreach f [libmgr::cellview_files $lib $cell $view] { lib_git_checkout $f }
  } e]} { libmgr::status "check out failed: $e"; return 0 }
  libmgr::refresh_after $lib $cell $view
  libmgr::status "checked out [libmgr::cv_label $lib $cell $view]"
  xschem log_action [list libmgr::do_checkout $lib $cell $view]
  return 1
}

proc libmgr::do_cancel_checkout {lib cell {view {}}} {
  if {[catch {
    foreach f [libmgr::cellview_files $lib $cell $view] { lib_git_cancel_checkout $f }
  } e]} { libmgr::status "cancel checkout failed: $e"; return 0 }
  libmgr::refresh_after $lib $cell $view
  libmgr::status "cancelled checkout of [libmgr::cv_label $lib $cell $view]"
  xschem log_action [list libmgr::do_cancel_checkout $lib $cell $view]
  return 1
}

proc libmgr::do_checkin {lib cell view message} {
  if {[catch {
    lassign [libmgr::git_target $lib $cell $view] root ps
    lib_git_commit $root $ps $message
  } e]} { libmgr::status "check in failed: $e"; return 0 }
  libmgr::refresh_after $lib $cell $view
  libmgr::status "checked in [libmgr::cv_label $lib $cell $view]"
  xschem log_action [list libmgr::do_checkin $lib $cell $view $message]
  return 1
}

# Library-level check-in: commit everything pending under THIS library's pathspec
# only (never a sibling library or unrelated repo files — spec §2.1 / §7).
proc libmgr::do_checkin_lib {lib message} {
  if {[catch {
    set path [library_resolve $lib]
    if {$path eq {}} { error "no such library: $lib" }
    set ctx [lib_git_context $path]
    if {$ctx eq {}} { error "$lib is not under git revision control" }
    lassign $ctx root pathspec
    lib_git_commit $root [list $pathspec] $message
  } e]} { libmgr::status "check in failed: $e"; return 0 }
  libmgr::refresh_after $lib
  libmgr::status "checked in library $lib"
  xschem log_action [list libmgr::do_checkin_lib $lib $message]
  return 1
}

# A local-mode-labelled report of a library's checked-out cell/views (spec §3:
# under plain git this is YOUR uncommitted edits + checkouts, not cross-user
# locks; the label makes that explicit).
proc libmgr::checkouts_text {lib} {
  set path [library_resolve $lib]
  if {$path eq {}} { return "Library '$lib' not found.\n" }
  set lfs [expr {[lsearch -exact [lib_git_available] lfs] >= 0}]
  set mode [expr {$lfs ? "Git LFS locks" : "local edit-lock (your uncommitted edits + checkouts)"}]
  set out "Checkouts for library '$lib'  \[mode: $mode\]\n\n"
  if {[lib_git_root $path] eq {}} { append out "  (not under git revision control)\n"; return $out }
  set cks [lib_git_checkouts $path]
  if {![llength $cks]} { append out "  (nothing checked out)\n"; return $out }
  foreach cv $cks { append out "  $cv\n" }
  return $out
}
proc libmgr::do_show_checkouts {lib} {
  viewdata [libmgr::checkouts_text $lib] ro
  return 1
}

# --- History form (two panes: commit list above, message below) --------------
# Non-modal viewer. Upper ttk::treeview lists commits (date | short hash |
# subject), newest first; selecting one shows its full message in the lower
# read-only text pane. Returns the window path. Scoped to $pathspecs.
proc libmgr::history_dialog {title root pathspecs} {
  variable hist_counter
  variable hist_msg
  # prune state for any History windows the user already closed
  foreach k [array names hist_msg] { if {![winfo exists $k]} { unset hist_msg($k) } }
  incr hist_counter
  set w .lmhist$hist_counter
  catch {destroy $w}
  toplevel $w
  wm title $w $title
  wm geometry $w 660x480

  ttk::panedwindow $w.pw -orient vertical
  ttk::frame $w.top
  ttk::treeview $w.top.tv -columns {date hash subject} -show headings \
      -selectmode browse -yscrollcommand "$w.top.sb set"
  $w.top.tv heading date    -text Date
  $w.top.tv heading hash    -text Commit
  $w.top.tv heading subject -text Subject
  $w.top.tv column date    -width 130 -stretch 0
  $w.top.tv column hash    -width 90  -stretch 0
  $w.top.tv column subject -width 400 -stretch 1
  ttk::scrollbar $w.top.sb -orient vertical -command "$w.top.tv yview"
  grid $w.top.tv -row 0 -column 0 -sticky nsew
  grid $w.top.sb -row 0 -column 1 -sticky ns
  grid rowconfigure $w.top 0 -weight 1
  grid columnconfigure $w.top 0 -weight 1

  ttk::frame $w.bot
  text $w.bot.txt -height 8 -wrap word -state disabled -yscrollcommand "$w.bot.sb set"
  ttk::scrollbar $w.bot.sb -orient vertical -command "$w.bot.txt yview"
  grid $w.bot.txt -row 0 -column 0 -sticky nsew
  grid $w.bot.sb  -row 0 -column 1 -sticky ns
  grid rowconfigure $w.bot 0 -weight 1
  grid columnconfigure $w.bot 0 -weight 1

  $w.pw add $w.top -weight 3
  $w.pw add $w.bot -weight 1
  ttk::frame $w.b
  ttk::button $w.b.close -text Close -command [list destroy $w]
  pack $w.b.close -side right -padx 4
  pack $w.b -side bottom -fill x -pady 2
  pack $w.pw -side top -fill both -expand 1

  set hist_msg($w) [dict create]
  foreach rec [lib_git_log_records $root $pathspecs] {
    set hash [dict get $rec hash]
    $w.top.tv insert {} end -id $hash -values [list \
      [dict get $rec date] [dict get $rec short] [dict get $rec subject]]
    set full "commit [dict get $rec short]    [dict get $rec date]    [dict get $rec author]\n\n[dict get $rec subject]"
    set body [dict get $rec body]
    if {$body ne {}} { append full "\n\n$body" }
    dict set hist_msg($w) $hash $full
  }
  bind $w.top.tv <<TreeviewSelect>> [list libmgr::history_show $w]
  bind $w <Escape> [list destroy $w]
  set first [lindex [$w.top.tv children {}] 0]
  if {$first ne {}} { $w.top.tv selection set $first; libmgr::history_show $w }
  return $w
}

# Refresh the lower message pane from the selected commit row.
proc libmgr::history_show {win} {
  variable hist_msg
  if {![winfo exists $win.top.tv]} return
  set sel [$win.top.tv selection]
  set msg ""
  if {$sel ne {} && [info exists hist_msg($win)] && [dict exists $hist_msg($win) [lindex $sel 0]]} {
    set msg [dict get $hist_msg($win) [lindex $sel 0]]
  }
  $win.bot.txt configure -state normal
  $win.bot.txt delete 1.0 end
  $win.bot.txt insert end $msg
  $win.bot.txt configure -state disabled
}

# do_history seam: resolve the target's {root pathspecs} and open the form.
# Returns the window path, or "" (with a status note) when not under git.
proc libmgr::do_history {lib cell {view {}}} {
  if {[catch {libmgr::git_target $lib $cell $view} res]} { libmgr::status "history: $res"; return "" }
  lassign $res root ps
  return [libmgr::history_dialog "History — [libmgr::cv_label $lib $cell $view]" $root $ps]
}
proc libmgr::do_history_view {lib cell view} { return [libmgr::do_history $lib $cell $view] }
proc libmgr::do_history_cell {lib cell}      { return [libmgr::do_history $lib $cell {}] }
proc libmgr::do_history_lib {lib} {
  set path [library_resolve $lib]
  if {$path eq {}} { libmgr::status "history: no such library: $lib"; return "" }
  set ctx [lib_git_context $path]
  if {$ctx eq {}} { libmgr::status "history: $lib is not under git revision control"; return "" }
  lassign $ctx root pathspec
  return [libmgr::history_dialog "History — $lib" $root [list $pathspec]]
}

# --- ctx_* handlers (gather input via dialogs, then delegate to do_*) ---------
proc libmgr::ctx_show_checkouts {} {
  variable sel_lib
  if {$sel_lib eq {}} { libmgr::status "select a library first"; return }
  libmgr::do_show_checkouts $sel_lib
}
proc libmgr::ctx_checkin_lib {} {
  variable sel_lib
  if {$sel_lib eq {}} { libmgr::status "select a library first"; return }
  set msg [libmgr::commit_dialog "Check in library '$sel_lib'"]
  if {$msg eq {}} return
  libmgr::do_checkin_lib $sel_lib $msg
}
proc libmgr::ctx_history_lib {} {
  variable sel_lib
  if {$sel_lib eq {}} { libmgr::status "select a library first"; return }
  libmgr::do_history_lib $sel_lib
}
proc libmgr::ctx_history_cell {} {
  set lc [libmgr::current_cell]; if {$lc eq {}} return
  lassign $lc lib cell; libmgr::do_history_cell $lib $cell
}
proc libmgr::ctx_history_view {} {
  variable sel_lib; variable sel_cell
  set v [libmgr::cursel .libmgr.pw.view.lb]
  if {$sel_lib eq {} || $sel_cell eq {} || $v eq {}} return
  libmgr::do_history_view $sel_lib $sel_cell $v
}
proc libmgr::ctx_checkout_cell {} {
  set lc [libmgr::current_cell]; if {$lc eq {}} return
  lassign $lc lib cell; libmgr::do_checkout $lib $cell
}
proc libmgr::ctx_checkin_cell {} {
  set lc [libmgr::current_cell]; if {$lc eq {}} return
  lassign $lc lib cell
  set msg [libmgr::commit_dialog "Check in '$lib/$cell'"]
  if {$msg eq {}} return
  libmgr::do_checkin $lib $cell {} $msg
}
proc libmgr::ctx_cancel_checkout_cell {} {
  set lc [libmgr::current_cell]; if {$lc eq {}} return
  lassign $lc lib cell
  if {[libmgr::confirm_cancel [libmgr::cv_label $lib $cell]]} { libmgr::do_cancel_checkout $lib $cell }
}
proc libmgr::ctx_checkout_view {} {
  variable sel_lib; variable sel_cell
  set v [libmgr::cursel .libmgr.pw.view.lb]
  if {$sel_lib eq {} || $sel_cell eq {} || $v eq {}} return
  libmgr::do_checkout $sel_lib $sel_cell $v
}
proc libmgr::ctx_checkin_view {} {
  variable sel_lib; variable sel_cell
  set v [libmgr::cursel .libmgr.pw.view.lb]
  if {$sel_lib eq {} || $sel_cell eq {} || $v eq {}} return
  set msg [libmgr::commit_dialog "Check in '[libmgr::cv_label $sel_lib $sel_cell $v]'"]
  if {$msg eq {}} return
  libmgr::do_checkin $sel_lib $sel_cell $v $msg
}
proc libmgr::ctx_cancel_checkout_view {} {
  variable sel_lib; variable sel_cell
  set v [libmgr::cursel .libmgr.pw.view.lb]
  if {$sel_lib eq {} || $sel_cell eq {} || $v eq {}} return
  if {[libmgr::confirm_cancel [libmgr::cv_label $sel_lib $sel_cell $v]]} {
    libmgr::do_cancel_checkout $sel_lib $sel_cell $v
  }
}

proc libmgr::confirm_cancel {what} {
  set ans [tk_messageBox -parent .libmgr -type yesno -icon warning -title "Cancel checkout" \
    -message "Cancel checkout of '$what'?\n\nThis rolls the datafile(s) back to the last committed version (HEAD); uncommitted edits are lost."]
  return [expr {$ans eq "yes"}]
}

# Multiline commit-comment dialog. Returns the trimmed message, or {} on Cancel /
# empty (every check-in goes through this).
proc libmgr::commit_dialog {title} {
  variable dlg_done
  set d .libmgr.cm
  catch {destroy $d}
  toplevel $d
  wm title $d $title
  wm transient $d .libmgr
  ttk::label $d.l -text "Commit message:" -anchor w
  text $d.t -width 56 -height 8 -wrap word
  ttk::frame $d.b
  ttk::button $d.b.ok     -text OK     -command {set libmgr::dlg_done 1}
  ttk::button $d.b.cancel -text Cancel -command {set libmgr::dlg_done 0}
  pack $d.b.ok $d.b.cancel -side left -padx 4
  grid $d.l -row 0 -column 0 -sticky we  -padx 6 -pady {6 2}
  grid $d.t -row 1 -column 0 -sticky nsew -padx 6 -pady 2
  grid $d.b -row 2 -column 0 -pady 6
  grid rowconfigure $d 1 -weight 1
  grid columnconfigure $d 0 -weight 1
  bind $d <Escape> {set libmgr::dlg_done 0}
  libmgr::dlg_way_out $d
  set dlg_done -1
  catch {grab $d}; focus $d.t
  vwait libmgr::dlg_done
  set res {}
  if {$dlg_done == 1} { set res [string trim [$d.t get 1.0 {end - 1 chars}]] }
  catch {destroy $d}
  return $res
}

# --- copy / rename ---
# RMB > Copy on a cell opens the Cadence-style Copy form (src/copy_form.tcl,
# doc/claude/specs/copy_hierarchical.md). It returns a PLAN: which cells are
# copied under which names, and what happens to the references between them.
# libmgr::do_copy_plan runs it; libmgr::cell_dialog is still what Rename uses.
proc libmgr::ctx_copy_cell {} {
  set lc [libmgr::current_cell]
  if {$lc eq {}} return
  lassign $lc lib cell
  set plan {}
  if {[catch {copyform::open $lib $cell} plan]} { libmgr::status "copy form failed: $plan"; return }
  if {$plan eq {}} return
  libmgr::do_copy_plan $plan
}

# The account of the last copy or rename, line by line, into the CIW. The
# status bar carries the one-line summary; this is where the detail goes.
proc libmgr::echo_lines {lines} {
  if {[info commands ::ciw_echo] eq {}} return
  foreach l $lines { catch {::ciw_echo $l} }
}

# Run a Copy form plan (copyform::execute): copy the cells, point the copies at
# each other, and say what was done. The one executor of a plan and what the
# action log replays, so a replayed copy is the same copy. The report of the
# last run is kept in libmgr::last_copy_report.
proc libmgr::do_copy_plan {plan} {
  variable last_copy_report
  if {[catch {copyform::execute $plan} rep]} { libmgr::status "copy failed: $rep"; return 0 }
  set last_copy_report $rep
  lassign [lindex [dict get $rep copied] 0] sl sc dl dc
  libmgr::refresh_after $dl $dc
  set t [copyform::report_text $rep]
  libmgr::status [dict get $t summary]
  libmgr::echo_lines [dict get $t lines]
  xschem log_action [list libmgr::do_copy_plan [copyform::plan_min $plan]]
  return 1
}

# Copy one cell, every view. The states of the copy are made to simulate the
# copy (copyform::execute), which a file copy alone does not do: they would go
# on simulating the cell they were copied from.
proc libmgr::do_copy_cell {sl sc dl dc} {
  variable last_copy_report
  set plan [dict create cells [list [list $sl $sc $dl $dc copy]]]
  if {[catch {copyform::execute $plan} rep]} { libmgr::status "copy failed: $rep"; return 0 }
  set last_copy_report $rep
  libmgr::refresh_after $dl $dc
  set t [copyform::report_text $rep]
  libmgr::status [join [concat [list "copied $sl/$sc -> $dl/$dc"] [dict get $t extras]] {, }]
  libmgr::echo_lines [dict get $t lines]
  xschem log_action [list libmgr::do_copy_cell $sl $sc $dl $dc]
  return 1
}

proc libmgr::ctx_rename_cell {} {
  set lc [libmgr::current_cell]
  if {$lc eq {}} return
  lassign $lc lib cell
  set r [libmgr::cell_dialog "Rename cell" $lib $cell]
  if {$r eq {}} return
  lassign $r dl dc
  libmgr::do_rename_cell $lib $cell $dl $dc
}

# Rename a cell. Its own states follow the new name (their `design`, an include
# file kept inside the cell, the result files of the saved plot setup): a state
# left naming the old cell names a cell that no longer exists. OTHER cells that
# instantiate the renamed cell, or hold a state that simulates it, are not
# edited; the status bar says how many there are and the CIW names each.
proc libmgr::do_rename_cell {sl sc dl dc} {
  # who instantiates it is asked BEFORE the rename: afterwards the old name
  # resolves to nothing and no reference to it can be recognised
  set users {}
  set susers {}
  if {$sl ne $dl || $sc ne $dc} {
    catch {set users [copyform::cell_users $sl $sc]}
    catch {set susers [copyform::state_users $sl $sc]}
  }
  if {[catch {library_rename_cell $sl $sc $dl $dc} e]} { libmgr::status "rename failed: $e"; return 0 }
  set msg "renamed $sl/$sc -> $dl/$dc"
  set lines {}
  if {$sl ne $dl || $sc ne $dc} {
    copyform::fresh
    set map [dict create [list $sl $sc] [list $dl $dc]]
    set fixed {}
    catch {set fixed [copyform::retarget_states $dl $dc $map]}
    set n [llength $fixed]
    if {$n} { append msg ", $n state[expr {$n == 1 ? {} : {s}}] now simulate[expr {$n == 1 ? {s} : {}}] it" }
    foreach e $fixed {
      lassign $e path did
      lappend lines "rename: $dc [file tail [file dirname $path]]: [join $did {; }]"
    }
    set still {}
    set n [llength $users]
    if {$n} { lappend still "$n cell[expr {$n == 1 ? {} : {s}}] still instantiate[expr {$n == 1 ? {s} : {}}] $sl/$sc" }
    set m [llength $susers]
    if {$m} {
      lappend still "$m state[expr {$m == 1 ? {} : {s}}] still simulate[expr {$m == 1 ? {s} : {}}] [expr {$n ? {it} : "$sl/$sc"}]"
    }
    if {[llength $still]} { append msg "; [join $still {, }] (see the CIW)" }
    foreach u $users { lappend lines "rename: [join $u /] still instantiates $sl/$sc" }
    foreach u $susers {
      lassign $u ul uc uv
      lappend lines "rename: $ul/$uc $uv still simulates $sl/$sc"
    }
  }
  libmgr::refresh_after $dl $dc
  libmgr::status $msg
  libmgr::echo_lines $lines
  xschem log_action [list libmgr::do_rename_cell $sl $sc $dl $dc]
  return 1
}

# --- new cell / new library ---
proc libmgr::ctx_new_cell {} {
  variable sel_lib
  if {$sel_lib eq {}} { libmgr::status "select a library first"; return }
  set name [libmgr::simple_prompt "New cell in $sel_lib" "Cell name:" {}]
  if {$name eq {}} return
  libmgr::do_new_cell $sel_lib $name
}
proc libmgr::do_new_cell {lib cell} {
  if {[catch {library_new_cell $lib $cell} e]} { libmgr::status "new cell failed: $e"; return 0 }
  libmgr::refresh_after $lib $cell
  libmgr::status "created cell $lib/$cell (schematic view)"
  xschem log_action [list libmgr::do_new_cell $lib $cell]
  return 1
}

# "New library..." -- prompt, and on a REFUSAL re-open the window seeded with
# what the user typed and carrying the reason at its top, instead of closing
# over it (issue 0799 requirement 3). A reader would assume the status line was
# enough: it is not. Closing the window on a refusal throws away what the user
# typed and says why on a status bar behind where the window used to be -- and
# libmgr::on_lib overwrites that line with "library: <name>" on the very next
# click in the Library pane, so the reason can be gone before it is read.
# Two ways out, both immediate and both silent: Cancel/Escape returns {}, and so
# does an empty name. do_new_library is untouched, so the status line keeps
# carrying the sentence as well -- nothing that used to be visible was traded
# away for the window coming back.
proc libmgr::ctx_new_library {} {
  variable last_status
  set name {}; set path {}; set msg {}
  while {1} {
    set r [libmgr::newlib_dialog $name $path $msg]
    if {$r eq {}} return
    lassign $r name path
    if {[libmgr::do_new_library $name $path]} return
    set msg $last_status
  }
}
proc libmgr::do_new_library {name path} {
  if {[catch {library_new $name $path} e]} { libmgr::status "new library failed: $e"; return 0 }
  libmgr::refresh_after $name
  libmgr::status "created library $name"
  xschem log_action [list libmgr::do_new_library $name $path]
  return 1
}

proc libmgr::ctx_unregister_lib {} {
  variable sel_lib
  if {$sel_lib eq {}} return
  set ans [tk_messageBox -parent .libmgr -type yesno -icon question -title "Remove from list" \
    -message "Remove library '$sel_lib' from the registry?\n\nFiles on disk are NOT deleted."]
  if {$ans eq "yes"} { libmgr::do_unregister $sel_lib }
}
proc libmgr::do_unregister {lib} {
  if {[catch {library_unregister $lib} e]} { libmgr::status "remove failed: $e"; return 0 }
  libmgr::refresh_after
  libmgr::status "removed library $lib from the registry (files kept on disk)"
  xschem log_action [list libmgr::do_unregister $lib]
  return 1
}

# --- modal dialogs ---------------------------------------------------------
# Destination library (combobox) + new cell name (entry). Returns {lib cell} or
# {} on cancel / empty name.
proc libmgr::cell_dialog {title srclib srccell} {
  variable dlg_done
  set d .libmgr.cd
  catch {destroy $d}
  toplevel $d
  wm title $d $title
  wm transient $d .libmgr
  ttk::label $d.l1 -text "Destination library:"
  ttk::combobox $d.lib -state readonly -values [libmgr::lib_names]
  $d.lib set $srclib
  ttk::label $d.l2 -text "New cell name:"
  ttk::entry $d.cell -width 28
  $d.cell insert 0 $srccell
  ttk::frame $d.b
  ttk::button $d.b.ok     -text OK     -command {set libmgr::dlg_done 1}
  ttk::button $d.b.cancel -text Cancel -command {set libmgr::dlg_done 0}
  pack $d.b.ok $d.b.cancel -side left -padx 4
  grid $d.l1 $d.lib  -sticky w -padx 6 -pady 4
  grid $d.l2 $d.cell -sticky w -padx 6 -pady 4
  grid $d.b  -        -pady 6
  bind $d <Return> {set libmgr::dlg_done 1}
  bind $d <Escape> {set libmgr::dlg_done 0}
  libmgr::dlg_way_out $d
  set dlg_done -1
  catch {grab $d}; focus $d.cell; $d.cell selection range 0 end
  vwait libmgr::dlg_done
  set ok $dlg_done
  set res {}
  if {$ok == 1} {
    set name [string trim [$d.cell get]]
    if {$name ne {}} { set res [list [$d.lib get] $name] }
  }
  catch {destroy $d}
  return $res
}

# Single labelled entry. Returns the trimmed value, or {} on cancel / empty.
proc libmgr::simple_prompt {title label {default {}}} {
  variable dlg_done
  set d .libmgr.sp
  catch {destroy $d}
  toplevel $d
  wm title $d $title
  wm transient $d .libmgr
  ttk::label $d.l -text $label
  ttk::entry $d.e -width 28
  $d.e insert 0 $default
  ttk::frame $d.b
  ttk::button $d.b.ok     -text OK     -command {set libmgr::dlg_done 1}
  ttk::button $d.b.cancel -text Cancel -command {set libmgr::dlg_done 0}
  pack $d.b.ok $d.b.cancel -side left -padx 4
  grid $d.l $d.e -sticky w -padx 6 -pady 4
  grid $d.b -    -pady 6
  bind $d <Return> {set libmgr::dlg_done 1}
  bind $d <Escape> {set libmgr::dlg_done 0}
  libmgr::dlg_way_out $d
  set dlg_done -1
  catch {grab $d}; focus $d.e; $d.e selection range 0 end
  vwait libmgr::dlg_done
  set ok $dlg_done
  set res {}
  if {$ok == 1} { set res [string trim [$d.e get]] }
  catch {destroy $d}
  return $res
}

# Folder chooser for the New-library Directory field. Seeds the dialog at the
# current entry value (if it names a real dir), else the primary library.defs dir
# (where a blank field would create the library), else the cwd. Writes the chosen
# directory back into the entry; leaves it untouched on Cancel.
proc libmgr::newlib_browse {entry} {
  set start [string trim [$entry get]]
  if {$start eq {} || ![file isdirectory $start]} {
    set defs [library_primary_defs_file]
    if {$defs ne {} && [file isfile $defs]} {
      set start [file dirname $defs]
    } else {
      set start [pwd]
    }
  }
  set dir [tk_chooseDirectory -parent .libmgr.nl -mustexist 0 \
    -title "New library directory" -initialdir $start]
  if {$dir ne {}} { $entry delete 0 end; $entry insert 0 $dir }
}

# Library name + directory. Returns {name path} or {} on cancel / empty name.
# The three arguments are how a REFUSED press comes back (issue 0799): $name and
# $path pre-fill the two fields so nothing the user typed is lost, and $msg is
# shown as a red line across the TOP of the window, above the fields, so the
# reason is where the user is already looking. With no $msg the label is not
# created at all -- an ordinary New library must carry no empty red bar.
proc libmgr::newlib_dialog {{name {}} {path {}} {msg {}}} {
  variable dlg_done
  set d .libmgr.nl
  catch {destroy $d}
  toplevel $d
  wm title $d "New library"
  wm transient $d .libmgr
  if {$msg ne {}} {
    ttk::label $d.msg -text $msg -wraplength 380 -justify left -foreground red
  }
  ttk::label $d.l1 -text "Library name:"
  ttk::entry $d.name -width 28
  $d.name insert 0 $name
  ttk::label $d.l2 -text "Directory (blank = in same directory as library.defs):"
  ttk::frame $d.pf
  ttk::entry $d.pf.path -width 32
  $d.pf.path insert 0 $path
  ttk::button $d.pf.browse -text "Browse…" -command \
    [list libmgr::newlib_browse $d.pf.path]
  pack $d.pf.path -side left
  pack $d.pf.browse -side left -padx {4 0}
  ttk::frame $d.b
  ttk::button $d.b.ok     -text OK     -command {set libmgr::dlg_done 1}
  ttk::button $d.b.cancel -text Cancel -command {set libmgr::dlg_done 0}
  pack $d.b.ok $d.b.cancel -side left -padx 4
  if {$msg ne {}} { grid $d.msg - -sticky w -padx 6 -pady {6 0} }
  grid $d.l1 $d.name -sticky w -padx 6 -pady 4
  grid $d.l2 $d.pf   -sticky w -padx 6 -pady 4
  grid $d.b  -       -pady 6
  bind $d <Return> {set libmgr::dlg_done 1}
  bind $d <Escape> {set libmgr::dlg_done 0}
  # EVERY way this window can go away has to end the wait below, or New library
  # sits waiting for an answer that can never arrive (issue 0998). It matters
  # more here than in this file's other prompts because THIS one loops: since
  # 0799 a refused press re-opens the window, and "the window returned nothing"
  # is the only way out of that loop, so a window that can vanish without
  # returning is a hang rather than one lost press. The rest of the prompts had
  # the same gap without the loop and are issue 0999; the two handlers this
  # needed are now libmgr::dlg_way_out, shared by every prompt in the file.
  libmgr::dlg_way_out $d
  set dlg_done -1
  catch {grab $d}; focus $d.name
  vwait libmgr::dlg_done
  set ok $dlg_done
  set res {}
  if {$ok == 1} {
    set name [string trim [$d.name get]]
    if {$name ne {}} { set res [list $name [string trim [$d.pf.path get]]] }
  }
  catch {destroy $d}
  return $res
}

# --- view-level context actions --------------------------------------------
proc libmgr::ctx_rename_view {} {
  variable sel_lib; variable sel_cell
  set v [libmgr::cursel .libmgr.pw.view.lb]
  if {$sel_lib eq {} || $sel_cell eq {} || $v eq {}} return
  set nv [libmgr::simple_prompt "Rename view" "New view name:" $v]
  if {$nv eq {}} return
  libmgr::do_rename_view $sel_lib $sel_cell $v $nv
}
proc libmgr::do_rename_view {lib cell oldv newv} {
  if {[catch {library_rename_view $lib $cell $oldv $newv} e]} { libmgr::status "rename failed: $e"; return 0 }
  libmgr::refresh_after $lib $cell $newv
  libmgr::status "renamed view $lib/$cell/$oldv -> $newv"
  xschem log_action [list libmgr::do_rename_view $lib $cell $oldv $newv]
  return 1
}

proc libmgr::ctx_copy_view {} {
  variable sel_lib; variable sel_cell
  set v [libmgr::cursel .libmgr.pw.view.lb]
  if {$sel_lib eq {} || $sel_cell eq {} || $v eq {}} return
  set r [libmgr::view_dialog "Copy view" $sel_lib $sel_cell $v]
  if {$r eq {}} return
  lassign $r dl dc dv
  libmgr::do_copy_view $sel_lib $sel_cell $v $dl $dc $dv
}
# Copy one view. A simulation state copied into ANOTHER cell is made to
# simulate the cell it now belongs to (copyform::retarget_state): left alone it
# would open under the new cell and run the old one. A state copied inside its
# own cell is the same bench under a second name and is not touched.
proc libmgr::do_copy_view {sl sc sv dl dc dv} {
  if {[catch {library_copy_view $sl $sc $sv $dl $dc $dv} e]} { libmgr::status "copy failed: $e"; return 0 }
  set msg "copied view $sl/$sc/$sv -> $dl/$dc/$dv"
  if {$sl ne $dl || $sc ne $dc} {
    set f [file join [library_resolve $dl] $dc $dv $dc.state]
    set did {}
    if {[file isfile $f]} {
      copyform::fresh
      catch {set did [copyform::retarget_state $f [dict create [list $sl $sc] [list $dl $dc]]]}
    }
    if {[llength $did]} {
      append msg ", it now simulates $dl/$dc"
      libmgr::echo_lines [list "copy: $dc $dv: [join $did {; }]"]
    }
  }
  libmgr::refresh_after $dl $dc $dv
  libmgr::status $msg
  xschem log_action [list libmgr::do_copy_view $sl $sc $sv $dl $dc $dv]
  return 1
}

proc libmgr::ctx_new_view {} {
  variable sel_lib; variable sel_cell
  if {$sel_lib eq {} || $sel_cell eq {}} { libmgr::status "select a cell first"; return }
  set r [libmgr::newview_dialog $sel_lib $sel_cell]
  if {$r eq {}} return
  lassign $r name type
  libmgr::do_new_view $sel_lib $sel_cell $name $type
}
proc libmgr::do_new_view {lib cell view type} {
  if {[catch {library_new_view $lib $cell $view $type} e]} { libmgr::status "new view failed: $e"; return 0 }
  libmgr::refresh_after $lib $cell $view
  libmgr::status "created view $lib/$cell/$view ($type)"
  xschem log_action [list libmgr::do_new_view $lib $cell $view $type]
  return 1
}

# Destination library (combobox) + cell + new view name. Returns {lib cell view}
# or {} on cancel / empty cell-or-view.
proc libmgr::view_dialog {title srclib srccell srcview} {
  variable dlg_done
  set d .libmgr.vd
  catch {destroy $d}
  toplevel $d
  wm title $d $title
  wm transient $d .libmgr
  ttk::label $d.l1 -text "Destination library:"
  ttk::combobox $d.lib -state readonly -values [libmgr::lib_names]
  $d.lib set $srclib
  ttk::label $d.l2 -text "Destination cell:"
  ttk::entry $d.cell -width 28
  $d.cell insert 0 $srccell
  ttk::label $d.l3 -text "New view name:"
  ttk::entry $d.view -width 28
  $d.view insert 0 $srcview
  ttk::frame $d.b
  ttk::button $d.b.ok     -text OK     -command {set libmgr::dlg_done 1}
  ttk::button $d.b.cancel -text Cancel -command {set libmgr::dlg_done 0}
  pack $d.b.ok $d.b.cancel -side left -padx 4
  grid $d.l1 $d.lib  -sticky w -padx 6 -pady 4
  grid $d.l2 $d.cell -sticky w -padx 6 -pady 4
  grid $d.l3 $d.view -sticky w -padx 6 -pady 4
  grid $d.b  -       -pady 6
  bind $d <Return> {set libmgr::dlg_done 1}
  bind $d <Escape> {set libmgr::dlg_done 0}
  libmgr::dlg_way_out $d
  set dlg_done -1
  catch {grab $d}; focus $d.view; $d.view selection range 0 end
  vwait libmgr::dlg_done
  set ok $dlg_done
  set res {}
  if {$ok == 1} {
    set c [string trim [$d.cell get]]; set v [string trim [$d.view get]]
    if {$c ne {} && $v ne {}} { set res [list [$d.lib get] $c $v] }
  }
  catch {destroy $d}
  return $res
}

# View name + editor type. Returns {name type} or {}.
#   schematic/symbol  empty .sch/.sym body
#   verilog/veriloga  a source file seeded with a module header built from the
#                     cell's symbol pins (doc/claude/specs/mixed_signal_signal_browser.md §B4)
#   text              the cell's documentation, a .md seeded with a heading and
#                     the cell's other views (doc/claude/specs/text_view_type.md)
#   ngspice_state1    an ASE simulation-state view (doc/claude/specs/ase_l.md)
# The combobox values must stay a subset of what view_ext_of_type creates —
# library_new_view now errors on an unknown type instead of quietly writing a
# .sch, so an entry added here without a table row is a visible failure.
proc libmgr::newview_dialog {lib cell} {
  variable dlg_done
  set d .libmgr.nv2
  catch {destroy $d}
  toplevel $d
  wm title $d "New view in $cell"
  wm transient $d .libmgr
  ttk::label $d.l1 -text "View name:"
  ttk::entry $d.name -width 28
  ttk::label $d.l2 -text "Editor type:"
  ttk::combobox $d.type -state readonly -values {schematic symbol verilog veriloga text ngspice_state1}
  $d.type set schematic
  ttk::frame $d.b
  ttk::button $d.b.ok     -text OK     -command {set libmgr::dlg_done 1}
  ttk::button $d.b.cancel -text Cancel -command {set libmgr::dlg_done 0}
  pack $d.b.ok $d.b.cancel -side left -padx 4
  grid $d.l1 $d.name -sticky w -padx 6 -pady 4
  grid $d.l2 $d.type -sticky w -padx 6 -pady 4
  grid $d.b  -       -pady 6
  bind $d <Return> {set libmgr::dlg_done 1}
  bind $d <Escape> {set libmgr::dlg_done 0}
  libmgr::dlg_way_out $d
  set dlg_done -1
  catch {grab $d}; focus $d.name
  vwait libmgr::dlg_done
  set ok $dlg_done
  set res {}
  if {$ok == 1} {
    set n [string trim [$d.name get]]
    if {$n ne {}} { set res [list $n [$d.type get]] }
  }
  catch {destroy $d}
  return $res
}

# convenience global alias
proc library_manager {} { libmgr::open }
