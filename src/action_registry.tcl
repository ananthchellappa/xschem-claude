#
#  File: action_registry.tcl
#
#  This file is part of XSCHEM.
#
#  A declarative action registry: a single table (loaded from actions.csv) that
#  drives menus and the command palette. Keeping user actions as data — instead
#  of hand-syncing menu items, accelerators and help text — is what makes UI/UX
#  features (palette, customizable shortcuts, toolbars, tooltips) cheap to add.
#
#  This file owns the actions.csv table (menus, command palette, cheat-sheet
#  labels) and the keybindings.csv/mousebindings.csv loader. Input DISPATCH lives
#  in the C input-binding table (callback.c action_registry/input_bindings,
#  remappable via `xschem bind`); the 'accel' column here is a display string only.
#
#  This file is GPL like the rest of XSCHEM (see xschem.tcl header).

# --- CSV parsing -------------------------------------------------------------

# Parse one RFC4180-style CSV line into a list of fields. Handles quoted fields
# containing commas and doubled "" escapes. Embedded newlines are not supported
# (the registry keeps every row on a single line).
proc action_parse_csv_line {line} {
  set fields {}
  set field {}
  set inq 0
  set n [string length $line]
  for {set i 0} {$i < $n} {incr i} {
    set c [string index $line $i]
    if {$inq} {
      if {$c eq "\""} {
        if {[string index $line [expr {$i + 1}]] eq "\""} {
          append field "\""
          incr i
        } else {
          set inq 0
        }
      } else {
        append field $c
      }
    } else {
      if {$c eq "\""} {
        set inq 1
      } elseif {$c eq ","} {
        lappend fields $field
        set field {}
      } else {
        append field $c
      }
    }
  }
  if {$inq} {
    # Unterminated quoted field: the closing '"' is missing, so every remaining
    # character (including commas that should have been delimiters) was swallowed
    # into this one field. Warn loudly — silently returning the garbled row makes
    # the resulting wrong menu label / command impossible to trace to its source.
    puts stderr "action registry: unterminated quoted field in CSV line: [string range $line 0 60]..."
  }
  lappend fields $field
  return $fields
}

# Load actions.csv from the share dir into the global 'action_table' as an
# ordered list of dicts (one per row). Comment (#) and blank lines are skipped;
# the first non-comment line is the header that names the dict keys.
proc load_action_table {} {
  global XSCHEM_SHAREDIR action_table
  set action_table {}
  set path $XSCHEM_SHAREDIR/actions.csv
  if {![file exists $path]} {
    puts stderr "action registry: $path not found; menus fall back to hand-written items"
    return 0
  }
  set fp [open $path r]
  set data [read $fp]
  close $fp
  set header {}
  foreach line [split $data "\n"] {
    # Tolerate Windows CRLF. The default channel translation is 'auto', which
    # already maps \r\n -> \n on read, so this is a no-op for the normal path;
    # the trimright keeps the parser correct even if the channel is ever opened
    # in a non-auto (e.g. binary) translation mode where the \r would survive.
    set line [string trimright $line "\r"]
    if {$line eq {}} continue
    if {[string index $line 0] eq "#"} continue
    set fields [action_parse_csv_line $line]
    if {$header eq {}} {
      set header $fields
      continue
    }
    set row {}
    foreach col $header val $fields {
      dict set row $col $val
    }
    lappend action_table $row
  }
  return [llength $action_table]
}

# --- menu generation ---------------------------------------------------------

# Build (populate) the menu widget <topwin>.menubar.<menukey> from every table
# row whose 'menu' field equals <menukey>, in table order. Submenus recurse;
# dynamic submenus delegate to their populate hook. The parent menu widget is
# expected to already exist (created in build_widgets like the other menus).
proc build_menu_from_table {topwin menukey} {
  global action_table
  set m $topwin.menubar.$menukey
  foreach row $action_table {
    if {[dict get $row menu] ne $menukey} continue
    set type [dict get $row type]
    set label [dict get $row label]
    set accel [dict get $row accel]
    switch -- $type {
      separator {
        $m add separator
      }
      command {
        # action-log (file-menu plan): a menu pick whose command is replayable
        # as-is is recorded after it runs. nolog rows stay silent here: their
        # effect is logged at a resolution hook instead (dialog-resolved
        # load/saveas, the C exit hook) or has no faithful line (dialogs).
        set mcmd [dict get $row command]
        set nolog [expr {[dict exists $row nolog] && [dict get $row nolog] ne {}}]
        if {$mcmd ne {} && !$nolog} {
          set mcmd [list menu_action_logged $mcmd]
        }
        set opts [list -label $label -command $mcmd]
        if {$accel ne {}} { lappend opts -accelerator $accel }
        $m add command {*}$opts
      }
      cascade -
      dynamic {
        set sub [dict get $row submenu]
        set subw $topwin.menubar.$sub
        if {$type eq {dynamic}} {
          # Dynamic submenu: attach the populate hook to the menu widget's
          # -postcommand so it re-runs every time the user posts the submenu and
          # the list stays current. The previous build-time call populated it
          # once and never refreshed (only masked for file.open_recent because
          # add_recent_file also calls setup_recent_menu on each load).
          set hook [dict get $row hook]
          set postcmd [expr {$hook ne {} ? [list $hook $topwin] : {}}]
          if {![winfo exists $subw]} {
            menu $subw -tearoff 0 -takefocus 0 -postcommand $postcmd
          } else {
            $subw configure -postcommand $postcmd
          }
          $m add cascade -label $label -menu $subw
        } else {
          if {![winfo exists $subw]} {
            menu $subw -tearoff 0 -takefocus 0
          }
          $m add cascade -label $label -menu $subw
          build_menu_from_table $topwin $sub
        }
      }
      default {
        puts stderr "action registry: unknown row type '$type' for [dict get $row id]"
      }
    }
  }
}

# --- actions extracted from inline menu scripts ------------------------------
# These were inline -command {...} bodies in the File menu; promoting them to
# named procs keeps every 'command' field in the table a clean single call.

proc action_component_browser {} {
  global new_file_browser
  if {$new_file_browser} {
    file_chooser
  } else {
    load_file_dialog {Insert symbol} *.sym INITIALINSTDIR 2
  }
}

proc action_reload {} {
  set about_ [reload_asked_about]   ;# issue 2029: the sheet the question is about (xschem.tcl)
  if {[alert_ "Are you sure you want to reload?" {} 0 1] == 1 && $about_ eq [reload_asked_about]} {
    # issue 1980: the user's Yes throws the sheet's edits away, and their autosave file
    # goes with them once the reload has given the sheet (reload_discard_backup, xschem.tcl,
    # which runs `xschem reload`)
    # action-log: the reload branch self-logs (0062) -- no line here, or the
    # confirmed reload would be recorded twice
    reload_discard_backup
  } else {
    ## issue 2373: the question was left (No, Escape, its window's close), or another sheet
    ## came in front while it stood: nothing was reloaded. The wrapper of every menu pick
    ## wrote this entry's command, the opening of the question, live; it is told that the
    ## door did nothing (form_left_tells, xschem.tcl)
    catch {form_left_tells action_reload}
  }
}

# issue 2004: File > Image export > `SVG Selection Export`, `PNG Selection Export`, `PDF
# Selection Export` and `EPS Selection Export`: the cut-out. The area of what is selected is
# exported by the plain words of `xschem print`, which take the selection's area and unselect
# it. Unselecting ends whatever is in hand as if it were put down, and it happens before the
# engine asks for a file, so this door looks first and hands the engine a file it can write:
#  - something in hand (a move, a copy, a paste, a placement, a wire or a shape begun): refused,
#    with the way out; the thing in hand, the selection and the sheet are not touched;
#  - nothing selected: refused (a box, as the EPS entry always did, with the EPS entry's own
#    words for EPS);
#  - the file chooser cancelled, or a folder that is not there or cannot be written: nothing
#    written, the selection kept, and for the folder it is said (export_not_written).
# The entries `SVG Export`, `PNG Export` and `PDF/PS Export` write the view whatever is
# selected (`xschem print svg_view` ...), and the typed words are as they were.
# Answers 1 when the export was asked of the engine, 0 when not. `file`: the file to write,
# for a script; with none the chooser asks, and without a display the engine takes its own
# plot file.
proc export_selection {fmt {file {}}} {
  set view [dict create svg {SVG Export} png {PNG Export} pdf {PDF/PS Export} eps {}]
  if {![dict exists $view $fmt]} { error "export_selection: svg, png, pdf or eps, not '$fmt'" }
  set name "[string toupper $fmt] Selection Export"
  set gui [llength [info commands winfo]]
  if {[export_in_hand]} {
    set say "$name: something is in hand (a move, a copy, a paste, a placement or a wire begun).\
Put it down or press Escape first, then export again; nothing was written and nothing was changed (export)"
    catch {ciw_echo $say error}
    catch {xschem statusmsg -hold "Put down what is in hand or press Escape first ($name)"}
    if {!$gui} { puts stderr $say }
    return 0
  }
  if {[xschem get lastsel] == 0} {
    # the EPS entry says what it always said, by the engine's own refusal
    if {$fmt eq {eps}} { xschem print eps ; return 0 }
    set say "$name works only on a selection.\
Select what to export first, or use [dict get $view $fmt] for the whole view."
    if {$gui} { alert_ $say {} } else { puts stderr $say }
    return 0
  }
  if {$file eq {}} {
    if {!$gui} { xschem print $fmt ; return 1 }
    set ext [dict get {svg *.svg png *.png pdf *.{ps,pdf} eps *.{ps,pdf}} $fmt]
    set first [file join [pwd] [file rootname [file tail [xschem get schname]]].$fmt]
    set file [save_file_dialog {Select destination file} $ext INITIALLOADDIR $first]
    if {$file eq {}} { return 0 }
  }
  # a file that is there is asked about itself; the folder only for a new name, and for a PDF,
  # which is written through a second file beside it
  # issue 2157: a PDF or an EPS is put in place by a rename, which does not follow a link; a
  # picture and an SVG file are written through a link, so the folder asked is the one the
  # link's target lies in. A name the PDF and PostScript writer cannot be handed is said
  # here too: all before the engine is asked, which unselects first.
  set kind [expr {$fmt eq {pdf} || $fmt eq {eps} ? {rename} : {}}]
  set dir [file dirname [file normalize [expr {$kind eq {} ? [export_lands_in $file] : $file}]]]
  if {$kind eq {rename} && [export_name_braces [file normalize $file]]} {
    export_not_written $file brace
    return 0
  }
  if {$kind eq {} && [export_link_loops $file]} { export_not_written $file ; return 0 }
  if {[file exists $file] && ![file writable $file]} { export_not_written $file $kind ; return 0 }
  if {(![file exists $file] || $fmt eq {pdf}) && (![file isdirectory $dir] || ![file writable $dir])} {
    export_not_written $file $kind
    return 0
  }
  xschem print $fmt $file
  return 1
}

# issue 2004: is something in hand in this window: a wire, a line, a rectangle, a polygon or an
# arc begun, a move, a copy, a merge or a paste, a text, a symbol or a pin being placed (the
# bits STARTWIRE, STARTRECT, STARTLINE, STARTMOVE, STARTCOPY, STARTMERGE, PLACE_TEXT,
# STARTPOLYGON, STARTARC, PLACE_SYMBOL, START_SYMPIN of xschem.h)
proc export_in_hand {} {
  if {[catch {xschem get ui_state} ui] || ![string is integer -strict $ui]} { return 0 }
  return [expr {($ui & (1|2|4|32|64|256|1024|2048|4096|8192|16384)) != 0}]
}

# issue 2004: an export could not open its file (the engine's SVG writer calls this, and
# export_selection before it asks the engine): said in the Command window and on the status
# line, with the way on. Answers the sentence.
# issue 2157: the sentence says what the name is, and its way on is true for it. `kind`
# empty: the file is opened and written into, through a link if the name is one (a picture,
# an SVG file): a link is said as a link, with the folder its target lies in. `rename`: a
# PDF or PostScript file, put in place by a rename, which does not follow a link. `brace`:
# a name the PDF and PostScript writer cannot be handed (export_name_braces).
proc export_not_written {file {kind {}}} {
  set dir [file dirname [file normalize $file]]
  set to [expr {$kind eq {} ? [export_lands_in $file] : $file}]
  set cure {Export again and choose another folder}
  if {$kind eq {brace}} {
    set what [expr {[export_name_braces [file tail $file]] ? [file tail $file] : $file}]
    set why "the name $what holds a brace or a backslash that a PDF or PostScript export cannot write"
    set short "the name holds a brace or a backslash"
    set cure {Export again and choose a name without them}
  } elseif {$kind eq {} && [export_link_loops $file]} {
    set why "[file tail $file] is a link that leads back to itself or through too many links"
    set short "the name is a link that leads nowhere"
    set cure {Export again and choose another name}
  } elseif {$to ne $file} {
    set to [file normalize $to]
    set cure {Export again and choose another name}
    if {![file isdirectory [file dirname $to]]} {
      set why "[file tail $file] is a link to $to, and the folder [file dirname $to] is not there"
      set short "the name is a link into a folder that is not there"
    } else {
      set why "[file tail $file] is a link to $to, which cannot be written"
      set short "the name is a link to a file that cannot be written"
    }
  } elseif {![file isdirectory $dir]} {
    set why "the folder $dir is not there"
    set short "the folder is not there"
  } else {
    set why "[file tail $file] cannot be written in $dir"
    set short "the file cannot be written there"
  }
  set say "Nothing was written: $why. $cure (export)"
  catch {ciw_echo $say error}
  catch {xschem statusmsg -hold "Nothing was written: $short (export)"}
  # issue 2190: the start line's print says it on the standard error at every writer's door:
  # the SVG writer asks this proc alone (svg_draw(), svgdraw.c)
  # (the mark then reads `said`: the start line adds no line of its own to this one)
  if {[info exists ::export_start_line]} { puts stderr $say ; set ::export_start_line said }
  return $say
}

