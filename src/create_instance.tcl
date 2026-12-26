# create_instance.tcl — Cadence-style "Create Instance".
#
# Two cooperating pieces (see doc/claude/specs/cadence_create_instance.md):
#
#   ciform::  the Create Instance FORM — a properties-form-style dialog with
#             Library Name / Cell Name / View Name / Instance Name entry fields
#             and a Browse button. It owns the placement lifecycle: whenever the
#             fields resolve to a real symbol (.sym) view -- and the cell is not
#             recursive -- the symbol is armed for placement so the preview
#             follows the cursor; click the canvas to drop, repeatedly, until
#             Esc. There is NO Place button: placement is a canvas click. With no
#             View there is no preview and nothing to place. `xschem
#             create_instance` opens it (logged / bindable / singleton).
#
#   mkinst::  the Library BROWSER the form's Browse button opens: the 3-column
#             Library / Cell / (symbol) View selector, with OK / Apply / Cancel.
#             Apply sends the selection to the form and keeps the browser open;
#             OK sends and closes; Cancel just closes. It is a pure selector now
#             -- it no longer arms placement itself.

# ===========================================================================
# ciform — the Create Instance form (owns the fields + the live preview)
# ===========================================================================
namespace eval ciform {
  variable lib      ""
  variable cell     ""
  variable view     ""
  variable instname ""
  # keep-placing: a valid symbol is armed; after each drop it re-arms so the user
  # can place copies until Esc. xschem's place_symbol is one-shot (the drop clears
  # PLACE_SYMBOL), so we re-issue it on the canvas ButtonRelease.
  variable armed         0
  variable hook_installed 0
  # issue 2378: the tab or window the form was opened from, by its own number (see ciform::where)
  variable place         {}
  # a sentence of ciform::not_placed stands in the status line: the next click in the sheet the
  # form was opened from tries again (ciform::after_drop)
  variable refused       0
  # what the own canvas of that window had for Escape before the form took it: {canvas script}
  variable esc_was       {}
}

proc ciform::status {msg} { catch {.ciform.status configure -text $msg} }

proc ciform::placing {} { return [expr {[xschem get ui_state] & 8192}] }
proc ciform::abort_if_placing {} { if {[ciform::placing]} { catch {xschem abort_operation} } }

# Issue 2378: THE FORM PUTS THE SYMBOL IN HAND IN THE WINDOW IT WAS OPENED FROM. The form is a
# window of its own, and every arming called `xschem place_symbol` for whatever window was
# current. The current window follows the pointer onto a drawing area: on its way from the
# sheet where the key was pressed to the form the pointer crosses another window's sheet, and
# the symbol was then in hand THERE. None followed the pointer back in the window of the key,
# the first click there dropped nothing and armed a second symbol, and Escape typed in the form
# gave up the one of the window that was crossed last and left the other in hand.
# ciform::open notes the tab or window that asked (ciform::note_place), by its own number:
# no other tab or window is ever given that number, and it stays with the sheet where the
# close of the first tab gives a sheet another name (simulate_callback_own, xschem.tcl, has
# the same rule). ciform::where answers where that place is now, as a list of three:
#   ok     <name> <canvas>   it is open and its window shows it
#   other  <name> <canvas>   it is a tab of the main window and another tab is in front: the
#                            window the form was opened from shows another sheet
#   gone   {}     {}         it is closed
# <canvas> is the drawing area its clicks and keys come through (the main canvas for a tab).
# A sheet loaded into that same tab or window, and a way down or up in it, is still that
# place: the form goes on in what its window shows, as it always did with one window.
# With no note (the form was never opened by ciform::open) the place is the current window.
proc ciform::where {} {
  variable place
  set cur {} ; catch {set cur [xschem get current_win_path]}
  set win {} ; set top .
  catch {
    foreach e [xschem windows] {
      if {($place ne {} && [lindex $e 5] eq $place) || ($place eq {} && [lindex $e 0] eq $cur)} {
        set win [lindex $e 0] ; set top [lindex $e 1]
      }
    }
  }
  if {$win eq {}} { return [list gone {} {}] }
  if {$top ne {.}} { return [list ok $win $win] }
  set front $win ; catch {set front [xschem get drw_front_win]}
  return [list [expr {$front eq $win ? {ok} : {other}}] $win .drw]
}
# `script` is carried out, at the caller's level, with the tab or window `win` current. Where
# another one is current, `win` is made current by a switch that draws nothing and writes no
# line into the session log, the answer of the switch is read from the window that IS current
# afterwards, and then the window that was current is current again, with tabs the tab that
# was in front in front again (simulate_callback_back, xschem.tcl: the way back of issue 2377,
# used as it stands). Answers {ok <what the script answered>}, or one word where nothing was
# carried out:
#   inhand  a move or a copy rides the pointer in the window that is current. The engine keeps
#           ONE record of a gesture under way for the whole program (fluid_gesture_arm(),
#           move.c): a symbol put in hand, or given up, in another window would take that
#           record from the gesture that is under way
#   held    `win` is in the middle of a command (a window that is cannot be left again)
#   busy    the window that is current is in the middle of a command and could not be left
proc ciform::visit {win script} {
  set cur {} ; catch {set cur [xschem get current_win_path]}
  if {$cur eq $win} { return [list ok [uplevel 1 $script]] }
  if {[xschem get ui_state] & 96} { return inhand }
  set held 1
  catch {set held [expr {[xschem get semaphore $win] > 0}]}
  if {$held} { return held }
  set front {} ; set queue {}
  catch {set front [xschem get drw_front_win]}
  catch {set queue $::tctx::tab_queue}
  catch {xschem new_schematic switch $win {} 0}
  set now {} ; catch {set now [xschem get current_win_path]}
  if {$now ne $win} { return busy }
  set rc [catch {uplevel 1 $script} r o]
  simulate_callback_back $win $front $cur $queue
  if {$rc} { return -options $o $r }
  return [list ok $r]
}
# What the form holds in hand is given up where it put it: in the tab or window it was opened
# from. With that one current this is ciform::abort_if_placing, as it always was. From another
# window it is a visit, made only while the form has a symbol armed (`armed`), and also to a
# tab that is not in front: a symbol the form left in hand there is given up, so that none
# waits in a sheet nobody sees. Called BEFORE `armed` is cleared.
proc ciform::abort_in_place {} {
  variable armed
  lassign [ciform::where] st win
  if {$st eq {gone}} return
  set cur {} ; catch {set cur [xschem get current_win_path]}
  if {$cur eq $win} { ciform::abort_if_placing ; return }
  if {!$armed} return
  catch {ciform::visit $win {ciform::abort_if_placing}}
}
# The one sentence of a symbol that was not put in hand, in the form's status line. `why`:
# gone, other (ciform::where), inhand, held, busy (ciform::visit). The way out it names is the
# one that holds in every case: Create Instance asked again in the sheet that is meant, which
# makes that sheet's window the one the form places in. What the form held in hand is given
# up where its window can be reached (ciform::abort_in_place).
proc ciform::not_placed {why} {
  variable armed ; variable refused
  ciform::abort_in_place
  set armed 0
  set refused 1
  # the key `i` is named where the main canvas has it for this form (the Cadence key file)
  set again {use Edit > Create Instance}
  catch { if {[string first {xschem create_instance} [bind .drw <Key-i>]] >= 0} { set again {press i} } }
  # (the way out stands before the reason: the status line is one line, and a form made
  # narrow by hand cuts its end)
  switch -exact -- $why {
    gone    { set s "not placing: $again in the sheet you mean (the window this form was opened from is closed)" }
    other   { set s "not placing: $again in the sheet you mean (the window this form was opened from shows another sheet now)" }
    inhand  { set s "not placing: put down what is in hand in the window in front, or press Esc there, then $again in the sheet you mean" }
    held    { set s "not placing: let the command under way in the window this form was opened from end, then $again there" }
    default { set s "not placing: let the command under way in the window in front end, then $again in the sheet you mean" }
  }
  ciform::status $s
  return
}