# issue 2157: the file a write into `file` lands in: a link is followed to its end, whether
# its target is there or not (the engine's picture writers open the name and write through
# it). A name that is no link is answered as it is.
proc export_lands_in {file} {
  set f $file
  for {set i 0} {$i < 40 && ![catch {file readlink $f} t]} {incr i} {
    set f [file join [file dirname $f] $t]
  }
  return $f
}

# issue 2157: 1 when the name is a link that leads nowhere: back to itself (a link to itself,
# a pair), or through more links than the system follows when it opens a file (the walk of
# export_lands_in ends on a link still). A write through such a name writes nothing.
proc export_link_loops {file} {
  return [expr {![catch {file readlink [export_lands_in $file]}]}]
}

# issue 2157: 1 when the name cannot be handed to the PDF and PostScript writer. The engine
# gives it on as a braced word (ps_draw(), psprint.c, to convert_to_pdf): a brace without
# its pair, or a backslash that takes a brace away, loses the word, and nothing was written
# without a word. A pair of braces, a space, a dollar, a bracket are carried as they are.
proc export_name_braces {file} {
  return [expr {[catch {llength "{$file}"} n] || $n != 1 || [lindex "{$file}" 0] ne $file}]
}

# issue 2158: an export wrote its file (asked by the writers once the file is there: the
# engine's print_image() and svg_draw(), and convert_to_pdf for ps_draw()). A line `Nothing
# was written: ... (export)` that a refused export left on the status line is taken down,
# when it is that line this tab's record still reads: it said that nothing was written over
# a file that was just written. A sentence of another door stays. Answers 1 when it took
# the line down.
proc export_wrote {} {
  # issue 2190: the start line's print reads here that its file is there (the block
  # if(cli_opt_do_print) of Tcl_AppInit(), xinit.c): a print that wrote nothing ends with 1
  if {[info exists ::export_start_line]} { set ::export_start_line wrote }
  if {[catch {xschem get statusmsg} now]} { return 0 }
  if {![string match {Nothing was written: * (export)} $now]} { return 0 }
  catch {xschem statusmsg { }}
  return 1
}

# issue 2060: the look before the write, for File > Image export > `PNG Export` and `PDF/PS
# Export` (the engine's print_image() and ps_draw() ask this once they have their file, so
# the print keys, `Hierarchical PDF/PS Export` and the typed `xschem print png|pdf|ps ...`
# ask it too). A picture is written into its file: a file that is there is asked about
# itself, the folder for a new name (export_selection's rule). `folder` 1, a PDF or a
# PostScript file: it is put in place by a rename, which asks the folder alone, whatever the
# file's own permissions are. Answers 1 when nothing can be written: it is then said with
# export_not_written's two sentences (on the standard error too where there is no display)
# and the engine writes nothing.
proc export_refused {file {folder 0}} {
  # issue 2157: a picture is written through a link, so the folder asked is the one the
  # link's target lies in (a link into a folder that is not there wrote nothing without a
  # word); a PDF or PostScript file takes the link's place, in the link's own folder
  set dir [file dirname [file normalize [expr {$folder ? $file : [export_lands_in $file]}]]]
  set nodir [expr {![file isdirectory $dir] || ![file writable $dir]}]
  set kind [expr {$folder ? {rename} : {}}]
  if {$folder && [export_name_braces $file]} {
    # issue 2157: a name the PDF and PostScript writer cannot be handed
    set kind brace
  } elseif {!$folder && [export_link_loops $file]} {
    # issue 2157: a link that leads nowhere: a picture written through it wrote nothing
    # without a word (said below)
  } elseif {![file isdirectory $file]} {
    # a name that is a folder takes no export: a picture wrote nothing there without a word, a
    # PDF or PostScript file was put inside that folder under a temporary name
    if {$folder || ![file exists $file]} {
      if {!$nodir} { return 0 }
    } elseif {[file writable $file]} {
      return 0
    }
  }
  set say [export_not_written $file $kind]
  # issue 2157: the start line's print (--pdf, --png with --plotfile) says it on the terminal
  # also with a window: -q closes the window, and the Command window with it, at once
  # (issue 2190: at the start line export_not_written has said it there)
  if {![llength [info commands winfo]] && ![info exists ::export_start_line]} { puts stderr $say }
  # the session log holds a comment for it, in place of the pick's or the typed line's own
  # words (menu_action_logged, ciw_log_outcome and the menus' wrapper add no line once one is
  # written): nothing was exported, and those words given again from the log would ask for a
  # file, or write one
  catch {xschem log_action -noecho "# nothing was written: export to [string map [list \n { }] $file]"}
  return 1
}

# --- issue 1981: the key a menu entry shows is the key the form has for it -----
# The accelerator beside a menu entry is a static string (actions.csv's `accel` column for the
# File menu, `-accelerator` in xschem.tcl for the others). A form that gives a key another job
# with a Tk binding on the drawing window (src/cadence_style_rc: `bind .drw <Alt-Key-e>
# {cadence::return_to_top; break}`) left the old key beside the entry: File > `Open selected
# schematic in new window` showed Alt+E, and Alt-e went to the top of the hierarchy.
# menukeys::follow walks every entry of a window's menu bar and, for an entry whose shown key
# the form has given to something else, shows the key the form has for the entry's own command
# (a form binding that runs the same command), or none. The form's key table is read, not
# copied: [bind <drawing window>]. A key the form does not touch, and every key of the stock
# form, is shown as it was: the bindings set_bindings itself makes (the command palette's, the
# Descend form's key, the plain forwards to `xschem callback`) are not a form's.
# The text an entry was built with is kept (stock), so the walk can be run again after the
# form changes a key. It reads and sets menu entries only.
namespace eval menukeys {
  variable stock   ;# stock(<menu path>,<entry label>) = the accelerator the entry was built with
  array set stock {}
  # same(<a proc of the form>) = the menu commands that proc does the job of, under the key
  # the menu shows: such an entry keeps its key. Data of the form (src/cadence_style_rc sets
  # it beside its bindings); empty in the stock form.
  variable same
  array set same {}
  variable sym     ;# accelerator spelling of a key -> X keysym name
  array set sym {
    Esc Escape Del Delete Space space Ins Insert Enter Return BackSpace BackSpace Tab Tab
    {Print Scrn} Print Left Left Right Right Up Up Down Down Home Home End End
    # numbersign $ dollar * asterisk ! exclam & ampersand = equal - minus ? question
    _ underscore : colon @ at + plus / slash . period , comma ; semicolon ^ asciicircum
  }
  # issue 2003: the engine's own key table (`xschem bindings dump`) as it is before the user's
  # files and the form move anything in it: load_input_bindings notes it. Unset until then.
  variable stock_table
  # job(<what a menu entry runs>) = the action of the engine's key table that does the entry's
  # job, for an entry whose command is not spelled as the action table spells that action's.
  # A check box is spelled by what a press does: its variable flipped, then its command.
  variable job
  array set job {
    {set draw_grid [expr {!$draw_grid}]; xschem redraw} view.toggle_draw_grid
    {xschem set cadsnap [expr {$cadsnap / 2.0} ]}       view.snap_half
    {xschem set cadsnap [expr {$cadsnap * 2.0} ]}       view.snap_double
    toggle_case                                         edit.toggle_case
  }
  variable ours    ;# ours(<menu path>,<entry label>) = the text put beside an entry in place of its own
  array set ours {}
  variable code    ;# a code of the engine's key table (an X keysym number) -> X keysym name
  array set code {
    32 space 65288 BackSpace 65289 Tab 65293 Return 65307 Escape 65360 Home 65361 Left
    65362 Up 65363 Right 65364 Down 65367 End 65377 Print 65379 Insert 65535 Delete
  }
}

# An accelerator text -> the key it names as {mods keysym}, mods a sorted list of
# Control Alt Shift Super; {} when the text names no key (a mouse button, an empty text).
# A letter's case carries Shift (`E` is the key e, `Shift+E` the key E), as Tk's keysyms do.
proc menukeys::parse {accel} {
  variable sym
  set a [string trim $accel]
  if {$a eq {} || [string match *Butt.* $a] || [string match *Click* $a]} { return {} }
  set mods {}
  while {[regexp {^(Ctrl|Control|Alt|Shift|Super)[+-](.+)$} $a -> m rest]} {
    lappend mods [string map {Ctrl Control} $m]
    set a $rest
  }
  if {[info exists sym($a)]} {
    set k $sym($a)
  } elseif {[regexp {^F[0-9]+$} $a]} {
    set k $a
  } elseif {[string length $a] == 1 && [string is alpha $a]} {
    if {[lsearch -exact $mods Shift] >= 0} { set k [string toupper $a] } else { set k [string tolower $a] }
  } elseif {[string length $a] == 1 && [string is digit $a]} {
    set k $a
  } else {
    return {}
  }
  return [menukeys::canon $mods $k]
}

# one spelling for a key: a letter's Shift is in its case, modifiers are sorted
proc menukeys::canon {mods k} {
  set out {}
  foreach m $mods {
    switch -- $m {
      Mod1 - Meta { set m Alt }
      Mod4 { set m Super }
      Ctrl { set m Control }
    }
    if {$m eq {Shift} && [string length $k] == 1 && [string is alpha $k]} {
      set k [string toupper $k]
      continue
    }
    if {[lsearch -exact $out $m] < 0} { lappend out $m }
  }
  return [list [lsort $out] $k]
}

# a Tk key sequence with a keysym (`<Alt-Key-e>`) -> {mods keysym}; {} for anything else
proc menukeys::of_seq {seq} {
  variable sym
  # Tk lists `<Key-i>` as `i`: a single character is that key
  if {[string length $seq] == 1} {
    if {[string is alnum $seq]} { return [menukeys::canon {} $seq] }
    if {[info exists sym($seq)]} { return [menukeys::canon {} $sym($seq)] }
    return {}
  }
  if {![regexp {^<(.+)>$} $seq -> body] || [string match *<* $body]} { return {} }
  set parts [split $body -]
  set k [lindex $parts end]
  # a sequence that ends in `-` names the minus key
  if {$k eq {} && [llength $parts] > 1} { set k minus ; set parts [lrange $parts 0 end-1] }
  set mods {}
  set iskey 0
  foreach p [lrange $parts 0 end-1] {
    if {$p eq {Key} || $p eq {KeyPress}} { set iskey 1 ; continue }
    if {[lsearch -exact {Control Ctrl Alt Shift Mod1 Meta Mod4 Super} $p] < 0} { return {} }
    lappend mods $p
  }
  if {$k eq {Key} || $k eq {KeyPress} || $k eq {KeyRelease} || $k eq {}} { return {} }
  if {!$iskey && [string length $k] > 1 && [string match {Button*} $k]} { return {} }
  return [menukeys::canon $mods $k]
}

# what a binding script or a menu command does, without what it is wrapped in
proc menukeys::plain {script} {
  set s [string trim $script]
  regsub {;\s*break\s*$} $s {} s
  set s [string trim $s]
  set again 1
  while {$again} {
    set again 0
    if {![catch {llength $s} n] && $n == 2 &&
        [lsearch -exact {menu_action_logged by_hand} [lindex $s 0]] >= 0} {
      set s [string trim [lindex $s 1]] ; set again 1
    }
  }
  regsub -all {\s+} $s { } s
  return $s
}

# is this binding one that set_bindings (xschem.tcl) makes for every form
proc menukeys::is_stock {drw script} {
  set s [string trim $script]
  # a plain forward to the engine's key table, with or without `; break`
  if {[regexp {^xschem callback [^;\n]*$} [menukeys::plain $s]]} { return 1 }
  if {![catch {winfo toplevel $drw} top] && $s eq "command_palette $top; break"} { return 1 }
  if {[llength [info commands hi_descend_keybind_script]] &&
      ![catch {hi_descend_keybind_script} h] && $s eq [string trim $h]} { return 1 }
  return 0
}

# the form's own keys on a drawing window: a list {mods keysym} -> what the key does
proc menukeys::form_keys {drw} {
  set out {}
  if {![llength [info commands winfo]] || ![winfo exists $drw]} { return $out }
  foreach seq [bind $drw] {
    set k [menukeys::of_seq $seq]
    if {$k eq {}} continue
    set script [bind $drw $seq]
    # a command mode may hold the slot for its length (cmdmode.tcl): what is underneath counts
    catch {set script [cmdmode::pristine $drw $seq $script bind_seq_spelling]}
    if {$script eq {} || [menukeys::is_stock $drw $script]} continue
    dict set out $k [menukeys::plain $script]
  }
  return $out
}