# Bring the (existing) form to the front with keyboard focus (same withdraw/
# deiconify trick the Library Manager uses to defeat focus-stealing prevention,
# doc/claude/specs/library_manager_launch.md).
proc ciform::raise_to_front {} {
  set w .ciform
  if {![winfo exists $w]} return
  # bring to front via the shared helper (raises without creeping; issue 0054), then focus
  raise_activate_toplevel $w
  catch {focus -force $w.f.elib}
  after idle [list ciform::refocus $w]
}
proc ciform::refocus {w} { if {[winfo exists $w]} { catch {focus -force $w.f.elib} } }

# Re-arm the same symbol after each canvas drop, so placement continues until Esc.
# Appended (+) to the canvas ButtonRelease binding so it runs AFTER xschem has
# handled the drop; a no-op unless a symbol is armed and a drop just completed.
# Issue 2378: the hook was on the main canvas alone, so in a window of its own the form put ONE
# symbol in hand and armed no next one after the drop. It is put on the own canvas of the
# window the form was opened from as well (a canvas made later keeps its own binding of the
# release, so the main canvas's hook is never copied to it). `w` is the canvas the release came
# through: a release in a window that is not the one the form was opened from is no drop of
# its symbol and arms nothing.
proc ciform::install_drop_hook {} {
  variable hook_installed
  if {!$hook_installed && [winfo exists .drw]} {
    bind .drw <ButtonRelease> {+ciform::after_drop %b %W}
    set hook_installed 1
  }
  set cv [lindex [ciform::where] 2]
  if {$cv ne {} && $cv ne {.drw} && [winfo exists $cv]
      && [string first ciform::after_drop [bind $cv <ButtonRelease>]] < 0} {
    bind $cv <ButtonRelease> {+ciform::after_drop %b %W}
  }
}
proc ciform::after_drop {b {w {}}} {
  variable armed ; variable refused
  if {$b != 1} return
  if {!$armed && !$refused} return
  if {![winfo exists .ciform]} { set armed 0; set refused 0; return }
  lassign [ciform::where] st win cv
  if {$st ne {gone} && $w ne {} && $w ne $cv} return
  if {$st eq {ok}} {
    set did [ciform::visit $win {ciform::placing}]
    if {[lindex $did 0] eq {ok} && [lindex $did 1]} return   ;# preview still attached -> no drop happened
  }
  ciform::arm                     ;# a drop completed -> re-arm the same symbol
}

# Set the Library/Cell/View (and optionally Instance Name) fields from a list,
# like `xschem library_manager` (e.g. `xschem create_instance [libmgr::selection]`
# or `[xschem get_inst_lcv]`). A 4th element, if present, sets the Instance Name;
# otherwise it is left untouched.
proc ciform::set_fields {lcv} {
  variable lib; variable cell; variable view; variable instname
  set lib  [lindex $lcv 0]
  set cell [lindex $lcv 1]
  set view [lindex $lcv 2]
  if {[llength $lcv] >= 4} { set instname [lindex $lcv 3] }
}