# {mods keysym} -> the text a menu shows for it
proc menukeys::text {key} {
  lassign $key mods k
  set names {Control Ctrl Alt Alt Shift Shift Super Super}
  set parts {}
  foreach m {Control Alt Super Shift} {
    if {[lsearch -exact $mods $m] >= 0} { lappend parts [dict get $names $m] }
  }
  if {[string length $k] == 1 && [string is alpha $k]} {
    if {[string is upper $k] && [lsearch -exact $parts Shift] < 0} { lappend parts Shift }
    set k [string toupper $k]
  } else {
    set k [string map {Escape Esc Delete Del space Space numbersign # dollar $ asterisk * exclam !
                       ampersand & equal = minus - question ? underscore _ colon : at @ plus +
                       asciicircum ^} $k]
  }
  lappend parts $k
  return [join $parts +]
}

# The key one entry shows, by the form's keys: `was` when the form leaves the key alone or
# gives it the entry's own command; else the form's key for that command, or {}.
# issue 2003: `eng` is the engine's key table as menukeys::engine gives it and `job` the action
# of that table that does the entry's job (menukeys::job_of); with neither, the keys of the
# drawing window alone are followed, as before.
proc menukeys::for_entry {was cmd keys {eng {}} {job {}}} {
  set k [menukeys::parse $was]
  if {$k ne {} && [dict exists $keys $k]} {
    set mine [menukeys::plain $cmd]
    if {[menukeys::does [dict get $keys $k] $mine]} { return $was }
    if {$mine ne {}} {
      dict for {fk does} $keys { if {[menukeys::does $does $mine]} { return [menukeys::text $fk] } }
    }
    if {$eng eq {} || [menukeys::not_its_key $k $job $eng]} { return {} }
    # the engine's table may still hold a key for the entry's job
    return [menukeys::engine_key [menukeys::action_of $k $job $eng] $eng 0]
  }
  if {$eng eq {}} { return $was }
  return [menukeys::engine_for $was $k $job $eng]
}

# issue 2003: the key of one entry by the engine's key table, for an entry whose shown key no
# binding of the drawing window took. Only a key the form or the user's files MOVED in the
# table changes what an entry shows: with the table as it ships every entry shows what it did.
# The entry's action: menukeys::action_of.
#  - the shown key has the action it had and the keys of the entry's action are where they
#    were, or the shown key now does the entry's job: shown as it was;
#  - the shown key was given another action, or taken away: the table's key for the entry's
#    action, or none;
#  - an entry that shows no key: the key the form put in the table for the entry's job.
proc menukeys::engine_for {was k job eng} {
  set stock [dict get $eng stock]
  set now [dict get $eng now]
  if {$k eq {}} {
    # a text that names no key (a mouse button) stays; so does an entry with no known job
    if {[string trim $was] ne {} || $job eq {}} { return $was }
    return [menukeys::engine_key $job $eng 1]
  }
  # a key that a binding of the drawing window holds in every form (the Command palette's)
  # never reaches the engine: the table says nothing about it
  if {[dict exists [dict get $eng taken] $k]} { return $was }
  set a0 [expr {[dict exists $stock $k] ? [dict get $stock $k] : {}}]
  set a1 [expr {[dict exists $now $k] ? [dict get $now $k] : {}}]
  set mine [menukeys::action_of $k $job $eng]
  if {[menukeys::not_its_key $k $job $eng]} { return $was }
  if {$a1 ne $a0} {
    if {$a1 ne {} && $a1 eq $mine} { return $was }
    return [menukeys::engine_key $mine $eng 0]
  }
  # the shown key has the action it had. An entry whose text does not name the key of its job
  # as the table spells it (Tools > `Insert polygon` showed P until issue 2059; the table has
  # Shift+P) follows the keys of its job.
  if {$mine eq $a0 || [menukeys::keys_of $mine $stock] eq [menukeys::keys_of $mine $now]} { return $was }
  return [menukeys::engine_key $mine $eng 0]
}

# The action of the engine's table that is an entry's own. The action its shown key `k` has in
# the table as it ships; but the entry's job (menukeys::job_of) where the table has, or
# shipped with, a key for that job: the text of such an entry names another job's key (as
# Tools > `Insert polygon` did until issue 2059). A job the table holds no key for is no
# guide: the action table names
# many menu entries by an id of their own (`edit.rotate_in_place_selected_objects`), and the
# key's action is the engine's (`edit.rotate_in_place`).
proc menukeys::action_of {k job eng} {
  set stock [dict get $eng stock]
  set a0 [expr {$k ne {} && [dict exists $stock $k] ? [dict get $stock $k] : {}}]
  if {$job ne {} && $job ne $a0 && ([llength [menukeys::keys_of $job $stock]]
      || [llength [menukeys::keys_of $job [dict get $eng now]]])} { return $job }
  return $a0
}

# Is the key `k` that an entry shows another entry's: the menus do not know this entry's job,
# and they know that another entry showing the same key does the job the key has in the table
# as it ships (`owned`, noted by menukeys::owners). Options > `Enable orthogonal wiring`
# showed Shift-L, the key of Tools > `Insert line`, until issue 2059 took the text away: the
# follower leaves such an entry as it was built and does not put Insert line's new key beside
# it. An entry whose job is known follows its job (as Tools > `Insert polygon` did while it
# showed P, the key of Symbol > `Place symbol pin`).
proc menukeys::not_its_key {k job eng} {
  if {$job ne {} || $k eq {} || ![dict exists $eng owned]} { return 0 }
  return [dict exists [dict get $eng owned] $k]
}

# One menu and its cascades: the keys that an entry shows and that the menus know to be that
# entry's own job in the table as it ships; added to the dict named `outvar`.
proc menukeys::owners {m eng jobs seenvar outvar} {
  variable stock
  upvar 1 $seenvar seen $outvar out
  if {[info exists seen($m)] || ![winfo exists $m] || [winfo class $m] ne {Menu}} return
  set seen($m) 1
  set last [$m index end]
  if {$last eq {none} || $last eq {}} return
  set st [dict get $eng stock]
  for {set i 0} {$i <= $last} {incr i} {
    set type [$m type $i]
    if {$type eq {cascade}} {
      set sub [$m entrycget $i -menu]
      if {$sub ne {}} { menukeys::owners $sub $eng $jobs seen out }
      continue
    }
    if {$type ne {command} && $type ne {checkbutton}} continue
    set id "$m,[$m entrycget $i -label]"
    set k [menukeys::parse [expr {[info exists stock($id)] ? $stock($id) : [$m entrycget $i -accelerator]}]]
    if {$k eq {} || ![dict exists $st $k]} continue
    set text [expr {[info exists stock($id)] ? $stock($id) : [$m entrycget $i -accelerator]}]
    if {[menukeys::entry_job $m $i $text $eng $jobs] eq [dict get $st $k]} { dict set out $k 1 }
  }
}

# The action that does the job of entry `i` of menu `m`, whose key text as built is `text`: by
# the entry's command (menukeys::job_of); else the action of the key the entry shows, where
# the action table names that action by the entry's own label (Tools > `Insert line` runs
# `xschem line gui`, and the row `tools.insert_line` of the table is labelled `Insert line`).
proc menukeys::entry_job {m i text eng jobs} {
  set job [menukeys::job_of $m $i $jobs]
  if {$job ne {} || $eng eq {} || ![dict exists $eng labels]} { return $job }
  set k [menukeys::parse $text]
  set st [dict get $eng stock]
  if {$k eq {} || ![dict exists $st $k]} { return {} }
  set a0 [dict get $st $k]
  if {[dict exists [dict get $eng labels] $a0] && [dict get $eng labels $a0] eq [$m entrycget $i -label]} { return $a0 }
  return {}
}

# the action table's label of each action: id -> label
proc menukeys::labels {} {
  global action_table
  set out {}
  if {[info exists action_table]} {
    foreach row $action_table {
      if {[dict get $row type] eq {command}} { dict set out [dict get $row id] [dict get $row label] }
    }
  }
  return $out
}

# the keys a table (menukeys::table) has for one action, in the table's order
proc menukeys::keys_of {act table} {
  set out {}
  dict for {k id} $table { if {$id eq $act} { lappend out $k } }
  return $out
}

# the first key of the engine's table, in the table's order, that runs the action `act`,
# that the menus can spell and that no binding of the drawing window keeps from the engine;
# {} when there is none. `moved` 1: only a key the table did not ship with for that action.
proc menukeys::engine_key {act eng moved} {
  if {$eng eq {} || $act eq {}} { return {} }
  set stock [dict get $eng stock]
  set taken [dict get $eng taken]
  dict for {nk id} [dict get $eng now] {
    if {$id ne $act || [dict exists $taken $nk]} continue
    if {$moved && [dict exists $stock $nk] && [dict get $stock $nk] eq $id} continue
    return [menukeys::text $nk]
  }
  return {}
}

# a code of the engine's key table (an X keysym number) with its modifiers (`ctrl+alt`, `0`)
# -> {mods keysym}; {} for a key the menus cannot spell (a keypad key)
proc menukeys::of_code {num mods} {
  variable code
  variable sym
  if {![string is integer -strict $num]} { return {} }
  if {[info exists code($num)]} {
    set k $code($num)
  } elseif {$num >= 65470 && $num <= 65481} {
    set k F[expr {$num - 65469}]
  } elseif {$num >= 33 && $num <= 126} {
    set k [format %c $num]
    if {![string is alnum $k]} {
      if {![info exists sym($k)]} { return {} }
      set k $sym($k)
    }
  } else {
    return {}
  }
  set m {}
  foreach t [split $mods +] {
    switch -- [string tolower $t] {
      ctrl - control { lappend m Control }
      alt - mod1 { lappend m Alt }
      super - mod4 { lappend m Super }
      shift { lappend m Shift }
    }
  }
  # a lowercase letter's code with shift is a row that cannot fire: with Shift held the engine
  # is given the capital's code and no shift (`key 107 alt+shift` never runs; `key 75 alt` does)
  if {[lsearch -exact $m Shift] >= 0 && [string length $k] == 1 && [string is lower -strict $k]} { return {} }
  set key [menukeys::canon $m $k]
  # only a key whose menu text reads back as the same key
  if {[menukeys::parse [menukeys::text $key]] ne $key} { return {} }
  return $key
}

# rows of `xschem bindings dump` -> a list {mods keysym} -> action id, in the table's order:
# the keys of the drawing area that the menus can spell
proc menukeys::table {rows} {
  set out {}
  foreach row $rows {
    lassign $row dev num mods ctx id
    if {$dev ne {key} || $ctx ne {canvas}} continue
    set k [menukeys::of_code $num $mods]
    if {$k ne {} && ![dict exists $out $k]} { dict set out $k $id }
  }
  return $out
}

# The engine's key table as the menus read it: `stock` (as it ships), `now`, and `taken`, the
# keys a binding of the drawing window keeps from the engine (any binding that is not a plain
# forward to `xschem callback`). {} when the table was not noted at the start.
proc menukeys::engine {drw} {
  variable stock_table
  if {![info exists stock_table] || [catch {xschem bindings dump} rows]} { return {} }
  set taken {}
  if {[llength [info commands winfo]] && [winfo exists $drw]} {
    foreach seq [bind $drw] {
      set k [menukeys::of_seq $seq]
      if {$k eq {}} continue
      set script [bind $drw $seq]
      catch {set script [cmdmode::pristine $drw $seq $script bind_seq_spelling]}
      if {$script eq {} || [regexp {^xschem callback [^;\n]*$} [menukeys::plain $script]]} continue
      dict set taken $k 1
    }
  }
  return [dict create stock [menukeys::table $stock_table] now [menukeys::table $rows] taken $taken]
}

# what the menus know of jobs: <what an entry runs> -> the action of the engine's table that
# does it. The action table's own commands (actions.csv), then the table menukeys::job.
proc menukeys::jobs {} {
  global action_table
  variable job
  set out {}
  if {[info exists action_table]} {
    foreach row $action_table {
      if {[dict get $row type] ne {command}} continue
      set c [menukeys::plain [dict get $row command]]
      if {$c ne {} && ![dict exists $out $c]} { dict set out $c [dict get $row id] }
    }
  }
  foreach {c id} [array get job] { dict set out [menukeys::plain $c] $id }
  return $out
}

# the action of the engine's table that does the job of entry `i` of menu `m`, or {}.
# A check box is spelled by what a press does; a radio button's command alone names no job.
proc menukeys::job_of {m i jobs} {
  set type [$m type $i]
  set mine [menukeys::plain [$m entrycget $i -command]]
  if {$type eq {radiobutton}} { return {} }
  if {$type eq {checkbutton}} {
    set v [$m entrycget $i -variable]
    if {$v eq {}} { return {} }
    set mine [menukeys::plain "set $v \[expr {!\$$v}\]; $mine"]
  }
  if {$mine ne {} && [dict exists $jobs $mine]} { return [dict get $jobs $mine] }
  return {}
}

# does what a form's key runs (`does`) do the job of the menu command `mine`: the same
# command, or a proc of the form that the form's table names for it (menukeys::same)
proc menukeys::does {does mine} {
  variable same
  if {$mine eq {}} { return 0 }
  if {$does eq $mine} { return 1 }
  set p [lindex [split $does { }] 0]
  if {[info exists same($p)] && [lsearch -exact $same($p) $mine] >= 0} { return 1 }
  return 0
}