# The optional argument is a {lib cell view [instname]} list: when given it
# pre-fills the form (overwriting the current fields) and re-arms. With no arg the
# singleton keeps whatever it last held.
proc ciform::open {{lcv {}}} {
  # This is the single chokepoint every route funnels through — the Cadence `i`
  # key (bind .drw <Key-i> {xschem create_instance}), Edit > Create Instance, and
  # any scripted `xschem create_instance [lcv]` — so the guards here cover them all.
  #
  # A symbol view holds only pins + artwork, never instances of other symbols, so
  # Create Instance is meaningless there. The `i` binding is global to the drawing
  # canvas, which is reused for symbol editing, so it reaches here in symbol mode
  # too. Test the current design's extension, NOT netlist_type: an empty schematic
  # also reports netlist_type "symbol" (save.c: instances==0 -> CAD_SYMBOL_ATTRS),
  # so guarding on that would wrongly block placing the first instance on a blank
  # sheet.
  if {[string match {*.sym} [xschem get schname]]} { symbol_view_notice; return }
  # Creating an instance IS an edit: refuse it on a read-only view (issue 0051).
  if {[xschem get readonly]} { readonly_notice; return }
  set w .ciform
  ciform::note_place   ;# issue 2378: the tab or window that asks is the one the form places in
  ciform::install_drop_hook
  set have [expr {[llength $lcv] > 0}]
  if {[winfo exists $w]} {
    # singleton: optionally re-fill from the list, then raise and re-arm.
    if {$have} { ciform::set_fields $lcv }
    ciform::grab_esc   ;# 0122 E2: the re-focused form re-claims the shared canvas-Esc slot
    ciform::raise_to_front
    ciform::arm
    return
  }
  catch {slickprop::init_fonts}   ;# reuse the slick property-form fonts for the look

  toplevel $w
  wm title $w "Create Instance"

  ttk::frame $w.f -padding 8
  pack $w.f -side top -fill both -expand 1
  set row 0
  foreach {key label} {lib "Library Name" cell "Cell Name" view "View Name" \
                       instname "Instance Name"} {
    ttk::label $w.f.l$key -text $label -anchor w
    ttk::entry $w.f.e$key -textvariable ciform::$key -width 34
    catch {$w.f.l$key configure -font slickPropLabel}
    catch {$w.f.e$key configure -font slickPropValue}
    grid $w.f.l$key -row $row -column 0 -sticky w  -padx {0 10} -pady 3
    grid $w.f.e$key -row $row -column 1 -sticky we -pady 3
    # editing any field re-evaluates the selection and re-arms the preview
    bind $w.f.e$key <KeyRelease> {+ciform::on_change}
    incr row
  }
  grid columnconfigure $w.f 1 -weight 1
  ttk::button $w.f.browse -text "Browse…" -command ciform::browse
  grid $w.f.browse -row $row -column 1 -sticky e -pady {8 0}

  ttk::label $w.status -anchor w -relief sunken -padding {4 2} \
    -text "type a Library / Cell / View or Browse — a valid symbol arms for placement; Esc finishes"
  pack $w.status -side bottom -fill x

  ttk::frame $w.b
  ttk::button $w.b.legacy -text "Legacy Xschem" -command ciform::legacy
  ttk::button $w.b.close  -text "Close"         -command "destroy $w"
  pack $w.b.legacy -side left  -padx 4 -pady 4
  pack $w.b.close  -side right -padx 4 -pady 4
  pack $w.b -side bottom -fill x

  # Esc ends placement AND dismisses the form (and the browser), whether the
  # canvas or the form has focus. The CANVAS one goes through grab_esc (issue 0245): it claims
  # the shared slot with a guarded, total script and ends at the C Escape terminal, where the
  # bare `{ciform::escape; break}` it replaces ended at a `destroy` and aborted nothing.
  # The FORM-focused one forwards too: open() ends by focusing $w.f.elib, so until the user next
  # clicks the canvas this binding -- not the `.drw` slot -- is the one Tk fires (issue 0245).
  # The Close BUTTON keeps plain ::escape.
  ciform::grab_esc
  bind $w   <Key-Escape> {ciform::canvas_escape}
  bind $w   <Destroy>    {if {{%W} eq {.ciform}} {ciform::on_destroy}}

  if {$have} { ciform::set_fields $lcv }
  ciform::raise_to_front
  ciform::arm   ;# pre-filled (or a reopened singleton) -> arm immediately
}

# Issue 2378: the tab or window the form is opened from (the one that is current at the key or
# at the menu pick) is noted by its own number. Opened again from another one (the way out
# every sentence of ciform::not_placed names), the form moves there: what it holds in hand in
# the place before is given up, and that place's own canvas gets its Escape back.
proc ciform::note_place {} {
  variable place
  set num {} ; catch {set num [xschem get window_number]}
  if {$place ne {} && $place ne $num} {
    ciform::abort_in_place
    ciform::release_place_esc
  }
  set place $num
}

proc ciform::on_change {} { ciform::arm }

# Browse: open the Library Browser, which sends its selection back via set_lcv.
proc ciform::browse {} { mkinst::open }

# Called by the Library Browser (Apply / OK): fill the lib/cell/view fields and
# re-arm. The Instance Name field is left untouched (it is the user's to set).
proc ciform::set_lcv {l c v} {
  variable lib; variable cell; variable view
  set lib $l; set cell $c; set view $v
  ciform::arm
}