# walk one menu and its cascades
proc menukeys::walk {m keys seenvar {eng {}} {jobs {}}} {
  variable stock
  variable ours
  upvar 1 $seenvar seen
  if {[info exists seen($m)] || ![winfo exists $m] || [winfo class $m] ne {Menu}} return
  set seen($m) 1
  set last [$m index end]
  if {$last eq {none} || $last eq {}} return
  for {set i 0} {$i <= $last} {incr i} {
    set type [$m type $i]
    if {$type eq {cascade}} {
      set sub [$m entrycget $i -menu]
      if {$sub ne {}} { menukeys::walk $sub $keys seen $eng $jobs }
      continue
    }
    if {$type ne {command} && $type ne {checkbutton} && $type ne {radiobutton}} continue
    set id "$m,[$m entrycget $i -label]"
    set now [$m entrycget $i -accelerator]
    # issue 2003: an entry built with no key is followed too (the engine's table may hold a
    # key for its job). A text another hand put beside an entry since the last walk (not the
    # text it was built with, not the one put here) is the entry's own from then on.
    if {[info exists stock($id)]} {
      set mine [expr {[info exists ours($id)] ? $ours($id) : $stock($id)}]
      if {$now ne $mine} { unset stock($id) ; unset -nocomplain ours($id) }
    }
    if {![info exists stock($id)]} {
      if {$now eq {} && $eng eq {}} continue
      set stock($id) $now
    }
    set job {}
    if {$eng ne {}} { set job [menukeys::entry_job $m $i $stock($id) $eng $jobs] }
    set want [menukeys::for_entry $stock($id) [$m entrycget $i -command] $keys $eng $job]
    if {$want ne $now} { $m entryconfigure $i -accelerator $want }
    if {$want ne $stock($id)} { set ours($id) $want } else { unset -nocomplain ours($id) }
    if {$stock($id) eq {} && ![info exists ours($id)]} { unset stock($id) }
  }
}

# is the menu bar of `topwin` the schematic editor's: its File menu is the one built from the
# action table (build_menu_from_table), told by that table's first File entry
proc menukeys::is_editor_bar {topwin} {
  global action_table
  if {![winfo exists $topwin.menubar.file] || ![info exists action_table]} { return 0 }
  foreach row $action_table {
    if {[dict get $row menu] eq {file} && [dict get $row type] eq {command}} {
      return [expr {![catch {$topwin.menubar.file index [dict get $row label]} i] && $i ne {none}}]
    }
  }
  return 0
}

# The door: make every entry of the menu bar of `topwin` ({} is the main window) show the key
# the form has. `drw` is the drawing window whose bindings are the form's key table.
# Returns the number of menus walked; without a display it does nothing and returns 0.
proc menukeys::follow {{topwin {}} {drw .drw}} {
  if {![llength [info commands winfo]] || ![winfo exists $topwin.menubar]} { return 0 }
  # only the editor's own menu bar: a waveform viewer window has its own menus and its own keys
  if {![menukeys::is_editor_bar $topwin]} { return 0 }
  set keys [menukeys::form_keys $drw]
  # issue 2003: and the keys moved in the engine's own table (`xschem bind key`, a keybindings.csv)
  set eng [menukeys::engine $drw]
  set jobs {}
  if {$eng ne {}} {
    set jobs [menukeys::jobs]
    dict set eng labels [menukeys::labels]
    # the keys that one entry is known to own (menukeys::not_its_key)
    set owned {}
    array set oseen {}
    foreach w [winfo children $topwin.menubar] { menukeys::owners $w $eng $jobs oseen owned }
    if {[winfo class $topwin.menubar] eq {Menu}} { menukeys::owners $topwin.menubar $eng $jobs oseen owned }
    dict set eng owned $owned
  }
  array set seen {}
  foreach w [winfo children $topwin.menubar] { menukeys::walk $w $keys seen $eng $jobs }
  # a menu bar that is a Tk menu holds its cascades as entries
  if {[winfo class $topwin.menubar] eq {Menu}} { menukeys::walk $topwin.menubar $keys seen $eng $jobs }
  return [array size seen]
}

# issue 2003: the engine's key table was changed (`xschem bind`, `xschem unbind`: the engine
# calls this). The menus follow at the next idle moment, once for any number of changes.
proc menukeys::later {} {
  variable pending
  if {[info exists pending] || ![llength [info commands winfo]]} return
  set pending [after idle {unset -nocomplain ::menukeys::pending ; catch {menukeys::follow_all}}]
  return
}

# every window's menu bar (the form calls this once its keys are bound)
proc menukeys::follow_all {} {
  set n 0
  if {![llength [info commands winfo]]} { return 0 }
  foreach top [concat {{}} [winfo children .]] {
    if {$top ne {} && [winfo class $top] ne {Toplevel}} continue
    # a window's own drawing window holds the keys that work in it
    if {[winfo exists $top.menubar]} { incr n [menukeys::follow $top $top.drw] }
  }
  return $n
}