# The .sym datafile for the current fields, or "" when the fields do not name a
# real symbol view (the requirement: no view -> no preview -> cannot place).
proc ciform::resolve {} {
  variable lib; variable cell; variable view
  if {$lib eq "" || $cell eq "" || $view eq ""} { return "" }
  set f [xschem cellview_path "$lib/$cell" $view]
  if {$f eq "" || ![string match {*.sym} $f]} { return "" }
  return $f
}

# A circuit is physical: a cell may not contain itself, directly OR through an
# ancestor. A selection is recursive when its schematic view is ANY schematic in
# the current hierarchy stack (the open schematic and every parent descended
# through) -- instantiating it there would close a loop.
# Issue 2378: with `win`, the stack read is the one of that tab or window (`xschem windows`
# gives every one's stack without making it current): the test was made against the hierarchy
# of whatever window was current, so a cell could be refused, or let through, for another
# window's sheet. Without `win` it reads the current window, as before.
proc ciform::is_recursive {lib cell {win {}}} {
  set sch [xschem cellview_path "$lib/$cell" schematic]
  if {$sch eq {}} { return 0 }
  set sch [file normalize $sch]
  set stack {}
  if {$win ne {}} {
    foreach e [xschem windows] { if {[lindex $e 0] eq $win} { set stack [lindex $e 6] } }
  } else {
    set top [xschem get currsch]
    for {set n 0} {$n <= $top} {incr n} { lappend stack [xschem get schname $n] }
  }
  foreach anc $stack {
    if {$anc ne {} && [file normalize $anc] eq $sch} { return 1 }
  }
  return 0
}

# Arm the current fields' symbol for placement (preview attaches to the cursor on
# the canvas). Re-arming aborts the previous, undropped preview first. A no-op
# (with an explanatory status) when the fields are incomplete, name no symbol
# view, or would recurse. The Instance Name, if set, becomes the instance's
# name= attribute.
# Issue 2378: all of it in the tab or window the form was opened from (ciform::where), which
# is made current for the arming where another window is (ciform::visit); the recursion test
# reads that window's stack. Where that window is closed, shows another sheet or could not be
# reached, nothing is armed anywhere and the status line says so (ciform::not_placed). Armed
# from another window, the status line names the sheet the symbol waits in.
proc ciform::arm {} {
  variable lib; variable cell; variable view; variable instname; variable armed; variable refused
  if {![winfo exists .ciform]} { set armed 0; set refused 0; return }
  set refused 0
  set f [ciform::resolve]
  if {$f eq ""} {
    ciform::abort_in_place
    set armed 0
    if {$lib eq "" || $cell eq "" || $view eq ""} {
      ciform::status "specify Library, Cell and View to place an instance"
    } else {
      ciform::status "no symbol view for $lib/$cell ($view)"
    }
    return
  }
  lassign [ciform::where] st win
  if {$st ne {ok}} { return [ciform::not_placed $st] }
  if {[ciform::is_recursive $lib $cell $win]} {
    ciform::abort_in_place
    set armed 0
    ciform::status "cannot instantiate $cell here — it is in the current hierarchy (recursion)"
    return
  }
  set there [expr {[xschem get current_win_path] eq $win}]
  set did [ciform::visit $win {
    ciform::abort_if_placing
    if {$instname ne ""} {
      xschem place_symbol $f "name=$instname"
    } else {
      xschem place_symbol $f
    }
  }]
  if {[lindex $did 0] ne {ok}} { return [ciform::not_placed [lindex $did 0]] }
  set armed 1
  # (the canvas of that window can be another one than at the key: a tab made a window of its own)
  ciform::install_drop_hook
  ciform::grab_place_esc
  if {$there} {
    ciform::status "placing $lib/$cell ($view) — click the canvas to place; Esc to finish"
  } else {
    set in {} ; catch { foreach e [xschem windows] { if {[lindex $e 0] eq $win} { set in [file tail [lindex $e 4]] } } }
    ciform::status "placing $lib/$cell ($view) in '$in' — click its canvas to place; Esc to finish"
  }
}

# Esc / close: end placement, dismiss the browser AND the form.
proc ciform::escape {} {
  variable armed
  ciform::abort_in_place   ;# issue 2378: in the tab or window the form was opened from
  set armed 0
  catch {destroy .mkinst}
  catch {destroy .ciform}
}
# The CANVAS Escape (issue 0245): ::escape and THEN the C Escape terminal. This form seizes the
# shared `.drw <Key-Escape>` slot, and Tk fires only the specific <Key-Escape> binding -- never
# the generic <KeyPress> -> C dispatcher on the same bindtag -- so without this forward a canvas
# Escape with the form open ran no abort_operation, no tclstop, no MENUSTARTWIRE clear (measured:
# an armed `xschem wire` survived it and the next click began an unrequested wire draw).
# NOT folded into ::escape, which is also the form-focused <Key-Escape> and never reached C.
proc ciform::canvas_escape {} {
  ciform::escape
  catch {xschem escape}
}
# issue 0122 E2 / 0245: the shared canvas-Esc slot, same protocol as the Add-Pin / Add-Wire-Label
# forms (see addpin::grab_esc in xschem.tcl). The script is TOTAL: form alive -> canvas_escape,
# form gone -> the C terminal, so a grab that outlives its form cannot swallow Escape.
proc ciform::grab_esc {} {
  bind .drw <Key-Escape> {if {[winfo exists .ciform]} {ciform::canvas_escape} else {xschem escape}; break}
  ciform::grab_place_esc
}
proc ciform::release_esc {} { canvas_esc_release .ciform }
# Issue 2378: the same Escape on the own canvas of the window the form was opened from (the
# slot above is the main canvas's): there Escape gave up the symbol in hand and left the form
# up, and with the hook of ciform::install_drop_hook on that canvas the next click would arm
# a symbol again. What that canvas had for Escape is kept and put back when the form goes or
# moves to another window (ciform::release_place_esc), unless something else took the key
# meanwhile.
proc ciform::grab_place_esc {} {
  variable esc_was
  set cv [lindex [ciform::where] 2]
  if {$cv eq {} || $cv eq {.drw} || ![winfo exists $cv]} return
  set mine {if {[winfo exists .ciform]} {ciform::canvas_escape} else {xschem escape}; break}
  set has [bind $cv <Key-Escape>]
  if {$has eq $mine} return
  if {[lindex $esc_was 0] ne $cv} { ciform::release_place_esc }
  set esc_was [list $cv $has]
  bind $cv <Key-Escape> $mine
}
proc ciform::release_place_esc {} {
  variable esc_was
  lassign $esc_was cv was
  set esc_was {}
  if {$cv eq {} || ![winfo exists $cv]} return
  if {[string first ciform::canvas_escape [bind $cv <Key-Escape>]] >= 0} { bind $cv <Key-Escape> $was }
}
# Form destroyed by any means: abort an armed placement, hand canvas-Esc to a surviving sibling
# form, and take the browser down with it. It used to blank the shared slot unconditionally --
# a teardown that named nothing (0241) and left a still-open Add-Wire-Label form with no canvas
# Escape at all (issue 0245, measured).
proc ciform::on_destroy {} {
  variable armed ; variable refused ; variable place
  catch {ciform::release_esc}
  catch {ciform::release_place_esc}
  catch {ciform::abort_in_place}   ;# issue 2378: in the tab or window the form was opened from
  set armed 0
  set refused 0
  set place {}
  catch {destroy .mkinst}
}

# Drop to the classic flat symbol-picker dialog. Issue 2378: for the tab or window the form
# was opened from, as every arming of the form (the dialog waits in that window, and the
# window that was current is current again when it has answered); where that window is
# closed, shows another sheet or could not be reached, no dialog comes and the status line
# says so (ciform::not_placed).
proc ciform::legacy {} {
  lassign [ciform::where] st win
  if {$st ne {ok}} { return [ciform::not_placed $st] }
  set did [ciform::visit $win {xschem place_symbol}]
  if {[lindex $did 0] ne {ok}} { ciform::not_placed [lindex $did 0] }
  return
}


# ===========================================================================
# mkinst — the Library Browser (a pure selector: OK / Apply / Cancel)
# ===========================================================================
namespace eval mkinst {
  variable sel_lib  ""
  variable sel_cell ""
  # set while restore_from_form repositions the panes, to mute the live push
  variable suppress_push 0
}