# action-log (file-menu plan): run a menu pick's command and record it,
# after evaluation -- a failed pick becomes a '#' comment so the log file
# stays source-able (same rule as CIW-typed commands and Layer A).
proc menu_action_logged {cmd} {
  # self-log-at-core dedup: reset the flag, run the pick, and record the menu
  # command only if the mutating subcommand did not already self-log it.
  xschem log_action -reset
  ## issue 1950: File > Save on a read-only sheet THAT HOLDS UNSAVED EDITS says the sentence with the cure
  ## (save_readonly_say) and does not raise: a raise out of a menu pick is Tk's
  ## error box, which cuts a line off after 45 characters. The log line is the
  ## one a refused pick had before.
  if {[string trim $cmd] eq {xschem save} && [llength [info procs ::save_readonly_case]] \
      && [save_readonly_case]} {
    xschem log_action "# failed: $cmd"
    save_readonly_say
    return
  }
  ## issue 2032: File > Save on a sheet that was never saved opens the Save as form, as the
  ## key does (save_never_saved_door, xschem.tcl). The form that saved has logged its own line
  ## (`xschem saveas {<name>} schematic`). A form that was given up logs NOTHING, as at the
  ## toolbar's button and the key: a line here was replayed as a save the session never made
  ## (it waited at the form, or wrote untitled.sch with no display). The pick is noted as
  ## recorded, so that the wrapper of every menu pick (menu_invoke_logged) adds no line either.
  if {[string trim $cmd] eq {xschem save} && [llength [info procs ::save_never_saved_door]] \
      && [save_never_saved_door]} {
    if {![xschem log_action -emitted]} { xschem log_action -nothing }
    return
  }
  ## issue 1954: a menu entry is a door a hand uses (by_hand, xschem.tcl)
  if {[catch {uplevel #0 [list by_hand $cmd]} err]} {
    ## issue 2371: the comment as a whole, also of a command of several lines (log_comment_text)
    if {![xschem log_action -emitted]} { xschem log_action [log_comment_text failed $cmd] }
    error $err
  }
  if {![xschem log_action -emitted]} { xschem log_action $cmd }
  # D1 (issue 0070): mirror the pick's OUTPUT to the CIW pane + transcript file.
  # issue 1993: not the 1 or 0 that `xschem save` and `xschem saveas` answer a script. A pick
  # of File > Save, Save as or Save as symbol shows in the Command window what it showed
  # before the command had an answer (a save that failed has its alert and its sentence).
  # issue 2075: nor the 1 or 0 that File > `Open selected schematic in new window` answers a
  # script (open_sub_schematic): a refused pick left a `0` under its sentence.
  if {$err ne {} && ![regexp {^\s*(xschem\s+save(as)?|open_sub_schematic)\M} $cmd]} { ciw_echo $err result ; xschem log_action -result $err }
}

# --- EVERY menu pick is logged, by construction (issue 0930) -------------------
#
# THE STANDING REQUIREMENT, the user's words: "We want to log everything! I said
# that 3 months ago!" -- prompted by ASE-L > Tools > Waveform Viewer producing no
# log line at all. The action-logging spec's own sentence is "Every user action
# is logged" (doc/claude/specs/action_logging.md section 2).
#
# ⚠ WHY THIS IS AN INTERCEPTOR AND NOT A `-command` WRAPPER. `menu_action_logged`
# above is the per-entry wrapper, and it works -- but it is attached in exactly
# ONE place, `build_menu_from_table`, which is called for the single menu key
# `file`. MEASURED: 6 of 238 command-bearing entries in a live main window were
# wrapped; the other 232 logged only by accident, when their command happened to
# be an `xschem` verb whose C core self-logs. ASE-L was the pure case -- 15 of
# its 24 menubar entries wrote nothing whatever, and its 68 `ase::echo` calls
# emit `#= ` COMMENTS, which are not replayable actions. Hand-attaching a
# wrapper to every entry is what produced that state; the spec's three-layer
# table never named Tk menu items as a layer at all, and section 5 defers
# "non-File menus" explicitly. So this closes a spec gap, not a regression.
#
# ⚠ AND WHY IT WRAPS `invoke` RATHER THAN REWRITING `-command`. Rewriting the
# entry's `-command` at build time costs 19 exact-equality test rows across 11
# files that read the string back with `entrycget -command`. Wrapping the widget
# command leaves every `-command` string byte-identical.
#
# It catches a real pick because Tk's own `::tk::MenuInvoke` ends in
# `uplevel #0 [list $w invoke active]` (/usr/share/tcltk/tk8.6/menu.tcl:652-665,
# read on this machine) -- so mouse picks, keyboard traversal and a test's
# `$m invoke N` all arrive at the same place.
#
# THE COPY OF A MENU BAR THAT TK SHOWS IS WRAPPED TOO (measured for issue 2327): on X11
# Tk shows a copy of the menu a window carries (`.#menubar.#menubar#option`), made by
# `::tk::MenuDup` (tearoff.tcl) with the `menu` command, so the copy goes through the
# wrapper below, and a hand's pick arrives in the copy, under the copy's own path.
#
# Dedup is `menu_action_logged`'s: reset the emitted flag, run the pick, and
# write the command only if nothing underneath already self-logged it. That is
# what keeps a file-menu row -- already wrapped -- from being logged twice, and
# what keeps an `xschem` verb that self-logs in the C core from doubling up.
#
# `::menu_action_log 0` turns it off wholesale.
set_ne ::menu_action_log 1

# issue 2045: A PICK THAT ONLY BEGINS A GESTURE WRITES NO LINE. The command of such an entry
# (Tools > Insert wire, Insert line, Insert rect ..., Edit > Move objects, Duplicate objects,
# View > Zoom box) is in the log only as the gesture's RESULT, written when it ends: so it is
# for the key, the context menu and the toolbar. The bare command, given again from the log,
# left a command waiting for ever (its clicks and its Escape are not in the log), and the next
# `xschem undo` of the log only let that command go: the replay kept an edit the session had
# taken back. A line typed in the Command window is still written as typed (ciw_exec).
#
# issue 2342: THE PICK OF Help > `Command palette` ONLY BRINGS THE PALETTE UP, and is under the
# same switch. Its command (`command_palette <window>`) was written as the pick's line: given
# again it left the palette up with nobody at it, and where no display is the replay stopped
# there. The palette's key writes no line either; what the palette then runs leaves the line
# it left before (the engine's own, where the command has one: palette_run). The same for
# the Help menu's entries that only show a window to read, whose line did the same given
# again: Help > `Help` and `Keys` (a help text opened read-only) and `About XSCHEM`. A line
# typed in the Command window is still written as typed.
#
# issue 2329: THE PICK OF Edit > `Push schematic` WRITES NO LINE OF ITS OWN EITHER. Where the
# selection holds no block the entry only arms a pick (`click the instance to descend into`),
# whose click and whose Escape are not in the log: the bare `hi_descend`, given again, left
# that pick armed with nobody to end it. What the entry leads to writes its own line, as it
# does for the key: the way down (`xschem descend ...`, `hi_descend_newwin ...`), or the
# comment of a form that did nothing (door_press_declined, src/xschem.tcl). A line typed in
# the Command window is still written as typed.
proc ::menu_pick_begins_gesture {cmd} {
  if {[regexp {^\s*hi_descend\s*$} $cmd]} { return 1 }
  if {[regexp {^\s*(command_palette(\s+\S+)?|about|textwindow\s+("[^"]*\.help"|\S+\.help)\s+ro)\s*$} $cmd]} { return 1 }
  if {[::menu_pick_shows_window $cmd]} { return 1 }
  return [regexp {^\s*xschem\s+(wire|snap_wire|line(\s+gui)?|rect|polygon|arc|circle|zoom_box|(move|copy)_objects(\s+(stretch|kissing))*)\s*$} $cmd]
}

# issue 2374: THE PICK OF AN ENTRY THAT ONLY BRINGS UP A WINDOW TO LOOK AT WRITES NO LINE.
# Properties > `View`, Tools > `Calculator`, `Results Display Window`, `Net highlight
# styles...`, `Execute TCL command` and `Library Manager`, Simulation > `List running
# sub-processes`, View > Show/Hide > `Visible layers`, Help > `Show Keybindings`,
# `Keybindings (from table)` and `Tip of the day (quiz)...` bring up a window and change
# nothing of the sheet. The wrapper wrote the entry's command: given again with a display
# it brought the window up with nobody at it, and with no display it ended the replay there
# for those whose command needs a display, so a wire drawn after the Calculator was opened
# was not drawn. No later line of a log needs such a window up: what is done IN the window
# writes its own lines (a tick of Visible layers, a text evaluated in Execute TCL command,
# the styles the editor sets), or is no line at all.
# This is the ONE list of those commands. Every door of such a command reads it: the menu's
# entry (menu_invoke_logged, through menu_pick_begins_gesture above), the Command palette's
# row (palette_line_due, the same way) and the key (key_line_due below, asked by
# dispatch_input_action(), callback.c). A line typed in the Command window is still written
# as typed, and given again it does what it did.
# File > `Component browser` (action_component_browser) is of the list: it brings up the
# chooser `Insert symbol` and does nothing by itself. A symbol taken from it and put down
# writes the instance's own line, which is whole without the opening; the opening, given
# again, left a chooser up with nobody at it, and with no display it ended the replay before
# the instance was made. The chooser's keys are the engine's own and wrote no opening line.
# So are the two LISTS of highlighted nets, Symbol > List of nets > `Print list of highlight
# nets` and the one with buses expanded (`xschem print_hilight_net 1` and `3`): a `View data`
# window to read. The engine's arm writes its own line only for the forms of that command
# that make things (the dispatcher's print_hilight_net arm, scheduler.c).
# And three texts of the Simulation menu: `Changelog from current hierarchy`, `View last
# job data` and `View last job errors`. Each shows a text in a `View data` window, or says
# that there is none. Given again the changelog's line left its window up with nobody at it,
# and the other two showed what the replaying session's own last job had left.
# The last two are scripts of the menu itself (the Simulation menu, xschem.tcl) and are
# taken by their WHOLE text, their blanks made one, as every other member is: a command that
# only begins like one of them and does more (an entry of the designer's own made from the
# stock one, with a second command after it or another body) is no member, and its pick
# writes its line. The two texts stand here a second time: where the menu's script changes
# and this copy does not, the entry writes its line again and the suite of the issue says so.
proc ::menu_pick_shows_window {cmd} {
  if {[regexp {^\s*(xschem\s+(view_prop|library_manager|print_hilight_net\s+[13])|action_component_browser|viewdata\s+\[list_hierarchy\]|calc::open|rdw::open|list_running_cmds|show_bindkeys|show_keybindings_help|startup_quiz::show|net_hilight_style_editor|tclcmd|select_layers\s+xschem\s+redraw)\s*$} $cmd]} { return 1 }
  set c [regsub -all {\s+} [string trim $cmd] { }]
  foreach {slot said} {
    data  {No last job data: no job has run yet, or the last one wrote none.}
    error {No last job errors: no job has run yet, or the last one reported none.}
  } {
    if {$c eq "if { \[info exists execute($slot,last)\] && \$execute($slot,last) ne {} } { viewdata \$execute($slot,last) } else { catch { ::xschem::notify {$said} } }"} { return 1 }
  }
  return 0
}

# issue 2373: A PICK THAT IS BACK WITH A THING IN HAND, OR WITH ITS PLACING FORM UP, WRITES NO
# LINE OF ITS OWN. Tools > `Insert text` and `Insert JPG/PNG/SVG image`, File > `Merge`, and
# Symbol > `Place net wire label`, `Place schematic input port`, `Place schematic output
# port`, `Place symbol pin` and `Add Wire Label` ask what to place and come back with it on
# the pointer, or with the form up that places it. The wrapper wrote the entry's command, the
# OPENING, and what was put down wrote its own line after it (`xschem text ...`, an image's
# lines, `xschem paste <x> <y> -file <file>`, `xschem instance ...`): given again the opening
# waited at the text's form or at a file chooser, left a label on the pointer with nobody at
# it, or left the form up. These commands, and no other, are measured where the command is
# back and has written no line (menu_pick_holds):
#  - a thing is in hand, or the command's placing form is up: no line. The start is then no
#    line of the log, as a start by its key is none: what is put down writes its line alone,
#    Escape gives the thing up with no line, and where the pick let a selection go the engine
#    writes the line of that before the next line (start_let_go_note(), save.c). The wait for
#    a wrapper's line is ended as an event of the drawing area ends it (`xschem log_action
#    -reset inside`): a line that somebody else writes next is not taken for the start's.
#  - nothing is in hand and no form is up (the text's form, the chooser or the Merge form
#    was left; a view that takes no label): the comment of a door that did nothing, `#
#    declined: <command>` (door_declined_text, xschem.tcl).
# The Command palette's row of such a command leaves the same (palette_line_due). A line
# typed in the Command window is still written as typed. Tools > `Grab screen area` is not
# in the list and keeps its line.
# BESIDE A SEPARATE SCHEMATIC WINDOW the engine writes no line for a selection that a start
# let go (start_let_go_own(), save.c: a log cannot say which of two windows a replay stands
# in when it reads that line). There the opening was the one line that let the selection go
# when the log was given again: without it a replay kept selected what the session had let
# go, and the next `xschem delete` of the log took it. So where such a command let a
# selection go and the engine says that no line of its own will tell it
# (menu_pick_let_go answers 2), the entry's command is written as it was before this issue,
# back with a thing in hand or with nothing, by the menu's entry and by the palette's row:
# the log is for that pick what it was. Given again the label's opening takes the label in
# hand and the next line of the log ends it; the text's and the image's opening stand at
# their form, a stop that is seen.
# NOT WHERE THE COMMAND GIVEN AGAIN LETS NO SELECTION GO (menu_pick_opens_for_mark). The mark
# the engine answers for can be an earlier start's (a label by its key, given up: no line
# since), and the command is written for the mark's sake only where its opening lets a
# selection go when it is given again. `xschem add_symbol_pin` and `xschem add_wire_label`
# open their placing form and let nothing go; `xschem merge` lets the selection go when a
# file was taken, not when its chooser was left. For these the command would only bring the
# form up again at a replay, which then acted on the selection all the same: they leave what
# they leave with no such mark (no line with the placing form up, the comment of a door that
# did nothing for Merge back with nothing in hand).
proc ::menu_pick_places {cmd} {
  return [regexp {^\s*xschem\s+(place_text|add_image|merge|net_label\s+[0-3]|add_symbol_pin|add_wire_label)\s*$} $cmd]
}
## 1: the entry's command is written for the sake of a mark that gets no line of the engine
## (lg: menu_pick_let_go, read when the command is back). By what the command's opening does
## when it is given again: the pin's and the wire label's command let no selection go; Merge
## lets one go only where it is back with a thing in hand (menu_pick_holds). Read by the
## menu's wrapper and by the palette's line (menu_invoke_logged, palette_line_due).
proc ::menu_pick_opens_for_mark {cmd lg} {
  if {$lg != 2 || ![::menu_pick_places $cmd]} { return 0 }
  switch -- [lindex $cmd 1] {
    add_symbol_pin - add_wire_label { return 0 }
    merge { return [::menu_pick_holds $cmd] }
  }
  return 1
}
## what such a pick is back with: 1 a thing in hand (the window's ui_state, the selection's
## bit left out) or the command's own placing form up; 0 nothing
proc ::menu_pick_holds {cmd} {
  set hand 0
  catch {set hand [xschem get ui_state]}
  if {($hand & ~8) != 0} { return 1 }
  if {![llength [info commands winfo]]} { return 0 }
  foreach {verb form} {add_symbol_pin .addpin add_wire_label .addlabel} {
    if {[lindex $cmd 1] eq $verb && [winfo exists $form]} { return 1 }
  }
  return 0
}
## what the engine holds of a selection that a start let go in the window in front, asked
## when a command of the list is back and before any line is written for it: 0 nothing, 1 a
## mark whose line the engine writes, 2 a mark that gets no line (a separate schematic
## window is open). The rule is the engine's and is asked there (start_let_go_state(),
## save.c), read only. 0 for a command that is not of the list.
proc ::menu_pick_let_go {cmd} {
  if {![::menu_pick_places $cmd]} { return 0 }
  set s 0
  catch {set s [xschem get start_let_go]}
  return $s
}

# issue 2373: A PICK OF THE LIST THAT ENDED WHAT STOOD ARMED OR IN HAND SAYS SO. A start typed
# in the Command window is a line of the log (`xschem move_objects`, `xschem wire`): given
# again it stands armed until something ends it. The opening of a pick of the list ended it
# when it was given again; with no opening the replay kept the typed start armed to its end
# and acted on another selection (R1 selected, `xschem move_objects` typed, Symbol > `Place
# net wire label` picked and put down, `xschem delete`: the session deleted the label, the
# replay deleted R1). So the wrapper reads what stands armed or in hand before the command
# (menu_pick_hand: the window's ui_state, the selection's bit left out) and, where a bit of
# that is down when the command is back, writes one line before anything else it leaves
# (menu_pick_ended_line):
#  - `xschem abort_operation` where the command let a selection go (menu_pick_let_go): given
#    again it ends what is armed and lets the selection go. The engine's own line of the
#    selection let go stands before it and does nothing while something is armed.
#  - `xschem abort_operation 1` where it let none go: the selection is kept.
# With nothing armed at a replay (a start by its key or by a menu's entry is no line) either
# line only does what the engine's line before it did. The wait for a wrapper's line is ended
# first (`xschem log_action -reset inside`): the line is not the start's own, so it takes no
# mark of a selection let go off unwritten, and Escape or `u` on the thing in hand writes no
# line for it. The Command palette's row does the same (palette_line).
# Not reached: a start whose bit stays up under the thing the pick takes in hand (a typed
# move after its click), and a pick that begins another gesture after a typed start
# (menu_pick_begins_gesture): the engine alone knows that a start which has a line was ended.
proc ::menu_pick_hand {cmd} {
  if {![::menu_pick_places $cmd]} { return 0 }
  set hand 0
  catch {set hand [xschem get ui_state]}
  return [expr {$hand & ~8}]
}
## 1: the command of the list ended what stood before it. hand0: what stood armed or in hand
## before the command (the selection's bit left out); rc: the command raised.
proc ::menu_pick_ended {cmd hand0 rc} {
  if {$rc || $hand0 == 0 || ![::menu_pick_places $cmd]} { return 0 }
  return [expr {($hand0 & ~[::menu_pick_hand $cmd]) != 0}]
}
## the line of that; lg: menu_pick_let_go, read before this line
proc ::menu_pick_ended_line {lg} {
  catch {xschem log_action -reset inside}
  catch {xschem log_action [expr {$lg ? {xschem abort_operation} : {xschem abort_operation 1}}]}
  return
}

# issue 2327: A LINE OF TK'S OWN DIALOGS IS NO LINE OF THE LOG. Every menu that is made goes
# through the wrapper below, the two menus of Tk's file and folder choosers included (`Files
# of type:`, whose entries call `::tk::dialog::file::SetFilter <window> <type>`, and
# `Directory:`, whose entries are `set ::tk::dialog::file::<name>(selectPath) <folder>`). Such
# a pick only changes what the chooser shows; what the door did is in the door's own line.
# Given again, the first of the two stopped a replay typed in the Command window (`bad window
# path name ".__tk_filedialog"`). 1 for a menu that lives in one of Tk's own dialogs and for
# a command of Tk's own namespace.
proc ::menu_pick_is_tks {w cmd} {
  return [expr {[string match {*.__tk_*} $w] || [regexp {^\s*(::tk::|tk::|set\s+::tk::)} $cmd]}]
}

# issue 2327: THE SETTING OF A TICKED OR RADIO ENTRY IS A LINE OF THE LOG. Tk itself sets the
# entry's variable inside `invoke`, and no line held it: the log wrote the entry's command
# alone (`if { $flat_netlist==1 } {xschem set flat_netlist 1} else { xschem set flat_netlist
# 0}`, `xschem redraw`), or nothing where the entry has no command, so a log given again
# ended with other settings than the session, and the netlist written next was another one.
# The name of the entry's variable as a global (`::flat_netlist`), or {}: for an entry that
# is not ticked or radio, for one with no variable, and for a menu that is not under a
# window's menu bar (a form's option menu, a context menu: not changed, issue 2327's
# Limits). A menu bar is the menu its window carries (`. configure -menu`), or the copy of
# it that Tk shows and a hand picks in (its `-type` is `menubar`).
proc ::menu_pick_setting {w real idx} {
  if {![llength [info commands winfo]]} { return {} }
  set var {}
  if {[catch {
    if {[$real type $idx] in {checkbutton radiobutton}} { set var [$real entrycget $idx -variable] }
    set top $w
    while {[winfo exists [winfo parent $top]] && [winfo class [winfo parent $top]] eq {Menu}} {
      set top [winfo parent $top]
    }
    set bar [expr {[$top cget -type] eq {menubar}}]
    set p [winfo parent $top]
    if {!$bar && [winfo toplevel $p] eq $p} { set bar [expr {[$p cget -menu] eq $top}] }
  }] || $var eq {} || !$bar} { return {} }
  return ::[string trimleft $var :]
}

# issue 2327: where the session log ends now (0 with no log), and whether a line the pick
# itself wrote since then is the engine's `xschem set <the setting> <its value>` (Options >
# `Enable stretch`, `Enable orthogonal wiring`, View > `Dim unselected objects` write it):
# the value is in the log then, and the setting gets no second line.
proc ::menu_pick_log_size {} {
  set n 0
  catch {set n [file size [xschem get actionlog_filename]]}
  return $n
}
proc ::menu_pick_logged_setting {log0 var val} {
  set new {}
  if {[catch {open [xschem get actionlog_filename] r} f]} { return 0 }
  catch {seek $f $log0 ; set new [read $f]}
  close $f
  set new [split $new \n]
  ## or the setting's own line, written during the pick by the action the entry's command ran
  ## (setting_by_hand_logged below): the value is in the log then too
  return [expr {[lsearch -exact $new "xschem set [string trimleft $var :] $val"] >= 0
                || [lsearch -exact $new [list set $var $val]] >= 0}]
}

# issue 2327: A SETTING OF THE MENU BAR CHANGED BY A KEY WRITES WHAT A PICK OF ITS ENTRY WRITES.
# The keys that tick an entry of the bar or move a radio group (`:` for `Flat netlist`, `5`,
# Ctrl-b, Alt-b, `_`, Alt-x, Alt-z, Ctrl-$, Ctrl-Shift-V, the key of `Show netlist after netlist
# command`, the chord a user gives the grid's action) wrote nothing, or a switch with no value
# (`xschem toggle_show_netlist`): a log given again left the entry as the replaying xschem had
# it, and the netlist written next was the other one. The code such a key runs now calls this
# ONE writer where the setting has changed (setting_by_hand_logged() in callback.c; the script
# of view.toggle_draw_grid). It writes the two lines of a pick of the setting's entry: the
# setting's own line with the value it has now (`set ::flat_netlist 1`), and the entry's
# command where the entry has one, which is what carries the value into the engine when the
# log is given again (`xschem only_probes $::only_probes`, `xschem set sym_txt $sym_txt;
# xschem redraw`). So two doors to one setting write the same lines, and a replay of a key is
# the replay of a pick. A setting that no entry of the bar shows at this value, and a session
# with no display (no menu is built), gets the setting's line alone.
proc ::setting_by_hand_logged {name} {
  set var ::[string trimleft $name :]
  if {[catch {set val [set $var]}]} return
  catch {xschem log_action [list set $var $val]}
  set cmd {}
  catch {
    lassign [::menu_setting_entry $var $val] m i
    if {$m ne {}} { set cmd [$m entrycget $i -command] }
  }
  if {[string trim $cmd] ne {} && ![::menu_pick_begins_gesture $cmd]} { catch {xschem log_action $cmd} }
  return
}
# the entry that shows a setting at a value, as {menu index}, or {}: a ticked entry of that
# variable, or the radio entry of that variable whose value it is; looked for in the menu of
# the window in front and then in the main window's (menu_bars_now)
proc ::menu_setting_entry {var val} {
  foreach bar [::menu_bars_now] {
    set r [::menu_setting_entry_in $bar $var $val]
    if {$r ne {}} { return $r }
  }
  return {}
}
# THE MENUS OF THE WINDOW IN FRONT, AND THEN THE MAIN WINDOW'S: for each window the bar it
# carries and then its menu widget by its name (<window>.menubar). A window that shows the
# drawing area alone (View > `Fullscreen` a second time) carries NO bar, and a designer has only
# the keys there: asked for the bar it carries alone, a key wrote the setting's line and no
# entry's command, and the log given again ticked `VHDL netlist` while the engine stayed at
# SPICE. The menu widget is still there by its name (toggle_fullscreen(), xinit.c, puts it back
# by that name), so it is looked into there.
proc ::menu_bars_now {} {
  if {![llength [info commands winfo]]} { return {} }
  set tops {}
  catch {lappend tops [xschem get top_path]}
  lappend tops {}
  set bars {}
  foreach top $tops {
    set w [expr {$top eq {} ? {.} : $top}]
    set carried {}
    catch {set carried [$w cget -menu]}
    foreach bar [list $carried $top.menubar] {
      if {$bar eq {} || $bar in $bars || ![winfo exists $bar] || [winfo class $bar] ne {Menu}} continue
      lappend bars $bar
    }
  }
  return $bars
}
proc ::menu_setting_entry_in {m var val} {
  set n [$m index end]
  if {$n eq {none}} { return {} }
  for {set i 0} {$i <= $n} {incr i} {
    set ty [$m type $i]
    if {$ty eq {cascade}} {
      set sub [$m entrycget $i -menu]
      if {$sub ne {} && $sub ne $m && [winfo exists $sub]} {
        set r [::menu_setting_entry_in $sub $var $val]
        if {$r ne {}} { return $r }
      }
    } elseif {$ty in {checkbutton radiobutton}} {
      if {"::[string trimleft [$m entrycget $i -variable] :]" ne $var} continue
      if {$ty eq {radiobutton} && [$m entrycget $i -value] ne $val} continue
      return [list $m $i]
    }
  }
  return {}
}

# issue 2327: A DOOR OF THE HAND THAT RUNS A COMMAND OF ITS OWN, NOT AN ENTRY'S (the command
# palette). `Toggle show netlist window` of the palette ticked `Show netlist after netlist
# command` and wrote no line: the log given again left the entry unticked. Such a door now
# notes the settings the menu shows before its command (settings_by_hand_begin) and, after it,
# looks at each one the command CHANGED (settings_by_hand_end). The setting is found by what
# changed, with no table of the door's entries: every variable of a ticked or radio entry of
# the menus of the window in front. A LINE OF THE BAR'S ENTRY IS WRITTEN ONLY WHERE THE SESSION
# RAN IT: the bar entry's command may do more than carry the value (Highlight > `Compare
# schematics` lets the selection go), and written after a command of the door that did not run
# it (`Set schematic to compare and compare with`), the log given again did what the session
# never did. So: where the setting's entry has no command, the setting's line alone (`set
# ::netlist_show 1`); where the door's command is the entry's command, the same text, what a
# pick of the entry writes; in every other case nothing: the door's command wrote what it
# writes (`xschem set enable_stretch 1`, the engine's own line, which carries the value; a
# comment for `Toggle tip of the day at startup`; nothing for the compare entry), and a
# setting that this leaves with no line is not carried by the log. Nothing either where the
# command wrote the value itself.
# Nothing where another window or another sheet is in front after the command (a command that
# opens or switches: each window has settings of its own), nothing where the command gave a
# log again (the settings a replay changes are the replayed log's, and the door's own line
# names that log), and nothing with no session log.
# The engine's commands themselves write what they wrote: a script's `xschem
# toggle_show_netlist` writes no line.
proc ::settings_by_hand_begin {} {
  set vals {}
  catch {
    foreach bar [lrange [::menu_bars_now] 0 0] {
      foreach var [::menu_setting_vars_in $bar] {
        if {![dict exists $vals $var] && ![catch {set v [set $var]}]} { dict set vals $var $v }
      }
    }
  }
  return [list [::settings_by_hand_where] $vals [::menu_pick_log_size]]
}
# the window and the sheet in front, and how many replays have begun (replay_door_began, xschem.tcl)
proc ::settings_by_hand_where {} {
  set w {}
  catch {set w [list [xschem get current_win_path] [xschem get schname]]}
  catch {lappend w $::replay_door_began}
  return $w
}
proc ::settings_by_hand_end {note cmd} {
  lassign $note where vals log0
  if {$where ne [::settings_by_hand_where]} return
  set new {}
  if {[catch {open [xschem get actionlog_filename] r} f]} return
  catch {seek $f $log0 ; set new [read $f]}
  close $f
  set own 0
  foreach l [split $new \n] {
    set l [string trim $l]
    if {$l ne {} && [string index $l 0] ne {#}} { set own 1 ; break }
  }
  dict for {var old} $vals {
    if {[catch {set val [set $var]}] || $val eq $old} continue
    if {[::menu_pick_logged_setting $log0 $var $val]} continue
    set m {}
    catch {lassign [::menu_setting_entry $var $val] m i}
    if {$m eq {}} continue
    set ecmd [string trim [$m entrycget $i -command]]
    if {$ecmd ne {} && $ecmd ne [string trim $cmd]} continue
    if {$ecmd eq {} || $own} { catch {xschem log_action [list set $var $val]} } else { ::setting_by_hand_logged $var }
  }
  return
}
# the variables of the ticked and radio entries under a menu, each once, as ::name
proc ::menu_setting_vars_in {m} {
  set o {}
  set n [$m index end]
  if {$n eq {none}} { return $o }
  for {set i 0} {$i <= $n} {incr i} {
    set ty [$m type $i]
    if {$ty eq {cascade}} {
      set sub [$m entrycget $i -menu]
      if {$sub ne {} && $sub ne $m && [winfo exists $sub]} {
        foreach v [::menu_setting_vars_in $sub] { if {$v ni $o} { lappend o $v } }
      }
    } elseif {$ty in {checkbutton radiobutton}} {
      set v [$m entrycget $i -variable]
      if {$v eq {}} continue
      set v "::[string trimleft $v :]"
      if {$v ni $o} { lappend o $v }
    }
  }
  return $o
}

# issue 2327: A PICK MADE WHILE ANOTHER PICK'S FORM STILL WAITS. "A line was written" is ONE
# flag for the session (`xschem log_action -reset`, `-emitted`). A pick made in the menu bar
# while the form of another entry waits with no grab (Tools > `Search` up, a tick made in
# Options) runs INSIDE that entry's pick: it cleared the flag and raised it again with its
# own line, and the entry that waited, finding a line written, wrote no line of its own when
# its form ended. So a pick that begins inside another notes what the flag said for the pick
# around it (menu_pick_inside_begin, before its own `-reset`) and puts that back at its own
# end (menu_pick_inside_end): 1 where the pick around it had its line already, so that no
# second one is written, else 0. `::menu_pick_depth` counts the picks that are under way, one
# inside the other. {} for a pick that is inside no other: nothing is noted or put back.
# The flag is put back at 0 by `xschem log_action -reset inside`, not by the `-reset` a pick
# BEGINS with: that one also tells the engine that a door's command begins (issue 2303: a
# start made inside it has the door's own line), and the end of a pick begins none.
# Not told apart (issue 2327's Limits): a line that the WAITING entry's own form writes from
# one of its buttons while a second entry's form waits inside it counts for the second entry.
set_ne ::menu_pick_depth 0
proc ::menu_pick_inside_begin {} {
  if {$::menu_pick_depth < 1} { return {} }
  set outer 0
  catch {set outer [xschem log_action -emitted]}
  return $outer
}
proc ::menu_pick_inside_end {outer} {
  if {$outer eq {}} return
  if {$outer} { catch {xschem log_action -nothing} } else { catch {xschem log_action -reset inside} }
  return
}

# The intercepted `invoke`. `$real` is the renamed widget command; everything
# that is not an `invoke` is passed straight through untouched.
proc ::menu_invoke_logged {w real args} {
  ## issue 2375: a command entry of a schematic window's menu bar (`Netlist`, `Simulate`) acts
  ## on THAT window's sheet: its window is made the current one first, and an entry that
  ## could not is not invoked and writes no line (bar_entry_window, src/xschem.tcl, says the
  ## one sentence). Asked here, with the log's switch on or off, because the entry's own
  ## command is the line the session log writes for the pick and is left as it is.
  if {[lindex $args 0] eq {invoke} && [llength [info commands ::bar_entry_window]]
      && ![::bar_entry_window $w $real [lindex $args 1]]} { return }
  if {[lindex $args 0] ne {invoke} || ![info exists ::menu_action_log] ||
      !$::menu_action_log} {
    return [uplevel 1 [list $real {*}$args]]
  }
  set idx [lindex $args 1]
  set cmd {}
  catch {set cmd [$real entrycget $idx -command]}
  ## issue 2327: a pick in a menu of one of Tk's own dialogs (the file and folder choosers'
  ## `Files of type:` and `Directory:` menus) is no line of the log (menu_pick_is_tks).
  if {[::menu_pick_is_tks $w $cmd]} { return [uplevel 1 [list $real {*}$args]] }
  ## issue 2327: the setting a ticked or radio entry of a window's menu bar holds (its
  ## variable; {} for every other entry), read before the pick as the command is.
  set var [::menu_pick_setting $w $real $idx]
  ## A cascade or a separator has no command; nothing to record, and the pick
  ## is navigation rather than an action.
  if {$cmd eq {} && $var eq {}} { return [uplevel 1 [list $real {*}$args]] }
  ## issue 2327: what the flag says for the pick this one is made inside, if any
  set outer [::menu_pick_inside_begin]
  ## issue 2373: what stands armed or in hand before a command of the list (menu_pick_hand)
  set hand0 [::menu_pick_hand $cmd]
  catch {xschem log_action -reset}
  set log0 [::menu_pick_log_size]
  incr ::menu_pick_depth
  set rc [catch {uplevel 1 [list $real {*}$args]} res]
  incr ::menu_pick_depth -1
  ## After evaluation, exactly like menu_action_logged and the CIW: a pick that
  ## FAILED becomes a `#` comment so the log file stays source-able.
  set emitted 0
  catch {set emitted [xschem log_action -emitted]}
  ## issue 2373: what the engine holds of a selection that the command let go, read before
  ## any line of this pick is written (menu_pick_let_go)
  set lg [::menu_pick_let_go $cmd]
  ## issue 2327: the setting's own line, with the value the pick LEFT (a pick can put the
  ## value back: switch_undo answered No), before the entry's line; not where the pick
  ## itself wrote the setting with that value (menu_pick_logged_setting).
  if {$var ne {} && ![catch {set val [set $var]}]
      && !($emitted && [::menu_pick_logged_setting $log0 $var $val])} {
    catch {xschem log_action [list set $var $val]}
  }
  ## issue 2373: a command of the list that ended what stood armed or in hand says so before
  ## anything else the pick leaves (menu_pick_ended_line)
  set said [::menu_pick_ended $cmd $hand0 $rc]
  if {$said} { ::menu_pick_ended_line $lg }
  if {!$emitted && $cmd ne {}} {
    if {$rc} {
      ## issue 2371: the comment as a whole, also of a command of several lines
      catch {xschem log_action [log_comment_text failed $cmd]}
    } elseif {[::menu_pick_places $cmd]} {
      ## issue 2373: a pick that is back with a thing in hand or with its placing form up
      ## writes no line and ends the wait for one; back with nothing, it leaves the comment
      ## of a door that did nothing (menu_pick_places). Where a selection was let go that the
      ## engine writes no line for and the command given again lets one go
      ## (menu_pick_opens_for_mark), its command as before this issue: not where the line of
      ## what it ended was written, which lets that selection go
      if {!$said && [::menu_pick_opens_for_mark $cmd $lg]} {
        catch {xschem log_action $cmd}
      } elseif {[::menu_pick_holds $cmd]} {
        catch {xschem log_action -reset inside}
      } else {
        catch {xschem log_action [door_declined_text $cmd]}
      }
    } elseif {![::menu_pick_begins_gesture $cmd]} {
      catch {xschem log_action $cmd}
    }
  }
  ## issue 2327: the pick this one was made inside keeps what it had
  ::menu_pick_inside_end $outer
  if {$rc} { return -code error $res }
  return $res
}

# Install once.
#
# ⚠ TWO GUARDS, AND THE FIRST ONE IS NOT OPTIONAL. Under `--nogui` there is no
# Tk, so `::menu` does not exist and a bare `rename` raises at SOURCE time --
# which does not merely skip the feature, it aborts the whole startup:
#   can't rename "::menu": command doesn't exist
#   xschem: STARTUP ABORTED: ... action_registry.tcl ... See issue 0663.
# i.e. every headless run of the binary, including the entire regression suite.
# MEASURED before this guard existed. The second guard is on the renamed name so
# a re-source cannot stack two layers of interception and log every pick twice.
if {[info commands ::menu] ne {} && [info commands ::menu_unlogged] eq {}} {
  rename ::menu ::menu_unlogged
  proc ::menu {w args} {
    set r [uplevel 1 [list ::menu_unlogged $w {*}$args]]
    ## The widget command moves aside and an alias takes its name. An alias
    ## rather than a generated proc so the widget path can contain any
    ## character Tk allows without quoting games.
    set real ::menu_real_$w
    if {[catch {rename $w $real}]} { return $r }
    interp alias {} $w {} ::menu_invoke_logged $w $real
    ## Tk deletes the real widget command on destroy and would leave the alias
    ## dangling; drop it with the widget.
    bind $w <Destroy> +[list apply {{ww} {
      if {[winfo exists $ww]} return
      catch {interp alias {} $ww {}}
    }} $w]
    return $r
  }
}

# --- (removed) Phase-2 Tcl-intercept accelerators ------------------------------
# Phase 2 generated Tk key-detail bindings from the 'accel' column
# (migrated_action_ids / bind_accelerators_from_table / remap_action_accel).
# Retired at 3d.5a and deleted at 3d.5b: a Tk key-detail binding pre-empts the
# generic <KeyPress>, shadowing the C binding table and bypassing its idle gate.
# The capability is strictly superseded: bind any chord (including to a
# Tcl-backed action id) with `xschem bind` or keybindings.csv (see below).
# The 'accel' column remains as a DISPLAY string for menus and the palette.

# --- loadable input-binding files (Phase 3d.4b) -------------------------------
# keybindings.csv / mousebindings.csv hold one chord per row,
#   device,code,mods,ctx,action,idle
# in exactly the `xschem bind` token vocabulary: device key|wheel|button; code =
# X keysym number, button number, or up|down (wheel); mods 0 or ctrl|alt|shift|
# super joined by '+'; ctx canvas|graph|global; idle 1 = skip while busy. An
# action of '-' UN-binds the chord. The rows are replayed through `xschem bind`/
# `xschem unbind` once at startup (load_input_bindings below), so editing a file
# remaps or disables any default without recompiling. The shipped files in
# XSCHEM_SHAREDIR are GENERATED from the built-in C table by
# save_input_bindings_file and load as a no-op when untouched; copies in
# USER_CONF_DIR are loaded after them and win.

# Replay one binding file. Returns the number of rows applied; a malformed row
# warns on stderr and is skipped (a typo in a user file must not break startup).
proc load_input_bindings_file {path} {
  if {![file exists $path]} { return 0 }
  set fp [open $path r]
  set data [read $fp]
  close $fp
  set n 0
  set header {}
  foreach line [split $data "\n"] {
    # Tolerate Windows CRLF: the default 'auto' channel translation already maps
    # \r\n -> \n on read, so this is a no-op for the normal path; it keeps the
    # parser correct if the channel is ever opened in a non-auto translation mode
    # where a trailing \r would otherwise corrupt the last field (e.g. 'idle\r').
    set line [string trimright $line "\r"]
    if {$line eq {}} continue
    if {[string index $line 0] eq "#"} continue
    set fields [action_parse_csv_line $line]
    if {$header eq {}} { set header $fields; continue }
    lassign $fields device code mods ctx action idle
    if {$action eq {}} {
      puts stderr "input bindings: $path: row without an action: $line"
      continue
    }
    if {$action eq "-"} {
      set cmd [list xschem unbind $device $code $mods $ctx]
    } else {
      set cmd [list xschem bind $device $code $mods $ctx $action]
      if {$idle eq "1" || $idle eq "idle"} { lappend cmd idle }
    }
    if {[catch $cmd err]} {
      puts stderr "input bindings: $path: $err ($line)"
      continue
    }
    incr n
  }
  return $n
}

# Startup entry point: share-dir defaults first, then the user's overrides.
proc load_input_bindings {} {
  global XSCHEM_SHAREDIR USER_CONF_DIR
  set n 0
  foreach dir [list $XSCHEM_SHAREDIR $USER_CONF_DIR] {
    foreach f {keybindings.csv mousebindings.csv} {
      incr n [load_input_bindings_file [file join $dir $f]]
    }
    # issue 2003: the table as it ships, before the user's files and the form move a key in
    # it: what the menus' own key texts were written for (menukeys::engine)
    if {$dir eq $XSCHEM_SHAREDIR && ![info exists ::menukeys::stock_table]} {
      catch {set ::menukeys::stock_table [xschem bindings dump]}
    }
  }
  return $n
}

# Write the LIVE binding table (`xschem bindings dump`) as a loadable csv,
# keeping only the listed devices (e.g. {key} -> keybindings.csv,
# {wheel button} -> mousebindings.csv). This is the generator for the shipped
# default files: regenerate them after changing the built-in C table so the
# files never drift from the builtins (the smoke test diffs them).
proc save_input_bindings_file {path devices} {
  set fp [open $path w]
  puts $fp "# Generated from the built-in binding table by save_input_bindings_file;"
  puts $fp "# loaded at startup (after which a USER_CONF_DIR copy is loaded and wins)."
  puts $fp "# Edit a row to remap a chord; set action to '-' to un-bind it."
  puts $fp "# device key|wheel|button; code = X keysym / button number / up|down;"
  puts $fp "# mods 0 or ctrl|alt|shift|super joined by '+'; ctx canvas|graph|global;"
  puts $fp "# idle 1 = chord is skipped while the editor is busy."
  puts $fp "device,code,mods,ctx,action,idle"
  foreach row [xschem bindings dump] {
    lassign $row dev code mods ctx id idle
    if {[lsearch -exact $devices $dev] < 0} continue
    set i [expr {$idle eq "idle" ? "1" : ""}]
    puts $fp "$dev,$code,$mods,$ctx,$id,$i"
  }
  close $fp
}

# --- generated keybindings cheat-sheet ---------------------------------------
# Phase 3d.3: the cheat-sheet is now a generated *view of the live binding table*
# (`xschem bindings dump`), so it can never drift from what the C dispatch actually
# does. The decorative actions.csv `accel` column is no longer consulted; only the
# human-readable `label` is joined in (by action id). Since d4a every bound id has
# an actions.csv row; the show-the-id fallback below stays as a safety net so a
# freshly-coined C id is still visible (and flagged by the smoke test) before its
# csv row lands.

# Render one binding signature (device, keysym/code, mods) as a readable chord, e.g.
# {key 107 ctrl} -> "Ctrl+k", {wheel up 0} -> "Wheel up", {button 3 0} -> "Button 3".
proc keybinding_chord_label {dev code mods} {
  set pfx ""
  foreach {tok disp} {ctrl Ctrl+ alt Alt+ super Super+ shift Shift+} {
    if {[string match "*$tok*" $mods]} { append pfx $disp }
  }
  if {$dev eq "wheel"}  { return "${pfx}Wheel $code" }
  if {$dev eq "button"} { return "${pfx}Button $code" }
  # device == key: code is an X keysym number
  set named {65362 Up 65364 Down 65361 Left 65363 Right 65289 Tab 65293 Return \
             65307 Esc 65535 Delete 65288 BackSpace 32 Space}
  if {[dict exists $named $code]} {
    set k [dict get $named $code]
  } elseif {$code >= 33 && $code <= 126} {
    set k [format %c $code]
  } else {
    set k "key$code"
  }
  return "${pfx}$k"
}

proc generate_keybindings_text {} {
  global action_table
  # action id -> human label, from actions.csv (the single source for names)
  set label {}
  foreach row $action_table { dict set label [dict get $row id] [dict get $row label] }

  set lines {}
  lappend lines "XSCHEM KEYBOARD & MOUSE BINDINGS"
  lappend lines "Generated live from the binding table (xschem bindings dump)."
  lappend lines [string repeat - 64]
  lappend lines ""
  set groups {Keys {} Mouse {}}
  foreach row [xschem bindings dump] {
    lassign $row dev code mods ctx id idle
    # graph-routing rows are context plumbing, not user commands -> footnote, not list
    if {$id eq "graph.forward"} continue
    set chord [keybinding_chord_label $dev $code $mods]
    set desc  [expr {[dict exists $label $id] ? [dict get $label $id] : $id}]
    set ann {}
    if {$ctx eq "global"} { lappend ann "global" }
    if {$idle eq "idle"}  { lappend ann "when idle" }
    set suffix [expr {[llength $ann] ? " ([join $ann {, }])" : ""}]
    set g [expr {$dev eq "key" ? "Keys" : "Mouse"}]
    dict lappend groups $g [format "  %-16s %s%s" $chord $desc $suffix]
  }
  foreach g {Keys Mouse} {
    set rows [dict get $groups $g]
    if {![llength $rows]} continue
    lappend lines "\[$g\]"
    foreach r [lsort $rows] { lappend lines $r }
    lappend lines ""
  }
  lappend lines [string repeat - 64]
  lappend lines "  Keys/wheel also forward to a waveform graph when the pointer is over one."
  lappend lines "  Remap any row: xschem bind <device> <code> <mods> <ctx> <action> \[idle\]"
  return [join $lines "\n"]
}

# Show the generated cheat-sheet in a read-only window.
proc show_keybindings_help {} {
  viewdata [generate_keybindings_text] ro .keybindings_help
}

# --- command palette ---------------------------------------------------------
# Fuzzy-searchable launcher over the action table. Reuses fuzzy_subseq_score
# (the file-chooser matcher in xschem.tcl). Bound to Ctrl+Shift+P in
# set_bindings; runs entirely in the UI layer (does not go through the C
# keysym dispatcher).

# Which palette result row should get the first-launch attention color, or -1 for none.
# Purpose-built for the net highlight style editor (the spec is explicit this is a one-off):
# returns its row's index in $rows while the user has not opened it yet (seen==0). Pure so it
# is unit-testable without a listbox.
proc palette_emphasis_index {rows seen} {
  if {$seen} { return -1 }
  set i 0
  foreach row $rows {
    if {[dict get $row id] eq {tools.net_hilight_style_editor}} { return $i }
    incr i
  }
  return -1
}

# Rebuild the result list to match the current query. Guarded so that arrow/
# Return key releases (which also fire <KeyRelease>) don't rebuild and reset
# the selection while the user is navigating.
proc palette_refilter {} {
  global action_table palette_rows palette_query palette_last_query
  set w .cmd_palette
  if {![winfo exists $w]} return
  if {[info exists palette_last_query] && $palette_last_query eq $palette_query} return
  set palette_last_query $palette_query
  set q $palette_query
  set scored {}
  foreach row $action_table {
    if {[dict get $row type] ne {command}} continue
    # label-only rows (empty command) describe binding-table-backed actions; they
    # carry cheat-sheet metadata, not something the palette could run -> skip.
    if {[dict get $row command] eq {}} continue
    if {$q eq {}} {
      lappend scored [list 0 $row]
      continue
    }
    set sc [fuzzy_subseq_score $q [dict get $row label]]
    foreach field {help id} {
      set s [fuzzy_subseq_score $q [dict get $row $field]]
      if {$s > $sc} { set sc $s }
    }
    if {$sc >= 0} { lappend scored [list $sc $row] }
  }
  if {$q ne {}} { set scored [lsort -decreasing -integer -index 0 $scored] }
  set palette_rows {}
  $w.l delete 0 end
  set n 0
  foreach pair $scored {
    if {$n >= 200} break
    set row [lindex $pair 1]
    lappend palette_rows $row
    set label [dict get $row label]
    set accel [dict get $row accel]
    if {$accel ne {}} {
      $w.l insert end [format "%-46s %s" $label "\[$accel\]"]
    } else {
      $w.l insert end $label
    }
    incr n
  }
  if {[llength $palette_rows] > 0} {
    $w.l selection clear 0 end
    $w.l selection set 0
    $w.l activate 0
  }
  # First-launch emphasis: tint the net-highlight style editor's row until the user has opened
  # it once (net_hilight_editor_seen). A Tk listbox can't bold a single item, so use a per-item
  # -foreground (overridable via ::palette_emphasis_color).
  set seen [expr {[info exists ::net_hilight_editor_seen] ? $::net_hilight_editor_seen : 1}]
  set ei [palette_emphasis_index $palette_rows $seen]
  if {$ei >= 0} {
    set acc [expr {[info exists ::palette_emphasis_color] ? $::palette_emphasis_color : {#1a6fff}}]
    catch { $w.l itemconfigure $ei -foreground $acc }
  }
}

# Move the listbox selection by $dir (+1/-1), clamped.
proc palette_move {dir} {
  set w .cmd_palette
  if {![winfo exists $w]} return
  set last [expr {[$w.l index end] - 1}]
  if {$last < 0} return
  set cur [$w.l index active]
  if {$cur eq {}} { set cur 0 }
  set new [expr {$cur + $dir}]
  if {$new < 0} { set new 0 }
  if {$new > $last} { set new $last }
  $w.l selection clear 0 end
  $w.l selection set $new
  $w.l activate $new
  $w.l see $new
}

# Run the highlighted action and close the palette.
proc palette_run {} {
  global palette_rows
  set w .cmd_palette
  if {![winfo exists $w]} return
  set sel [$w.l curselection]
  if {[llength $sel]} {
    set idx [lindex $sel 0]
  } else {
    set idx [$w.l index active]
  }
  if {$idx eq {} || $idx < 0 || $idx >= [llength $palette_rows]} return
  set row [lindex $palette_rows $idx]
  set cmd [dict get $row command]
  destroy $w
  if {$cmd ne {}} {
    ## issue 1954: the palette is a door a hand uses (by_hand, xschem.tcl)
    ## issue 2327: and a setting of the menu bar that its command changed is written into the
    ## session log where its entry has no command, or the command run here is the entry's
    ## (settings_by_hand_begin)
    ## issue 2359: and the entry's own line, where nothing else says what it did (palette_line)
    set note {}
    catch {set note [::settings_by_hand_begin]}
    set pnote {}
    catch {set pnote [::palette_line_begin]}
    set rc [catch {uplevel #0 [list by_hand $cmd]} err]
    if {$rc} { puts stderr "command palette: $err" }
    catch {::palette_line_ran}
    catch {::settings_by_hand_end $note $cmd}
    catch {::palette_line $pnote $row $cmd $rc}
  }
}

# issue 2359: AN ENTRY RUN FROM THE PALETTE WRITES THE LINE A PICK OF ITS MENU ENTRY WRITES, WHERE
# NOTHING ELSE SAYS WHAT IT DID. palette_run wrote no line of its own: an entry left one only
# where the engine writes its command itself (`xschem select_all`, `xschem delete`, `xschem
# undo`). `Select all connected wires/labels/pins`, `Zoom In`, `Clear Schematic`, `Create new
# window/tab`, `Open selected symbol in new window`, the highlight entries and the scrolls
# left none, where a pick of the menu's entry and the key write the entry's command: a
# session given again ended with another selection, another view, or with the lines of the
# work in a new tab carried out in the tab the palette was opened in.
# THE ONE RULE (palette_line, called by palette_run after the entry's command and after the
# settings of the menu bar were looked at): the entry's command is written, as the menu's
# wrapper writes it (menu_invoke_logged; a command that raised as `# failed: <command>`),
# unless one of these holds, and then the entry leaves what it left before:
#  - the session log gained a line while the command ran (the engine's own line, a setting's
#    value, a door's comment, a notice): that line is the record, and no second one is
#    written. Read from the log's file, as settings_by_hand_end reads it. A comment counts:
#    `Toggle tip of the day at startup` says its notice and leaves no live line, and its bare
#    command, given again, would flip the saved switch of the xschem that replays (issue 2327).
#  - the table marks the entry `nolog`, or the menu's own switch says its command only begins
#    something (menu_pick_begins_gesture): the result is the line, written when it is there.
#  - the command only BEGAN something, seen at its end: it waited for an answer (a form, a
#    box, a file chooser: `vwait` or `tkwait` was called while it ran), a thing is in hand or
#    a command waits for its click that did not before (the window's ui_state, the selection's
#    bit left out), or a window came up that is no schematic window. Its bare command, given
#    again, would wait at that form or leave that thing in hand with nobody there.
#  - a door inside the command said that it did nothing (a line that should make a tab and
#    made none: `Create new window/tab` with every place taken; a door that refused by its
#    own sentence; a form given up): counted by door_did_nothing_note (xschem.tcl). The live
#    line, given again, would stop a replay where the session went on. Where the door wrote
#    nothing itself, the entry leaves `# declined: <command>`, the comment a pick of the
#    menu's entry leaves there (door_press_declined, issue 2192); an entry marked `nolog`
#    leaves none, as its menu entry leaves none.
# The line is not written through `xschem log_action -reset` and `-emitted`: those two tell
# the engine that a wrapper's line follows (issue 2303), and an entry that takes a thing in
# hand gets no line here.
set_ne ::palette_line_waits 0
set_ne ::palette_line_depth 0
## a wait for an answer: `vwait` or `tkwait` was called
proc ::palette_line_waited {args} { incr ::palette_line_waits }
## the windows that are up and are no schematic window (a toplevel with a drawing area)
proc ::palette_line_tops {} {
  set o {}
  if {![llength [info commands winfo]]} { return $o }
  foreach c [winfo children .] {
    if {[winfo toplevel $c] ne $c || [winfo class $c] eq {Menu} || [winfo exists $c.drw]} continue
    lappend o $c
  }
  return $o
}
## before the entry's command: where the log ends, the waits counted so far, the windows
## that are up, what the window in front has in hand
proc ::palette_line_begin {} {
  incr ::palette_line_depth
  if {$::palette_line_depth == 1} {
    foreach c {vwait tkwait} { catch {trace add execution ::$c enter ::palette_line_waited} }
  }
  set hand 0
  catch {set hand [xschem get ui_state]}
  return [list [::menu_pick_log_size] $::palette_line_waits [::palette_line_tops] $hand [::palette_line_doors]]
}
## how many presses of a door did nothing so far (door_did_nothing_note, xschem.tcl), and
## whether one did since the count `n0`
proc ::palette_line_doors {} {
  return [expr {[info exists ::door_did_nothing] ? $::door_did_nothing : 0}]
}
proc ::palette_line_door_did_nothing {n0} {
  return [expr {[::palette_line_doors] != $n0}]
}
## the entry's command is back: the waits are counted no more (palette_line_begin's pair)
proc ::palette_line_ran {} {
  if {$::palette_line_depth > 0} { incr ::palette_line_depth -1 }
  if {$::palette_line_depth == 0} {
    foreach c {vwait tkwait} { catch {trace remove execution ::$c enter ::palette_line_waited} }
  }
}
## what the entry leaves (the rule over palette_line_waited): 1 its own command, 2 the comment
## of a door that did nothing, 0 nothing
proc ::palette_line_due {note row cmd {lg 0}} {
  lassign $note log0 waits0 tops0 hand0 doors0
  if {$note eq {} || [string trim $cmd] eq {}} { return 0 }
  if {[dict exists $row nolog] && [dict get $row nolog] ne {}} { return 0 }
  if {[catch {open [xschem get actionlog_filename] r} f]} { return 0 }
  set new {}
  catch {seek $f $log0 ; set new [read $f]}
  close $f
  foreach l [split $new \n] {
    set l [string trim $l]
    if {$l ne {}} { return 0 }
  }
  ## issue 2373: a command of the list, where a selection was let go for which the engine
  ## writes no line (lg: menu_pick_let_go) and the command given again lets one go, leaves
  ## its own command, as a pick of its menu entry does (menu_pick_opens_for_mark)
  if {[::menu_pick_opens_for_mark $cmd $lg]} { return 1 }
  if {[::palette_line_door_did_nothing $doors0]} { return 2 }
  if {[::menu_pick_begins_gesture $cmd]} { return 0 }
  ## issue 2373: a command that takes a thing in hand or brings its placing form up leaves
  ## what a pick of its menu entry leaves (menu_pick_places): nothing where it is back with
  ## the thing or the form, the comment where it is back with nothing
  if {[::menu_pick_places $cmd]} { return [expr {[::menu_pick_holds $cmd] ? 0 : 2}] }
  if {$::palette_line_waits != $waits0} { return 0 }
  set hand $hand0
  catch {set hand [xschem get ui_state]}
  if {($hand & ~$hand0 & ~8) != 0} { return 0 }
  foreach t [::palette_line_tops] { if {$t ni $tops0} { return 0 } }
  return 1
}
proc ::palette_line {note row cmd rc} {
  ## issue 2373: as the menu's wrapper does for a command of the list. What the engine holds
  ## of a selection let go is read before any line is written (menu_pick_let_go); a command
  ## that ended what stood armed or in hand says so before anything else it leaves
  ## (menu_pick_ended, menu_pick_ended_line), and that line lets the selection go, so the
  ## command's own line is then not asked for. What the entry leaves is read before that
  ## line is written: it is no line of the command's own run.
  set lg [::menu_pick_let_go $cmd]
  set hand0 0
  catch {set hand0 [expr {[lindex $note 3] & ~8}]}
  set said [::menu_pick_ended $cmd $hand0 $rc]
  set due [::palette_line_due $note $row $cmd [expr {$said ? 0 : $lg}]]
  if {$said} { ::menu_pick_ended_line $lg }
  if {$due == 2} {
    ## door_declined_text (xschem.tcl): a command of several lines stays a comment as a whole
    catch {xschem log_action [door_declined_text $cmd]}
  } elseif {$due == 1} {
    ## issue 2371: a command that raised, as the menu's wrapper writes it (log_comment_text)
    if {$rc} { catch {xschem log_action [log_comment_text failed $cmd]} } else { catch {xschem log_action $cmd} }
  }
  return
}

# issue 2374: THE KEY OF SUCH A COMMAND LEAVES WHAT ITS MENU ENTRY LEAVES. For some keys the
# engine's key table runs a Tcl command, and it wrote that command once it was back
# (dispatch_input_action(), callback.c): `=` wrote the opening of Execute TCL command;
# Shift-B the opening of the header's form, also where the form was left; `p` and `l` the
# opening of the pin's and of the wire label's placing form. Given again each brought its
# form up with nobody at it. The engine now asks here what the key leaves, by the rule of
# the menu's wrapper and of the palette's row, read from the same lists:
#  - a command that only brings up a window to look at (menu_pick_shows_window): nothing;
#  - a command that takes a thing in hand or brings its placing form up (menu_pick_places):
#    nothing where it is back with the thing or the form, the comment of a door that did
#    nothing where it is back with nothing, and its command where a selection was let go
#    that the engine writes no line for (menu_pick_opens_for_mark);
#  - a door inside the command said that it did nothing (a form that was left tells:
#    form_left_tells, xschem.tcl; counted by door_did_nothing_note): the comment;
#  - every other command: its command, as before.
# `doors0`: how many presses of a door had done nothing before the key's command. Answers 1
# the command, 2 the comment, 0 nothing. The line of a pick that ENDED what stood armed
# (menu_pick_ended) is the menu's and the palette's alone: what a key starts and ends is the
# engine's own.
proc ::key_line_due {cmd doors0} {
  if {[::menu_pick_shows_window $cmd]} { return 0 }
  if {[::menu_pick_places $cmd]} {
    if {[::menu_pick_opens_for_mark $cmd [::menu_pick_let_go $cmd]]} { return 1 }
    return [expr {[::menu_pick_holds $cmd] ? 0 : 2}]
  }
  if {[::palette_line_door_did_nothing $doors0]} { return 2 }
  return 1
}

# Open (or re-open) the command palette as a small dialog near the top of the
# parent toplevel.
proc command_palette { {parent {}} } {
  global palette_query palette_last_query
  if {$parent eq {} || ![winfo exists $parent]} { set parent . }
  set parent [winfo toplevel $parent]
  set w .cmd_palette
  if {[winfo exists $w]} { destroy $w }
  toplevel $w
  wm title $w {Command palette}
  catch {wm transient $w $parent}
  set palette_query {}
  catch {unset palette_last_query}
  entry $w.q -textvariable palette_query
  listbox $w.l -height 14 -width 72 -activestyle dotbox -exportselection 0
  pack $w.q -side top -fill x -padx 2 -pady 2
  pack $w.l -side top -fill both -expand 1 -padx 2 -pady 2
  bind $w.q <KeyRelease> palette_refilter
  bind $w.q <Down>   {palette_move 1 ; break}
  bind $w.q <Up>     {palette_move -1 ; break}
  bind $w.q <Next>   {palette_move 10 ; break}
  bind $w.q <Prior>  {palette_move -10 ; break}
  bind $w.q <Return> {palette_run ; break}
  bind $w.q <Escape> {destroy .cmd_palette ; break}
  bind $w.l <Double-Button-1> palette_run
  bind $w.l <Return> palette_run
  bind $w <Escape> {destroy .cmd_palette}
  palette_refilter
  # center horizontally near the top of the parent window
  catch {
    update idletasks
    set x [expr {[winfo rootx $parent] + ([winfo width $parent] - [winfo reqwidth $w]) / 2}]
    set y [expr {[winfo rooty $parent] + 80}]
    if {$x < 0} { set x 0 }
    wm geometry $w +$x+$y
  }
  focus $w.q
}