proc mkinst::cursel {lb} {
  set i [$lb curselection]
  if {$i eq {}} { return {} }
  return [$lb get [lindex $i 0]]
}

proc mkinst::status {msg} { catch {.mkinst.status configure -text $msg} }

proc mkinst::raise_to_front {} {
  set w .mkinst
  if {![winfo exists $w]} return
  if {[winfo ismapped $w]} {
    set geo [wm geometry $w]; wm withdraw $w; wm deiconify $w; catch {wm geometry $w $geo}
  } else {
    catch {wm deiconify $w}
  }
  raise $w
  catch {focus -force $w.pw.lib.lb}
  after idle [list mkinst::refocus $w]
}
proc mkinst::refocus {w} { if {[winfo exists $w]} { catch {focus -force $w.pw.lib.lb} } }

proc mkinst::open {} {
  set w .mkinst
  if {[winfo exists $w]} {
    mkinst::raise_to_front
    mkinst::populate_libs
    mkinst::restore_from_form
    return
  }
  toplevel $w
  wm title $w "Library Browser"
  wm geometry $w 640x420

  ttk::panedwindow $w.pw -orient horizontal
  pack $w.pw -side top -fill both -expand 1
  foreach {col title} {lib Library cell Cell view View} {
    set f [ttk::frame $w.pw.$col]
    ttk::label $f.h -text $title -anchor w -padding {4 2}
    listbox $f.lb -exportselection 0 -activestyle dotbox \
            -yscrollcommand "$f.sb set" -width 16 -height 18
    ttk::scrollbar $f.sb -orient vertical -command "$f.lb yview"
    grid $f.h  -row 0 -column 0 -columnspan 2 -sticky we
    grid $f.lb -row 1 -column 0 -sticky nsew
    grid $f.sb -row 1 -column 1 -sticky ns
    grid rowconfigure $f 1 -weight 1
    grid columnconfigure $f 0 -weight 1
    $w.pw add $f -weight 1
  }

  ttk::label $w.status -anchor w -relief sunken -padding {4 2} \
    -text "pick a Library / Cell / symbol View — choices fill the form live; Esc or Cancel to close"
  pack $w.status -side bottom -fill x

  # No OK/Apply: every selection is applied to the form immediately (see
  # mkinst::push). Only Cancel remains; Esc dismisses too.
  ttk::frame $w.b
  ttk::button $w.b.cancel -text "Cancel" -command mkinst::cancel
  pack $w.b.cancel -side right -padx 4 -pady 4
  pack $w.b -side bottom -fill x

  bind $w.pw.lib.lb  <<ListboxSelect>> mkinst::on_lib
  bind $w.pw.cell.lb <<ListboxSelect>> mkinst::on_cell
  bind $w.pw.view.lb <<ListboxSelect>> mkinst::on_view
  bind $w <Key-Escape> {mkinst::cancel; break}

  mkinst::populate_libs
  mkinst::raise_to_front
  mkinst::restore_from_form
}

# Dismiss the browser (Esc / Cancel). The form keeps whatever was applied live.
proc mkinst::cancel {} { catch {destroy .mkinst} }

# Apply the browser's current selection to the Create Instance form (every
# selection change calls this). Suppressed while restore_from_form is positioning
# the panes, so reopening does not clobber the form with transient partial state.
proc mkinst::push {} {
  variable sel_lib; variable sel_cell; variable suppress_push
  if {$suppress_push} return
  ciform::set_lcv $sel_lib $sel_cell [mkinst::cursel .mkinst.pw.view.lb]
}

proc mkinst::populate_libs {} {
  variable sel_lib; variable sel_cell
  set lb .mkinst.pw.lib.lb
  if {![winfo exists $lb]} return
  $lb delete 0 end
  set names {}
  foreach pair [xschem libraries] { lappend names [lindex $pair 0] }
  foreach n [lsort $names] { $lb insert end $n }
  .mkinst.pw.cell.lb delete 0 end
  .mkinst.pw.view.lb delete 0 end
  set sel_lib  ""
  set sel_cell ""
}

# Library chosen -> fill the Cell column, clear Cell/View, push {lib "" ""} so the
# form tracks the (now incomplete) selection.
proc mkinst::on_lib {} {
  variable sel_lib; variable sel_cell
  set sel_lib [mkinst::cursel .mkinst.pw.lib.lb]
  set sel_cell ""
  set cl .mkinst.pw.cell.lb
  $cl delete 0 end
  .mkinst.pw.view.lb delete 0 end
  if {$sel_lib ne {}} {
    foreach c [xschem lib_cells $sel_lib] { $cl insert end $c }
  }
  mkinst::push
}

# symbol views of <lib/cell>: those whose datafile resolves to a .sym
proc mkinst::symbol_views {lib cell} {
  set out {}
  foreach v [xschem cell_views $lib $cell] {
    if {[string match {*.sym} [xschem cellview_path "$lib/$cell" $v]]} { lappend out $v }
  }
  return $out
}

# Cell chosen -> list its symbol views. If the cell has EXACTLY ONE symbol view,
# select it so clicking the cell also fills the form's View field; with several,
# leave the View unselected (the user picks one) and the form's View stays empty.
proc mkinst::on_cell {} {
  variable sel_lib; variable sel_cell
  set sel_cell [mkinst::cursel .mkinst.pw.cell.lb]
  set vl .mkinst.pw.view.lb
  $vl delete 0 end
  if {$sel_lib eq {} || $sel_cell eq {}} { mkinst::push; return }
  set sv [mkinst::symbol_views $sel_lib $sel_cell]
  foreach v $sv { $vl insert end $v }
  if {[llength $sv] == 1} {
    $vl selection set 0; $vl activate 0
    mkinst::status "$sel_lib/$sel_cell ([lindex $sv 0])"
  } elseif {[llength $sv] == 0} {
    mkinst::status "no symbol view for $sel_lib/$sel_cell"
  } else {
    mkinst::status "$sel_lib/$sel_cell — choose a symbol View"
  }
  mkinst::push
}

proc mkinst::on_view {} {
  variable sel_lib; variable sel_cell
  set v [mkinst::cursel .mkinst.pw.view.lb]
  if {$v ne {}} { mkinst::status "$sel_lib/$sel_cell ($v)" }
  mkinst::push
}

# On (re)open, highlight whatever the form currently holds, so the browser comes
# up positioned on the form's Library / Cell / View.
proc mkinst::restore_from_form {} {
  variable suppress_push
  # Read ciform's vars by ABSOLUTE name (::ciform::…): from a mkinst:: proc a relative
  # `ciform::lib` resolves to ::mkinst::ciform::lib under Tcl 9 (TIP 278, no global
  # fallback) and would silently read nothing. The info exists guard also avoids a
  # "no such variable" error if the form was never opened / the namespace was reset.
  set lib  [expr {[info exists ::ciform::lib]  ? $::ciform::lib  : {}}]
  set cell [expr {[info exists ::ciform::cell] ? $::ciform::cell : {}}]
  set view [expr {[info exists ::ciform::view] ? $::ciform::view : {}}]
  if {$lib eq {}} return
  set suppress_push 1   ;# positioning only — do not echo back to the form
  mkinst::restore_path $lib $cell $view
  set suppress_push 0
}
proc mkinst::restore_path {lib cell view} {
  set ll .mkinst.pw.lib.lb
  set i [lsearch -exact [$ll get 0 end] $lib]
  if {$i < 0} return
  $ll selection clear 0 end; $ll selection set $i; $ll activate $i; $ll see $i
  mkinst::on_lib
  if {$cell eq {}} return
  set cl .mkinst.pw.cell.lb
  set i [lsearch -exact [$cl get 0 end] $cell]
  if {$i < 0} return
  $cl selection clear 0 end; $cl selection set $i; $cl activate $i; $cl see $i
  mkinst::on_cell
  if {$view eq {}} return
  set vl .mkinst.pw.view.lb
  set i [lsearch -exact [$vl get 0 end] $view]
  if {$i >= 0} { $vl selection clear 0 end; $vl selection set $i; $vl activate $i; $vl see $i; mkinst::on_view }
}
