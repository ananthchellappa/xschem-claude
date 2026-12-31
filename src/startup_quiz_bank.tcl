#
#  File: startup_quiz_bank.tcl
#
#  This file is part of XSCHEM.
#
#  The questions of the tip-of-the-day quiz (src/startup_quiz.tcl,
#  doc/claude/specs/startup_quiz.md). Read the first time a question is needed.
#
#  ONE ENTRY:
#
#    startup_quiz::add <id> {
#      type   tf | mc              true/false, or multiple choice
#      kind   shipped              tf: a true statement about something that is there
#             upcoming             tf: a planned feature, so the answer is false
#                                  mc: "which of these is not built yet?"
#             myth                 tf: a false statement that is not a plan either
#             howto                mc: how do you do this
#      topic  {...}                shown top right; at most 6 questions per topic
#      q      {...}                the statement, or the question
#      a      {{...} {...} ...}    mc only: 3 to 5 options (shuffled on screen)
#      ok     true | false         tf: the answer
#             <index>              mc: the right option, counting from 0
#      last   <index>              mc, optional: an option that stays at the bottom
#      why    {...}                shown after the answer; teach the right way here
#      proof  {...}                see below. REQUIRED.
#      only   {...}                optional: ask this only where the expression is
#                                  true (a key of the Cadence profile, a symbol
#                                  of a PDK workarea). For the Cadence profile
#                                  test a command its rc defines, never the
#                                  cadence namespace: ASE-L creates that in any
#                                  session (utils/annot_mode.tcl)
#    }
#
#  The id may hold a-z, 0-9, '-' and '_'. It is what the "already answered" list
#  remembers, so do not reuse the id of a question that was removed. Text may be
#  wrapped over several lines; runs of white space become one blank. Plain ASCII
#  only. An entry that does not validate is left out and the suite goes red.
#
#  THE PROOF. Every entry states a fact about this program in front of a user, and
#  the program keeps changing. `proof` is an expression that is true while the
#  entry is still right, evaluated by tests/headless/test_startup_quiz.tcl (band
#  A) and by nothing else, over helpers that suite defines:
#
#    [P_proc name]                 a command or proc of that name exists
#    [P_body name text]            that proc's body holds the text
#    [P_bodyre name regexp]        ... or matches the regexp
#    [P_has file text]             the file (path from the repo root) holds the text
#    [P_hasre file regexp]         ... or matches the regexp
#    [P_order file a b]            ... holds a, and b somewhere after it
#    [P_text file]                 the file's text, for a test of your own
#    [P_file path]                 the file exists
#    [P_action id] [P_palette id]  actions.csv has the row / the palette can run it
#    [P_label id label]            the row's label is exactly that
#    [P_bind dev code mods ctx id] the live binding table has exactly that row
#    [P_sub name]                  `xschem <name>` is a subcommand
#    [P_default var value]         xschem.tcl has `set_ne <var> <value>`
#
#  plus any Tcl command that exists in a --nogui session. For a shipped feature
#  the proof says the thing is there (the proc, the menu label, the key); for an
#  upcoming one it says the thing is still absent, so the day somebody builds the
#  feature the suite reddens this question and it gets moved to `shipped`, with a
#  new explanation. Text inside a proof must have balanced braces.
#
#  WHEN YOU SHIP A FEATURE, add a question for it here. When you rename a menu
#  entry or move a key, the proof of every question that mentions it fails; fix
#  the question, not the proof.

# ---------------------------------------------------------------- Command palette
startup_quiz::add palette-open {
  type mc  kind howto  topic {Command palette}
  q   {Which chord opens the command palette, a searchable list of commands?}
  a   {{Ctrl+Shift+P} {Ctrl+P} {Ctrl+Q} {Alt+F5}}
  ok  0
  why {Ctrl+Shift+P, also Help > Command palette. Type a few letters, use the arrows,
       press Return. Ctrl+P places an input port, Ctrl+Q quits, and Alt+F5 raises the CIW.}
  proof {[P_has src/xschem.tcl {<Control-Shift-Key-P> "command_palette}] && [P_proc ::command_palette]
         && [P_bind key 65474 alt canvas tools.raise_ciw]}
}
startup_quiz::add palette-search {
  type mc  kind howto  topic {Command palette}
  q   {In the command palette, what can you type to find a command?}
  a   {{Part of its label, its one-line description or its action id}
       {Its keyboard shortcut, such as Ctrl+N}
       {Only the first letters of its menu label}
       {The name of an instance or net in the schematic}}
  ok  0
  why {The palette matches the letters you type, in order, against each command's label,
       description and id, so a word from the description works even when you have
       forgotten the menu name. The shortcut is shown, but not searched.}
  proof {[P_bodyre ::palette_refilter {foreach field \{help id\}}]}
}
startup_quiz::add palette-scope {
  type tf  kind myth  topic {Command palette}
  q   {The command palette only offers what is already on the menus.}
  ok  false
  why {It also runs commands that have no menu entry at all, such as Raise CIW window,
       Select same net (incl. label-connected) and Double snap factor.}
  proof {[P_palette tools.raise_ciw] && [P_palette select.same_net_by_label]
         && [P_palette view.snap_double] && ![P_has src/xschem.tcl {-label "Raise CIW window"}]
         && ![P_has src/xschem.tcl {-label "Double snap factor"}]}
}

# ------------------------------------------------------------------- Key bindings
startup_quiz::add keys-remap {
  type mc  kind howto  topic {Key bindings}
  q   {To change the key binding of your most-used command, you would:}
  a   {{Put the changed rows in a keybindings.csv in ~/.xschem and restart}
       {Edit the shortcut column of actions.csv}
       {Open Help > Keybindings (from table), edit the row and save}
       {Rebuild XSCHEM: key bindings are compiled in}}
  ok  0
  why {Key chords are data. The defaults ship in keybindings.csv; rows in your own copy
       under ~/.xschem are read after them and win. For a quick try, 'xschem bind' does
       the same in a running session. The shortcut text in actions.csv binds nothing;
       the menus show the key the table has for an entry whose job they know.}
  proof {[P_bodyre ::load_input_bindings {XSCHEM_SHAREDIR \$USER_CONF_DIR}]
         && [P_file src/keybindings.csv] && [P_sub bind] && [P_sub unbind]}
}
startup_quiz::add keys-unbind {
  type mc  kind howto  topic {Key bindings}
  q   {In your own ~/.xschem/keybindings.csv, how do you switch a default chord off?}
  a   {{Set that row's action to -}
       {Leave that row's action empty}
       {Set that row's action to none}
       {Leave the row out of your file}}
  ok  0
  why {An action of - un-binds the chord. An empty or unknown action is only warned
       about and skipped, and leaving the row out changes nothing, because the shipped
       default still applies.}
  proof {[P_body ::load_input_bindings_file {if {$action eq "-"}}]
         && [P_body ::load_input_bindings_file {row without an action}]}
}
startup_quiz::add keys-live {
  type mc  kind howto  topic {Key bindings}
  q   {You remapped some chords. Where do you see what is really bound now?}
  a   {{Help > Keybindings (from table)}
       {The shortcut text beside each menu entry}
       {Help > Keys}
       {Help > Show Keybindings}}
  ok  0
  why {Keybindings (from table) is generated from the live binding table each time you
       open it. The shortcut text in the menus follows a remap only for the entries
       whose job the menus know and for keys they can spell; the two older Help entries
       are fixed text.}
  proof {[P_has src/xschem.tcl {-label "Keybindings (from table)" -command "show_keybindings_help"}]
         && [P_body ::generate_keybindings_text {xschem bindings dump}]}
}
startup_quiz::add keys-ownproc {
  type mc  kind howto  topic {Key bindings}
  q   {To make F9 run a Tcl proc of your own, which line goes in a file you pass with --script?}
  a   {{bind .drw <Key-F9> {my_proc; break}}
       {xschem bind key F9 0 canvas my_proc}
       {set replace_key(F9) my_proc}
       {set accel(my_proc) F9}}
  ok  0
  why {'xschem bind' and keybindings.csv attach only the built-in action ids. For your own
       Tcl, bind the key on the canvas (.drw) yourself, as the Cadence profile does for its
       extra keys.}
  proof {[P_has src/cadence_style_rc {bind .drw <Key-i> {xschem create_instance; break}}]
         && [P_has src/callback.c {bind: unknown action}]}
}

startup_quiz::add keys-menu-text {
  type tf  kind myth  topic {Key bindings}
  q   {When you remap a key, the shortcut shown beside the menu entry changes with it.}
  ok  false
  why {The text beside a menu entry is fixed. Help > Keybindings (from table) is the list
       that follows what is really bound.}
  proof {[P_body ::generate_keybindings_text {xschem bindings dump}]
         && [P_has src/actions.csv {The 'accel'}] && [P_has src/actions.csv {DISPLAY string only and binds nothing}]}
}

# -------------------------------------------------------------------- Starting up
startup_quiz::add rc-script {
  type mc  kind howto  topic {Starting up}
  q   {Which launch option runs a Tcl file after the window is up and the schematic is loaded?}
  a   {{--script <file>} {--rcfile <file>} {--preinit <file>} {--tcl <file>}}
  ok  0
  why {--script runs last of the startup files, so it can use every xschem command and
       every window. --rcfile is read before the xschem command exists, and --preinit
       and --tcl take Tcl text, not a file.}
  proof {[P_order src/xinit.c {Tcl_CreateCommand(interp, "xschem"} {source_tcl_file(cli_opt_tcl_script)}]
         && [P_order src/xinit.c {load_schematic(1, fname} {source_tcl_file(cli_opt_tcl_script)}]}
}
startup_quiz::add rc-norecent {
  type mc  kind howto  topic {Starting up}
  q   {You want to open a few files without them showing up under File > Open recent.
       You start XSCHEM with:}
  a   {{--norecent} {--nolog} {-q} {-i}}
  ok  0
  why {--norecent leaves the recent-files list alone for the whole session. --nolog
       switches off the action log and the CIW, -q quits when the command line is done,
       and -i skips the rc files.}
  proof {[P_has src/options.c {!strcmp("norecent", opt)}] && [P_has src/options.c {!strcmp("nolog", opt)}]}
}
startup_quiz::add rc-local {
  type mc  kind howto  topic {Starting up}
  q   {With an installed XSCHEM, how do you give one project its own settings?}
  a   {{Put a file named xschemrc in the directory you start from}
       {Put a file named .xschemrc in the directory you start from}
       {Put a file named xschemrc next to the schematic}
       {Name the project in the XSCHEM_PROJECT environment variable}}
  ok  0
  why {A file named xschemrc (no dot) in the start directory is read instead of
       ~/.xschem/xschemrc, not after it, so copy over anything you still need from your
       personal one.}
  proof {[P_has src/xinit.c {"%s/xschemrc",pwd_dir}] && ![P_has src/xinit.c {.xschemrc}]
         && ![P_has src/xinit.c XSCHEM_PROJECT] && ![P_has src/xschem.tcl XSCHEM_PROJECT]}
}
startup_quiz::add rc-intree {
  type tf  kind shipped  topic {Starting up}
  q   {Run straight from the source tree, XSCHEM does not read ~/.xschem/xschemrc.}
  ok  true
  why {True, and deliberate: an in-tree run reads only the xschemrc beside the program.
       Name your own with --rcfile, or put your settings in a file passed with --script.}
  proof {[P_order src/xinit.c {if(!running_in_src_dir)} {"%s/xschemrc", user_conf_dir}]}
}
startup_quiz::add rc-xschem-cmd {
  type tf  kind myth  topic {Starting up}
  q   {You can put xschem commands, such as 'xschem bind ...', straight into xschemrc.}
  ok  false
  why {xschemrc is read before the xschem command exists, so such a line fails. Put it in
       a file passed with --script, or in the postinit_commands variable, which is run
       once startup is done.}
  proof {[P_order src/xinit.c {END SOURCING xschemrc} {Tcl_CreateCommand(interp, "xschem"}]
         && [P_has src/xschem.tcl postinit_commands]}
}

# ------------------------------------------------------------- CIW and action log
startup_quiz::add ciw-raise {
  type mc  kind howto  topic {CIW and action log}
  q   {You closed the CIW, the log and command window. How do you get it back?}
  a   {{Press Alt+F5 on the schematic}
       {View > Show / Hide > CIW}
       {Press F5 on the schematic}
       {Restart XSCHEM: a closed CIW is gone}}
  ok  0
  why {Closing the CIW only hides it, and it keeps its text. Alt+F5 brings it back, and so
       does Raise CIW window in the command palette.}
  proof {[P_bind key 65474 alt canvas tools.raise_ciw] && [P_palette tools.raise_ciw]
         && [P_has src/ciw.tcl {wm protocol .ciw WM_DELETE_WINDOW {wm withdraw .ciw}}]
         && [llength [lsearch -all -glob [xschem bindings dump] {key 65474 *}]] == 1}
}
startup_quiz::add log-what {
  type tf  kind shipped  topic {CIW and action log}
  q   {XSCHEM writes what you do to a log as Tcl commands, which can be replayed like a macro.}
  ok  true
  why {Each session keeps an action log of replayable commands, mirrored live in the CIW.
       Tools > Replay action log... runs one back into the session. A wire, a line or a shape
       you draw is written once, as its result, when it is put down: beginning it (by its key
       or from a menu) writes no command, and a u that only gives it up writes a comment.}
  proof {[P_sub log_action] && [P_proc ::replay_action_log] && [P_palette tools.replay_action_log]
         && [P_has src/xschem.tcl {menubar.tools add command -label "Replay action log..."}]
         && [P_proc ::menu_pick_begins_gesture]
         && [P_body ::menu_invoke_logged {menu_pick_begins_gesture}]
         && [P_has src/scheduler.c {log_action("# undo: what was begun is given up, no edit is taken back");}]}
}
startup_quiz::add log-where {
  type mc  kind howto  topic {CIW and action log}
  q   {With no --logdir option, where is a session's action log written?}
  a   {{In $TMPDIR, or /tmp: Xschem.log, Xschem.log.1, ...}
       {In the directory XSCHEM was started from}
       {In ~/.xschem, as Xschem.log}
       {Next to the schematic, as <cell>.log}}
  ok  0
  why {The log is a throw-away file, so it goes to the temp directory; --logdir puts it
       somewhere lasting. The CIW's title bar shows the exact file of this session.}
  proof {[P_has src/util.c {getenv("TMPDIR")}] && [P_has src/util.c {"%s/Xschem.log"}]
         && [P_has src/ciw.tcl {wm title .ciw "xschem CIW - }]}
}
startup_quiz::add log-undo {
  type tf  kind upcoming  topic {CIW and action log}
  q   {After you replay an action log, a single Undo takes back the whole replay.}
  ok  false
  why {Today each replayed command is its own undo step, so a 50-line log takes 50 undos.
       Making a replay one step is planned.}
  proof {[P_proc ::replay_action_log] && ![P_bodyre ::replay_action_log {(?i)undo}]
         && ![regexp {undo_barrier|undo_group|undo_transaction} [P_text src/actions.c][P_text src/scheduler.c]]}
}
startup_quiz::add ciw-tab {
  type tf  kind shipped  topic {CIW and action log}
  q   {In the CIW's command line, Tab completes commands, xschem subcommands, variables
       and file names.}
  ok  true
  why {Up and Down walk through the commands you typed before, and Ctrl+BackSpace deletes
       a word.}
  proof {[P_has src/ciw.tcl {bind .ciw.c.e <Tab> {ciw_complete; break}}] && [P_proc ::ciw_complete]
         && [P_proc ::ciw_hist_move] && [P_proc ::ciw_delete_word]}
}

startup_quiz::add ciw-close-log {
  type tf  kind myth  topic {CIW and action log}
  q   {Closing the CIW window stops the action log.}
  ok  false
  why {Closing only hides the window. The log file keeps being written, and Alt+F5 shows
       the window again.}
  proof {[P_has src/ciw.tcl {wm protocol .ciw WM_DELETE_WINDOW {wm withdraw .ciw}}]
         && ![P_hasre src/ciw.tcl {\.ciw WM_DELETE_WINDOW[^\n]*(nolog|log_action|destroy)}]}
}
startup_quiz::add ciw-echo-names-sheet {
  type tf  kind myth  topic {CIW and windows}
  q   {With two schematic windows open, nothing tells you which sheet a line typed in the
       CIW started on, or which sheet it ended on.}
  ok  false
  why {The echo ends with the sheet the line started on, as in
       "> xschem netlist   [sheetB.sch]" (with the window's number where two open sheets
       share a file name): a typed line starts on the window the pointer entered last. A
       line that moves the place itself, such as a load and a netlist in one line, is
       followed by one more tag, "[-> sheetC.sch]": the sheet it ended on. With one window
       the echo is the line alone.}
  proof {[P_proc ::ciw_line_target] && [P_body ::ciw_exec {set where_ [ciw_line_target]}]
         && [P_body ::ciw_line_target {[llength $tops] < 2}]
         && [P_proc ::ciw_line_place] && [P_body ::ciw_exec {[ciw_line_target end]}]}
}

# ---------------------------------------------------------------------- Selection
startup_quiz::add sel-look {
  type mc  kind howto  topic {Selection}
  q   {How do you change the way selected objects are drawn, for instance to a halo?}
  a   {{View > Selection look}
       {Options > Selection look}
       {Add sel_style=halo to the object's attributes}
       {Properties > Selection colour}}
  ok  0
  why {View > Selection look offers Classic, Bright, Bright with box (the default) and
       Halo. In an rc file: set selection_style halo.}
  proof {[P_has src/xschem.tcl {menubar.view add cascade -label "Selection look"}]
         && [P_has src/xschem.tcl {{Classic classic Bright bright {Bright with box} brightbox Halo halo}}]
         && [P_default selection_style brightbox] && ![P_has src/xschem.tcl {Selection colour}]}
}
startup_quiz::add sel-deselect-one {
  type mc  kind howto  topic {Selection}
  q   {On the schematic, away from any graph, what does pressing d do?}
  a   {{Starts a mode where clicking a selected object deselects just that one}
       {Deletes the selection}
       {Duplicates the selection}
       {Descends into the selected instance}}
  ok  0
  why {d starts 'deselect one object at a time': click what you want out of the selection,
       Esc to finish. Over a waveform graph the same key drops a delta marker instead.}
  proof {[P_bind key 100 0 canvas edit.deselect_mode] && [P_sub deselect_mode]
         && [P_bind key 100 0 graph graph.forward]}
}
startup_quiz::add sel-same-net {
  type tf  kind shipped  topic {Selection}
  q   {One command selects a whole net, including the pieces that are joined to it only by
       sharing a label.}
  ok  true
  why {Command palette: Select same net (incl. label-connected). Its sibling, Add same net
       to selection, adds the net to what is already selected.}
  proof {[P_palette select.same_net_by_label] && [P_palette select.same_net_by_label_add]
         && [P_sub select_same_net]}
}

startup_quiz::add sel-dim {
  type mc  kind howto  topic {Selection}
  q   {A Find has just selected something somewhere in a busy schematic. Which gesture dims
       everything else for as long as you hold it, so that the selection stands out?}
  a   {{Hold Alt-Shift and the right mouse button}
       {Hold Ctrl and the right mouse button}
       {Press and hold the D key}
       {Double-click an empty spot of the canvas}}
  ok  0
  why {Alt-Shift-RightButton held down dims what is not selected until the button comes up;
       with nothing selected it brings out what is highlighted, as a Find in Highlight mode
       leaves it. Ctrl-Alt-Shift-D, or View > Dim unselected objects, keeps the dimming on whenever
       something is selected. View > Dimming amount sets how much (30 percent by default).
       In an rc file: set selection_dim 1.}
  proof {[P_bind button 3 shift+alt canvas view.selection_dim_peek]
         && [P_bind key 68 ctrl+alt canvas view.toggle_selection_dim]
         && [P_action view.selection_dim_peek] && [P_palette view.toggle_selection_dim]
         && [P_label view.toggle_selection_dim {Dim unselected objects}]
         && [P_sub toggle_selection_dim]
         && [P_default selection_dim 0] && [P_default selection_dim_percent 30]
         && [P_has src/xschem.tcl {add checkbutton -label "Dim unselected objects" -variable selection_dim}]
         && [P_has src/xschem.tcl {add cascade -label "Dimming amount"}]}
}

# ---------------------------------------------------------------------- Highlight
startup_quiz::add nh-save {
  type mc  kind howto  topic {Net highlight}
  q   {You tuned colours and patterns in Tools > Net highlight styles... How do you keep
       them for the next session?}
  a   {{Press Save... and keep the offered file in ~/.xschem}
       {Press OK}
       {Press Apply}
       {Nothing to do: every change is saved as you make it}}
  ok  0
  why {Only Save... writes the styles to disk, and only the offered location,
       ~/.xschem/net_hilight_style, is loaded by itself at the next start. OK and Apply
       change the running session only.}
  proof {[P_body ::nhse_save {-initialfile net_hilight_style}]
         && [P_body ::load_net_hilight_conf {net_hilight_style}]}
}
startup_quiz::add nh-ants {
  type tf  kind shipped  topic {Net highlight}
  q   {A highlighted net can blink or show marching ants, and each highlight style has its
       own colour, width and dash pattern.}
  ok  true
  why {Tools > Net highlight styles... edits all of that with a live preview, with no rc
       file to write by hand.}
  proof {[P_proc ::net_hilight_style_editor] && [P_palette tools.net_hilight_style_editor]
         && [P_has src/xschem.tcl march_fwd]}
}
startup_quiz::add flylines {
  type tf  kind shipped  topic {Net highlight}
  q   {XSCHEM can draw dashed fly-lines from the net under the pointer to the places it is
       connected to by name only, with no wire between them.}
  ok  true
  why {Options > Show hover fly-lines (implicit connectivity). It is off by default.}
  proof {[P_has src/xschem.tcl {-label "Show hover fly-lines (implicit connectivity)"}]
         && [P_default flylines 0] && [P_file src/flyline.c]}
}

startup_quiz::add fly-freeze {
  type tf  kind upcoming  topic {Net highlight}
  q   {While hover fly-lines are showing, a key freezes them so that they stay on screen
       when the pointer moves away.}
  ok  false
  why {Fly-lines follow the pointer for now and go when it leaves the net. A key to pin
       them is planned.}
  proof {![info exists ::flylines_freeze] && ![info exists ::flylines_frozen]
         && ![regexp -nocase {fly} [P_text src/keybindings.csv][P_text src/actions.csv]]
         && ![P_has src/flyline.c fly_frozen]}
}

# ------------------------------------------------------------------------ Editing
startup_quiz::add fluid-grab {
  type tf  kind myth  topic {Editing}
  q   {You have to select a wire before you can drag its end.}
  ok  false
  why {With fluid editing, on by default, the first click on the end of a wire, or on a
       corner or edge of a rectangle, grabs it and you drag straight away. The switch is
       Options > Fluid editing (first-click tip/edge grab).}
  proof {[P_default fluid_editing 1]
         && [P_has src/xschem.tcl {-label "Fluid editing (first-click tip/edge grab)"}]}
}
# issue 2427: a drag from the terminal a selected wire ends on.
startup_quiz::add drag-selected-wire-from-its-terminal {
  type mc  kind howto  topic {Moving with the wires}
  q   {With the Cadence-style settings a wire is selected and you drag it from the terminal it
       ends on. What happens?}
  a   {{The wire moves, and a wire from the terminal keeps it connected}
       {The end of the wire comes off the terminal}
       {A new wire is begun from the terminal}}
  ok  0
  why {It is the drag you get from the middle of the wire. To take a wire off its terminals,
       hold Ctrl while you drag it (issue 2427).}
  proof {[P_has src/callback.c {!wire_endpoint_is_free(wire_n, which)) which = 0;}]}
}
startup_quiz::add fluid-refuse {
  type tf  kind shipped  topic {Editing}
  q   {If dragging connected objects would short two nets together or break a connection,
       XSCHEM refuses the move and leaves the schematic as it was.}
  ok  true
  why {On by default, with a line in the CIW saying why the move was refused. The escape
       hatch, should you ever need it, is the fluid_enforce_invariants variable.}
  proof {[P_default fluid_enforce_invariants 1] && [P_has src/move.c fluid_enforce_invariants]}
}
startup_quiz::add fluid-refused-case {
  type mc  kind howto  topic {Editing}
  q   {A move was refused ("would short/merge nets") and you think the refusal is wrong.
       How do you get something a developer can reproduce it with?}
  a   {{Help > Debug > Start FLUID trace, then make the move again: the CIW line names a
        folder that holds a test case}
       {Save the schematic under another name right after the refusal}
       {Set fluid_enforce_invariants to 0 and make the move again}}
  ok  0
  why {While the FLUID trace is on, a refused move, or a wire held in place, leaves a folder
       beside the trace log: the sheet before the move, the sheet the move would have made,
       the symbols, why.txt (which labels, pins and nets) and case.tcl, which makes the same
       move again in a fresh xschem. With the trace off, the refusal line says how to get one.}
  proof {[P_proc fluid_case::save] && [P_proc fluid_case::replay] && [P_sub fluid_trace]
         && [P_has src/move.c {to save a test case: Help > Debug > Start FLUID trace, then repeat the move}]
         && [P_has src/move.c {tcleval("catch {fluid_case::save} fluid_case_said");}]
         && [P_has src/xschem.tcl {"Start FLUID trace"}]}
}
startup_quiz::add move-refused-slanted-two-pieces {
  type mc  kind howto  topic {Moving with the wires}
  q   {You move a bus tap one grid across its bus with Edit > Move objects stretching attached
       wires, and the Command window says "move refused: a wire would be left slanted in two
       pieces". What does the sentence tell you to try?}
  a   {{Another distance near it, one that the tool has just tried and found to be made}
       {The same move once more: the second time it is made}
       {The move without its wires}}
  ok  0
  why {At that one place no straight wire keeps the nets as they are: both halves of the wire
       that runs through the pin would be left slanted, so the move is refused and the sheet
       stays as it was. The tool then tries the distances next to it and names one that is
       made with straight wires (two grids, as a rule). The move without its wires is no cure: it takes the pin off
       the wire and says nothing.}
  proof {[P_has src/move.c {move refused: a wire would be left slanted in two pieces, no straight one keeps the nets as they are }]
         && [P_has src/move.c {another distance (dx %g dy %g is made)}]
         && [P_has src/xschem.tcl {Move objects stretching attached wires}]}
}
startup_quiz::add rotate-in-place {
  type tf  kind shipped  topic {Editing}
  q   {Alt+R rotates the selection where it stands, and it also turns objects that are in
       the middle of being dragged.}
  ok  true
  why {Alt+F and Alt+V flip the same way, horizontally and vertically.}
  proof {[P_bind key 114 alt canvas edit.rotate_in_place] && [P_bind key 102 alt canvas edit.flip_in_place]
         && [P_bind key 118 alt canvas edit.flipv_in_place]}
}
startup_quiz::add pin-stubs {
  type mc  kind howto  topic {Editing}
  q   {You select an instance and press Space. What happens?}
  a   {{Each unconnected pin gets a short wire stub with a net label}
       {The instance is rotated by 90 degrees}
       {The view is centred on the instance}
       {The instance's properties open}}
  ok  0
  why {Space adds a stub and an outward net label to every unconnected pin of the selected
       instance, or to just the pins you selected. It is also Symbol > Add pin stubs + labels.}
  proof {[P_bind key 32 0 canvas edit.add_pin_stubs] && [P_label edit.add_pin_stubs {Add pin stubs + labels}]
         && [P_sub add_pin_stubs]}
}
startup_quiz::add hover-outline {
  type tf  kind shipped  topic {Editing}
  q   {Before you click, the object under the pointer gets a dashed outline, so you can see
       what the click would pick.}
  ok  true
  why {On by default. The variables hover_highlight and hover_highlight_color (yellow) in
       an rc file switch it off or recolour it. Where a crosshair stands for the pointer
       (the Cadence-style settings) the outline is on the object under the crosshair, which
       is the one the click picks.}
  proof {[P_default hover_highlight 1] && [P_default hover_highlight_color yellow]
         && [P_has src/callback.c {tclgetboolvar("hover_highlight")}]}
}

# ---------------------------------------------------------------------- Crosshair
startup_quiz::add crosshair-is-the-position {
  type tf  kind myth  topic {Crosshair}
  q   {With the small crosshair of the Cadence-style settings on the sheet, a click picks
       the object under the tip of the arrow pointer, not the one under the crosshair.}
  ok  false
  why {The crosshair is the position. The dashed hover outline, a click, a double click, the
       Alt click, Ctrl or Shift with the right button, the pick modes, the click after m or
       c and the handle you stretch all take what is under the crosshair, the pointer
       snapped to the grid. That holds when draw_crosshair is on and
       use_cursor_for_selection is set, or with the full-size crosshair. With no crosshair
       they read the pointer.}
  proof {[P_has src/callback.c {void action_pos(double *x, double *y)}]
         && [P_has src/callback.c {int action_follows_crosshair(void)}]
         && [P_default use_cursor_for_selection 0]}
}
startup_quiz::add crosshair-between-grid-points {
  type mc  kind howto  topic {Crosshair}
  q   {The crosshair stands for the pointer and jumps from grid point to grid point. A small
       object lies between two grid points, too far from both for a click. How do you
       select it?}
  a   {{Drag a selection rectangle around it, or make the snap finer}
       {Click with the tip of the arrow exactly on it}
       {Hold Alt and click it}
       {It cannot be selected while the crosshair is on}}
  ok  0
  why {A click takes what lies within the pick distance of the crosshair. The corners of a
       selection rectangle are the pointer's own, so a rectangle takes the object; a finer
       snap (Options > Half Snap Threshold) puts the crosshair on it.}
  proof {[P_has src/callback.c {a rectangle still takes an object that lies between two snap points}]
         && [P_has src/xschem.tcl {-label "Half Snap Threshold"}]}
}
# Issue 2224: the release of such a click asks the place its press asked.
startup_quiz::add click-keeps-clicked-object {
  type tf  kind shipped  topic {Crosshair}
  q   {Cadence-style keys, no crosshair drawn, several objects selected: a plain click with
       the tip of the arrow on one of them keeps that object selected alone.}
  ok  true
  why {The release of the click drops the others and keeps the clicked object, which it
       looks for where the press looked: under the arrow when no crosshair stands for the
       pointer, under the crosshair when one does. It used to look at the grid point nearest
       the arrow in both cases, so without a crosshair it could keep a neighbour, or leave
       the whole selection as it was.}
  proof {[P_has src/callback.c {action_pos() (issue 2224)}]
         && [P_has src/callback.c {int action_follows_crosshair(void)}]}
}

# Issue 1740. Asked where the connected drag is what a plain drag does (the Cadence
# profile) and fluid editing is on, which is where the answer holds.
startup_quiz::add wire-drag-junction {
  type tf  kind myth  topic {Wires}
  q   {A wire ends on the middle of another wire, with a solder dot where they meet. If you
       drag the first wire far enough to one side, the wire it ends on is pulled along.}
  ok  false
  why {The wire it ends on stays where it is, however far you drag: the dot slides along it
       and the dragged wire stretches or shrinks. A corner at the dragged wire's other end
       follows it. Options > Fluid editing switches this on; the Cadence profile has it on.}
  only  {[llength [info commands ::cadence::q_key]] > 0
         && [info exists ::fluid_editing] && $::fluid_editing}
  proof {[P_has src/move.c {static int fluid_place_wire_junctions(void)}]
         && [P_hasre src/move.c {tclgetboolvar\("fluid_editing"\)\) \{\n\s+fluid_place_wire_junctions\(\);}]
         && [P_has src/move.c {if(k == 0 && fluid_junction_placed(n)) break;}]
         && [P_has src/cadence_style_rc {set fluid_editing 1}]
         && [P_has tests/headless/test_wire_drag_junction_1740.tcl {B1 the bare T in four orientations}]}
}
# Issue 1741. Same gate as the question above.
startup_quiz::add wire-drag-escape {
  type tf  kind shipped  topic {Wires}
  q   {You start dragging a wire and press Escape before letting go. Afterwards only the wire
       you dragged is selected, not the wires that were attached to its ends.}
  ok  true
  why {The attached wires follow the drag but are not yours: Escape puts every wire back and
       leaves selected only what you had picked. The same holds after a finished drag.}
  only  {[llength [info commands ::cadence::q_key]] > 0
         && [info exists ::fluid_editing] && $::fluid_editing}
  proof {[P_order src/move.c {issue 1741: an aborted connected drag leaves only} {my_free(_ALLOC_ID_, &xctx->fluid_startsel_id);}]
         && [P_has src/move.c {if(fluid_was_dirty || abort_sel_changed) draw();}]
         && [P_has tests/headless/test_wire_drag_junction_1740.tcl {G7 click the bar's upper half, drag it, press Escape}]}
}
# Issue 2007.
startup_quiz::add undo-steps-a-wire-run {
  type mc  kind howto  topic {Wires}
  q   {You have pressed w and clicked three points: two pieces of wire are down and the wire
       still hangs on the pointer. You press u. What happens?}
  a   {{The last piece goes, and the wire in hand starts where that piece started}
       {The last piece goes, and the wire in hand still starts at its far end}
       {Both pieces go and the wire is given up}
       {The wire is given up and both pieces stay}}
  ok  0
  why {Inside a run of wire pieces u steps the run back one point, and U steps it forward
       again. When no piece of the run is left, the next u gives the wire up, as Escape does.}
  proof {[P_has src/actions.c {int wire_run_step(int redo)}]
         && [P_has src/scheduler.c {if(wire_run_step(redo)) return TCL_OK;}]}
}
startup_quiz::add undo-gives-up-a-wire-begun {
  type tf  kind shipped  topic {Wires}
  q   {You make an edit, press w and click once: the wire hangs on the pointer and nothing of
       it is put down yet. u now gives the wire up and leaves your edit alone.}
  ok  true
  why {u first lets go of what is under way and never takes back an edit you were not
       looking at. The next u takes the edit back. The same holds for m or c pressed with
       nothing selected, while the move or the copy waits for its click.}
  proof {[P_has src/scheduler.c {static int undo_gives_up_wire_or_waiting(void)}]
         && [P_has src/scheduler.c {if(!redo && undo_gives_up_wire_or_waiting()) return TCL_OK;}]
         && [P_has src/callback.c {void escape_gesture_keeping_selection(void) { escape_do(0, 0); }}]}
}

# ---------------------------------------------------------------- Lines and shapes
# Issue 2045.
startup_quiz::add undo-gives-up-a-shape-begun {
  type mc  kind howto  topic {Lines and shapes}
  q   {You make an edit, then begin a rectangle (r): one corner is fixed and the rectangle
       hangs on the pointer. You press u. What happens?}
  a   {{The rectangle is given up and your edit stays}
       {The rectangle is given up and your edit is taken back with it}
       {Your edit is taken back and the rectangle stays on the pointer}
       {The rectangle is put down as it stands}}
  ok  0
  why {u first lets go of what is under way: a rectangle, a polygon, an arc, a circle, a zoom
       box or a line (Shift+L) begun is given up and nothing else is taken back; the status
       line says so (Undo: in-progress shape abandoned, or line abandoned). The next u takes
       your edit. In a run of line pieces u steps back one point, as it does for a wire.}
  proof {[P_has src/scheduler.c {if(leave_shape_draw_for(redo ? "Redo" : "Undo") && redo == 0) return TCL_OK;}]
         && [P_has src/actions.c {static void line_run_note(int run_was}]
         && [P_has src/scheduler.c {(xctx->ui_state2 & (MENUSTARTWIRE | MENUSTARTSNAPWIRE | MENUSTARTLINE))}]
         && [P_has src/scheduler.c {char word[] = "Undo: in-progress line abandoned";}]
         && [P_has src/callback.c {"%s: in-progress shape abandoned"}]}
}
startup_quiz::add escape-move-then-polygon {
  type mc  kind howto  topic {Lines and shapes}
  q   {A device is selected. You press Shift+P and click three times (a polygon is begun),
       then m. What happens?}
  a   {{The polygon is given up, nothing of it is stored, and the device hangs on the pointer}
       {The device hangs on the pointer and the polygon stays begun: the next click adds a
        point}
       {The polygon is closed and stored, then the device hangs on the pointer}
       {Nothing: m is refused until the polygon is ended}}
  ok  0
  why {The status line and the Command window say Move: polygon given up. The key of a move
       or a copy gives a wire, a line or a shape begun up first, as the key of a drawing
       command gives a move up (issue 2259). Before, both were under way together: the
       finished shape was lost and Escape put the device down. Escape with a polygon begun
       and nothing on the pointer still closes and stores it (issue 2205).}
  proof {[P_has src/callback.c {int leave_draw_for_move(const char *what)}]
         && [P_has src/callback.c {"%s: polygon given up"}]
         && [P_has src/callback.c {leave_draw_for_move("Move");}]}
}
startup_quiz::add resting-command-is-not-in-progress {
  type mc  kind howto  topic {Lines and shapes}
  q   {You put a piece of line down (Shift+L, two clicks) and press Escape once: nothing hangs
       on the pointer, and the line command stays on for the next line. Then you press r.
       What does the status line say about the line?}
  a   {{Nothing: no line was in progress, and the rectangle command is on}
       {Rectangle: in-progress line abandoned}
       {Line command still on: press Escape first}}
  ok  0
  why {A command that only rests has nothing to lose: it goes off for the new command with
       no word, at r, Shift+P, a symbol, the Descend pick and the other commands. The same
       for the wire command after its double click, and for a command that only waits for
       its first click (w or Shift+L, no click made). A line or a wire that IS begun is
       still named: Rectangle: in-progress line abandoned (issue 2206).}
  proof {[P_has src/scheduler.c {static int wire_line_only_rests(void)}]
         && [P_has src/scheduler.c {rests = wire_line_only_rests(); /* issue 2206: read before the teardown too */}]
         && [P_has src/scheduler.c {return 1; /* it only waits for its first click */}]}
}
startup_quiz::add draw-key-gives-up-a-move {
  type mc  kind howto  topic {Lines and shapes}
  q   {A device hangs on the pointer after m. You press r to draw a rectangle. What happens
       to the device?}
  a   {{The move is given up: the device is back at its place, still selected, and the
        rectangle command is on}
       {It stays on the pointer while you draw, and the next click after the rectangle
        puts it down}
       {It is put down where the pointer is}
       {Nothing: r is refused until you press Escape}}
  ok  0
  why {The status line and the Command window say Rectangle: move given up, as Escape
       does. The same for Shift+P, the arc, the circle, w, Shift+L and the snap wire, from
       the keys, the menu and the toolbar, and for a copy under way (c). Before, the
       rectangle drawn with a device on the pointer was gone at the pointer's next step and
       Escape then put the device down (issue 2259).}
  proof {[P_has src/callback.c {"%s: %s given up, as Escape does"}]
         && [P_has src/callback.c {int leave_move_copy_for(const char *what)}]}
}
startup_quiz::add polygon-below-three-points {
  type mc  kind howto  topic {Lines and shapes}
  q   {You press Shift+P, click once and press Escape. What is stored on the sheet?}
  a   {{Nothing: a polygon of fewer than three points is not stored, and the status line
        says so}
       {A polygon of one point, which you cannot see}
       {A short line from the click to the pointer}
       {Nothing, and the polygon command stays on for the next click}}
  ok  0
  why {The status line says Polygon: fewer than three points, nothing is stored. No undo
       step is made and the title stays clean. What counts is the places the points lie on:
       with fewer than three, Escape, Return, a double click and a click on the first point
       all store nothing. Three places and more are closed and stored as before (issue
       2261).}
  proof {[P_has src/actions.c {"Polygon: fewer than three points, nothing is stored"}]
         && [P_has src/actions.c {# polygon given up: fewer than three points, nothing is stored}]}
}

# ---------------------------------------------------------------- Command options
# Issue 2390.
startup_quiz::add f3-options-of-the-command {
  type mc  kind howto  topic {Command options}
  q   {A wire is under way (w) and the next piece should be thick, a bus. Which key brings
       up the options of the wire command, without ending the wire?}
  a   {{F3: the Wire options form comes up and the keys stay with the sheet}
       {q: the property form of the piece on the pointer}
       {w a second time}
       {None: draw the piece, end the wire, then change the piece in its property form}}
  ok  0
  why {F3 (Command options in the palette) opens the options form of the drawing command
       that is on: thick and the corner style for a wire; thick and dashed for a line; with
       the fill for a rectangle, an arc, a circle, a polygon. A command starts on its options
       as they stand and shows no form until you ask. With no such command on, one sentence
       says so and the sheet is not touched (issue 2390).}
  proof {[P_bind key 65472 0 canvas tools.command_options]
         && [P_palette tools.command_options]
         && [P_label tools.command_options {Command options}]
         && [P_proc command_options_form] && [P_proc command_options_show]
         && [P_has src/scheduler.c {Tcl_SetResult(interp, (char *)command_active_name(), TCL_VOLATILE);}]}
}
startup_quiz::add f3-options-apply-from-the-next {
  type tf  kind myth  topic {Command options}
  q   {In the options form of a command (F3) you tick Thick while a run of wire pieces is
       under way. The pieces of the run that are on the sheet already turn thick too.}
  ok  false
  why {What you set holds from the next piece or shape on: what is drawn already is not
       touched, and the command goes on. The piece is saved as its property form would
       write it (bus=true, dash=5, fill=full). The options are remembered until you leave
       xschem; the next session starts plain, and no file of yours is written (issue 2390).}
  proof {[P_proc command_options_prop] && [P_proc command_option]
         && [P_has src/actions.c {opt = drawn_options("wire", optbuf, S(optbuf));}]
         && [P_has src/actions.c {drawn_options("rect", optbuf, S(optbuf));}]
         && [P_body command_options_prop {bus=true}]}
}

# ---------------------------------------------------------------- Labels and pins
startup_quiz::add wire-label {
  type mc  kind howto  topic {Labels and pins}
  q   {Which key opens the Add Wire Label form, where each click then drops the next label
       on a wire or a pin?}
  a   {{l} {w} {t} {p}}
  ok  0
  why {l opens Add Wire Label, also on the Symbol menu: type one or more names and click
       where each should go. w draws a wire, t places text and p places a symbol pin.}
  proof {[P_bind key 108 0 canvas edit.add_wire_label] && [P_bind key 112 0 canvas sym.place_symbol_pin]
         && [P_has src/xschem.tcl {-label "Insert wire" -command "xschem wire" -accelerator W}]
         && [P_has src/xschem.tcl {-label "Insert text" -command "xschem place_text" -accelerator T}]}
}
startup_quiz::add pin-rename {
  type tf  kind myth  topic {Labels and pins}
  q   {When you rename a schematic pin, the net labels that carried the old name keep it.}
  ok  false
  why {The labels in that schematic are renamed along with the pin. On by default; the
       switch is Symbol > Renaming a pin renames its net labels.}
  proof {[P_default pin_rename_propagate 1]
         && [P_has src/xschem.tcl {-label "Renaming a pin renames its net labels"}]}
}
# Issue 2046.
startup_quiz::add pin-names-stay-in-any-netlist-mode {
  type tf  kind myth  topic {Labels and pins}
  q   {On a symbol sheet the names of the pins are kept on the sheet only while Options >
       Netlist format / Symbol mode is set to Symbol global attrs: in another mode the first u
       takes them off.}
  ok  false
  why {The names of the pins stay on a symbol sheet through u and U in every netlist mode,
       with the undo kept on disk or in memory, and a pin you move takes its name along. A
       symbol sheet is one whose file is a .sym, or any sheet in the mode Symbol global attrs.}
  proof {[P_has src/actions.c {int symbol_sheet(void)}]
         && [P_has src/actions.c {if(!symbol_sheet()) return;  /* only while editing a symbol}]
         && [P_has src/xschem.tcl {-label "Symbol global attrs"}]
         && [P_has src/xschem.tcl {-label "Netlist format / Symbol mode"}]}
}

# Issue 2223: the outline goes to the pin a plain press would take.
startup_quiz::add hover-outline-on-pin {
  type tf  kind myth  topic {Labels and pins}
  q   {With pin selection on, the dashed hover outline never shows a pin: at a device's pin
       it stays on the device, or on the wire that ends there, though the click selects the
       pin.}
  ok  false
  why {Where a plain press would take a pin, the outline is a small dashed box about that
       pin: a click selects the pin and a drag begins a wire from it. When the device is
       already selected the press picks the device up, and the outline is on the device.
       Pin selection is Options > Enable pin selection (click a pin to select it); the
       Cadence-style settings switch it on.}
  proof {[P_has src/callback.c {static int hover_press_pin(double ax, double ay}]
         && [P_has src/draw.c {the pin a plain press would take (issue 2223}]
         && [P_has src/xschem.tcl {-label "Enable pin selection (click a pin to select it)"}]
         && [P_has src/cadence_style_rc {set en_pin_select 1}]}
}

# Issue 2420: clicks at one place go through the objects there.
startup_quiz::add clicks-go-through-objects {
  type tf  kind myth  topic {Pin selection}
  q   {With the Cadence-style settings, every click on a device's terminal selects the pin; to
       select the device you must click its body.}
  ok  false
  why {The first click there takes the pin. Click again, without a double click, and the next
       object there is taken: the pin, the device, the piece of wire, whatever else lies there,
       and round again. A drag and a double click are what they were. It is Options >
       `Clicks at one place go through the objects there`; the Cadence-style settings switch
       it on.}
  proof {[P_has src/xschem.tcl {-label "Clicks at one place go through the objects there"}]
         && [P_has src/cadence_style_rc {set click_cycles_objects 1}]
         && [P_default click_cycles_objects 0]
         && [P_has src/callback.c {static void click_cycle_release(int state, int mx, int my)}]}
}

# Issue 2305: a pin answers no further than one grid step from itself (ten units, or the
# sheet's snap step where that is larger).
startup_quiz::add pin-reach-one-grid-step {
  type tf  kind myth  topic {Pin selection}
  q   {With pin selection on and the sheet zoomed far out, a click on the middle of a small
       device (a resistor, a pass gate) selects one of its pins, because a pin answers a
       click anywhere within a fixed distance on the screen.}
  ok  false
  why {A pin answers a click within about 12 pixels of its point (times the display's
       scaling), but never from further than one snap step of the sheet: ten units, or
       your snap where that is coarser. A click inside the pin's own square always takes
       the pin. So at the default snap a click on the middle of a resistor takes the
       resistor, however far out you zoom. The dashed hover outline shows which a click
       will take.}
  proof {[P_has src/findnet.c {#define PIN_REACH_MAX 10.0}]
         && [P_has src/findnet.c {t = MINOR(t, MAJOR(tclgetcadsnap(), PIN_REACH_MAX));}]
         && [P_has src/xschem.h {#define CADWIREMINDIST 12.0}]
         && [P_has src/xschem.tcl {-label "Enable pin selection (click a pin to select it)"}]}
}

# Issue 2396: a device that lies wholly within its own pins' reach is taken by a click on its
# body; with nothing but pins selected a move or a copy takes nothing up and says so.
startup_quiz::add small-device-body-click {
  type mc  kind howto  topic {Pin selection}
  q   {Pin selection is on. A bus tap is one short line between its two pins, and each pin
       answers a click up to one snap step away. How do you select the tap itself with one
       click?}
  a   {{Click on its line, nearer the middle than either end}
       {It cannot be clicked: drag a rectangle round it}
       {Click on the wire beside one of its pins}}
  ok  0
  why {A device whose drawn body lies within reach of its own pins is taken by a click on
       its body, nearer the body's middle than the pin: at the stock snap a bus tap, a
       no-connect mark, a probe, a sheet pin drawn at half size; at snap 20 a ground
       too. Nearer the pin, and on the wire beside it, the click takes the pin. The dashed
       outline shows which. With only pins selected, m and c take nothing up and say so.}
  proof {[P_has src/findnet.c {int pin_yields_to_body(int i, int j, double rx, double ry)}]
         && [P_order src/findnet.c {int pin_yields_to_body(int i, int j, double rx, double ry)} {ps = inst_pin_scale(i);}]
         && [P_order src/findnet.c {ps = inst_pin_scale(i);} {reach = MAJOR(tclgetcadsnap(), PIN_REACH_MAX);}]
         && [P_has src/callback.c {static int press_takes_body(const Selected *psel, Selected *sel, int *already_selected)}]
         && [P_has src/move.c {Nothing taken up: only pins are selected}]
         && [P_file xschem_library/devices/bus_tap.sym] && [P_file xschem_library/devices/noconn.sym]
         && [P_file xschem_library/devices/ngspice_probe.sym] && [P_file xschem_library/devices/ipin.sym]
         && [P_file xschem_library/devices/gnd.sym]}
}

# Issue 2385: where a crosshair stands for the pointer a wire answers no further than a pin
# does: on the wire and one snap step beside it; zoomed far out, where a step is a pixel or
# two, from a third of the screen's pick distance.
startup_quiz::add crosshair-wire-one-snap-step {
  type mc  kind howto  topic {Crosshair}
  q   {The crosshair stands for the pointer (the Cadence-style settings). From how far
       beside a wire does a click select it?}
  a   {{From one snap step; zoomed far out, from a few pixels of the screen}
       {From the whole pick distance of the screen, as with the arrow}
       {Only from a click exactly on the wire}}
  ok  0
  why {With the crosshair every click is at a snap point, and a wire answers from one snap
       step (ten units, or your snap where that is coarser), as a pin does: a click on a
       transistor's body two steps from the wire on its base takes the transistor. Zoomed
       far out, where a step is a pixel or two, it answers from a third of the screen's
       pick distance, a few pixels. The dashed outline shows which.}
  proof {[P_has src/findnet.c {static double wire_pick_dist2(void)}]
         && [P_has src/findnet.c {t = MINOR(t, MAJOR(MAJOR(tclgetcadsnap(), PIN_REACH_MAX), t / WIRE_REACH_MIN_PART));}]
         && [P_has src/findnet.c {#define WIRE_REACH_MIN_PART 3.0}]
         && [P_has src/util.c {" -wire %.10g"}]}
}

# Issue 2330: where a plain press would begin a wire from a wire's end, the dashed hover
# outline is a box on that end.
startup_quiz::add hover-box-on-a-wire-corner {
  type tf  kind shipped  topic {Wires}
  q   {On a sheet you can edit, where two or more wires meet with no pin within reach, none of
       them selected and no wire tool resting armed, the dashed hover outline is a box on that
       point, not on a wire: a plain press there begins a new wire.}
  ok  true
  why {A plain press there begins a wire: a drag draws it; a click leaves it in hand in the
       Cadence-style settings (Escape gives it up) and takes nothing in the stock ones. No
       box where the press does something else: a pin within reach (the pin's box), a
       selected wire, the tool at rest after a double click, a read-only sheet, a free end
       with fluid editing on. To select a wire at a corner, click its middle.}
  proof {[P_has src/callback.c {static int hover_press_wire_end(const Selected *obj, Selected *esel)}]
         && [P_has src/callback.c {press_wire_end(&sel, state, intuitive, NULL)}]
         && [P_has src/draw.c {case WIRE_END:}]
         && [P_has src/xschem.h {#define WIRE_END 256}]}
}
startup_quiz::add pins-size-keys {
  type mc  kind howto  topic {Labels and pins}
  q   {On a large sheet the input, output and inout pins are too small to read. How do you
       make every pin of the sheet 10 per cent bigger, body and name together?}
  a   {{Ctrl+Up in the Cadence-style settings, or the command xschem pins_size bigger}
       {Ctrl+Plus with nothing selected}
       {Alt+Up}
       {Zoom in: a pin has one size}}
  ok  0
  why {Ctrl+Up makes every pin of the sheet 10 per cent bigger and Ctrl+Down smaller, about
       the pin's connection point: the wires stay on the pins and the netlist is the same.
       The size is kept on each pin as pin_scale=<factor>; xschem pins_size 1 gives the
       stock size back. In the stock settings the two chords pan the sheet. Ctrl+Plus
       grows the text of what is selected; Alt+Up doubles the snap.}
  proof {[P_sub pins_size] && [P_has src/callback.c {"edit.pins_bigger",  NULL, "xschem pins_size bigger"}]
         && [P_has src/cadence_style_rc {xschem bind key 65362 ctrl canvas edit.pins_bigger}]
         && [P_has src/cadence_style_rc {xschem bind key 65364 ctrl canvas edit.pins_smaller}]
         && [P_has src/cadence_style_rc {xschem bind key 43    ctrl canvas edit.text_grow}]
         && [P_has src/cadence_style_rc {xschem bind key 65362 alt canvas view.snap_double}]}
}

# ---------------------------------------------------------------------- Hierarchy
startup_quiz::add view-toggle {
  type mc  kind howto  topic {Hierarchy}
  q   {Which chord switches between a cell's schematic and its symbol?}
  a   {{Alt+2} {Alt+S} {Ctrl+Tab} {Shift+E}}
  ok  0
  why {Alt+2 opens the other view of the current cell; the command palette has it as Toggle
       schematic/symbol view.}
  proof {[P_bind key 50 alt canvas view.toggle_view_type] && [P_palette view.toggle_view_type]
         && [llength [lsearch -all -glob [xschem bindings dump] {* view.toggle_view_type*}]] == 1}
}
startup_quiz::add descend-dialog {
  type tf  kind shipped  topic {Hierarchy}
  q   {When you press e on an instance, you can choose which view to open, read only or
       editable, and whether it opens here, in a new window or in a new tab.}
  ok  true
  why {The Descend dialog asks all three. Edit > Push schematic opens the same dialog.}
  proof {[P_proc ::hi_descend] && [P_has src/xschem.tcl {if {![info exists hi_descend_key]} { set hi_descend_key e }}]
         && [P_has src/xschem.tcl {-text "Read only" -variable ::hi_descend_dlg_mode}]
         && [P_has src/xschem.tcl {$w.dest.tab -text "New tab"}]
         && [P_has src/xschem.tcl {$w.dest.win -text "New window"}]}
}
startup_quiz::add make-editable {
  type mc  kind howto  topic {Hierarchy}
  q   {A schematic opened read only. How do you start editing it?}
  a   {{Edit > Make Editable}
       {File > Unlock}
       {Options > Read only}
       {Press Ctrl+E}}
  ok  0
  why {Edit > Make Editable switches the window to editing; the same entry reads Make Read
       Only while the window is editable. Ctrl+E goes back up one level of the hierarchy.}
  proof {[P_has src/xschem.tcl {"Make Editable" : "Make Read Only"}] && [P_proc ::toggle_readonly]
         && ![P_has src/xschem.tcl {-label "Unlock"}] && ![P_has src/xschem.tcl {-label "Read only"}]
         && [P_has src/actions.csv {edit.pop,command,edit,Pop,Ctrl+E,xschem go_back}]}
}
# Issue 1916.
startup_quiz::add hier-round-trip-keeps-view {
  type tf  kind shipped  topic {Hierarchy}
  q   {After Netlist and Run started while the schematic window shows the inside of a block,
       the window is back on that sheet at the zoom you had, with the same objects selected.}
  ok  true
  why {The netlist is made from the top test bench, so the window goes up and comes
       back down. Since issue 1916 it comes back with your zoom, origin and selection, for
       Netlist > Recreate and the Convergence Aids highlight too. A hierarchical PDF print
       and xschem list_hierarchy keep them too, also in the highlight and deselect
       modes; a move, a copy, a placement or a paste under way they give up first.}
  proof {[P_proc ::ase::design_trip_home] && [P_body ::ase::with_design_current {ase::design_trip_home $entrysch $entrypath $view $parked}]
         && [P_body ::ase::design_trip_home {xschem selection_unpark $parked}] && [P_sub selection_park]
         && [P_has src/spice_netlist.c {hier_win_back(win, what & 1);}]}
}
# Issue 1935.
startup_quiz::add ase-netlist-in-block-sees-unsaved-bench {
  type tf  kind shipped  topic {Hierarchy}
  q   {You delete a source on the test bench, do not save, go down into a block and press
       Netlist and Run in the ASE-L window. The simulation is of the bench without that
       source.}
  ok  true
  why {The netlist is made from the test bench as the window holds it, unsaved edits
       included, and when you go back up the bench is as you left it, with its * in the
       title. Before issue 1935 the saved bench was simulated and the edit was left only
       in the autosave file beside the cell. With the autosave backup switched off
       (set autosave_backup 0) ASE-L refuses, and says to switch it on again first.}
  proof {[P_proc ::ase::unsaved_on_the_way]
         && [P_body ::ase::with_design_current {[ase::unsaved_on_the_way $lev $cur]}]
         && [P_body ::ase::with_design_current {if {!$carry && $heldsheet eq {}}}]
         && [P_body ::ase::hier_ascend_to {xschem go_back 0}]
         && [P_has src/scheduler.c {!strcmp(argv[2], "unsaved_levels")}]}
}
# Issue 1936.
startup_quiz::add walk-keeps-unsaved-edit {
  type tf  kind shipped  topic {Files}
  q   {With an edit you have not saved on a sheet, Simulation > Graphs > Create device OP
       .save file (or traversal typed at the prompt) leaves the edit on the sheet, with the
       * of unsaved changes still in the title.}
  ok  true
  why {These commands go down into every block of the sheet and back. Since issue 1936
       the sheet keeps your unsaved edits and its *, Undo still takes them back, and Save
       writes them. When no autosave file holds the edits (the autosave backup is
       switched off: set autosave_backup 0) the command refuses before it starts and says
       to save the sheet first.}
  proof {[P_proc ::quiet_walk_refusal]
         && [P_body ::quiet_walk_refusal {xschem get unsaved_levels}]
         && [P_body ::quiet_walk_keep {set ::descend_readonly 0}]
         && [P_body ::quiet_walk_back {xschem load_backup $sheet 0}]
         && [P_body ::traversal {quiet_walk_refusal}]
         && [P_body ::op_annot::save_cards {quiet_walk_refusal}]}
}
# Issue 1938.
startup_quiz::add ase-op-cards-on-edited-bench {
  type tf  kind shipped  topic {Operating point}
  q   {With an edit you have not saved on the test bench, Netlist and Run still saves the
       device operating-point parameters (gm, gds, vth and the others) of that run.}
  ok  true
  why {Since issue 1938 the netlist of a bench with unsaved edits has its device OP save
       cards. Collecting them goes down into every block and back, keeps your edit and
       does not touch a block you never edited. Only when no autosave file holds the
       edit (set autosave_backup 0) the netlist is written without the cards, and the
       Command window says to save the sheet with File > Save and netlist again.}
  proof {![P_body ::ase::op_cards_capture {if {[ase::design_is_dirty]}}]
         && [P_body ::ase::op_cards_capture {catch {::op_annot::save_cards} block}]
         && [P_body ::ase::op_cards_capture {quiet_walk_sentence}]
         && [P_body ::op_annot::save_cards {quiet_walk_refusal}]
         && [P_proc ::op_annot::switch_back]
         && [P_body ::quiet_walk_back {op_annot::switch_back}]}
}
startup_quiz::add netlist-keeps-selection {
  type tf  kind myth  topic {Hierarchy}
  q   {Making a netlist (the Netlist button, the n key, Shift-N, Netlist and Run) unselects
       everything on the schematic.}
  ok  false
  why {It did. Since issue 1923 the same objects are selected before and after a netlist,
       in all five formats, hierarchical or of the current sheet only, also when it fails,
       in the highlight and deselect modes, and behind ASE-L's Netlist and Run. The one case
       left: a hierarchical netlist asked while a move, a copy, a placement, a drawing, a
       selection box or a zoom box is under way ends it and unselects: finish that first.}
  proof {[P_has src/scheduler.c {sel_kept = netlist_sel_keep();}] && [P_has src/scheduler.c {netlist_sel_back(sel_kept);}]
         && [P_has src/callback.c {netlist_sel_back(sel_kept);}] && [P_has src/spice_netlist.c {void netlist_sel_back(void *kept)}]
         && [P_has src/spice_netlist.c {if(hier_gesture_under_way()) return NULL;}]
         && [P_has src/spice_netlist.c {~(SELECTION | MENUSTART | NET_HILIGHT | NET_UNHILIGHT | DESEL_MODE)) != 0;}]
         && [P_order src/ase.tcl {catch {set selkept [::op_annot::sel_keep]}} {catch {::op_annot::sel_back $selkept}}]
         && [P_order src/op_annot.tcl {set selkept [::op_annot::sel_keep]} {::op_annot::sel_back $selkept}]}
}

# --------------------------------------------------------------- Windows and tabs
startup_quiz::add tab-detach {
  type tf  kind shipped  topic {Windows and tabs}
  q   {A schematic tab can be pulled out into a window of its own.}
  ok  true
  why {Right-click the tab and choose Detach to window. The first, main schematic stays
       where it is.}
  proof {[P_has src/xschem.tcl {-text {Detach to window}}] && [P_has src/xinit.c detach_tab]}
}
# issue 2422: the close of the main window's first tab beside a detached one.
startup_quiz::add first-tab-close-leaves-detached-window {
  type tf  kind myth  topic {A tab's menu}
  q   {You detached a tab into a window of its own. When you now close the first tab of the
       main window, the detached window goes and its sheet comes back into the main window.}
  ok  false
  why {The detached window stays where it is with its sheet and its unsaved edits. The main
       window shows the next tab it still holds; when it holds none it shows an empty sheet,
       and its close button then does not end xschem: File > Quit Xschem does (issue 2422).}
  proof {[P_has src/xinit.c {WITH TABS ONLY A TAB OF THE MAIN WINDOW IS SWAPPABLE}]
         && [P_has src/scheduler.c {closewindow && !other_schematic_open()}]
         && [P_body ::main_window_close {The main window stays, empty: other windows are open}]}
}
startup_quiz::add tabs-off {
  type mc  kind howto  topic {Windows and tabs}
  q   {You would rather have every schematic in a window of its own than in a tab. You:}
  a   {{Untick View > Tabbed interface}
       {Untick Options > Tabbed interface}
       {Start XSCHEM with --no_tabs}
       {Set open_in_new_window to 1 in your rc file}}
  ok  0
  why {View > Tabbed interface, or 'set tabbed_interface 0' in an rc file. Change it while
       only one schematic is open. open_in_new_window only stops File > Open from replacing
       what you have; with tabs on, the new one is still a tab.}
  proof {[P_has src/xschem.tcl {menubar.view add checkbutton -label "Tabbed interface" -variable tabbed_interface}]
         && [P_default tabbed_interface 1] && ![P_has src/options.c no_tabs]
         && [P_default open_in_new_window 0]}
}
# Issue 1954.
startup_quiz::add already-open-sees-above {
  type tf  kind shipped  topic {Windows and tabs}
  q   {You went down from a test bench into a block and now open the bench once more, in
       another tab. XSCHEM asks first, because the bench is already open in the tab you
       went down from.}
  ok  true
  why {The Already open box sees a sheet a window went down from, not only the sheet it
       shows, and it is asked from the same window too (issue 1954). Two windows on one
       sheet do not keep their unsaved edits apart, so edit the sheet in one of them only.
       OK opens it all the same, Cancel opens nothing. You are asked at a menu entry, a key
       or a dialog; a script that calls the open command itself is not asked there.}
  proof {[P_proc already_open_question] && [P_body already_open_by_hand {hand_door_in}]
         && [P_proc by_hand] && [P_body ::menu_action_logged {by_hand}]
         && [P_has src/xinit.c {int already_open_box(}]
         && [P_body already_open_words {went down from it into a block}]
         && [P_has src/xinit.c {int sheet_open_where(}]}
}
# Issue 1961.
startup_quiz::add block-beside-bench-asks {
  type tf  kind myth  topic {Key bindings}
  q   {With a block selected on a test bench, File > Open selected schematic in new window
       opens the block in a new tab at once and asks nothing.}
  ok  false
  why {It asks first, with the Already open box (issue 1961). So do New tab and New window
       of the Descend form (the key e) and, with the Cadence-style keys, Ctrl-Shift-x. The new
       tab holds the bench above the block, and two tabs on one sheet do not keep their
       unsaved edits apart. OK opens the tab all the same; Cancel opens nothing. A script
       that calls the command itself is not asked.}
  proof {[P_proc already_open_beside_ask] && [P_body open_sub_schematic {already_open_beside_ask}]
         && [P_body hi_descend_newwin {already_open_beside_ask}]
         && [P_body already_open_beside_ask {already_open_by_hand}]
         && [P_body hi_descend_keybind_script {by_hand {hi_descend}}]
         && [P_body hi_descend_pick_done {by_hand}]
         && [P_has src/cadence_style_rc {by_hand {cadence::descend_into_inst_newwin_ro}}]
         && [P_label file.open_sub_sch {Open selected schematic in new window}]}
}
# Issue 1962.
startup_quiz::add op-values-marked-after-edit {
  type tf  kind shipped  topic {Operating point}
  q   {After Netlist and Run with Operating Point info ticked you delete a source and do
       not run again. The values of the run stay on the sheet, and a line at the top left
       of the sheet says that they are of the run before an edit.}
  ok  true
  why {The line reads: Values of the run before an edit. Netlist and Run draws the new
       ones (issue 1962). It is there while the devices and wires of the sheet are not those
       of the netlist the values come from, also after an edit made while the simulation
       ran. An undo back, a reload or the next Netlist and Run take it away; a save and a
       Run of the old netlist do not. The SVG and PDF prints carry it too.}
  proof {[P_has src/actions.c {int op_values_old(void)}]
         && [P_has src/actions.c {Values of the run before an edit. Netlist and Run draws the new ones.}]
         && [P_has src/draw.c {op_values_mark_draw();}]
         && [P_has src/save.c {op_values_note();}]
         && [P_has src/scheduler.c {op_values_netlisted();}]
         && [P_has src/svgdraw.c {op_values_mark_text()}]
         && [P_has src/psprint.c {op_values_mark_text()}]}
}
startup_quiz::add window-saved-place-inside-screen {
  type tf  kind shipped  topic {Windows and tabs}
  q   {A window whose remembered place lies past the edge of the screen you are on now
       (it was saved on a larger one) opens inside the screen, at the size it had where
       the screen can hold that size.}
  ok  true
  why {The place a schematic window, a Waveform Viewer or the Calculator had last time is
       given back while it is inside the screen, or a few pixels past an edge (a maximised
       window is saved so). One that would stick out further is brought in, clear of the
       task bar. The size is kept, except for the main window where the screen cannot
       hold it: that one is cut to the screen when XSCHEM starts.}
  proof {[P_proc ::geom_inside_screen] && [P_body ::set_geom {geom_inside_screen $win $geom}]
         && [P_body ::calc::restore_layout_body {geom_inside_screen .calc $geom}]
         && [P_body ::screen_tolerance {return 16}] && [P_body ::geom_inside_screen {screen_tolerance}]
         && [P_body ::screen_usual {taskbar { return 48 }}]}
}
startup_quiz::add form-by-pointer-inside-screen {
  type tf  kind myth  topic {Windows and tabs}
  q   {Edit Properties opens by the pointer, so with the pointer near the right or the
       lower edge of the screen its OK button ends up off the screen.}
  ok  false
  why {The form still opens by the pointer, but where it would pass an edge of the screen
       it is moved back just far enough for the whole form, OK included, to be in view.
       The forms for a pin, a text, a wire and the other shapes do the same.}
  proof {[P_proc ::place_inside_screen]
         && [P_body ::slickprop::edit_form {place_inside_screen .dialog}]
         && [P_body ::schpin::edit_form {place_inside_screen .dialog}]
         && [P_body ::text_line_slick {place_inside_screen .dialog}]}
}
startup_quiz::add window-brought-inside-keeps-saved-place {
  type mc  kind howto  topic {Windows and tabs}
  q   {On the small screen of a laptop a schematic window was brought inside the screen.
       What happens to the place you saved for it on the large screen at your desk?}
  a   {{It is kept, until you move or resize the window yourself}
       {It is replaced at once by the place on the small screen}
       {The file of window places is deleted and every window starts at its default}
       {It is kept only if you start XSCHEM with a geometry on the command line}}
  ok  0
  why {A window that XSCHEM itself brought inside does not overwrite the place it was
       saved at: back at the large screen it opens where it used to. Once you move or
       resize it, the new place is what is remembered.}
  proof {[P_body ::store_geom {geom_brought_inside($win)}]
         && [P_body ::set_geom {set ::geom_brought_inside($win) [list $_saved $geom [wm geometry $win]]}]}
}
startup_quiz::add info-window-leaves-keyboard-where-it-was {
  type tf  kind shipped  topic {Netlist names and notes}
  q   {You press the netlist key on a sheet with a loose wire and the ERC's Info window
       comes up. The next key you type still goes to the sheet.}
  ok  true
  why {The Info window comes up as before, and the keyboard stays where it was: on the
       sheet, or on the Command window's line when the netlist was typed there. Click in
       the Info window when you want to copy from it or to close it with Escape. Before,
       the window manager gave the new window the keyboard: a letter meant for the sheet
       did nothing there, and Escape closed the Info window.}
  proof {[P_body ::show_infotext {::ase::ui::kbd_back $kw_ {} 0 0 [list .infotext]}]
         && [P_proc ::ase::ui::kbd_back]}
}
startup_quiz::add main-window-larger-than-screen-is-cut {
  type tf  kind myth  topic {Starting up}
  q   {The main window was saved 1040 lines high on the large screen at your desk. Started
       on a laptop screen of 768 lines it comes back 1040 lines high, with its status line
       below the screen's edge.}
  ok  false
  why {A main window that the screen you are on cannot hold is cut to the screen when
       XSCHEM starts, with room for a task bar below it, so the status line at its foot is
       in view. The file of window places keeps the size you saved: back at the large
       screen the large window is there again, until you resize the window yourself.}
  proof {[P_proc ::geom_cut_to_screen] && [P_body ::set_geom {geom_cut_to_screen $win $geom}]
         && [P_body ::set_geom {if {$win eq {.}}}]}
}

# ------------------------------------------------------------------ Forms in view
startup_quiz::add form-frame-counted-at-screen-edge {
  type tf  kind shipped  topic {Forms in view}
  q   {Edit Properties opened with the pointer low on the screen comes up with OK, Apply
       and Cancel whole, also where only its frame would pass the lower edge of the screen.}
  ok  true
  why {A form that opens by the pointer is moved up just far enough when it would pass an
       edge, and what the window manager draws round it (the title bar, the border) counts
       as part of it. A form that fits stays where the pointer put it, and the next form of
       the session opens where you left the last one.}
  proof {[P_proc ::screen_frame_drawn] && [P_body ::geom_inside_screen {screen_frame_drawn $win}]}
}
startup_quiz::add form-smallest-size-keeps-buttons {
  type tf  kind myth  topic {Forms in view}
  q   {The Edit Properties form can be dragged so short that its OK, Apply and Cancel
       buttons are no longer drawn.}
  ok  false
  why {The form has a smallest size. Dragged short, its list of fields gives way and
       scrolls, down to two rows; there the form stops, with Prev, Next, OK, Apply and
       Cancel whole.}
  proof {[P_proc ::slickprop::min_size] && [P_body ::slickprop::edit_form {slickprop::min_size}]
         && [P_body ::slickprop::min_size {wm minsize .dialog}]}
}
startup_quiz::add info-window-dismiss-in-view {
  type tf  kind myth  topic {Forms in view}
  q   {On a small screen (1366x768) the Info window that comes up with the netlister's
       remarks has its Dismiss button below the screen.}
  ok  false
  why {Each time the Info window comes up it is kept inside the screen: moved up just far
       enough for Dismiss to be in view. A place you left it at that fits is kept, and its
       size is never changed. After a click in it, Escape closes it too.}
  proof {[P_proc ::infowindow_inside] && [P_body ::infowindow {after idle {catch infowindow_inside}}]
         && [P_body ::infowindow_inside {geom_inside_screen $z}]}
}
# Issue 2202.
startup_quiz::add propform-prev-next-foot-stays {
  type tf  kind shipped  topic {Forms in view}
  q   {Edit Properties opened low on the screen: Next onto a device whose form has more rows
       makes the form taller upwards, and Prev, Next, OK, Apply and Cancel stay where they
       were.}
  ok  true
  why {Another device can have more rows above the fields (Library, Cell and View where the
       first had Symbol). Where growing down would take the form's foot into the strip kept
       free for a task bar, the form moves up by what it gained; elsewhere it grows down as
       ever. Its smallest size is read again, so dragged short it keeps its buttons whole.
       The same after a master change in the form or a press on another device.}
  proof {[P_body ::slickprop::nav {catch {slickprop::fit_again $h0}}]
         && [P_body ::slickprop::on_identity_changed {catch {slickprop::fit_again $h0}}]
         && [P_body ::slickprop::on_selection_changed {catch {slickprop::fit_again $h0}}]
         && [P_body ::slickprop::fit_again {[screen_usual taskbar]}]}
}
# Issue 2203.
startup_quiz::add propform-field-area-follows-screen {
  type tf  kind myth  topic {Forms in view}
  q   {On a screen 600 pixels high, Edit Properties of a symbol with 30 attributes comes up
       with OK, Apply and Cancel below the screen.}
  ok  false
  why {The list of fields takes the height the screen leaves beside the rest of the form,
       and scrolls: the buttons are in view and the last field is reached with the wheel or
       the scrollbar. On a screen that holds the form nothing changes. A question box (Yes,
       No) now has a smallest size too: dragged short it stops with its buttons whole.}
  proof {[P_body ::slickprop::edit_form {set ih [slickprop::fields_room $ih]}]
         && [P_body ::slickprop::fields_room {screen_room .dialog}]
         && [P_body ::alert_ {catch {dialog_minsize_floor .alert}}]}
}

# -------------------------------------------------------------------------- Files
startup_quiz::add autosave {
  type tf  kind myth  topic {Files}
  q   {If a session ends without saving, the edits made since the last save are gone.}
  ok  false
  why {Each edit is written to a backup beside the cell, and the next time you open the
       cell XSCHEM asks 'Recover unsaved changes?' when a newer backup is there. On by
       default (autosave_backup).}
  proof {[P_default autosave_backup 1] && [P_proc ::xschem_recover_backup]
         && [P_has src/xschem.tcl {-title {Recover unsaved changes?}}] && [P_sub backup]}
}
# Issue 1951.
startup_quiz::add earlier-work-question-not-given-up {
  type tf  kind myth  topic {Earlier unsaved work}
  q   {XSCHEM starts on a sheet that has unsaved work of an earlier session beside it, and its
       window stays minimized for a minute. The question 'Recover unsaved changes?' is then
       given up for this start.}
  ok  false
  why {False since issue 2290. While such a file is there the question is not given up: it
       comes as soon as the window is on screen, no other dialog is up and nothing is in
       hand (a selection alone does not hold it off). The tip of the day waits for it. Before,
       it was tried for ten seconds and then dropped with no word.}
  proof {[P_proc ::backup_offer_launch_left]
         && [P_body ::backup_offer_launch_show {after 1000 [list backup_offer_launch_show $n]}]
         && [P_body ::backup_offer_launch_show {& ~8}]}
}
startup_quiz::add earlier-work-kept-aside {
  type mc  kind howto  topic {Earlier unsaved work}
  q   {An earlier session left unsaved work beside tb.sch (the file tb~.sch) and you were never
       asked about it (a script opened the sheet). Your first edit writes this session's sheet
       into tb~.sch. Where is the earlier work?}
  a   {{In a file tb_unsaved_<date>_<time>.sch beside the sheet; File > Open in new window shows it}
       {Gone: the first edit replaces it}
       {In the undo list: press u}
       {In /tmp, in the emergency-save folder}}
  ok  0
  why {Since issue 2291 the earlier file is copied first, beside the cell, under the cell's name
       with _unsaved_ and that file's own date and time, and the status line says so. Open it
       with File > Open in new window: it opens beside your sheet and asks nothing. Nothing
       removes it but you. After you answered the question (Cancel says so in its box) the
       first edit replaces the file, as before.}
  proof {[P_has src/save.c {"_unsaved_%s%s"}] && [P_proc ::autosave_aside_say] && [P_sub backup]
         && [P_body ::xschem_recover_backup {xschem backup answered}]
         && [P_body ::autosave_aside_short {(File > Open in new window)}]}
}
startup_quiz::add save-keeps-earlier-work-aside {
  type mc  kind howto  topic {Earlier unsaved work}
  q   {The autosave is switched off. An earlier session left unsaved work beside tb.sch (the
       file tb~.sch, newer than the sheet's file) and you were never asked about it. You edit
       the sheet and press File > Save. What happens to the earlier work?}
  a   {{It is kept first as tb_unsaved_<date>_<time>.sch beside the sheet, and the save says so}
       {It is gone: a save removes the autosave file}
       {The save is refused until you move tb~.sch away}
       {It stays in tb~.sch for good}}
  ok  0
  why {Since issue 2300 a save does not remove, unseen, an autosave file newer than the sheet's
       file that this window did not write and was never asked about: it keeps that work
       aside first, as the first edit does with the autosave on, and one sentence says where.
       The same holds for the file of a second xschem that has the sheet open: each keeps
       the other's work aside every time it finds it, at an edit and at a save.}
  proof {[P_has src/save.c {save_backup_done(&bklook);}] && [P_proc ::autosave_left_say]
         && [P_body ::autosave_aside_words {this save removed}]}
}
startup_quiz::add descend-refused-autosave-off {
  type tf  kind shipped  topic {Files}
  q   {With the autosave backup switched off (set autosave_backup 0), Ctrl-x or e on a sheet
       that has unsaved edits does not go down into the block.}
  ok  true
  why {Going down throws the sheet away and the way back up reads it again; unsaved edits
       come back from the autosave file beside the cell, and with the autosave off there is
       none. So the way down is refused, and the status line and the Command window name the
       two ways out: File > Save, or set autosave_backup 1. Before issue 1951 the editor went
       down and the edit was gone on the way back.}
  proof {[P_has src/save.c {int descend_carry_check(const char *verb)}]
         && [P_has src/save.c {code = "unsaved-not-carried";}]
         && [P_has src/save.c {code = "foreign-autosave-file";}]
         && [P_has src/actions.c {!descend_carry_check("Descend")}]
         && [P_has src/actions.c {!load_backup_mine(filename, set_title)}]
         && [P_default autosave_backup 1]}
}
# Issue 1952.
startup_quiz::add descend-checks-autosave-write {
  type tf  kind myth  topic {Files}
  q   {When the autosave file of a sheet cannot be written (a read-only file, for instance),
       going down into a block and back quietly brings back an older sheet.}
  ok  false
  why {Since issue 1952 the way down writes the autosave file afresh and checks the write.
       When it fails the editor stays on the sheet, with the edits and the * in the title,
       and says so: the status line names the way out (File > Save first) and the Command
       window holds the whole sentence. The editor remembers that the sheet is ahead of its
       file (xschem get backup_ahead).}
  proof {[P_has src/save.c {code = "autosave-write-failed";}]
         && [P_has src/save.c {if(write_backup_leaving()) return 1;}]
         && [P_has src/scheduler.c {!strcmp(argv[2], "backup_ahead")}]
         && [P_has src/actions.c {if(!write_backup()) xctx->backup_ahead = 1;}]}
}
# Issue 1956.
startup_quiz::add in-hand-not-written-at-way-down {
  type tf  kind shipped  topic {Autosave}
  q   {A symbol that still hangs on the pointer when you press e to go down into a block is
       gone when you come back up: it is not left on the sheet as if you had put it down.}
  ok  true
  why {The way down writes the sheet's autosave file, so that the way back up cannot lose an
       unsaved edit. It leaves out what you have not put down yet: a new symbol, text or pin,
       or a copy after Ctrl-v. Whatever was on the sheet before is written, also when it is
       selected. A block you CUT from the sheet is written too: it lives only in its paste,
       and comes back put down.}
  proof {[P_has src/save.c {int write_backup_leaving(void)}]
         && [P_has src/save.c {if(write_backup_leaving()) return 1;}]
         && [P_has src/save.c {static int skip_in_hand(unsigned short type, unsigned int id)}]
         && [P_has src/save.c {if(!xctx->preview_new_valid) return;}]
         && [P_has src/select.c {void placement_creates(void)}]
         && [P_has src/scheduler.c {write_backup_leaving() ? "1" : "0"}]}
}
startup_quiz::add descend-refusal-said-once {
  type tf  kind myth  topic {Autosave}
  q   {When the way down from a sheet with unsaved edits is refused in the Descend dialog, the
       Command window gives the reason twice: the sentence, and under it a line that starts
       with hi_descend.}
  ok  false
  why {The refusal is said once, in the sentence that names the ways out (File > Save, or
       set autosave_backup 1). The line 'hi_descend: cannot descend into x1 (...)' is kept
       only for the few refusals that have no sentence of their own, such as the deepest
       level reached.}
  proof {[P_proc ::descend_refusal_said]
         && [P_body ::hi_descend_finish {if {![descend_refusal_said $why]}}]}
}
# Issue 1957.
startup_quiz::add ase-way-home-asked {
  type tf  kind shipped  topic {Autosave}
  q   {ASE-L's Netlist, pressed from inside a block while the bench above has unsaved edits
       whose autosave file cannot be written, leaves the window on the bench and says why.}
  ok  true
  why {For the netlist ASE-L goes up to the bench and comes back down by itself. The way back
       down is asked as your own Ctrl-x is: a sheet whose autosave file does not hold its
       edits is not left. The window stays on the bench, with the edit and its * in the title,
       and ASE-L names the way out (File > Save, or make the file writable). The netlist is
       written all the same, and Netlist and Run goes on from it.}
  proof {[P_proc ::ase::hier_left_above_msg] && [P_proc ::ase::ui::left_above_said]
         && [P_body ::ase::hier_redescend {xschem descend -fallback -inst $n $form}]
         && [P_body ::ase::with_design_current {if {!$back} { catch {xschem set readonly $ro} }}]
         && [P_has src/save.c {if(xctx->readonly && !file_writable(bak))}]}
}
# Issue 1982.
startup_quiz::add descend-missing-schematic-stays {
  type tf  kind shipped  topic {Status line}
  q   {Pressing e on a block whose schematic file is missing leaves the window on the sheet
       you were on, and the status line says what to do.}
  ok  true
  why {Nothing is opened: no empty sheet one level down and no box. The status line gives the
       way out first (save a new sheet under the missing name, or set the block's schematic
       attribute with q), and the Command window has the whole sentence with the block and the
       file. A device that is not a block and a block whose symbol is not found say a sentence
       of their own the same way.}
  proof {[P_has src/actions.c {static int descend_no_sch_file(int n, const char *symname, const char *filename)}]
         && [P_has src/actions.c {if(fallback && descend_no_sch_file(n, symname, filename)) return 0;}]
         && [P_proc ::descend_refusal_sentence]
         && [P_body ::hi_descend_finish {set s [descend_refusal_sentence $instname $why]}]}
}
startup_quiz::add descend-primitive-cell-says-so {
  type tf  kind myth  topic {Status line}
  q   {Pressing e on a standard cell, which has a symbol and no schematic, tells you to save a
       new sheet for it.}
  ok  false
  why {A primitive cell of a library has no schematic by design. The way down is refused, the
       window stays, and the status line says that it is a primitive cell and that Edit > Push
       symbol shows its symbol. Only a block whose schematic file is missing is told how to
       make one.}
  proof {[P_has src/actions.c {descend_refusal_say("primitive-no-schematic", NULL, brief, whole);}]
         && [P_proc ::descend_refusal_sentence]}
}
# Issues 2009 and 2010. A topic of its own: {Hierarchy} is full and {Status line} has room for one.
startup_quiz::add descend-form-names-the-file-to-make {
  type tf  kind shipped  topic {The way down}
  q   {For a block whose schematic is missing, the View line of the form 'Descend into ...'
       names the file to make: the same file the refusal names in the Command window.}
  ok  true
  why {In a library whose cells are folders that is <cell>/schematic/<cell>.sch, where File >
       Save as puts a new sheet and where the way down then finds it. For a device that is not
       a block, such as a voltage source, and for a primitive cell the line names no schematic
       at all: it says what the device is and that Edit > Push symbol shows its symbol.}
  proof {[P_proc ::hi_descend_dlg_pathtext]
         && [P_body ::hi_descend_dlg_pathupd {hi_descend_dlg_pathtext $inst $r}]
         && [P_body ::hi_descend_dlg_pathtext {set home [descend_sch_home $sym]}]}
}
startup_quiz::add descend-attribute-missing-file-says-a-sentence {
  type tf  kind shipped  topic {The way down}
  q   {A block's schematic attribute names a file that is not there, and you do not take the
       cell's own schematic instead. The status line then says to correct or clear the
       attribute with q.}
  ok  true
  why {The way out comes first in the status line of the window you are back on, also after
       the form's New tab; the Command window has the whole sentence with the attribute's
       value and the file that is not there. Where the cell's own schematic cannot be opened
       either, no question and no box come first: the way down is refused straight away.}
  proof {[P_has src/actions.c {descend_refusal_say("view-missing", NULL, brief, whole);}]
         && [P_body ::descend_refusal_sentence {view-missing not-a-schematic}]
         && [P_body ::descend_sure_refusal {return [descend_file_refused $base]}]}
}
startup_quiz::add descend-not-a-schematic-is-refused {
  type tf  kind myth  topic {The way down}
  q   {Pressing e on a block whose schematic file is there but holds something else, such as a
       text or a netlist, lands you on an empty sheet one level down.}
  ok  false
  why {The way down is refused like a missing file. The window stays on its sheet, and the
       status line says that the file is there and is not a schematic, with the way out first:
       name a schematic in the block's schematic attribute (q). An empty file and a new sheet
       that holds its header alone still open.}
  proof {[P_has src/actions.c {static int descend_not_a_schematic(FILE *fd)}]
         && [P_has src/actions.c {descend_refusal_say("not-a-schematic", NULL, brief, whole);}]
         && [P_proc ::descend_file_not_a_schematic]}
}
# Issues 2037, 2038 and 2039. Two more under {The way down} (another item of the same round adds
# one there); the walks get a topic of their own.
startup_quiz::add descend-form-marks-a-file-it-will-refuse {
  type tf  kind shipped  topic {The way down}
  q   {For a block whose schematic file is there but is a text, the View line of the form
       'Descend into ...' shows the file with '(not a schematic)' behind it, before you press OK.}
  ok  true
  why {The line marks what OK will refuse: '(missing)', '(cannot be read)', '(not a schematic)'
       or '(a folder, not a schematic)'. It asks the test the refusal itself asks, so the line
       and the refusal cannot say different things about the file.}
  proof {[P_sub descend_file_state]
         && [P_body ::hi_descend_dlg_pathtext {xschem descend_file_state $p}]
         && [P_has src/actions.c {st = descend_sch_file_state(filename);}]}
}
startup_quiz::add descend-own-schematic-after-yes-short-form {
  type tf  kind myth  topic {The way down}
  q   {After Yes at 'Do you want to open this cell's own schematic instead?' the status line
       begins with the file that is not there and says what was done at its end.}
  ok  false
  why {What was done comes first: 'Opened the cell's own schematic, <file>: ...', then the
       block and the file its schematic attribute names. The whole sentence is in the Command
       window (Alt+F5 raises it), under the line of the command.}
  proof {[P_has src/actions.c {"Opened the cell's own schematic, %s: 'schematic' on '%s' "}]
         && [P_has src/actions.c {ciw_echo $::descend_fallback_msg note}]}
}
startup_quiz::add walks-stay-on-the-sheet {
  type tf  kind myth  topic {Walks in the hierarchy}
  q   {Going down from a row of the waveform viewer's signal browser into a block whose
       schematic file is a text leaves the schematic window one level down on an empty sheet.}
  ok  false
  why {The walk stays on the sheet and says why it did not go down, in the status line and in
       the Command window, as the key e does. The same holds for ASE-L's find of a variable and
       for select_inst and probe_net typed in the Command window. Nothing is asked in a walk.
       The typed 'xschem descend' with no flag is as it was, for scripts.}
  proof {[P_body ::wviewer::hier_walk {xschem descend -stay -inst $real}]
         && [P_body ::ase::ui::var_find_walk {xschem descend -stay 1}]
         && [P_body ::descend_hierarchy {xschem descend -stay $instnum}]}
}
# Issue 2335.
startup_quiz::add wave-selected-to-schematic {
  type mc  kind howto  topic {Walks in the hierarchy}
  q   {In the Waveforms window you clicked the waveform of a net that is two blocks down in the
       design. How do you get to that net on the schematic?}
  a   {{Shift-E typed over the strips, or Show in Schematic on the waveform's right-click menu}
       {The plain key e typed over the strips}
       {Ctrl-E typed over the strips}
       {Only by hand: open the design window and descend block by block}}
  ok  0
  why {Shift-E takes what is selected to the schematic: with a waveform selected in a strip the
       session's design window is opened if needed, taken to the waveform's level and raised,
       and the net is highlighted there. With no waveform selected it takes the Signal
       Browser's row. The plain key e deletes empty strips, Ctrl-E deletes all markers. The
       Cadence key file lists Shift-E with the lines that move it.}
  proof {[P_proc ::wviewer::waves_to_schematic]
         && [P_body ::wviewer::browser_descend_at {wviewer::strips_to_schematic $tok}]
         && [P_body ::wviewer::strips_to_schematic {wviewer::waves_to_schematic $token $pairs}]
         && [P_body ::wviewer::strips_to_schematic {wviewer::browser_descend_here $token}]
         && [P_has src/wave_viewer.tcl {-label {Show in Schematic} -accelerator Shift+E}]
         && [P_has src/cadence_style_rc {# bind WaveViewer <Key-E> {break}}]
         && [P_has src/cadence_style_rc {# bind WaveBrowserTree <Key-E> {break}}]}
}
# Issue 1983.
startup_quiz::add ase-way-home-campaign-doors {
  type tf  kind shipped  topic {ASE-L Run and the sheet}
  q   {Run Campaign, pressed from inside a block while the bench above has unsaved edits whose
       autosave file cannot be written, runs the campaign and says over the session window's
       status bar that the window is left on the bench.}
  ok  true
  why {The campaign takes its netlist by the same trip up to the bench as Netlist does, and the
       way back down is not made from a sheet whose edits its autosave file does not hold. The
       points run on the netlist of the edited bench. The sentence, with the way out, stands
       over the status bar and in the Campaign form's note while the points run. Re-run Point
       and Export for Optimizer say it over the status bar too.}
  proof {[P_proc ::ase::ui::camp_left_above_said]
         && [P_body ::ase::ui::camp_run {ase::ui::camp_left_above_said $key}]
         && [P_body ::ase::ui::campres_rerun {ase::ui::camp_left_above_said $key 1}]
         && [P_body ::ase::ui::optexport {ase::ui::left_above_said $key}]}
}
# Issue 1958.
# Issue 1977, second pass; the explanation is issue 2005's.
startup_quiz::add autosave-none-after-paste-given-up {
  type tf  kind shipped  topic {Clipboard}
  q   {On a sheet with no unsaved edits you press Ctrl-v and then give the paste up. No autosave
       file is left beside the cell, so the next start does not ask to recover anything.}
  ok  true
  why {A copy that hangs on the pointer is not an edit yet: nothing is written for it, and
       giving it up leaves the title and the files beside the cell as they were. A sheet that
       has unsaved edits keeps its file, with the edits and without the copy.}
  proof {[P_has src/paste.c {if(in_hand) xctx->modify_hold++;}]
         && [P_has src/callback.c {int quiet = !xctx->merge_is_cut && (seq == xctx->merge_modify_seq);}]
         && [P_has src/callback.c {if(quiet) xctx->modify_hold++;}]}
}
# Issue 2005.
startup_quiz::add paste-in-hand-declares-nothing {
  type mc  kind howto  topic {Clipboard}
  q   {You press Ctrl-c and Ctrl-v, and the copy hangs on the pointer. When does the title get
       its * and the autosave file the copy?}
  a   {{When you click to put the copy down}
       {At Ctrl-v, while the copy still hangs on the pointer}
       {At Ctrl-c}
       {Never: a paste is not an edit}}
  ok  0
  why {A copy in hand is like a text or a symbol in hand: it is no edit until you put it down.
       If xschem ends while it hangs on the pointer, the next start does not offer it back,
       and Escape, u or U leave the sheet, the title and the autosave file as they were.}
  proof {[P_has src/paste.c {if(in_hand) xctx->modify_hold++;}]
         && [P_has src/paste.c {in_hand = 1; /* issue 2005: the copy is in hand, not put down */}]
         && [P_has src/save.c {if(!(xctx->ui_state & (START_SYMPIN | PLACE_SYMBOL | PLACE_TEXT | STARTMERGE)))}]}
}
startup_quiz::add autosave-written-beside {
  type tf  kind shipped  topic {Autosave}
  q   {When an autosave write fails half way (a disk that fills up), the autosave file of the
       last good write is still there, whole.}
  ok  true
  why {The sheet is written to a file beside the autosave file, and only a whole file takes
       its name: a write that fails leaves the last good copy, which a crash recovery or the
       way back up reads. A read-only autosave file is still not replaced: the way down says
       so. A part file that a killed session left beside the cell is never read, and is
       removed once that session is gone.}
  proof {[P_has src/save.c {static int backup_part_name(char *dest, int destsize, const char *bak)}]
         && [P_has src/save.c {if(rename(part, bak)) ok = 0;}]
         && [P_has src/save.c {if(beside && exists && !file_writable(bak))}]}
}
# Issue 1980.
startup_quiz::add discard-removes-autosave {
  type tf  kind myth  topic {Autosave}
  q   {You edit a sheet, press File > Open and answer No at "save file?". The next time you
       open that sheet you are asked whether to recover the edits you threw away.}
  ok  false
  why {Your No drops the edits, and once the other sheet has loaded their autosave file is
       removed, so nothing is offered back; File > Reload answered Yes does the same. The
       file stays when nothing was loaded (a name that cannot be opened is refused), while
       another tab still holds the sheet with those edits, and when another session has
       written it since. A script's "xschem reload" asks nothing and leaves it.}
  proof {[P_has src/actions.c {void discard_backup_note(void)}]
         && [P_has src/actions.c {if(said_no) discard_backup_note();}]
         && [P_has src/actions.c {discard_backup_after_load(load_schematic(1, f, 1, 1));}]
         && [P_has src/save.c {static int backup_is_as_noted(const char *bak)}]
         && [P_body ::reload_discard_backup {xschem backup discard_note}]
         && [P_body ::reload_discard_backup {xschem backup discard_done}]
         && [P_body ::action_reload {reload_discard_backup}]}
}
# Issue 1999. The topics {Autosave}, {Hierarchy} and {Saving and closing} are full; these two
# have one of their own.
startup_quiz::add way-up-other-session-file {
  type tf  kind myth  topic {Two xschem on one bench}
  q   {Two xschem sessions have one bench open. You delete a device on it and go down into a
       block; meanwhile the other session edits the bench. Back up with Ctrl-e, your window
       shows the other session's edits in place of yours.}
  ok  false
  why {The way back up looks at the bench's autosave file before it takes it. A file that
       was written since you went down is left as it is, your window shows your own bench
       from the copy it kept at the way down, with its *, and the Command window says so.
       Yes for that bench at Quit then saves your edit. Only one of the two sessions can
       keep the cell: save in one of them and File > Reload in the other.}
  proof {[P_has src/save.c {int level_backup_replaced(int level, const char *cellfile)}]
         && [P_has src/save.c {void level_backup_note(int level)}]
         && [P_has src/actions.c {if(theirs) level_backup_return(filename, set_title, theirs);}]
         && [P_has src/save.c {own unsaved edits, as it left them; they are in no file now.}]}
}
startup_quiz::add close-in-block-leaves-other-session-file {
  type tf  kind shipped  topic {Two xschem on one bench}
  q   {Two xschem sessions have one bench open, and you are inside a block below it. When the
       other session has edited the bench since you went down, closing your tab, or No for
       the bench at Quit, leaves the bench's autosave file where it is.}
  ok  true
  why {Your answer drops your own edits of the bench. The autosave file beside it holds the
       other session's sheet by then, so it stays: a close removes only a file that is
       still the one this window wrote, for the sheet on screen and for every sheet above
       it. With nobody else on the bench the file is removed, as before.}
  proof {[P_has src/save.c {if(!backup_claimed_elsewhere(bak) && level_backup_as_noted(xctx, i, bak))}]
         && [P_has src/save.c {if(why == 1 && bak[0] && !strcmp(bak, xctx->backup_owned)) xctx->backup_owned[0] = '\0';}]}
}
startup_quiz::add other-session-save-keeps-my-bench {
  type tf  kind shipped  topic {Two xschem on one bench}
  q   {Another xschem session saves the bench while you are inside a block, with an unsaved
       edit of your own on that bench. Back up with Ctrl-e, your edit is still on the sheet.}
  ok  true
  why {That save removes the bench's autosave file, the only file your edit was in. Your
       window kept the bench as you left it when it went down: it shows that, with its *,
       and the Command window says that the file is gone. File > Save then asks first,
       because the cell on the disk has changed. The same when that file cannot be read,
       and since issue 2040 when a second tab of your own xschem saved the bench.}
  proof {[P_has src/save.c {static void level_backup_removed_here(const char *bak)}]
         && [P_has src/save.c {if(stat(bak, &sb)) return kept ? 2 : 0;}]
         && [P_has src/save.c {load_content_from = tmp;}]}
}
# Issues 2040, 2041 and 2042: a topic of their own.
startup_quiz::add tab-way-up-shows-own-bench {
  type tf  kind myth  topic {Two tabs on one bench}
  q   {One xschem, two tabs. In the first you delete a device on a bench and go down into a
       block; in the second you open the same bench and edit it. Back up with Ctrl-e in the
       first tab, it shows the second tab's sheet.}
  ok  false
  why {Each tab keeps the bench as it left it when it went down. When another tab has
       written the bench's autosave file with a sheet of its own, or removed it by a save,
       the first tab shows its own bench with its *, leaves that file alone and says so in
       the Command window. Only one of the two tabs can keep the sheet: save in one of them
       and File > Reload in the other.}
  proof {[P_has src/xschem.h {int sch_backup_tab[CADMAXHIER];}]
         && [P_has src/save.c {if(xctx->sch_backup_tab[level] == 1) return 1;}]
         && [P_has src/save.c {else c->sch_backup_tab[i] = 2;}]
         && [P_has src/save.c {xschem has written it since, and that tab's sheet is in it.}]}
}
startup_quiz::add door-tab-one-line-of-edits {
  type tf  kind shipped  topic {Two tabs on one bench}
  q   {You opened a block in a new tab beside its bench (File > Open selected schematic in new
       window) and went on editing the bench in the first tab. Ctrl-e in the block's tab
       shows the bench with those edits, and the Command window says so.}
  ok  true
  why {The new tab took the bench with its unsaved edits along: the two tabs are one line of
       edits, and a save in one of them is the other's too. When the bench comes back with
       edits the other tab made since, one sentence says so, also for edits that were thrown
       away there. Only an edit of its own on the bench makes the block's tab keep a bench
       of its own.}
  proof {[P_has src/save.c {static void level_backup_taken(const char *bak)}]
         && [P_has src/save.c {comes back with the edits that another tab or window of this }]
         && [P_has src/save.c {else if(c->sch_backup_tab[i] == 3) c->sch_backup_known[i] = 0;}]}
}
startup_quiz::add two-spellings-one-autosave-file {
  type tf  kind shipped  topic {Two tabs on one bench}
  q   {One xschem has a bench open in two tabs, once by its own path and once through a
       linked folder. XSCHEM knows that the two tabs share one autosave file, although the
       two paths are spelled differently.}
  ok  true
  why {Whose an autosave file is, is asked of the file itself (device and inode), not of the
       path as it is spelled. So a save in the tab that came through the link is told to the
       other tab, and the offer to recover an earlier session's edits is not made for a
       file that a tab of this xschem holds, whichever way the bench was opened.}
  proof {[P_has src/save.c {static int backup_same_file(const char *a, const char *b)}]
         && [P_has src/save.c {if(!theirs && backup_same_file(bak, c->backup_owned)) return 1;}]
         && [P_has src/save.c {!backup_same_file(bak, other)) continue;}]}
}
startup_quiz::add way-up-short-form-pointer-first {
  type tf  kind myth  topic {Two tabs on one bench}
  q   {When a way back up has something to say about a bench's autosave file, the short form
       on the status line ends with "(see the Command window)".}
  ok  false
  why {It begins with "See the Command window:". The status line holds a short form and the
       Command window the whole sentence. A narrow window cuts the end of the line, and
       since issue 2042 that is the reason, not the words that say where the whole sentence
       is.}
  proof {[P_has src/save.c {"See the Command window: '%s' shows this %s's own edits; its autosave "}]
         && ![P_has src/save.c {its autosave file %s (see the Command window).}]}
}
# Issues 2099 to 2102 (the topic {Two tabs on one bench} is full): two tabs, one autosave file.
startup_quiz::add edit-beside-other-tabs-autosave-file {
  type tf  kind myth  topic {Two tabs, one autosave file}
  q   {Two tabs show the same bench, each with an edit of its own, and the bench's autosave
       file is read-only. The next edit says in the Command window that File > Save is the
       way to keep it.}
  ok  false
  why {File > Save there writes the cell from that tab and removes the autosave file the
       other tab relies on. So the sentence names the two ways that lose no tab's edit
       unsaid: save in the other tab and File > Reload here, or close the other tab and
       File > Save here. With no other tab on the sheet it names File > Save, as before.}
  proof {[P_proc ::autosave_failed_tab_way]
         && [P_body ::autosave_failed_tab_way {set first {save in the other tab}}]
         && [P_has src/save.c {int autosave_file_is_another_tabs(void)}]
         && [P_has src/actions.c {my_itoa(autosave_file_is_another_tabs())}]}
}
startup_quiz::add clear-leaves-other-tabs-autosave-file {
  type tf  kind shipped  topic {Two tabs, one autosave file}
  q   {The first tab went down into a block with unsaved edits on its bench. A tab opened
       beside it (File > Open selected schematic in new window) shows that bench and is
       cleared, No at the question. Up in the first tab, its edits are there.}
  ok  true
  why {A clear removes the autosave file of the sheet it throws away, but not while
       another tab still relies on that file and the cleared tab took its sheet from it:
       the first tab's edits are in it. With no other tab on the sheet the file goes with
       the clear, and so does the file of a tab that opened the cell again and wrote its
       own sheet there. The cleared tab starts with an empty undo list.}
  proof {[P_has src/save.c {backup_same_file(xctx->backup_owned, xctx->backup_line_of)}]
         && [P_has src/save.c {if(r) backup_line_note(cellfile);}]
         && [P_has src/actions.c {drop_owned_backup();}]}
}
startup_quiz::add way-up-short-form-says-tab {
  type tf  kind shipped  topic {Two tabs, one autosave file}
  q   {After a way up beside an autosave file that another xschem session wrote, the status
       line of a schematic window that shows tabs says that the sheet shows this tab's own
       edits.}
  ok  true
  why {The short form says "tab" wherever the schematic window shows its tab strip, and
       "this window's" in a window of its own. The whole sentence, with the two ways out,
       is in the Command window.}
  proof {[P_has src/save.c {bwho = (tab || window_shows_tabs()) ? "tab" : "window";}]
         && [P_has src/save.c {static int window_shows_tabs(void)}]}
}
# Issues 2197, 2198 and 2200: two tabs and a run. The topics {The box Ask Save} and {Two tabs
# on one bench} are full; these stand under {Save as}, {Two tabs, one autosave file} and
# {Closing a tab}.
startup_quiz::add save-note-after-no-names-the-tab {
  type tf  kind shipped  topic {Save as}
  q   {After a No at the question whether to save this tab's sheet over what another tab
       saved, the note in the Command window names the tab by the number its title bar
       shows.}
  ok  true
  why {The note stays in the Command window after the tab has left the front: a Quit that
       stops at this No brings back the tab it was pressed in. So it says, for example,
       "tab [4] keeps its sheet. To keep both, go to that tab and save its sheet under
       another name (File > Save as)". Before issue 2197 it said "this tab".}
  proof {[P_proc ::save_saved_elsewhere_note]
         && [P_body ::save_saved_elsewhere_note {go to that [lindex [split $who] 0] and save its sheet}]}
}
startup_quiz::add way-up-whole-sentence-says-tab {
  type tf  kind myth  topic {Two tabs, one autosave file}
  q   {In a tab, the whole sentence in the Command window after a way up beside another
       session's autosave file says that "This window shows" the sheet with its own edits.}
  ok  false
  why {Since issue 2198 the whole sentence says "This tab shows ..." and "gives up this
       tab's edits" wherever the schematic window shows its tab strip, as the short form
       in the status line does; so does the refusal of the way down beside such a file. A
       window of its own still reads "This window".}
  proof {[P_has src/save.c {Who = !strcmp(bwho, "tab") ? "This tab" : "This window";}]
         && [P_has src/save.c {window_shows_tabs() ? "tab" : "window", /* issue 2198}]}
}
startup_quiz::add ctrl-w-asks-while-the-bench-runs {
  type tf  kind myth  topic {Closing a tab}
  q   {Ctrl+W on a bench's sheet with nothing unsaved closes it at once, also while the
       bench's ASE-L simulation is running.}
  ok  false
  why {Since issue 2200 the key asks first where the tab is the only one that holds the
       bench, with the box File > Quit Xschem shows while a simulation runs: Let it finish
       closes nothing; Stop it and close stops the run and then closes the tab the key was
       pressed in. Ctrl+W on a tab of another sheet, or on a second tab of the same bench,
       closes as before. If the run ends first, the box goes by itself; nothing closes.}
  proof {[P_proc ::tab_run_close_ask]
         && [P_body ::close_schematic_window {if {$door eq {key} && ![tab_run_close_ask]} return}]
         && [P_body ::ase::ui::lbl_run_stopped_log {at Ctrl+W}]
         && [P_body ::ase::ui::runquit_follow {ase::ui::runquit_answer finish}]
         && [P_body ::ase::ui::lbl_runquit_ended {No simulation is running any more, so the question of}]}
}
# Issue 2308.
startup_quiz::add ctrl-w-asks-while-simulate-runs {
  type tf  kind myth  topic {Closing a tab}
  q   {Ctrl+W on a tab closes it at once, also while a simulator that this tab's Simulate
       button started in the background is still running.}
  ok  false
  why {Since issue 2308 the key asks first in the tab that started a run in the background,
       with the box File > Quit Xschem shows while a simulation runs. Let it finish closes
       nothing; Stop it and close ends the simulator, then closes that tab. A simulator in
       a terminal window (the entry Ngspice interactive) is not asked about: its tab
       closes at once and the terminal goes on.}
  proof {[P_body ::tab_runs_under_way {if {[lindex $r 3] eq $me} { lappend out $r }}]
         && [P_body ::ase::ui::lbl_runquit_text {started with the Simulate button}]
         && [P_body ::ase::ui::lbl_runquit_text {Then the schematic closes as it does at any other time.}]}
}
# Issue 2308.
startup_quiz::add simulate-mark-stays-while-sheet-is-edited {
  type tf  kind shipped  topic {Stopping a run}
  q   {While a simulator that the Simulate button started in the background is under way,
       the button stays orange also after the sheet is edited or saved (File > Save or
       Save as), and one more press of it stops that simulation.}
  ok  true
  why {Since issue 2308 the mark is kept until the run ends. Before, a delete, a move, a
       click on a device or a save made the button plain: the next press started a second
       simulator beside the first, which no press stopped any more. A sheet with no run
       under way is as it was: an edit takes the mark off. So is a simulator in a
       terminal window: there the next press opens a new terminal.}
  proof {[P_has src/actions.c {if(!simulate_run_here())}]
         && [P_has src/actions.c {if(!simulate_run_listed(v)) return 0;}]
         && [P_has src/save.c {if(!simulate_run_here())}]
         && [P_has src/save.c {run_here = simulate_run_here();}]
         && [P_body ::simulate {_simulate_sheet}]
         && [P_body ::simulate_from_button {[set $simvar] eq {orange}}]}
}
# Issue 2265.
startup_quiz::add close-quit-say-form-up {
  type tf  kind myth  topic {Closing a tab}
  q   {The form Edit Properties is up and the tab holds an unsaved edit. Ctrl+W asks whether
       to save, over the form.}
  ok  false
  why {The question and the form are one window, so the question cannot come while a
       property form is up. Since issue 2265 Ctrl+W and File > Quit Xschem say so in one line
       that names the form, and close nothing: the tab, the form and what you typed stay.
       Close the form and press again: the question comes as ever. Before, both did nothing
       and said nothing.}
  proof {[P_proc ::form_holds_question]
         && [P_body ::close_schematic_window {[form_holds_question close]}]
         && [P_body ::quit_xschem {[form_holds_question quit $door]}]
         && [P_body ::form_holds_question {first: nothing was closed ($verb)}]
         && [P_body ::property_form_up {{Edit Pin}}]}
}
# Issue 2265.
startup_quiz::add form-typed-not-lost-at-close {
  type tf  kind myth  topic {Closing a tab}
  q   {The form Edit Properties holds a value you typed and did not apply, and the sheet has
       no unsaved edit. Ctrl+W on the sheet closes it, and the typed value is gone.}
  ok  false
  why {While the form holds a change that was not applied, Ctrl+W, File > Quit Xschem and
       the main window's close button close nothing. One line names
       the form and the cure: OK or Cancel there, then the key again. It stands in the form
       itself, in the status line and in the Command window. With nothing typed the doors
       close as before. Before, the value was gone without a word.}
  proof {[P_proc ::slickprop::holds_typed]
         && [P_body ::form_holds_question {slickprop::holds_typed}]
         && [P_body ::form_holds_question {schpin::holds_typed}]
         && [P_body ::close_schematic_window {[form_holds_question close {} typed]}]
         && [P_body ::form_line_say {slickprop::limits_line $short}]}
}
startup_quiz::add two-spellings-silent-close {
  type tf  kind myth  topic {Two tabs, one autosave file}
  q   {A bench is open in one tab by its own path, with an edit. A tab that shows one of its
       blocks and only carries that bench was opened through a linked folder. Ctrl-w in the
       block's tab asks about the bench.}
  ok  false
  why {The two paths are one file, and the bench's edit is the other tab's to keep: the
       block's tab closes without a question, as it does when both tabs spell the path the
       same way. The way down from a second tab beside the other tab's read-only autosave
       file speaks of the other tab there too, not of File > Save.}
  proof {[P_has src/save.c {static int sheet_same_file(const char *a, const char *b)}]
         && [P_has src/save.c {sheet_same_file(c->sch[c->currsch], file)}]}
}
# Issue 2103 (the topics {A campaign under way} and {ASE-L during a campaign} are full).
startup_quiz::add way-down-while-a-point-runs {
  type mc  kind howto  topic {While a campaign runs}
  q   {ASE-L is running a point of a campaign again, and in the schematic window you press
       the key that goes down into a block. What happens?}
  a   {{The window stays where it is, and the status line says that a point is being run again}
       {The window goes down, and the point is stopped}
       {The window goes down by itself when the point has ended}
       {A box asks whether to stop the point}}
  ok  0
  why {While a campaign or one of its points runs, the schematic window stays where it is.
       The press says why, in the status line and once in the Command window: wait for the
       point to end, then go down again.}
  proof {[P_proc ::descend_busy_say]
         && [P_body ::descend_busy_words {a point of a campaign is being run again}]
         && [P_has src/scheduler.c {descend_busy_say("Descend");}]
         && [P_has src/ase.tcl {set ::ase::campaign_wait_win [xschem get current_win_path]}]}
}
# Issue 2174. The topics {Status line} and {Autosave} are full.
startup_quiz::add refusal-line-comes-down-when-cause-gone {
  type mc  kind howto  topic {Refusals in the status line}
  q   {The status line reads Autosave file is read-only: File > Save. You press File > Save,
       and the save works. What does the status line show then?}
  a   {{Nothing of that refusal: its line comes down, because its cause is gone}
       {The same line, until you click in the sheet}
       {The same line, until the next thing is said there}
       {The same line in red, until xschem is started again}}
  ok  0
  why {A refusal's line comes down when its cause is gone: the autosave refusal at a save
       that works and at the next edit whose autosave file is written, a way down refused
       for that file the same way, and the line of a way down pressed while a campaign runs
       when the campaign, or the point, has ended. A newer line stays. Before issue 2174
       such a line stood until something else was said there.}
  proof {[P_has src/scheduler.c {int statusmsg_refusal_down(int causes)}]
         && [P_body ::autosave_failed_say {xschem statusmsg -hold -refusal autosave}]
         && [P_has src/actions.c {statusmsg_refusal_down(STATUSMSG_REFUSAL_AUTOSAVE | STATUSMSG_REFUSAL_DOWN);}]
         && [P_body ::ase::campaign_live_end {xschem statusmsg -down busy}]}
}
# Issue 2309.
startup_quiz::add refused-quit-line-goes-at-apply {
  type tf  kind shipped  topic {Refusals in the status line}
  q   {A Quit was refused because the form Edit Properties holds a change that was not
       applied, and the status line says to press OK or Cancel in the form first. Pressing
       Apply in the form takes that line off the status line.}
  ok  true
  why {Since issue 2309 Apply takes the line down when nothing typed is left in the form:
       the change is written, so there is nothing left to press OK or Cancel for. The same
       in the form Edit Pin. Before, the line stayed until the form was closed or the next
       door was pressed. The other line, Close the form first, stays at Apply: a sheet is
       unsaved and its question still needs the form closed.}
  proof {[P_proc ::form_line_applied]
         && [P_body ::slickprop::apply_now {catch {form_line_applied}}]
         && [P_body ::schpin::edit_form {catch {form_line_applied}}]
         && [P_body ::form_line_applied {Press OK or Cancel in the form}]}
}
# Issue 2321. A sentence said in the Command window alone is also said, short, where you
# look.
startup_quiz::add flat-netlist-warning-short-line {
  type mc  kind howto  topic {Refusals in the status line}
  q   {You tick Flat netlist and press Netlist. The flatten step has a warning, and the
       Command window lies under the schematic window. Where are you told?}
  a   {{In the schematic window's status line, a short form that points at the Command window}
       {Only in the Command window}
       {In a box you have to close}
       {Nowhere: the netlist is written and nothing is said}}
  ok  0
  why {The status line says: The flat netlist was written with a warning; see the Command
       window. The whole sentence stays in the Command window, and each place is a comment
       line in the netlist that begins with ** flat netlist:. In ASE-L the line over the
       status bar says it through the run. The next netlist of the window takes the short
       form down.}
  proof {[P_proc ::xschem::short_say]
         && [P_body ::flat_netlist_say {xschem::short_say [flat_netlist_short $txt]}]
         && [P_body ::flat_netlist_short {The flat netlist was written with}]
         && [P_body ::ase::ui::nocards_show {ase::ui::netlist_lacks_why $key flat}]
         && [P_body ::xschem::short_say {see the Command window}]
         && [P_body ::netlist {flat_netlist_short_down}]}
}
startup_quiz::add replay-lines-not-carried-out-short-line {
  type tf  kind shipped  topic {Refusals in the status line}
  q   {Tools > Replay action log... has replayed a log, and two of its lines were not
       carried out (a replay writes no netlist). With the Command window under the
       schematic window, the status line says how many were not carried out.}
  ok  true
  why {The status line says: The replay did not carry out 2 requests; see the
       Command window. The Command window keeps the sentence that names each kind. A log
       that cannot be read says its short form the same way. A replay that stops at a line
       that fails brings the Command window forward instead, as before.}
  proof {[P_proc ::replay_short_say]
         && [P_body ::replay_runs_say {replay_short_say "The replay did not carry out $n}]
         && [P_body ::replay_action_log_run {replay_short_say {The log was not replayed: it cannot be read}}]
         && [P_body ::replay_short_say {xschem::short_say $short}]}
}
# Issue 2348: a refusal of the same-cell key is said short in the status line too. The key
# is the Cadence profile's.
startup_quiz::add same-cell-key-refusal-in-the-status-line {
  type tf  kind shipped  topic {Refusals in the status line}
  q   {You press Ctrl-Alt-h with a wire selected. The key selects nothing, and the status
       line of the schematic window tells you what to select first.}
  ok  true
  why {The key takes one instance, one note that names a lib/cell, or nothing (then the
       Library Manager's pick). With anything else selected it changes nothing. The status
       line says: Same cell: select one instance or one lib/cell note first; see the Command
       window. The whole sentence is in the Command window, as before. Ctrl-e at the top
       level says its short form the same way.}
  only  {[llength [info commands ::select_same_cell]] > 0}
  proof {[P_has utils/select_same_cell.tcl {catch {xschem::short_say "Same cell: $short"}}]
         && [P_has utils/select_same_cell.tcl {"select one instance or one lib/cell note first"}]
         && [P_has utils/cadence_nav.tcl {catch {xschem::short_say "Already at the top level"}}]}
}
startup_quiz::add waveforms-row-short-form-not-whole-sentence {
  type tf  kind myth  topic {Refusals in the status line}
  q   {The Waveforms window cannot draw a curve on a logarithmic Y axis (the curve has no
       value above zero). Its status row then holds the whole sentence, with the cure.}
  ok  false
  why {The row holds a short form that points at the Command window: 'name' is not drawn;
       see the Command window (for several curves: their number). The whole sentence, with
       the cure (Linear Y), is in the Command window. The short form is said whether or
       not the Command window is in view.}
  proof {[P_proc ::xschem::short_say]
         && [P_body ::wviewer::zero_flush {xschem::short_say [wviewer::logy_zero_short}]
         && [P_body ::wviewer::logy_zero_short {is not drawn}]
         && ![P_proc ::xschem::ciw_in_view]
         && [P_body ::xschem::short_say {see the Command window}]}
}
# Issue 1994. The topic {Files} is full.
startup_quiz::add typed-load-asks-save-file {
  type tf  kind shipped  topic {Opening a sheet}
  q   {A plain "xschem load <file>" that you type by hand loads over the sheet in the window.
       If that sheet has unsaved edits, you are asked "save file?" first.}
  ok  true
  why {As at File > Open: Yes saves and then loads, No drops the edits, Cancel loads nothing.
       A load that a script makes is not asked, as before. In the Command window a typed load
       is run as "load -gui" and opens a new tab when the window holds a sheet; a load typed
       there with -inplace, and one typed in the Execute TCL dialog, load over the window.}
  proof {[P_proc ::typed_load_by_hand]
         && [P_has src/scheduler.c {int typed = force && has_x && typed_load_asks();}]
         && [P_has src/scheduler.c {(force && !typed) || !has_x || !xctx->modified);}]
         && [P_has src/ciw.tcl {regsub {^(xschem[ \t]+load)[ \t]} $cmd {\1 -gui } cmd}]}
}
startup_quiz::add readonly-sheet-with-edits-is-asked {
  type tf  kind myth  topic {Opening a sheet}
  q   {You edit a sheet and then make it read-only. File > Open now loads another sheet
       without a question, because a read-only sheet cannot be saved anyway.}
  ok  false
  why {A box says that the sheet is read-only and holds unsaved edits. OK drops the edits
       and goes on; Cancel leaves everything as it is. To keep the edits, answer Cancel and
       use File > Save as with another name. File > Clear Schematic asks the same.}
  proof {[P_proc ::readonly_edits_ask] && [P_body ::readonly_edits_words {File > Save as}]
         && [P_has src/actions.c {tcl_call("readonly_edits_ask", name, NULL, NULL);}]
         && [P_label file.save_as {Save as}]}
}
startup_quiz::add open-inside-a-block-asks-about-the-bench {
  type tf  kind shipped  topic {Opening a sheet}
  q   {You are inside a block, one level below a test bench that has unsaved edits, and
       press File > Open. Before the other sheet loads you are asked about the bench too.}
  ok  true
  why {File > Open loads at the top level of the window, so the bench above leaves the
       window as well. The question is a close's with this door's words ("Save changes
       before another sheet is opened in this window?"): Yes saves the bench, No drops
       its edits, Cancel leaves you in the block with everything as it was. The bench is
       asked about first and its answer is carried out only once you have picked a file
       that can be read.}
  proof {[P_proc ::open_asks_above] && [P_body ::open_asks_above {hierarchy_ask $door $old}]
         && [P_body ::open_carries_above {hierarchy_carry $door $answers}]
         && [P_body ::hierarchy_door_words {another sheet is opened in this window}]
         && [P_has src/actions.c {above = open_asks_above();}]}
}
startup_quiz::add clear-inside-a-block-asks-about-the-bench {
  type tf  kind myth  topic {Opening a sheet}
  q   {You are inside a block, below a test bench that has unsaved edits, and press Ctrl-n
       (File > Clear Schematic). The window is cleared at once and the bench's edits are gone.}
  ok  false
  why {You are asked about the bench first ("Save changes before the window is cleared?"):
       Yes saves it, No drops its
       edits, Cancel clears nothing and leaves you in the block. Then comes "save file?" for
       the block itself if it has edits. The menu entry, the key and "xschem clear schematic"
       typed by hand ask; "xschem clear force" and a script's clear do not, and leave the
       bench's autosave file beside it.}
  proof {[P_proc ::clear_asks_above] && [P_body ::clear_asks_above {return [open_asks_above clear]}]
         && [P_body ::clear_asks_above {![typed_load_by_hand]}]
         && [P_body ::hierarchy_door_words {the window is cleared}]
         && [P_has src/actions.c {above = clear_asks_above();}]
         && [P_has src/actions.c {if(above == 1 && !open_carries_above()) return;}]
         && [P_has src/actions.c {if(above != 1) backup_keep_above();}]
         && [P_label file.clear_schematic {Clear Schematic}]}
}
# Issue 1995.
startup_quiz::add file-that-cannot-be-read-is-not-loaded {
  type tf  kind myth  topic {Opening a sheet}
  q   {In File > Open you type a name that does not exist. The window then shows an empty
       sheet under that name, ready for a new design.}
  ok  false
  why {An alert says that there is no such file, and nothing is opened: the sheet in the
       window, its unsaved edits and its undo list stay as they were. File > Open in new
       window makes no tab for such a name either, and File > Reload of a sheet whose file
       is gone, cannot be read or was never saved is refused in the same way. For a new
       cell use File > Clear Schematic and then File > Save as.}
  proof {[P_proc ::load_refused_say] && [P_body ::load_refused_words {Nothing was opened.}]
         && [P_has src/actions.c {int load_refused_unreadable(const char *door, const char *f)}]
         && [P_has src/actions.c {if(!filename && load_refused_unreadable("open", f)) skip = 1;}]
         && [P_has src/scheduler.c {load_refused_unreadable("reload", xctx->sch[xctx->currsch])}]
         && [P_label file.clear_schematic {Clear Schematic}] && [P_label file.save_as {Save as}]}
}
# Issue 2030. It takes the last place of {Opening a sheet}.
startup_quiz::add typed-load-of-unreadable-file-is-refused {
  type tf  kind myth  topic {Opening a sheet}
  q   {You type "xschem load -inplace <file>" in the Command window for a file that is there
       but that you may not read. The window then shows an empty sheet under that file's name.}
  ok  false
  why {The load is refused: an alert says "Open: the file cannot be read", and the sheet in
       the window, its unsaved edits and its undo list stay as they were. A name that does not
       exist still starts a new cell there, as before. A recent-file entry whose file cannot be
       opened says the same sentence.}
  proof {[P_has src/actions.c {int load_refused_there(const char *f)}]
         && [P_has src/scheduler.c {if(load_refused_there(fa)) go_on = 0;}]
         && [P_body ::load_refused_words {the file cannot be read}]
         && [P_has src/scheduler.c {if(has_x) tcl_call("load_refused_say", "load", f, NULL);}]}
}
# Issue 2029. {Opening a sheet}, {Files} and {Saving and closing} are full; a topic of its own.
startup_quiz::add typed-reload-is-asked {
  type tf  kind shipped  topic {Typed commands}
  q   {You delete a device and then type "xschem reload" in the Command window. Before the
       sheet is read again from its file you are asked "Are you sure you want to reload?".}
  ok  true
  why {A reload drops the unsaved edits, so a person who types it is asked, as at File >
       Reload: Yes reloads, No and the box closed by its corner leave the sheet, its edits and
       its undo list as they were. A script's reload is not asked, nor is one over a sheet
       with no unsaved edit. "xschem clear schematic" typed inside a block asks about the
       edited sheets above in the same way, as File > Clear Schematic does.}
  proof {[P_proc ::typed_reload_ask] && [P_body ::typed_reload_ask {Are you sure you want to reload?}]
         && [P_has src/scheduler.c {strcmp(tcleval("typed_reload_ask"), "yes")}]
         && [P_body ::clear_asks_above {![typed_load_by_hand]}]
         && [P_body ::action_reload {Are you sure you want to reload?}]}
}
# Issue 2029, File > Reload's own question; with issue 2029's first question under {Typed
# commands} it has a topic of its own.
startup_quiz::add reload-question-closed-is-no {
  type tf  kind myth  topic {Questions}
  q   {File > Reload asks "Are you sure you want to reload?". You close that box by its
       corner, without pressing a button. The sheet is reloaded and your unsaved edits are gone.}
  ok  false
  why {Only Yes is a yes. The box closed by its corner, or with Escape, answers No: the
       sheet, its edits and its autosave file stay. Return presses the button that holds the
       keyboard, which is Yes when the box comes up. The same holds for "Overwrite <file>?"
       in the classic file dialog.}
  proof {[P_body ::alert_ {set ans_ ::alert_yesno_answer([incr ::alert_yesno_serial]) ; set $ans_ 0}]
         && [P_body ::alert_ {wm protocol .alert WM_DELETE_WINDOW "set $ans_ 0 ; destroy .alert"}]
         && [P_body ::alert_ {bind .alert <Escape> "set $ans_ 0 ; destroy .alert"}]
         && [P_body ::alert_ {[focus] eq {.alert.b2}}]
         && [P_body ::action_reload {Are you sure you want to reload?}]}
}
# Issue 2269.
startup_quiz::add question-box-taller-than-screen-scrolls {
  type tf  kind shipped  topic {Questions}
  q   {A question box whose text has more lines than the screen is high shows the text in a
       field that scrolls, and its buttons stay in view.}
  ok  true
  why {Such a box is as tall as the screen allows: the wheel, the scrollbar, Page Up and
       Page Down move the text, and Return and Escape answer as always. It used to grow past
       the lower edge of the screen with its buttons out of sight (issue 2269). A box that
       fits the screen looks as it did.}
  proof {[P_proc box_text_scrolls]
         && [P_body ::alert_ {catch {box_text_scrolls .alert .alert.l1}}]
         && [P_body ::box_text_lines {if {$boxh + $drawn + $top <= $roomh} { return 0 }}]}
}
# Issue 1996.
startup_quiz::add wire-begun-is-given-up-at-file-open {
  type tf  kind shipped  topic {Wires}
  q   {You have begun a wire and, before ending it, you open another sheet in the same
       window with File > Open. The wire you had begun does not go on over the new sheet.}
  ok  true
  why {A wire begun on one sheet has no meaning on another: the open gives it up and
       switches the wire command off. A line or a shape begun, a move or a copy under way
       and a symbol in hand go the same way, also at a reload and at File > Clear
       Schematic. A Cancel at "save file?" leaves the wire in hand; a Yes there gives it
       up before the save.}
  proof {[P_has src/callback.c {int give_up_in_hand(void)}]
         && [P_has src/actions.c {give_up_in_hand(); /* issue 1996: what was begun on the sheet that leaves */}]
         && [P_has src/scheduler.c {if(!first_loaded && !route_newwin && !nodraw && undo_reset) give_up_in_hand();}]
         && [P_has tests/headless/test_in_hand_given_up_when_sheet_replaced_1996.tcl {W2 THE NEXT ACTION, a click on the new sheet}]}
}
# Issue 1981. The topics {Hierarchy} and {Windows and tabs} are full.
startup_quiz::add toggle-view-in-block-new-tab {
  type mc  kind howto  topic {User interface}
  q   {You went down into a block and press Alt+2 (Toggle schematic/symbol view). Where does
       the block's symbol come up?}
  a   {{In a new tab; the first tab stays inside the block, with the sheet above it}
       {In the same tab, in place of the block, at the top level}
       {Nowhere: the key works only at the top level}
       {In the Library Manager}}
  ok  0
  why {Below the top level the other view comes in a new tab (a new window with the tabbed
       interface off), so the sheet you came down from stays above the block with its unsaved
       edits, and Ctrl-e goes back up as before. Alt+2 again in the new tab brings the first
       tab forward. At the top level the other view replaces what the window shows, as it
       always did.}
  proof {[P_body ::alt2_toggle_view {xschem get currsch}]
         && [P_body ::alt2_toggle_view {alt2::unbusy_for}]
         && [P_proc ::alt2::unbusy_for]}
}
startup_quiz::add menu-key-follows-profile {
  type tf  kind myth  topic {Cadence profile}
  q   {In the Cadence profile the File menu still shows Alt+E beside "Open selected schematic
       in new window", although Alt-e is Return to top there.}
  ok  false
  why {A menu entry shows the key this profile has for it, or none: Alt-e is Return to top
       here, so that entry shows no key and is picked from the menu. Edit > Push symbol shows
       Ctrl+Y, the profile's key for it. The stock keys show what they always showed.}
  proof {[P_proc ::menukeys::follow_all]
         && [P_has src/cadence_style_rc {catch {menukeys::follow_all}}]
         && [P_has src/cadence_style_rc {cadence::return_to_top;}]
         && [P_has src/xinit.c {catch {menukeys::follow_all}}]}
  only  {[llength [info commands ::cadence::q_key]] > 0}
}
# Issue 2003. The topics {Key bindings} and {Cadence profile} are full.
startup_quiz::add menu-key-follows-bind {
  type tf  kind shipped  topic {User interface}
  q   {After 'xschem bind key 103 ctrl canvas view.toggle_draw_grid', Options > Draw grid
       shows Ctrl+G beside it.}
  ok  true
  why {A menu entry shows the key the key table has for its job. A key moved with
       'xschem bind', a keybindings.csv or a profile is followed: the Cadence profile's
       Ctrl+G, Alt+Down, Alt+Up and Ctrl+5 stand beside Draw grid, the two Snap Threshold
       entries and Toggle Case. An entry whose key went to another action shows its job's
       key now, or none. Help > Keybindings (from table) lists every key.}
  proof {[P_proc ::menukeys::engine_for] && [P_proc ::menukeys::later]
         && [P_has src/callback.c {tcleval("catch {menukeys::later}")}]
         && [P_body ::load_input_bindings {::menukeys::stock_table}]
         && [info exists {::menukeys::job(set draw_grid [expr {!$draw_grid}]; xschem redraw)}]
         && [P_has src/xschem.tcl {add checkbutton -label "Draw grid" -variable draw_grid}]}
}
# Issue 1959. The topic {Files} is full; these three have one of their own.
startup_quiz::add close-in-block-asks-autosave-off {
  type tf  kind myth  topic {Saving and closing}
  q   {With the autosave switched off inside a block (set autosave_backup 0), the window's
       close button drops an unsaved edit of the sheet above without a question.}
  ok  false
  why {The close asks about every sheet above that this window left with unsaved edits,
       whatever the autosave setting says then, and Cancel keeps the window. The close
       button asks with Ask Save (Yes, Cancel, No): of the last window as File > Quit
       Xschem, with another tab open as Ctrl+W. A tab's own Close tab asks '<sheet>:
       UNSAVED data: want to exit?'. Before issue 1959 it asked only with the autosave on.}
  proof {[P_has src/save.c {int hierarchy_modified(void)}]
         && [P_body ::session_close_ask quit_xschem]
         && ![P_hasre src/save.c {if\(xctx->modified\) return 1;\s*if\(!tclgetboolvar\("autosave_backup"\)\) return 0;}]
         && [P_has src/save.c {: UNSAVED data: want to exit?}]}
}
startup_quiz::add earlier-session-edits-offered {
  type mc  kind howto  topic {Saving and closing}
  q   {A session ended without a save. You start XSCHEM on that sheet again, or open it
       with File > Open, and the box 'Recover unsaved changes?' comes up. Which answer opens
       the sheet as saved and leaves the autosave file where it is?}
  a   {{Cancel} {Yes} {No} {The box has no such answer}}
  ok  0
  last 3
  why {Yes opens the sheet with the edits of the earlier session, marked unsaved; File >
       Save then keeps them. No opens it as saved and removes the file. Cancel opens it as
       saved and leaves the file; the first edit made here replaces it. The box comes up for
       an autosave file newer than the sheet's file that no window of this session wrote.
       It can be that of a session still open: answer No only when there is none.}
  proof {[P_proc ::backup_offer_words] && [P_proc ::backup_offer_at_launch]
         && [P_body ::xschem_recover_backup {-type yesnocancel}]
         && [P_body ::backup_offer_words {Cancel: open the sheet as saved and leave the file}]
         && [P_has src/scheduler.c {!strcmp(argv[2], "mine")}]
         && [P_has src/xinit.c {backup_offer_at_launch}] && [P_sub backup]
         && [P_has src/actions.c {tcl_call("xschem_recover_backup", xctx->sch[xctx->currsch], NULL, NULL);}]}
}
# Issue 1960.
startup_quiz::add undo-step-not-written-full-disk {
  type mc  kind howto  topic {Undo}
  q   {The disk that holds the undo files (XSCHEM_TMP_DIR, usually /tmp) is full, and an
       undo step cannot be written. What happens to the sheet in the window?}
  a   {{It stays as it is; the window keeps its undo in memory from then on, and says so once}
       {It is emptied at the next click on a device}
       {The editor closes the window to protect the file}
       {The edit that needed the step is refused}}
  ok  0
  why {An undo step that did not reach the disk is never read back. The window moves its
       undo to memory and says so once, in the status line and the Command window: steps
       taken before that cannot be undone, edits made after it can. Free some space, then
       Options > Undo buffer on Disk goes back to the disk. A step that is missing or empty
       on the disk is refused by u before the sheet is cleared.}
  proof {[P_has src/save.c {static void undo_write_failed(void)}]
         && [P_has src/save.c {static int undo_slot_on_disk(int ptr)}]
         && [P_has src/save.c {From now on undo is kept in memory in this window}]
         && [P_has src/save.c {Options > Undo buffer on Disk goes back}]}
}
startup_quiz::add save-written-beside-then-renamed {
  type tf  kind shipped  topic {Saving and closing}
  q   {File > Save on a disk that fills during the write leaves the saved file as it was:
       the sheet is written to a new file beside the cell first, and takes the saved
       file's place only when it is whole.}
  ok  true
  why {The new file is written beside the cell, checked, and renamed over the saved one.
       When the write fails an alert says the sheet was NOT saved; the last good file, the *
       in the title and the autosave file stay, and the Yes of the question at Quit does not
       quit. The alert names two ways on: free some space and File > Save again, or File >
       Save as into a folder that has room.}
  proof {[P_proc ::save_write_failed_alert] && [P_proc ::save_link_target]
         && [P_has src/save.c {if(placed && rename(w->part, w->target)) placed = 0;}]
         && [P_body ::save_write_failed_words {File > Save as}]
         && [P_body ::save_write_failed_words {the one of the last good save}]}
}
startup_quiz::add save-empty-sheet-over-design-asks {
  type mc  kind howto  topic {Saving and closing}
  q   {The sheet in the window is empty, and its file on the disk holds a design. You press
       File > Save. What happens?}
  a   {{A box asks whether to write the empty sheet over the file; its default is No}
       {The empty sheet is written over the file at once}
       {The save is refused: an empty sheet cannot be saved}
       {The file is reloaded}}
  ok  0
  why {A sheet with nothing on it is not written over a file that holds objects without a
       question. No leaves the file as it was: press u to get the design back. Yes writes the empty sheet. A sheet whose file holds no object is not asked,
       and neither is a script, a session started with --pipe or one with no display. At
       File > New, No stops there: the emptied sheet stays in its window.}
  proof {[P_proc ::save_empty_over_design_ask] && [P_body ::save_empty_over_design_ask {-default no}]
         && [P_body ::save_empty_over_design_ask {typed_by_hand}]
         && [P_body ::save_empty_over_design_ask {cli_opt_pipe}]
         && [P_has src/save.c {sheet_is_empty() && file_holds_objects(schname)}]}
}
startup_quiz::add save-as-failed-keeps-the-name {
  type tf  kind shipped  topic {Saving and closing}
  q   {File > Save as into a folder that cannot be written leaves the window under the
       name it had: the title does not change to a name that has no file.}
  ok  true
  why {The alert says the sheet was not saved and names the way out. The window keeps its
       old name, its edits and its *, so File > Save after it still writes the old file.
       The same holds when the folder's disk is full.}
  proof {[P_has src/save.c {issue 1975: the window keeps its old name}]
         && [P_has src/actions.c {if(!save_schematic_asked(res))}]}
}
startup_quiz::add autosave-failed-says-once {
  type tf  kind shipped  topic {Autosave}
  q   {When the autosave file of an edit cannot be written (a full disk), the editor says
       so once, at the first such edit, and names File > Save.}
  ok  true
  why {The sentence goes to the Command window and the status line: the edit and the ones
       after it are in the window only until a save. File > Save, or File > Save as into a
       folder that has room, keeps them. It is not said again at every edit.}
  proof {[P_proc ::autosave_failed_say] && [P_body ::autosave_failed_words {File > Save}]
         && [P_has src/actions.c {autosave_failed_say}]
         && [P_has src/save.c {int backup_last_write_failed(void)}]}
}
startup_quiz::add autosave-file-takes-the-cells-bits {
  type tf  kind shipped  topic {File permissions}
  q   {The autosave file of a cell that only you may read (mode 600) can be read by you
       alone, too.}
  ok  true
  why {The autosave file, and the hidden file it is written to, take the permission bits of
       the cell at every write, with your own read and write bits always there. A sheet that
       has no file yet gets the bits any new file gets. Before, the unsaved sheet of a
       private cell stood beside it readable by everybody.}
  proof {[P_has src/save.c {THE AUTOSAVE FILE AND ITS HIDDEN FILE TAKE THE PERMISSION BITS OF THE CELL}]
         && [P_has src/save.c {bits = (cb.st_mode & 0777) | S_IRUSR | S_IWUSR}]}
}
startup_quiz::add save-as-removes-the-old-autosave-file {
  type tf  kind shipped  topic {Save as}
  q   {After File > Save as into another Library, the autosave file beside the OLD cell is
       removed: opening the old cell again offers no edit to recover.}
  ok  true
  why {The edit is saved under the new name, so that file holds nothing unsaved. It goes
       only when it is this window's own: a file that another tab relies on, or that another
       xschem session wrote, stays. A Save as that fails removes nothing.}
  proof {[P_has src/save.c {A SAVE AS THAT WORKED REMOVES THE AUTOSAVE FILE OF THE OLD PLACE}]
         && [P_has src/save.c {remove_backup_file_if_owned(oldbak)}]}
}
startup_quiz::add autosave-sentence-names-its-cause {
  type mc  kind howto  topic {Read-only files}
  q   {The status line says: Autosave file is read-only: File > Save. What happened, and what
       does File > Save do about it?}
  a   {{The autosave file beside the cell cannot be written; the save removes it, and the
        next edit makes a new one}
       {The cell's own file is read-only; the save makes it writable}
       {The disk is full; the save frees some room}
       {Another xschem session holds the cell; the save closes that session}}
  ok  0
  why {The sentence in the Command window names the cause that was measured: a read-only
       autosave file, a full disk (or a quota), or a folder that takes no new file. Each has
       its own short form in the status line and its own way out.}
  proof {[P_body ::autosave_failed_short {Autosave file is read-only: File > Save.}]
         && [P_body ::autosave_failed_words {is read-only}]
         && [P_has src/save.c {const char *backup_last_write_why(void)}]}
}
startup_quiz::add new-tab-refusal-names-the-autosave-file {
  type tf  kind shipped  topic {Read-only files}
  q   {If the autosave file of an edited sheet cannot be written, the Descend form's New tab
       is refused, and the status line names File > Save first.}
  ok  true
  why {A new tab takes the sheet's unsaved edits from its autosave file and writes it. When
       that file is read-only the status line reads: Not going down: File > Save first
       (autosave file not writable). The Command window names the file. Save the sheet, then
       press New tab again. The words about another xschem session are kept for a file that
       is another session's.}
  proof {[P_has src/save.c {A FILE OF THIS SESSION THAT CANNOT BE WRITTEN IS NOT ANOTHER SESSION'S}]
         && [P_has src/save.c {"Not going down: %s (%s)."}]
         && [P_has src/save.c {"autosave file not writable"}]}
}
startup_quiz::add xschem-save-answers-1-or-0 {
  type mc  kind howto  topic {Scripts}
  q   {How does a script learn whether the command xschem save wrote the file?}
  a   {{It reads the command's answer: 1 when the file holds the sheet, 0 when the save did
        not happen}
       {It catches the error the command raises on a full disk}
       {It compares the file's time before and after}
       {It cannot: the command answers nothing}}
  ok  0
  why {For example: if {![xschem save]} {puts {not saved}}. The command xschem saveas answers
       the same way. A script that does not read the answer goes on as before; a read-only
       sheet still raises an error.}
  proof {[P_has src/scheduler.c {ISSUE 1993: THE COMMAND ANSWERS A SCRIPT}]
         && [P_has src/actions.c {int saveas(const char *f, int type)}]}
}
startup_quiz::add cut-needs-its-clipboard-file {
  type tf  kind shipped  topic {Clipboard}
  q   {A cut whose clipboard file cannot be written deletes nothing: the alert says that
       nothing was copied, and the selection stays on the sheet.}
  ok  true
  why {The clipboard is a file in your settings folder. When it cannot be written, copy
       and cut say what was not written, why, and what to do; a cut no longer deletes
       what it could not copy. The way back up answered Save on a file that cannot be
       written stays on the level in the same way, with the edits in the window.}
  proof {[P_proc ::other_write_failed_alert] && [P_body ::other_write_failed_words {Nothing was copied}]
         && [P_has src/scheduler.c {if(save_selection(2))}]
         && [P_has src/actions.c {Not going up: '%s' was not saved}]}
}
startup_quiz::add save-unwritable-names-save-as {
  type mc  kind howto  topic {Saving and closing}
  q   {File > Save answers with an alert: the sheet was NOT saved, its file cannot be
       written. Which way out does the alert name?}
  a   {{File > Save as, with another Library chosen in the form}
       {Edit > Make Editable, then File > Save again}
       {Close the window: the autosave file keeps the edits}
       {File > Reload}}
  ok  0
  why {Where the file or its folder is read-only on the disk no Save can write it, also
       not after Edit > Make Editable, and the Save as form proposes that same library.
       Choose a library that can be written in the form; the copy there becomes the sheet in
       the window. A read-only sheet with unsaved edits whose file cannot be written names
       the same way out at File > Save, Ctrl-s, the toolbar and Check and Save.}
  proof {[P_proc ::save_unwritable_alert] && [P_proc ::save_file_unwritable]
         && [P_body ::save_readonly_sentence {save_file_unwritable}]
         && [P_body ::check_and_save {save_file_unwritable}]
         && [P_has src/save.c {save_failed_alert(schname);}]
         && [P_label file.save_as {Save as}]}
}
startup_quiz::add check-and-save {
  type tf  kind shipped  topic {Files}
  q   {File > Check and Save checks the sheet against its symbol and its connectivity,
       saves it, and lists what it found as lines you can click to jump there.}
  ok  true
  why {Esc closes the report. On a read-only view nothing is saved.}
  proof {[P_palette file.check_and_save] && [P_proc ::check_and_save]
         && [P_has src/xschem.tcl {chksave::show}]}
}

# ---------------------------------------------------------------------- Libraries
startup_quiz::add lib-copy-bench {
  type mc  kind howto  topic {Library Manager}
  q   {You copied the cell my_buf3 as fast_buf3. To get a bench fast_buf3_tb that tests the
       new cell, saved simulation states included, you would:}
  a   {{Right-click my_buf3_tb > Copy, tick Copy Hierarchical, name the my_buf3 row fast_buf3}
       {Copy the my_buf3_tb folder in a file manager: the instance is re-pointed on first open}
       {Right-click my_buf3_tb > Rename and type fast_buf3_tb}
       {Copy my_buf3_tb with "Update instance references" set to None}}
  ok  0
  why {The Copy form lists the cells a bench uses. A row named after a cell that is already
       there reads Use existing: nothing is copied over it and the copied bench instantiates
       it. Name the bench fast_buf3_tb first and the form proposes fast_buf3 by itself. The
       copy's saved states simulate the copy.}
  proof {[P_proc ::copyform::execute] && [P_body ::copyform::row_action {return use}]
         && [P_body ::copyform::action_label {Use existing}]
         && [P_has src/copy_form.tcl {-text "Copy Hierarchical"}]
         && [P_body ::libmgr::do_copy_plan {copyform::execute}]}
}
startup_quiz::add lib-copy-state {
  type tf  kind myth  topic {Library Manager}
  q   {A test bench copied in the Library Manager keeps saved simulation states that still
       run the original bench.}
  ok  false
  why {The states of a copy are re-pointed: their design becomes the copy, an include file
       kept inside the cell is read from the copy, and saved plots follow the copy's own
       results. The status bar says how many states were re-pointed, the CIW lists them.}
  proof {[P_body ::copyform::retarget_state {design is now}]
         && [P_body ::libmgr::do_copy_cell {copyform::execute}]
         && [P_body ::copyform::execute {copyform::retarget_state}]}
}
startup_quiz::add lib-autostart {
  type mc  kind howto  topic {Library Manager}
  q   {To have the Library Manager open at every start, your xschemrc would contain:}
  a   {{set launch_library_manager 1}
       {xschem library_manager}
       {set new_file_browser 1}
       {set library_manager_autostart yes}}
  ok  0
  why {launch_library_manager is looked at once the window is up. A bare 'xschem
       library_manager' fails in xschemrc, which is read before the xschem command
       exists; in a --script file it works. By hand: Tools > Library Manager.}
  proof {[P_has src/xinit.c {tclgetboolvar("launch_library_manager")}] && [P_default launch_library_manager 0]
         && ![P_has src/xschem.tcl library_manager_autostart]
         && [P_order src/xinit.c {END SOURCING xschemrc} {Tcl_CreateCommand(interp, "xschem"}]}
}
startup_quiz::add lib-git {
  type tf  kind shipped  topic {Library Manager}
  q   {The Library Manager can keep cells under git revision control: right-click a cell
       to check it out, check it in or cancel the checkout.}
  ok  true
  why {Tools > Library Manager; the entries are on the right-click menus of the Cell and
       View columns.}
  proof {[P_has src/library_manager.tcl {-label "Check out"}]
         && [P_has src/library_manager.tcl {-label "Cancel checkout"}]
         && [P_proc ::libmgr::ctx_checkout_cell] && [P_file src/library_git.tcl]}
}
# Issue 1738. The key is the Cadence profile's, so it is asked there.
startup_quiz::add libmgr-raise-key {
  type mc  kind howto  topic {Library Manager}
  q   {The Library Manager is hidden behind other windows, and the schematic in front of
       you is a new, untitled one. Which key brings the Library Manager to the front?}
  a   {{Ctrl-Alt-S}
       {Ctrl-Alt-N}
       {Ctrl-Alt-H}
       {None: Ctrl-Alt-S needs a schematic that is in a library}}
  ok  0  last 3
  why {Ctrl-Alt-S shows the cell you are viewing, or the selected instance's cell, in the
       Library Manager. When there is nothing to show, as on an untitled schematic, it
       still raises the Library Manager and gives it the keyboard, and the CIW says why no
       cell was located. Ctrl-Alt-N places the cell selected in the Library Manager, and
       Ctrl-Alt-H selects every instance of it in the schematic.}
  only  {[llength [info commands ::cadence::q_key]] > 0}
  proof {[P_hasre src/cadence_style_rc {bind \.drw <Control-Alt-Key-s>\s+.locate_selected_in_libmgr;}]
         && [P_hasre src/cadence_style_rc {bind \.drw <Control-Alt-Key-n>\s+.place_libmgr_selection;}]
         && [P_hasre src/cadence_style_rc {bind \.drw <Control-Alt-Key-h>\s+.select_same_cell;}]
         && [P_order utils/lib_mgr_helpers.tcl {set tag result} {Library Manager raised, nothing located}]
         && [P_hasre utils/lib_mgr_helpers.tcl {\n\s+xschem library_manager\n\s+ciw_echo}]}
}

# ------------------------------------------------------------------- No-connect key
startup_quiz::add cadence-noconn-key {
  type mc  kind howto  topic {No-connect key}
  q   {In the Cadence key set, an output is left open on purpose and wants a no-connect
       symbol. Which key takes the no-connect of the devices library in hand?}
  a   {{Ctrl-Alt-Shift-N}
       {Ctrl-Alt-N}
       {Ctrl-Shift-N}
       {Ctrl-N}}
  ok  0
  why {Ctrl-Alt-Shift-N puts devices/noconn in hand: it follows the pointer, a press puts
       it down, Esc gives it up. Ctrl-Alt-N places the cell selected in the Library Manager,
       Ctrl-Shift-N opens the selected instance's schematic read-only in a new window, and
       Ctrl-N opens a new blank window. Press the keys on this letter with Caps Lock off.}
  only  {[llength [info commands ::cadence::q_key]] > 0}
  proof {[P_hasre src/cadence_style_rc {bind \.drw <Control-Alt-Shift-Key-N>\s+.cadence::place_noconn;}]
         && [P_has utils/cadence_nav.tcl {proc cadence::place_noconn}]
         && [P_has utils/cadence_nav.tcl {xschem cellview_path devices/noconn symbol}]
         && [P_hasre src/cadence_style_rc {bind \.drw <Control-Alt-Key-n>\s+.place_libmgr_selection;}]
         && [P_hasre src/cadence_style_rc {bind \.drw <Control-Shift-Key-N>\s+.cadence::open_inst_sch_readonly;}]
         && [P_hasre src/cadence_style_rc {bind \.drw <Control-Key-n>\s+.cadence::new_blank_window;}]}
}

# -------------------------------------------------------------------------- ASE-L
# ase-open's proof also holds its two menu wrong options to the source: no File
# row of src/actions.csv (build_menu_from_table builds that menu from it) names
# ASE-L as a word in its label or ase::launch in its command, and no Simulation
# entry of src/xschem.tcl names ASE-L as a word, annot_lbl_launch_ase or
# ase::launch, read with continued lines joined. Case is ignored in both.
# test_startup_quiz rows A23 to A28.
startup_quiz::add ase-open {
  type mc  kind howto  topic {ASE-L}
  q   {How do you open ASE-L, the simulation environment, for the schematic in front of you?}
  a   {{Tools > Launch ASE-L}
       {Simulation > Launch ASE-L}
       {File > New ASE-L session}
       {Click Simulate on the menu bar}}
  ok  0
  why {Tools > Launch ASE-L opens a session for the current schematic, or raises the one
       already open for it. The Simulate button is the older, one-shot simulate.}
  proof {[P_has src/xschem.tcl {menubar.tools add command -label [annot_lbl_launch_ase] -command "ase::launch_for_current"}]
         && [annot_lbl_launch_ase] eq {Launch ASE-L} && ![P_has src/xschem.tcl {New ASE-L session}]
         && ![regexp -nocase -line {^[^,]*,[^,]*,file(\.[^,]*)?,("[^"]*|[^,"]*)\mASE-L\M} [P_text src/actions.csv]]
         && ![regexp -nocase -line {^[^,]*,[^,]*,file(\.[^,]*)?,("[^"]*"|[^,"]*),("[^"]*"|[^,"]*),("[^"]*|[^,"]*)\mase::launch} [P_text src/actions.csv]]
         && ![regexp -nocase {menubar\.simulation add[^\n]*(\mASE-L\M|annot_lbl_launch_ase|ase::launch)} [regsub -all {\\\n\s*} [P_text src/xschem.tcl] { }]]}
}
startup_quiz::add ase-xyce {
  type tf  kind upcoming  topic {ASE-L}
  q   {ASE-L can run a simulation with Xyce as well as with ngspice.}
  ok  false
  why {ASE-L drives ngspice only for now, though it is built so that other simulators can
       be added. The older Simulation menu can already use Xyce.}
  proof {[P_proc ::ase::backend_names] && [ase::backend_names] eq {ngspice}}
}
startup_quiz::add ase-state {
  type tf  kind shipped  topic {ASE-L}
  q   {An ASE-L setup can be saved as a view of the cell, next to its schematic and symbol,
       and loaded again later.}
  ok  true
  why {In ASE-L: Session > Save State and Session > Load State. The saved state also shows
       up in the Library Manager as a view of the cell.}
  proof {[P_has src/ase_window.tcl {mb.session add command -label {Save State}}]
         && [P_has src/ase_window.tcl {mb.session add command -label {Load State}}]}
}
startup_quiz::add ase-tilde {
  type mc  kind howto  topic {ASE-L}
  q   {In ASE-L, what does Ctrl-clicking the ~ button do?}
  a   {{Updates the output values without plotting}
       {Plots the outputs into a new window}
       {Runs the simulation again}
       {Clears the Outputs list}}
  ok  0
  why {A plain click on ~ plots the outputs and updates their values; with Ctrl it only
       updates the values.}
  proof {[P_proc ::ase::ui::lbl_plot_outputs]
         && [ase::ui::lbl_plot_outputs] eq {Plot outputs and update values (Ctrl-click: values only)}
         && [P_has src/ase_window.tcl {bind $top.strip.plot <Control-Button-1>}]}
}
startup_quiz::add ase-results {
  type tf  kind shipped  topic {ASE-L}
  q   {ASE-L can keep a run's results under a name of your choice, and later switch back to
       them or delete them.}
  ok  true
  why {In ASE-L: Results > Save..., Select... and Delete...}
  proof {[P_proc ::ase::ui::rsave_dialog] && [P_proc ::ase::ui::rsel_dialog] && [P_proc ::ase::ui::rdel_dialog]}
}
startup_quiz::add ase-dest {
  type mc  kind howto  topic {ASE-L}
  q   {Where do the plots of ASE-L's ~ button go, unless you say otherwise?}
  a   {{They replace the plots ASE-L made before}
       {They are added to what is already there}
       {Into a new sub-window}
       {Into a new viewer window}}
  ok  0
  why {The drop-down in ASE-L's status bar offers Append, Replace, New SubWin and New Win,
       and starts at Replace: ASE-L's own earlier plots are replaced, and what you plotted
       yourself stays. 'set ase_plot_dest append' in an rc file changes the start.}
  proof {[P_proc ::ase::ui::plot_dest_labels]
         && [ase::ui::plot_dest_labels] eq {Append Replace {New SubWin} {New Win}}
         && [P_proc ::ase::plot_dest_default] && [P_default ase_plot_dest {}]}
}

# -------------------------------------------------------------------- Direct Plot
startup_quiz::add direct-plot {
  type tf  kind shipped  topic {Plotting}
  q   {With Direct Plot you click nets on the schematic, press Esc, and they are plotted in
       the waveform viewer.}
  ok  true
  why {ASE-L: Results > Direct Plot. Click a wire or net label for its voltage, the body
       of a source or ammeter for its current, or a device pin for the current into it; the
       pin gets an ellipse in its trace's colour. A pin's current is plotted only if the
       last run saved it (Outputs > To Be Saved > Select On Design, run). Otherwise a
       source's or ammeter's pin plots the device's current, sign reversed on its second
       pin.}
  proof {[P_has src/ase_window.tcl {mb.results add command -label {Direct Plot}}] && [P_proc ::ase::ui::direct_plot]
         && [P_sub pin_at] && [P_body ::ase::ui::sod_click {ase::ui::sod_terminal_at}]
         && [P_body ::ase::ui::sod_terminal_pick {ase::raw_vectors_present}]
         && [P_body ::ase::ui::sod_terminal_pick {ase::ui::sod_terminal_as_source}]
         && [P_body ::ase::ui::sod_terminal_pick {ase::ui::sod_source_standin_notes}]
         && [P_body ::ase::ui::sod_source_standin_notes {is the negative of that trace}]
         && [P_sub pin_marker] && [P_body ::ase::ui::dp_hilight {xschem pin_marker add}]}
}
startup_quiz::add direct-plot-rectangle {
  type mc  kind howto  topic {Plotting}
  q   {In ASE-L's Direct Plot, how do you pick several nets in one stroke?}
  a   {{Press and drag a rectangle to the left across them}
       {Double-click any one of them}
       {Select them first, then start Direct Plot}
       {It cannot be done: one click per net}}
  ok  0
  why {A rectangle dragged to the left takes every net it crosses; dragged to the right it
       takes the nets wholly inside it. That is the editor's own rule for its selection
       rectangle (select_touch). Nets only: a pin or a source is picked by a click. A net
       label counts when the rectangle crosses its name. A bus opens its bit dialog. Esc
       while you drag cancels the rectangle. The same works in Outputs > Select On Design.}
  proof {[P_proc ::ase::ui::sod_rect] && [P_sub nets_in] && [P_sub pick_band]
         && [P_has src/select.c {int inst_touched_by_rect(}]
         && [P_has src/scheduler.c {inst_touched_by_rect(i, x1, y1, x2, y2)}]
         && [P_body ::ase::ui::sod_rect {xschem nets_in}]
         && [P_body ::ase::ui::sod_drag {xschem pick_band start}]
         && [P_body ::ase::ui::sod_slots {ase::ui::sod_drag_script}]
         && [P_body ::ase::ui::sod_esc {xschem pick_band cancel}]
         && [P_default select_touch 1]}
}
startup_quiz::add direct-plot-take-back {
  type tf  kind shipped  topic {Plotting}
  q   {In Direct Plot, clicking a net that is already queued takes it out of the plot
       again.}
  ok  true
  why {A second click on a queued net, source or pin takes it back and takes its colour off
       the schematic; the other picks keep their colours. In Outputs > Select On Design the
       row goes back to what it was before you picked it. A rectangle drawn over picked
       nets takes them back too, and a double click counts as one click.}
  proof {[P_proc ::ase::ui::dp_unqueue] && [P_proc ::ase::ui::sod_unqueue]
         && [P_body ::ase::ui::sod_click {ase::ui::sod_toggle $key $exs $kind $token 1}]
         && [P_body ::ase::ui::sod_toggle {ase::ui::sod_take_back $key $exs $kind $token}]
         && [P_body ::ase::ui::sod_terminal_pick {ase::ui::sod_take_back}]
         && [P_sub unhilight_netname] && [P_sub unhilight_instname]
         && [P_body ::ase::ui::dp_unhilight {xschem unhilight_netname}]
         && [P_body ::ase::ui::sod_up {$again eq {1}}]}
}
startup_quiz::add pick-rectangle-takes-back {
  type tf  kind shipped  topic {Picking signals}
  q   {In Direct Plot or Select On Design, a rectangle dragged over nets that are picked
       already takes them back, and adds the nets in it that were not picked.}
  ok  true
  why {A rectangle follows the click's rule for every net it takes: a picked net is taken
       back, with its colour and its trace or row; any other is added. One rectangle can
       do both, and drawing it again undoes it. If Direct Plot ends with nothing picked,
       Esc plots nothing and the Waveform Viewer is left as it is: it is not opened with
       an empty strip.}
  proof {[P_proc ::ase::ui::sod_toggle]
         && [P_body ::ase::ui::sod_rect {ase::ui::sod_toggle $key $exs voltage $net}]
         && [P_body ::ase::ui::sod_toggle {ase::ui::sod_take_back $key $exs $kind $token}]
         && [P_proc ::ase::ui::dp_nothing_words]
         && [P_body ::ase::ui::sod_end {ase::ui::dp_nothing_words}]
         && [P_body ::ase::ui::dp_finish {catch {wviewer::plot_undo_back $key $ut}}]
         && [P_proc ::wviewer::plot_undo_back]}
}
startup_quiz::add pick-mode-own-colours {
  type tf  kind shipped  topic {Net highlight}
  q   {You have a few nets highlighted, enter Outputs > To Be Saved > Select On Design, pick
       two more nets and press Esc. The schematic then shows your highlights exactly as they
       were before the mode.}
  ok  true
  why {A pick mode sets your highlights aside when you enter it and shows only its own marks:
       in Select On Design the nets, sources and pins the session saves, in one colour; a
       pick adds to them, a second click takes away. Esc puts your highlights back. Direct
       Plot (Ctrl-4) starts clear too, but a plot keeps its traces' colours; your highlights
       return only when nothing was plotted.}
  proof {[P_proc ::ase::ui::sod_hi_take] && [P_proc ::ase::ui::sod_hi_restore]
         && [P_proc ::ase::ui::sod_hi_saved]
         && [P_body ::ase::ui::select_on_design {ase::ui::sod_hi_take $key}]
         && [P_body ::ase::ui::select_on_design {ase::ui::sod_hi_saved $key}]
         && [P_body ::ase::ui::sod_hi_take {xschem hilight_snapshot -clear}]
         && [P_body ::ase::ui::sod_hi_restore {xschem hilight_restore $snap}]
         && [P_body ::ase::ui::sod_end {ase::ui::sod_hi_restore $snap}]
         && [P_body ::ase::ui::sod_end {![llength $queue] || $drawn eq {0}}]
         && [P_body ::ase::ui::sod_click {ase::ui::sod_hi_object $key $kind $token}]
         && [P_sub hilight_snapshot] && [P_sub hilight_restore]}
}
startup_quiz::add device-own-highlight-stays {
  type tf  kind shipped  topic {Net highlight}
  q   {You select a device and highlight it, then highlight a net and take that net's
       highlight off again. The device keeps its highlight, also when it is a device that
       takes the colour of its nets.}
  ok  true
  why {A highlight you put on a device, a net label or a pin by itself is yours: it stays
       through any net highlighted and unhighlighted, a descend and the way back, undo and
       redo, a netlist and a pick mode. Take it off with unhighlight on the selected device
       or with unhighlight all. A device with highlight=true and the option to colour such
       devices follows its nets only while you have not highlighted it yourself.}
  proof {[P_has src/hilight.c {void hilight_inst_own(int i, int value)}]
         && [P_has src/hilight.c {hilight_inst_own(n, xctx->hilight_color)}]
         && [P_has src/hilight.c {if(hilight_inst_own_value(i, &own_value))}]
         && [P_has src/scheduler.c {hilight_inst_own(inst, xctx->hilight_color)}]
         && [P_sub hilight_instname] && [P_sub unhilight_instname] && [P_sub unhilight_all]}
}
startup_quiz::add sod-shows-saved-pins {
  type tf  kind shipped  topic {Plotting}
  q   {When you enter Outputs > To Be Saved > Select On Design, the pins whose currents the
       session already saves are marked on the schematic.}
  ok  true
  why {ASE-L draws an ellipse on each pin whose terminal current the session already asks the
       simulator for: a ticked row of the Saves tab, or a pin an expression on the Measures
       tab reads. Descend into a block and the pins saved there are marked too. The marks go
       when you press Esc. So a schematic needs no ammeter to show where a pin's current is
       saved; tools/migrate/probes_to_saves.py takes the old ones out.}
  proof {[P_proc ::ase::ui::sod_mark_saved] && [P_proc ::ase::ui::sod_saved_pins]
         && [P_body ::ase::ui::select_on_design {ase::ui::sod_mark_saved $key}]
         && [P_body ::ase::ui::sod_prompt_pump {ase::ui::sod_mark_saved $key}]
         && [P_body ::ase::ui::sod_saved_terminals {ase::probe_asked}]
         && [P_body ::ase::ui::sod_mark_saved {pin_marker add -fast -layer [ase::ui::sod_saved_layer] -tag save}]
         && [P_body ::ase::ui::sod_saved_layer {return 16}]
         && [P_body ::ase::ui::sod_mark_saved {dict exists $have}]
         && [P_sub pin_marker] && [P_file tools/migrate/probes_to_saves.py]}
}
startup_quiz::add viewer-plot-mode-key {
  type tf  kind shipped  topic {Plotting}
  q   {In a waveform viewer window, Ctrl+Shift+M switches the plot between single-plot and
       multi-plot mode.}
  ok  true
  why {The same as Options > Plot Mode in the viewer. The pointer only has to be over the
       plot: a viewer takes its keys without a click in it first, and a schematic editing
       key typed there does nothing. In the Cadence profile, Ctrl+Shift+4 switches the
       mode from the schematic window.}
  proof {[P_has src/wave_viewer.tcl {bind WaveViewer <Control-Shift-Key-M> {wviewer::plot_mode_toggle_at %W; break}}]
         && [P_has src/wave_viewer.tcl {proc wviewer::plot_mode_toggle_at }]
         && [P_has src/wave_viewer.tcl {-accelerator Ctrl+Shift+M}]
         && [P_has src/wave_viewer.tcl {add cascade -label {Plot Mode}}]
         && [P_hasre src/cadence_style_rc {bind \.drw <Control-Shift-Key-4>\s+\{ase::plot_mode_for_current invert;\s+break\}}]}
}
# Issue 1780, the user's ruling of 2026-11-27: every Direct Plot is one undo
# step in the viewer.
startup_quiz::add direct-plot-one-undo {
  type tf  kind shipped  topic {Plotting}
  q   {In the waveform viewer, pressing u right after a Direct Plot takes out exactly the
       nets that plot added, and nothing more.}
  ok  true
  why {Every Direct Plot is one undo step, and so is every difference of two nets sent
       from the schematic: u takes the nets of the last one out and U puts them back, also
       when that plot was the first thing done in the viewer, and whether or not it left
       waveforms on an earlier run. A plot that changed nothing is no step.}
  proof {[P_proc ::wviewer::plot_undo_open] && [P_proc ::wviewer::plot_undo_close]
         && [P_body ::ase::ui::dp_finish {catch {set ut [wviewer::plot_undo_open $key]}}]
         && [P_body ::ase::ui::dp_finish {catch {wviewer::plot_undo_close $key $ut}}]
         && [P_body ::ase::ui::pd_finish {catch {set ut [wviewer::plot_undo_open $key]}}]
         && [P_body ::ase::ui::pd_finish {catch {wviewer::plot_undo_close $key $ut}}]
         && [P_body ::wviewer::plot_undo_open {if {![wviewer::push_undo $token]} { return {} }}]
         && [P_body ::wviewer::plot_undo_close {lassign $was undo_hist($token) redo_hist($token)}]}
}

# ---------------------------------------------------------------- Waveform viewer
startup_quiz::add wv-open {
  type mc  kind howto  topic {Waveform viewer}
  q   {The Waveform Viewer is a window of its own, with tabs, strips and a signal browser.
       Where do you open it by hand?}
  a   {{In the ASE-L window: Tools > Waveform Viewer}
       {In the schematic window: View > Waveform Viewer}
       {In the schematic window: File > Waveform Viewer}
       {It opens by itself whenever a schematic is loaded}}
  ok  0
  why {The viewer belongs to an ASE-L session, so it is on ASE-L's own Tools menu. It also
       comes up by itself when a run ends with outputs to plot.}
  proof {[P_proc ::ase::ui::lbl_waveform_viewer] && [ase::ui::lbl_waveform_viewer] eq {Waveform Viewer}
         && [P_has src/ase_window.tcl {mb.tools add command -label [ase::ui::lbl_waveform_viewer]}]
         && ![P_has src/xschem.tcl {-label "Waveform Viewer"}] && ![P_has src/xschem.tcl {-label {Waveform Viewer}}]}
}
startup_quiz::add wv-tabs {
  type tf  kind shipped  topic {Waveform viewer}
  q   {The waveform viewer has tabs, and a tab can be divided into sub-windows.}
  ok  true
  why {Inside the viewer: File > New Tab (Ctrl+N) and Graph > New SubWin (Ctrl+Shift+N).}
  proof {[P_proc ::wviewer::new_tab_at] && [P_proc ::wviewer::new_subwin_at]
         && [P_has src/wave_viewer.tcl {bind WaveViewer <Control-Key-n> {wviewer::new_tab_at %W; break}}]}
}
startup_quiz::add wv-divider {
  type tf  kind upcoming  topic {Waveform viewer}
  q   {In the waveform viewer you can drag the divider between two sub-windows to make one
       of them bigger.}
  ok  false
  why {Sub-windows share the space equally for now. Dragging the divider is planned.}
  proof {[P_proc ::wviewer::sw_bound] && [info args ::wviewer::sw_bound] eq {j m v1 v2}
         && ![regexp {sw_drag|sw_resize|sw_divider|sw_frac|sw_ratio|sw_weight} [P_text src/wave_viewer.tcl]]}
}
startup_quiz::add wv-strips {
  type mc  kind upcoming  topic {Waveform viewer}
  q   {Which of these waveform viewer commands is not built yet?}
  a   {{Split Strip} {Move to Separate Strip} {Delete Empty Strips} {Combine Strips}}
  ok  3
  why {Split Strip, Move to Separate Strip and Delete Empty Strips are all there. Combine
       Strips is on the wish list.}
  proof {[P_has src/wave_viewer.tcl {Split Strip}] && [P_has src/wave_viewer.tcl {-label {Move to Separate Strip}}]
         && [P_has src/wave_viewer.tcl {Delete Empty Strips}]
         && ![regexp -nocase {combine} [P_text src/wave_viewer.tcl]]}
}
startup_quiz::add wv-clear {
  type mc  kind howto  topic {Waveform viewer}
  q   {In the waveform viewer, what does Ctrl+D (Clear All) remove?}
  a   {{Every strip and trace; the loaded results stay, so you can plot again at once}
       {Every strip and trace, and the loaded results, so you must simulate again}
       {Only the selected traces}
       {Only the markers}}
  ok  0
  why {Clear All empties the window but keeps the results it was showing, the plot mode and
       the cursors. Ctrl+E deletes all markers, and e deletes the empty strips.}
  proof {[P_has src/wave_viewer.tcl {bind WaveViewer <Control-Key-d> {wviewer::clear_all_at %W; break}}]
         && [P_has src/wave_viewer.tcl {bind WaveViewer <Control-Key-e> {wviewer::delete_all_markers_at %W; break}}]
         && [P_has src/wave_viewer.tcl {bind WaveViewer <Key-e> {wviewer::delete_empty_strips_at %W; break}}]
         && [P_proc ::wviewer::clear_all] && ![P_body ::wviewer::clear_all {xschem raw clear}]}
}
startup_quiz::add wv-undo {
  type tf  kind shipped  topic {Waveform viewer}
  q   {In the waveform viewer, u undoes your last change to the layout, such as moving or
       deleting a trace, and Shift+U redoes it.}
  ok  true
  why {The viewer keeps its own undo history, separate from the schematic's.}
  proof {[P_has src/wave_viewer.tcl {bind WaveViewer <Key-u> {wviewer::undo_at %W; break}}]
         && [P_has src/wave_viewer.tcl {bind WaveViewer <Key-U> {wviewer::redo_at %W; break}}]}
}

# ----------------------------------------------------------- Waveform viewer zoom
startup_quiz::add wv-wheel-one-axis {
  type tf  kind shipped  topic {Waveform viewer zoom}
  q   {In the Waveform Viewer, Ctrl+Shift+wheel zooms the X axis alone and
       Alt+Shift+wheel the Y axis alone, with the pointer anywhere in the graph.}
  ok  true
  why {Both keep the value under the pointer where it is. Ctrl+Shift+wheel zooms X on
       every strip of the subwindow, so the stack stays aligned; Alt+Shift+wheel zooms Y
       on the strip under the pointer. Ctrl+wheel still zooms both axes in the plot and
       one axis over its numbers; the plain wheel pans Y and Shift+wheel pans X.}
  proof {[P_bodyre ::wviewer::strip_bindings {<Control-Shift-Button-4>[^\n]*wheel_bind %W up ctrlshift}]
         && [P_bodyre ::wviewer::strip_bindings {<Alt-Shift-Button-4>[^\n]*wheel_bind %W up altshift}]
         && [P_bodyre ::wviewer::strip_bindings {<Control-Shift-MouseWheel>[^\n]*ctrlshift}]
         && [P_bodyre ::wviewer::strip_bindings {<Alt-Shift-MouseWheel>[^\n]*altshift}]
         && [P_body ::wviewer::wheel {$mods eq {ctrlshift} ? {x} : {y}}]}
}
startup_quiz::add wv-zoom-undo {
  type tf  kind shipped  topic {Waveform viewer zoom}
  q   {In the Waveform Viewer, u takes back the last zoom whichever way it was made:
       the wheel, Z and Ctrl+Z, a right-button box, a drag over the axis numbers, or
       Fit. A quick turn of several wheel steps comes back as one.}
  ok  true
  why {Every zoom is a step of the viewer's own undo history, and Shift+U gives it
       again. An axis that was automatic comes back automatic. Wheel steps within half
       a second of each other are one step. Only the pans (wheel, Shift+wheel, the
       arrows, the middle button) are not steps: u after a pan takes back the edit
       before it.}
  proof {[P_proc ::wviewer::zoom_step]
         && [P_body ::wviewer::wheel {wviewer::zoom_step $token $dir $gi $px $py $ax [wviewer::zoom_burst $token]}]
         && [P_body ::wviewer::graph_zoom {wviewer::zoom_step $token $dir $gi $px $py {} [wviewer::zoom_burst $token]}]
         && [P_body ::wviewer::zoom_step {wviewer::push_undo $token}]
         && [P_body ::wviewer::zoom_burst {$dt < $zoom_gap}]
         && [P_body ::wviewer::zoom_burst {[wviewer::zoom_clock] - $t}]
         && [P_body ::wviewer::zoom_clock {clock milliseconds}]
         && [P_has src/wave_viewer.tcl {variable zoom_gap 500}]
         && [P_body ::wviewer::btn3_filter {wviewer::zoom_note $ztok $zview}]
         && [P_body ::wviewer::strip_drag_release {wviewer::zoom_note $token $zview}]
         && [P_body ::wviewer::zoom_note {wviewer::push_undo $token}]
         && [P_body ::wviewer::fit {wviewer::push_undo $token}]
         && ![P_body ::wviewer::pan_x {push_undo}]}
}
startup_quiz::add wv-fit-auto {
  type tf  kind myth  topic {Waveform viewer zoom}
  q   {In the Waveform Viewer, View > Fit (or f) pins the axes to the fitted window:
       the next simulation run is drawn in that window until you fit again.}
  ok  false
  why {Fit shows the whole wave and leaves the axes automatic, so the next run is
       fitted again by itself, also when its signals are larger or its sweep is
       longer. A range you had set on a strip is replaced by Fit, and u takes the Fit
       back.}
  proof {[P_body ::wviewer::fit {dict set G $t {}}]
         && ![P_body ::wviewer::fit {xschem getprop rect 2 $gi $t}]
         && [P_body ::wviewer::fit {wviewer::push_undo $token}]}
}
startup_quiz::add wv-axes-suffix {
  type tf  kind shipped  topic {Waveform viewer zoom}
  q   {In Graph > Axes... of the Waveform Viewer a limit can be typed with an
       engineering suffix: 50u for X min, 2.5n, 1k, 1meg.}
  ok  true
  why {The fields read a number as the forms of ASE-L read it: f p n u m k meg g t in
       either case, a unit after it if you like (50us). m is milli, meg is mega, a
       capital M alone is milli too (the viewer says so). 2V is refused. Blank is an
       automatic axis. On a logarithmic axis too: 1k there is 1 kHz.
       Opened again, the dialog shows the stored number (50e-6). The typed
       wviewer::zoom_to reads the same way.}
  proof {[P_body ::wviewer::num_read {ase::si_parse $p $sufs}]
         && [P_body ::wviewer::axes_judge {wviewer::num_read $v $sufs}]
         && [P_bodyre ::wviewer::axes_ok {wviewer::axes_judge \[lindex \[wviewer::shared_graphs}]
         && [wviewer::num_read 50u [wviewer::num_suffixes]] eq {ok 50e-6}
         && [wviewer::num_read 2V [wviewer::num_suffixes]] eq {bad}
         && [wviewer::axes_judge {logx 1} {x1 1k} [wviewer::num_suffixes]] eq {ok {x1 3}}}
}
startup_quiz::add wv-axes-log-values {
  type mc  kind howto  topic {Waveform viewer axes}
  q   {A Bode plot in the Waveform Viewer has a logarithmic X axis. In Graph >
       Axes... you want it from 1 kHz to 1 MHz. What do you type for X min and X max?}
  a   {{1k and 1meg: a logarithmic axis takes and shows the values themselves}
       {3 and 6: a logarithmic axis counts powers of ten}
       {log(1k) and log(1meg)}
       {Nothing: a logarithmic axis is always fitted}}
  ok  0
  why {The fields of a logarithmic axis hold values, with suffixes as on a linear
       one, and show them when the dialog is opened again (1e3, 1e6). A plain 3 is
       3 Hz. Zero and negative limits are refused: such an axis has neither. A
       command typed by hand reads the same way. In a file (a session log, a
       script) a plain 3 is the power, as it always was; 1k and 10^3 mean the same
       everywhere.}
  proof {[P_proc ::wviewer::log_read]
         && [P_body ::wviewer::axes_judge {wviewer::log_read $v $sufs}]
         && [wviewer::log_read 1k [wviewer::num_suffixes]] eq {ok 3}
         && [wviewer::log_read 0u [wviewer::num_suffixes]] eq {bad logneg}
         && [wviewer::log_val 6] eq {1e6}
         && [P_body ::wviewer::axes_shown {wviewer::log_say $lg [dict get $out $k] value}]}
}
startup_quiz::add wv-split-axis-kind {
  type tf  kind shipped  topic {Waveform viewer axes}
  q   {Graph > Split Strip on a Bode plot in the Waveform Viewer gives every strip it
       makes the logarithmic X axis of the strip it was split from.}
  ok  true
  why {The strips that Split Strip and Move to Separate Strip make take Log X and the
       Y unit (dB, deg) of the strip they come from, and its X window; so does an
       empty strip they use instead, unless you set a tick on it. Log Y is not
       taken: the new strip's Y is fitted. For a linear strip beside a logarithmic
       one, untick Log X for it in Graph > Axes... while Shared X Axis is off.}
  proof {[P_body ::wviewer::move_trace_in_graphs {set D [dict replace $D logx [wviewer::dget $S logx 0]]}]
         && [P_has src/wave_viewer.tcl {-command [list wviewer::split_strip $gi $token kind2]}]
         && [P_body ::wviewer::split_target_strip {$token kind2}]
         && [wviewer::strip_untouched [wviewer::empty_graph]] == 1
         && [wviewer::dget [lindex [wviewer::split_graph_in_graphs [list [dict create traces {{expr a name a vec a color 4} {expr b name b vec b color 5}} logx 1 logy 0 x1 3 x2 6 y1 {} y2 {}]] 0 -1 0 2] 1] logx 0] == 1}
}
startup_quiz::add wv-drag-empty-strip-kind {
  type tf  kind myth  topic {Waveform viewer axes}
  q   {In the Waveform Viewer, a trace of a Bode plot dragged onto an empty strip that
       Graph > Add Graph put there leaves a linear strip beside the logarithmic one.}
  ok  false
  why {An empty strip nobody set anything on takes the kind of the trace that lands
       on it, dragged or pasted: Log X and the Y unit (dB, deg) of the strip the
       trace comes from, as Split Strip does. A strip you set keeps its own: tick
       Log X or Log Y for the empty strip in Graph > Axes... first and the trace
       lands on those ticks. u takes the move back, and the strip is as it was.}
  proof {[wviewer::land_born 2 [wviewer::empty_graph]] == 1
         && [wviewer::land_born 2 [dict replace [wviewer::empty_graph] logy 1]] == 2
         && [P_body ::wviewer::trace_drag_drop {$to $token kind2}]
         && [P_body ::wviewer::paste_traces {$colors $kinds}]
         && [wviewer::dget [lindex [wviewer::move_trace_in_graphs [list [dict create traces {{expr a name a vec a color 4} {expr b name b vec b color 5}} logx 1 logy 0 x1 3 x2 6 y1 {} y2 {}] [wviewer::empty_graph]] 0 1 1 [wviewer::land_born 2 [wviewer::empty_graph]]] 1] logx 0] == 1}
}
startup_quiz::add wv-emptied-strip-unit {
  type tf  kind myth  topic {Waveform viewer axes}
  q   {In the Waveform Viewer, a strip that showed phase traces in deg still reads in
       deg after its last trace was deleted or moved away, and so does the next
       trace moved onto it.}
  ok  false
  why {A strip that is emptied drops its Y unit: the unit belongs to the traces, and
       they have left. A trace that lands on the strip afterwards (a drag, a paste,
       Split Strip, Move to Separate Strip) reads in its own unit, so a magnitude
       is no longer labelled in degrees. u brings the traces back, and the unit
       with them.}
  proof {[dict exists [wviewer::strip_emptied [dict create traces {} logx 1 logy 0 x1 {} x2 {} y1 {} y2 {} yunit deg]] yunit] == 0
         && [P_body ::wviewer::delete_in_graphs {wviewer::strip_emptied $G}]
         && [P_body ::wviewer::move_trace_in_graphs {wviewer::strip_emptied $S}]}
}
startup_quiz::add wv-undo-after-run {
  type mc  kind howto  topic {Waveform viewer undo}
  q   {A bench was plotted from a transient run. ASE-L then runs an AC analysis and
       plots the same outputs as a Bode plot in the Waveform Viewer. What does the
       first u do there?}
  a   {{It leaves the Bode plot as it is; the u after it takes back your last edit}
       {It unticks Log X, so the Bode plot turns linear}
       {It deletes the traces of the run}
       {It starts the simulation again}}
  ok  0
  why {The plot of a run is one step for u. Going back to the plot it replaced
       holds the same traces, and the logarithmic X axis the AC plot set stays; a
       Y range you had typed comes back. A Log X you had set to another kind than
       the plot's own, which the run overwrote, comes back with that u too. A run
       that plots other traces: u brings the replaced traces back, on the X axis
       the data in view is plotted on.}
  proof {[P_body ::wviewer::owned_clear {wviewer::replace_step_mark $token}]
         && [P_body ::wviewer::axes_write {wviewer::xkind_user $own}]
         && [P_body ::wviewer::replace_step_kind {xkindby}]
         && [P_body ::wviewer::history_step {wviewer::replace_step_kind $snap}]
         && [wviewer::dget [lindex [lindex [wviewer::replace_step_kind [list [list [dict create traces {{expr a name a vec a color 4}} logx 0 logy 0 x1 {} x2 {} y1 0.5 y2 1.5]] 0 {} replace] [list [dict create traces {{expr a name a vec a color 4}} logx 1 logy 0 x1 {} x2 {} y1 {} y2 {}]]] 0] 0] logx 0] == 1
         && [wviewer::dget [wviewer::xkind_user [dict create traces {{expr a name a vec a color 4}} logx 0] ac] xkindby -] eq {user}
         && [wviewer::dget [wviewer::xkind_user [dict create traces {{expr a name a vec a color 4}} logx 1] ac] xkindby -] eq {-}}
}
startup_quiz::add wv-undo-keeps-automatic {
  type tf  kind shipped  topic {Waveform viewer undo}
  q   {In the Waveform Viewer, after Split Strip and u, a strip whose axes were
       automatic is automatic again: the next run on a longer sweep is fitted.}
  ok  true
  why {u gives back the strip as it was, not only its picture. An axis that was
       automatic before a split, a move or a delete follows the next run after u;
       a window you zoomed with the mouse comes back as you left it; an axis you
       typed in Graph > Axes... keeps its numbers.}
  proof {[P_body ::wviewer::push_undo {$foldnote($token)}]
         && [P_body ::wviewer::capture_live_graph_state {set foldnote($token)}]
         && [P_body ::wviewer::state_apply {wviewer::step_keep}]}
}
startup_quiz::add wv-axis-menu-is-undo-step {
  type tf  kind shipped  topic {Waveform viewer undo}
  q   {In the Waveform Viewer, Linear or Log picked in the right-click menu of an
       axis is an undo step: u takes the choice back.}
  ok  true
  why {The menu of the axis numbers and the two ticks of Graph > Axes... are one
       choice with two doors, and u treats them alike: it gives back the scale
       and the window the axis showed, and U gives the choice again.}
  proof {[P_body ::wviewer::set_axis_scale {wviewer::push_undo $token}]
         && [P_body ::wviewer::set_axis_scale {wviewer::log_action [list wviewer::set_axis_scale $token $gi $axis $log]}]}
}
startup_quiz::add wv-undo-that-shows-nothing-says-so {
  type mc  kind howto  topic {Waveform viewer undo}
  q   {After a run that plotted the same traces again you press u in the Waveform
       Viewer and the picture does not change. How do you know the key arrived?}
  a   {{The viewer's status line says which step u took and what to press next}
       {A dialog box pops up over the plot}
       {The plot flashes once}
       {You cannot tell}}
  ok  0
  why {The plot of a run is one step for u, and going back to the plot it replaced
       can show the same picture. The status line at the bottom of the viewer then
       reads, behind the plot mode: press u again: plot step, no change. It also
       says when there is nothing to undo or to redo. The word goes at your next
       edit, and it never takes the place of the pointer's readout.}
  proof {[P_body ::wviewer::history_step {wviewer::status_note $token [wviewer::step_word $dir $sn_kind}]
         && [P_body ::wviewer::status_refresh {wviewer::status_noted $txt $stnote($token)}]
         && [wviewer::step_word undo run 1] eq {press u again: plot step, no change}
         && [wviewer::step_word redo run 0] eq {no more to redo: plot step, no change}
         && [P_body ::wviewer::status_refresh {wviewer::status_fits $w $with}]
         && [wviewer::step_word undo none 0] eq {u: nothing to undo}}
}
startup_quiz::add wv-undo-brings-back-only-a-typed-y {
  type tf  kind shipped  topic {Waveform viewer undo}
  q   {In the Waveform Viewer, u after a run's plot brings back a Y range you typed
       in Graph > Axes..., but not a Y window the strip merely stored (after Delete
       Empty Strips or a split): there the curves stay fitted.}
  ok  true
  why {A window nobody typed should not come back over the curves of another
       analysis. A Y range typed in Graph > Axes... is marked as yours and comes
       back with u; a window a strip stored on the way, and a zoom, are left out,
       so the new curves stay in view.}
  proof {[P_body ::wviewer::axes_write {wviewer::ytyped_mark $own}]
         && [P_body ::wviewer::apply_range {wviewer::ytyped_mark $G}]
         && [P_body ::wviewer::replace_step_kind {wviewer::ytyped_is $A}]
         && [wviewer::dget [lindex [lindex [wviewer::replace_step_kind [list [list [dict create traces {{expr a name a vec a color 4}} logx 0 logy 0 x1 {} x2 {} y1 0.9 y2 0.92]] 0 {} replace] [list [dict create traces {{expr a name a vec a color 4}} logx 1 logy 0 x1 {} x2 {} y1 {} y2 {}]]] 0] 0] y1 -] eq {}
         && [wviewer::dget [lindex [lindex [wviewer::replace_step_kind [list [list [wviewer::ytyped_mark [dict create traces {{expr a name a vec a color 4}} logx 0 logy 0 x1 {} x2 {} y1 1 y2 100]]] 0 {} replace] [list [dict create traces {{expr a name a vec a color 4}} logx 1 logy 0 x1 {} x2 {} y1 {} y2 {}]]] 0] 0] y1 -] == 1}
}
startup_quiz::add wv-clear-all-undo {
  type mc  kind howto  topic {Waveform viewer undo}
  q   {You pressed Ctrl+D in the Waveform Viewer by mistake and every strip is gone.
       How do you get them back?}
  a   {{Press u: Clear All is one undo step}
       {There is no way back: Clear All cannot be undone}
       {Press Ctrl+R to read the results again}
       {Run the simulation again}}
  ok  0
  why {Since issue 2222 Clear All (Ctrl+D, Graph > Clear All) is one undo step like every
       other removal of the viewer: u gives the strips back with their waveforms, markers,
       selection and zoom, and U empties the window again. And only Ctrl+D itself is Clear
       All: pressed with Alt held, or with the X server's Mod4 or Mod5 modifier held (which
       keys carry those is the keyboard map's), the chord takes nothing away.}
  proof {[P_body ::wviewer::clear_all {wviewer::step_holds_view $token $view}]
         && [P_proc ::wviewer::step_holds_view]
         && [P_has src/wave_viewer.tcl {foreach wv_mod {Mod4 Mod5}}]
         && [P_has src/wave_viewer.tcl {bind WaveViewer $wv_up {continue}}]}
}
startup_quiz::add wv-strip-drops-unit-for-other-unit {
  type tf  kind shipped  topic {Waveform viewer axes}
  q   {In the Waveform Viewer, a phase trace dragged onto a strip that reads in dB
       makes that strip drop the dB behind its Y numbers.}
  ok  true
  why {A strip shows a unit only while every trace on it shares it. A trace of
       another unit that is dragged or pasted onto the strip takes the unit off,
       as a plot onto that strip always did; the strip keeps its ticks and its
       windows. Drag the trace away again and the strip reads in dB again, and
       the trace's own strip in degrees.}
  proof {[wviewer::land_born 2 [dict create traces {{expr a name a vec a color 4}} logx 1 yunit dB]] == 3
         && ![dict exists [lindex [wviewer::move_trace_in_graphs [list [dict create traces {{expr p name p vec p color 5}} logx 1 yunit deg] [dict create traces {{expr a name a vec a color 4}} logx 1 yunit dB]] 0 0 1 3] 1] yunit]
         && [P_body ::wviewer::paste_traces_in_graphs {[wviewer::dget $kd yunit {}] ne [dict get $D yunit]}]
         && [wviewer::dget [lindex [wviewer::units_settle [list [dict create traces {{expr {a db20()} name a vec a color 4}} logx 1]] {0} ac] 0] yunit -] eq {dB}
         && [P_body ::wviewer::move_trace {wviewer::units_settle $ng_}]}
}
startup_quiz::add wv-strip-a-run-leaves-follows-the-axis {
  type tf  kind shipped  topic {Waveform viewer strips}
  q   {After an AC run, a strip of the Waveform Viewer that the run's plot did not
       fill (a Calculator trace on a strip of its own) turns logarithmic in X too,
       unless you had set its Log X yourself.}
  ok  true
  why {A curve of the new analysis on the axis of the analysis before is pressed
       to one edge or out of view. After a run's plot, and after the plot button,
       every strip that follows the result takes the X axis of the analysis in
       view, in every tab of the viewer. A strip whose Log X you set, an empty
       strip, and a strip of traces kept on an earlier run keep theirs.}
  proof {[P_body ::ase::ui::auto_plot {wviewer::run_follow $key $gis}]
         && ![P_bodyre ::ase::ui::auto_plot {\$run[^\n]*run_follow}]
         && [P_body ::wviewer::run_follow {$tabstash($token)}]
         && [lindex [wviewer::strips_follow [list [dict create traces {{expr a name a vec a color 4}} logx 1 x1 0 x2 9] [dict create traces {{expr b name b vec b color 5}} logx 0 x1 1 x2 5]] {0} ac] 1] eq {1}
         && [lindex [wviewer::strips_follow [list [dict create traces {{expr a name a vec a color 4}} logx 1 x1 0 x2 9] [dict create traces {{expr b name b vec b color 5}} logx 0 x1 1 x2 5 xkindby user]] {0} ac] 1] eq {}}
}
startup_quiz::add wv-reload-of-another-analysis-follows-the-axis {
  type tf  kind myth  topic {Waveform viewer strips}
  q   {Over a transient plot you select a saved AC result in Results > Select and
       press Ctrl-R in the Waveform Viewer. The AC curves are drawn on the
       transient's linear X axis until you set Log X yourself.}
  ok  false
  why {Ctrl-R brings every waveform to the selected result, and the strips take the X
       axis of that analysis: logarithmic for AC and noise, linear for anything else,
       over the whole range of the data. The plot button with no output ticked, a
       results file typed in the viewer's own bar, a Direct Plot and a Plot Difference
       do the same. A strip whose Log X you set keeps it, and a reload of the same
       analysis moves no axis.}
  proof {[P_body ::wviewer::reload {catch {wviewer::follow_moved $token $was}}]
         && [P_body ::ase::ui::auto_plot {catch {wviewer::follow_moved $key $was_}}]
         && [P_body ::wviewer::follow_moved {return [wviewer::run_follow $token {}]}]
         && [wviewer::follow_due {tran} ac] == 1
         && [wviewer::follow_due {ac} ac] == 0
         && [P_body ::wviewer::rawbar_load {catch {wviewer::follow_moved $token $was1987}}]
         && [P_body ::ase::ui::dp_finish {catch {wviewer::follow_moved $key $was1987}}]
         && [wviewer::dget [lindex [wviewer::strips_follow [list [dict create traces {{expr a name a vec a color 4}} logx 0] [dict create traces {{expr b name b vec b color 5}} logx 1 x1 -9 x2 -8 xkindby user]] {} ac] 0 0] x1 -] eq {}}
}
# issues 2024 and 2027: the X axis a noise result gets, and the X window a strip that a plot makes takes.
startup_quiz::add wv-noise-result-log-x {
  type tf  kind shipped  topic {Waveform viewer X axis}
  q   {A noise result (the noise spectral density versus frequency) is drawn in the
       Waveform Viewer on a logarithmic X axis, as an AC result is.}
  ok  true
  why {A spectrum from 1 Hz to 1 MHz on a linear axis shows only its last decade. A
       noise result that is versus frequency gets a logarithmic X where it comes into
       the viewer: a trace on a new strip, and when the strips follow a result brought
       by Ctrl-R, by the plot button after Results > Select, or by the viewer's bar.
       Its Y gets no unit. A strip whose Log X you set keeps its kind; a noise
       analysis' totals stay linear.}
  proof {[dict get [wviewer::axis_hint noise {onoise_spectrum}] logx] == 1
         && [dict get [wviewer::axis_hint noise {onoise_spectrum}] yunit] eq {}
         && [dict get [wviewer::axis_hint tran {v(a)}] logx] == 0
         && [wviewer::axis_simtype [dict create type noise names {frequency onoise_spectrum}]] eq {noise}
         && [wviewer::axis_simtype [dict create type noise names {v(onoise_total)}]] eq {op}
         && [P_body ::wviewer::add_trace {wviewer::axis_simtype $trdb}]
         && [P_body ::wviewer::run_follow {wviewer::axis_simtype {}}]
         && [wviewer::dget [lindex [wviewer::strips_follow [list [dict create traces {{expr a name a vec a color 4}} logx 0]] {} noise] 0 0] logx -] == 1}
}
startup_quiz::add wv-made-strip-not-the-users-window {
  type tf  kind myth  topic {Waveform viewer X axis}
  q   {Over a transient you set Log X on one strip of the Waveform Viewer and typed an
       X range on it. An AC result then comes into view and a Direct Plot makes a new
       strip beside yours. The new strip comes up at the X range you typed.}
  ok  false
  why {A new strip joins the X window the plain strips of its subwindow show, so a net
       plotted into a zoomed window comes up at that zoom. It never takes the window of
       a strip whose Log X you set yourself: the viewer leaves that strip alone when
       another analysis comes into view, so its range can be one typed in seconds over
       a frequency sweep, and the new net showed nothing. The new strip then shows the
       whole range.}
  proof {[P_proc ::wviewer::xkind_user_strips]
         && [wviewer::xkind_user_strips [list [dict create traces {} logx 1 xkindby user] [dict create traces {} logx 1]]] eq {0}
         && [P_body ::wviewer::view_keep {[wviewer::xkind_user_strips $gs]}]
         && [P_body ::wviewer::view_keep_subwin {[wviewer::xkind_user_strips $gs]}]
         && [dict exists [lindex [wviewer::view_align {{} {}} [list [dict create x {-9 -8 1} y {{} {} 0} tr {{expr b name b vec b color 4}}] [dict create x {{} {} 1} y {{} {} 0} tr {{expr a name a vec a color 5}}]] {{0 1}} {1}] 1] x1]
         && ![dict exists [lindex [wviewer::view_align {{} {}} [list [dict create x {-9 -8 1} y {{} {} 0} tr {{expr b name b vec b color 4}}] [dict create x {{} {} 1} y {{} {} 0} tr {{expr a name a vec a color 5}}]] {{0 1}} {1} {} {0}] 1] x1]}
}
# issue 2082: under Shared X a first strip whose kind the user set hands its window to no plain strip.
startup_quiz::add wv-sharedx-your-first-strip-keeps-its-range {
  type tf  kind myth  topic {Waveform viewer X axis}
  q   {Shared X Axis is on, and the first strip of the Waveform Viewer is on a Log X you set,
       with an X range typed over a transient. An AC result comes into view. Every strip of
       the subwindow takes the first strip's range.}
  ok  false
  why {A strip takes the X window of the first strip of its subwindow, but not from a first
       strip whose X kind you set yourself, unless you set its own kind too. The viewer leaves
       your strip alone when another analysis comes into view, so its range can be one typed
       in seconds over a frequency sweep, and every strip was empty. The others show their
       own window; a range typed or zoomed under Shared X still moves them all.}
  proof {[P_body ::wviewer::shared_graphs {if {$u0 && [wviewer::dget $gg xkindby {}] ne {user}} { continue }}]
         && [P_bodyre ::wviewer::sharedx_keep {xkindby \{\}\] eq \{user\}}]
         && [lmap G [wviewer::shared_graphs [dict create sharedx 1 graphs [list [dict create traces {} logx 1 x1 -9 x2 -8 xkindby user] [dict create traces {} logx 1 x1 {} x2 {}] [dict create traces {} logx 1 x1 {} x2 {} xkindby user]]]] {wviewer::dget $G x1 -}] eq {-9 {} -9}
         && [lmap G [wviewer::shared_graphs [dict create sharedx 1 graphs [list [dict create traces {} logx 1 x1 3 x2 5] [dict create traces {} logx 1 x1 {} x2 {}]]]] {wviewer::dget $G x1 -}] eq {3 3}}
}
# issue 2083: the X range typed on the user's own strip is kept at a run's plot.
startup_quiz::add wv-typed-x-on-your-strip-kept-at-a-run {
  type tf  kind shipped  topic {Waveform viewer X axis}
  q   {In the Waveform Viewer you added a strip, chose Log X on it yourself and typed an X
       range on it in Graph > Axes.... Other results come into view, then a new run is
       plotted. The strip still holds the range you typed.}
  ok  true
  why {A strip you made yourself and whose X kind you set is yours: neither a reload nor a
       run's plot takes its X range away. Over a result of another analysis the range shows
       nothing until you change it (Graph > Axes..., or f to fit); at the next run of the
       analysis it was typed over, the strip is back on it. A strip the run's plot fills, or
       whose kind you did not set, follows the analysis in view.}
  proof {[P_body ::wviewer::sw_stored_apply {$drop && $l > $f && ([wviewer::dget $G xkindby {}] ne {user}}]
         && [P_body ::wviewer::sw_stored_apply {[llength [wviewer::owned_indices $G]]}]
         && [lmap G [wviewer::sw_stored_apply [list [dict create traces {{expr a name a vec a color 4}} logx 1 x1 -9 x2 -8 xkindby user] [dict create traces {{expr b name b vec b color 4}} logx 1 x1 -9 x2 -8]] 0 1 [wviewer::axis_sigs [list [dict create traces {{expr a name a vec a color 4}} logx 1 x1 -9 x2 -8] [dict create traces {{expr b name b vec b color 4}} logx 1 x1 -9 x2 -8]]] 1 [dict create type noise x0 frequency cur {/x/n.raw noise}] [dict create type tran x0 time cur {/x/t.raw tran}]] {wviewer::dget $G x1 -}] eq {-9 {}}}
}
# issue 2084: at a Ctrl-R onto another analysis the Y window of a zoom is given up.
startup_quiz::add wv-ctrl-r-other-analysis-gives-up-the-y-zoom {
  type tf  kind myth  topic {Waveform viewer reload}
  q   {You zoomed a strip of the Waveform Viewer over an AC result, then chose a saved
       transient in Results > Select and pressed Ctrl-R on the waveforms. The strip keeps
       the Y window of your zoom.}
  ok  false
  why {At a Ctrl-R onto another analysis the strips follow the result in view: the X window
       of the zoom is given up and its Y window with it, so each strip is fitted to the
       curves it now shows (25 to 80 dB says nothing about a transient at 0.9 V). A Y range
       you typed in Graph > Axes... stays (and comes back under a zoom made over it), and
       so does a zoom when the result read again is of the same analysis.}
  proof {[P_body ::wviewer::strips_follow {![wviewer::ytyped_is $G]}]
         && [P_body ::wviewer::run_follow {dict set drop $i y}]
         && [lmap G [lindex [wviewer::strips_follow [list [dict create traces {{expr a name a vec a color 4}} logx 1 x1 3 x2 5 y1 25 y2 80] [wviewer::ytyped_mark [dict create traces {{expr b name b vec b color 4}} logx 1 x1 3 x2 5 y1 25 y2 80]]] {} tran] 0] {wviewer::dget $G y1 -}] eq {{} 25}
         && [lmap G [lindex [wviewer::strips_follow [list [dict create traces {{expr a name a vec a color 4}} logx 1 x1 3 x2 5 y1 25 y2 80]] {} ac] 0] {wviewer::dget $G y1 -}] eq {25}}
}
# issue 2085: no u and no U leaves the result in view on the X kind of another analysis.
startup_quiz::add wv-u-after-ctrl-r-keeps-the-axis-of-the-result {
  type tf  kind shipped  topic {Waveform viewer reload}
  q   {Over an AC plot in the Waveform Viewer you zoomed, then brought a saved transient
       into view with Ctrl-R and pressed u. The transient stays on a linear X axis.}
  ok  true
  why {u puts the strips back as they were before the step it takes, but a step taken
       before a Ctrl-R onto another analysis follows that result: a strip that would come
       back logarithmic over a transient (or linear over an AC sweep) takes the kind of the
       result in view and shows its whole range. U does the same. A kind you set yourself, in
       the axis menu or in Graph > Axes..., comes back as you set it.}
  proof {[P_proc ::wviewer::step_follow]
         && [P_body ::wviewer::follow_moved {wviewer::hist_follow $token}]
         && [P_body ::wviewer::hist_follow {[wviewer::stack_follow }]
         && [P_body ::wviewer::stack_follow {[wviewer::step_follow }]
         && [lmap G [lindex [wviewer::step_follow [list [list [dict create traces {{expr a name a vec a color 4}} logx 1 x1 3 x2 5 y1 {} y2 {}] [dict create traces {{expr b name b vec b color 4}} logx 1 x1 -9 x2 -8 y1 {} y2 {} xkindby user]] 0] tran] 0] {list [wviewer::dget $G logx -] [wviewer::dget $G x1 -]}] eq {{0 {}} {1 -9}}}
}
# issue 2086: after u and U the reload's rule for a row of another analysis holds.
startup_quiz::add wv-u-does-not-draw-a-row-of-another-analysis {
  type tf  kind myth  topic {Waveform viewer reload}
  q   {An ASE-L row written for the AC analysis, vf(out), left the Waveform Viewer at a
       Ctrl-R onto a transient. You press u in the viewer, which puts the plot of before
       back. The row is drawn again, from the transient.}
  ok  false
  why {After u and U the rule of the reload holds: a row written for another analysis than
       the one in view is not drawn from it (it would be a wrong curve under the row's
       name). It is taken out again, the Command window says so with what plots it again,
       and the row's Value cell reads no curve. u shows the plot of before, less those rows.}
  proof {[P_proc ::wviewer::step_rows]
         && [P_order src/wave_viewer.tcl {wviewer::state_apply $token $snap $view} {catch {wviewer::step_rows $token $sr_was}}]
         && [P_body ::wviewer::step_rows {::ase::ui::reload_refuse $token $type}]
         && [P_body ::wviewer::step_rows {wviewer::undrawn_say $token $dead $rf $type}]
         && [P_proc ::ase::ui::reload_refuse]}
}
# issue 2138: back on a tab, the rows of another analysis leave it and are said.
startup_quiz::add wv-tab-back-takes-rows-of-another-analysis-out {
  type mc  kind howto  topic {Waveform viewer reload}
  q   {An AC plot of ASE-L's rows stands on the first tab of the Waveform Viewer. With a
       second tab in front, Ctrl-R brings the viewer to a transient. You click the first
       tab again. What has happened to the AC row vf(out) there?}
  a   {{It has left the tab: the Command window names it with what plots it again, and its Value cell reads no curve}
       {It is drawn from the transient under its own name}
       {The first tab still shows the AC analysis: each tab keeps its own result}
       {The tab is emptied: every waveform of it leaves}}
  ok  0
  why {Coming back to a tab, the rule of Ctrl-R is asked for it: a row written for another
       analysis than the one in view is not drawn from it. Its waveform leaves the tab, one
       line names it with the cure, and its Value cell reads no curve. Rows that name no
       analysis and waveforms plotted by hand stay. A switch with nothing to take out says
       nothing and changes nothing, and the switch is no undo step.}
  proof {[P_proc ::wviewer::tab_rows]
         && [P_body ::wviewer::select_tab {catch {wviewer::tab_rows $token}}]
         && [P_body ::wviewer::close_tab {catch {wviewer::tab_rows $token}}]
         && [P_body ::wviewer::tab_rows {wviewer::door_undrawn $token {} {} 1 1}]}
}
# issue 2306: Ctrl+W in the Waveforms window asks before it closes a tab that holds hand work.
startup_quiz::add wv-ctrl-w-asks-before-a-tab-with-hand-work-goes {
  type mc  kind howto  topic {Waveform viewer tabs}
  q   {The Waveforms window has two tabs. The one in front holds a waveform you added with
       Graph > Add Trace. You press Ctrl+W there. What happens?}
  a   {{A box Close Tab? names the tab and what it holds; the tab stays until you press Close tab}
       {The tab closes at once, and u brings it back}
       {The tab closes at once and cannot be brought back}
       {The whole Waveforms window closes}}
  ok  0
  why {The key asks one question when the tab in front holds a waveform or an expression
       that ASE-L's own plot did not make, or a marker: u does not undo a close; only a
       saved state brings a tab's waveforms back. Cancel has the keyboard, so Return
       answers Cancel. A tab with only what a run's end plotted, or with nothing, closes at
       once, and with one tab the key closes nothing. File > Close Tab asks the same
       question.}
  proof {[P_proc ::wviewer::close_tab_ask]
         && [P_body ::wviewer::close_tab_at {wviewer::close_tab_ask $tok}]
         && [P_body ::wviewer::close_tab_words {u does not undo a close}]
         && [P_body ::wviewer::lbl_close_tab_title {Close Tab?}]
         && [P_body ::wviewer::close_tab_menu {wviewer::close_tab_at}]
         && ![P_body ::wviewer::close_tab {close_tab_ask}]}
}
# issue 2306: Ctrl+Q, File > Close Window and the window's close button ask before a
# Waveforms window whose tabs hold hand work goes.
startup_quiz::add wv-close-window-asks-when-a-tab-holds-hand-work {
  type mc  kind howto  topic {Waveform viewer tabs}
  q   {The Waveforms window has three tabs; two hold waveforms you added with Graph > Add
       Trace. You press Ctrl+Q there, or click the window's close button. What happens?}
  a   {{One box Close Window? says how many tabs hold what; the window stays until you press Close window}
       {The window closes at once with all three tabs}
       {Three boxes come up, one for each tab}
       {Only the tab in front is closed}}
  ok  0
  why {Ctrl+Q, File > Close Window and the window's own close button ask one question when
       any tab holds a waveform or an expression that ASE-L's own plot did not make, or a
       marker: the tabs go with the window. Cancel has the keyboard. A window whose tabs
       hold only what a run's end plotted, or nothing, closes at once. Closing the ASE-L
       session window asks nothing about the tabs.}
  proof {[P_proc ::wviewer::close_window_ask]
         && [P_body ::wviewer::close_window_at {wviewer::close_window_door $tok key}]
         && [P_body ::wviewer::build_menubar {[list wviewer::close_window_door $token menu]}]
         && [P_body ::wviewer::lbl_close_window_title {Close Window?}]
         && ![P_body ::wviewer::close {close_window_ask}]}
}
# issue 2139: Ctrl-R with the selected saved result's folder gone.
startup_quiz::add wv-reload-says-the-selected-result-is-gone {
  type mc  kind howto  topic {Waveform viewer reload}
  q   {A saved result is selected in Results > Select, and its folder is then moved away in
       a terminal. You press Ctrl-R in the Waveform Viewer. What happens?}
  a   {{The last run is read; one line says that the selected result is gone, and the title stops naming it}
       {The last run is read without a word, under a title that still names the saved result}
       {Nothing is read: the viewer waits until the folder is back}
       {The saved result is read from memory}}
  ok  0
  why {Ctrl-R reads the last run and says so: the line names the selected result, the folder
       that is no longer there and the file read instead, at every Ctrl-R while it is so.
       The selection stays: put the folder back and press Ctrl-R (or the plot button), and
       the saved result is read and named in the title again. A folder that only cannot be
       read is not called gone.}
  proof {[P_proc ::ase::ui::reload_sel_gone]
         && [P_body ::ase::ui::lbl_reload_sel_away {is gone: $what is no longer in $dir}]
         && [P_body ::wviewer::reload {; the last run was read instead: [wviewer::db_label $rf $type]}]
         && ![P_body ::ase::ui::reload_sel_gone {ase::result_view_reset}]
         && [P_body ::ase::ui::result_view_suffix {if {[ase::ui::viewaway_is $key]} { return {} }}]
         && [P_body ::wviewer::reload {catch {::ase::ui::viewaway_note $token 1}}]
         && [P_body ::wviewer::attach_raw {catch {::ase::ui::viewaway_read $token $rawfile}}]}
}
# issue 2022: a phase stands apart in single-plot mode.
startup_quiz::add wv-delete-keeps-windows {
  type tf  kind myth  topic {Waveform viewer reload}
  q   {After you delete one strip in the Waveform Viewer, the strips that stay are held on
       the X and Y windows they showed, so a longer run read with Ctrl-R is drawn cut off
       where the old one ended.}
  ok  false
  why {It was so until issue 2221. A delete (Graph > Delete..., the Delete key) now leaves
       the windows of the strips that stay as they were: a strip nobody zoomed stays
       automatic and shows the whole of the next run, a strip you zoomed stays zoomed, and
       u gives every strip back as it stood.}
  proof {[P_body ::wviewer::delete_items {wviewer::step_holds_view $token $view}]
         && [P_body ::wviewer::delete_items {wviewer::capture_live_view_state $token}]
         && ![P_body ::wviewer::delete_items {wviewer::capture_live_graph_state $token}]}
}
# issue 2270: the strip a delete emptied, after u of a later plot into it.
startup_quiz::add wv-emptied-strip-after-undo-of-a-plot {
  type mc  kind howto  topic {Waveform viewer empty strip}
  q   {In the Waveform Viewer you delete the one waveform of a strip, a later run plots into
       that strip again, and you press u. What does the strip show?}
  a   {{It is empty again, on the X range it showed when you emptied it}
       {It is empty again, on X 0 to 10u beside strips on the run's range}
       {It keeps the waveform of the later run}
       {It is taken out of the window}}
  ok  0
  why {u takes the plot back, so the strip is empty again, and it goes on showing the X it
       showed when the delete emptied it. Until issue 2270 it came back on 0 to 10u, the
       range of a strip that never held a waveform. A second u gives the deleted waveform
       back. The delete notes that X in the strip; no range is stored, so the other strips
       still show a later, longer run whole.}
  proof {[P_body ::wviewer::state_apply {wviewer::emptied_back_x $gsn $keep}]
         && [P_body ::wviewer::delete_items {wviewer::emptied_note_x $out $view $emp}]
         && [dict get [lindex [wviewer::emptied_back_x [list [dict create traces {} x1 {} x2 {} xemptied {0 2e-4}]] [list {}]] 0] x2] eq {2e-4}}
}
# issue 2271: a zoom made after the delete does not outlive another result or a saved state.
startup_quiz::add wv-emptied-strip-zoom-dropped-at-a-reload {
  type tf  kind myth  topic {Waveform viewer empty strip}
  q   {In the Waveform Viewer, a zoom made after a delete emptied a strip is held in that
       strip when you then show another result from the results bar, or save the state
       and load it.}
  ok  false
  why {It was so until issue 2271. Those doors rebuild the window from what is stored, and
       a strip that holds a waveform drops a zoom made with the mouse there. The emptied
       strip now drops it too: it comes back on the X it showed when you emptied it, and
       under Shared X the other strips no longer stay on the zoom with it.}
  proof {[P_body ::wviewer::emptied_x_held {set note2271 [wviewer::emptied_x_of $G]}]
         && [wviewer::emptied_x_of [dict create traces {} x1 {} x2 {} xemptied {0 2e-4}]] eq {0 2e-4}
         && [wviewer::emptied_x_of [dict create traces {t} x1 {} x2 {} xemptied {0 2e-4}]] eq {}}
}
# issue 2279: the plot that fills a strip a delete or a move emptied fits its Y, with a unit or without.
startup_quiz::add wv-emptied-strip-fitted-by-the-next-plot {
  type mc  kind howto  topic {Waveform viewer empty strip}
  q   {In the Waveform Viewer you delete the one waveform of a strip, or drag it onto another
       strip. Then a plot (the next run, Add Trace) puts a waveform five times as high onto
       the strip it left. What Y range does the strip show?}
  a   {{The whole of the new waveform: the strip is fitted to it}
       {The range of the waveform that left, so most of the new one is out of sight}
       {0 to 2, the range of a strip that never held a waveform}
       {It is fitted only if the new waveform reads in dB or deg}}
  ok  0
  why {While the strip is empty it goes on showing what it showed. The plot that fills it
       gives that old window up: it belonged to a curve that is gone. A Y range you typed
       for that strip in Graph > Axes..., or a box drawn in it while empty, is given up
       too. A strip that neither a delete nor a move emptied keeps a range you typed,
       except that a waveform in dB or deg fits a strip that never held one.}
  proof {[P_body ::wviewer::add_trace {set G [wviewer::emptied_fit_y $G]}]
         && [P_body ::wviewer::delete_items {wviewer::emptied_mark_y $out}]
         && [P_body ::wviewer::move_trace_in_graphs {set S [dict replace $S yemptied 1]}]
         && [dict exists [lindex [wviewer::move_trace_in_graphs [list [dict create traces [list [dict create expr a name a vec a color 4]] logx 0 logy 0 x1 0 x2 1 y1 0 y2 1] [dict create traces {} logx 0 logy 0 x1 {} x2 {} y1 {} y2 {}]] 0 0 1] 0] yemptied]
         && [wviewer::dget [wviewer::emptied_fit_y [dict create traces {} y1 0 y2 1 yemptied 1]] y2 -] eq {}
         && [wviewer::dget [wviewer::emptied_fit_y [wviewer::ytyped_mark [dict create traces {} y1 0 y2 1 yemptied 1]]] y2 -] eq {}
         && [wviewer::dget [wviewer::emptied_fit_y [wviewer::ytyped_mark [dict create traces {} y1 0 y2 1]]] y2 -] eq {1}
         && [wviewer::dget [wviewer::emptied_fit_y [dict create traces {} y1 0 y2 1]] y2 -] eq {1}}
}
# issue 2279, the repair pass: under Shared X the strip a delete emptied reads the X of the others.
startup_quiz::add wv-emptied-strip-shared-x-goes-with-the-others {
  type mc  kind howto  topic {Waveform viewer empty strip}
  q   {In the Waveform Viewer Shared X Axis is ticked. You delete the one waveform of the
       third strip, zoom in with a box in the first strip, and press f. What X does the
       emptied strip show?}
  a   {{The whole run, like the other strips of its sub-window}
       {The box: f moves only strips that hold a waveform}
       {0 to 10u, the window of a strip that never held a waveform}
       {Nothing: a strip without a waveform has no X axis}}
  ok  0
  why {Under Shared X the strips of a sub-window read one X. A strip a delete emptied has
       no waveform to fit, so it takes the X of the first strip of its sub-window that holds
       one: after f, after a longer run read with Ctrl-R, after another result is shown and
       after a saved state is loaded. Until issue 2279 f and Ctrl-R left it behind, and it
       could come up on 0 to 10u. With Shared X off it goes on showing what it showed.}
  proof {[P_proc ::wviewer::emptied_shared_x]
         && [P_body ::wviewer::regenerate {wviewer::emptied_shared_x $lay}]
         && [P_body ::wviewer::fit {wviewer::emptied_shared_x [wviewer::layout_for $token]}]
         && [wviewer::emptied_shared_x [dict create sharedx 0 graphs {}]] eq {}}
}
# issue 2273: a box, a wheel step or a pan in a strip that never held a waveform.
startup_quiz::add wv-box-in-strip-that-never-held-a-waveform {
  type mc  kind howto  topic {Waveform viewer empty strip}
  q   {The Waveform Viewer shows a 10 ns transient on two strips and a third strip that
       Graph > Add Graph made, still empty, its X axis on 0 to 10u. You drag a zoom box
       with the right button inside the empty strip. Where do the two waveforms land?}
  a   {{On the box as if it were drawn in the first strip that holds a waveform; the empty strip shows that span too}
       {On the microseconds the empty strip's axis shows under the box, far off the run}
       {Nowhere: a box in an empty strip is ignored}
       {They stay; the empty strip alone zooms}}
  ok  0
  why {A box, a pan, a wheel notch and the arrow keys in a strip that never held a
       waveform act through the first strip of its sub-window that holds one: the
       pointer's place is read on that strip's span and scale (decades on Log X), and
       the empty strip is put on it. One u gives every strip back. A strip a delete
       emptied, or one whose X was typed in Graph > Axes..., is read by its own labels.}
  proof {[P_proc ::wviewer::x_acting]
         && [wviewer::x_acting [list [dict create traces [list [dict create vec a]]] [dict create traces {}]] 1] == 0
         && [wviewer::x_acting [list [dict create traces [list [dict create vec a]]] [dict create traces {} yemptied 1]] 1] == 1
         && [wviewer::x_acting [list [dict create traces [list [dict create vec a]]] [dict create traces {}]] 1 {{0 1e-8} {0 1e-5}}] == 0
         && [wviewer::x_acting [list [dict create traces [list [dict create vec a]]] [dict create traces {}]] 1 {{0 1e-8} {1e-9 2e-9}}] == 1
         && [P_body ::wviewer::x_gesture_begin {set act [wviewer::x_acting $gs $gi [wviewer::x_wins_if $token $gs $gi]]}]
         && [P_body ::wviewer::x_gesture_begin {xschem setprop -fast rect 2 $gi logx $lgA}]
         && [P_body ::wviewer::pan_x {set stepper [wviewer::x_acting $gs $gi $wins2273]}]}
}
startup_quiz::add wv-phase-row-gets-its-own-strip {
  type mc  kind howto  topic {Waveform viewer strips}
  q   {An AC bench plots two voltages and a phase row, ph(out), with the Waveform Viewer
       in single-plot mode. Where is the phase drawn?}
  a   {{On a strip of its own under the voltages' strip, which reads deg}
       {On the voltages' strip, which is stretched to hold the degrees}
       {In a new tab of the viewer}
       {Nowhere until you set multi-plot mode}}
  ok  0
  why {A phase in degrees and a magnitude share no scale: on one axis each flattens
       the other. In single-plot mode the plot of ASE-L's rows gives the phase rows
       one strip of their own, in deg, under the strip of the other rows, which keep
       their scale. Phase rows alone share one strip, multi-plot mode gives every row
       its strip, and under the destination Append the phase goes to a strip in deg
       under the target strip.}
  proof {[P_proc ::ase::ui::plot_apart]
         && [P_body ::ase::ui::auto_plot {wviewer::auto_plot_strips $key [llength $rows] [ase::ui::plot_apart $exs $key]}]
         && [P_body ::wviewer::auto_plot_strips {if {$two} { set want [llength $kinds] }}]
         && [P_body ::ase::ui::auto_plot {ase::ui::plot_apart_append $key $gis [ase::ui::plot_apart $exs $key]}]
         && [P_proc ::wviewer::apart_site]
         && [ase::ui::plot_apart {v(out) ph(out)}] eq {0 1}}
}
# issue 2071: every unit its own strip in single-plot mode.
startup_quiz::add wv-every-unit-its-own-strip {
  type mc  kind howto  topic {Waveform viewer strips}
  q   {An AC bench plots two voltages, a row db(vf(out)) and a phase row, with the
       Waveform Viewer in single-plot mode. How many strips does the plot make?}
  a   {{Three: the voltages, the dB row under them, the phase last}
       {One: single-plot mode puts every row on one strip}
       {Two: the dB row shares the strip of the voltages}
       {Four: one for each row}}
  ok  0
  why {Two kinds on one axis flatten each other, so in single-plot mode the plot of
       ASE-L's rows gives every unit the viewer knows a strip of its own: the rows
       with no unit (voltages and currents), the dB rows, and the phases in degrees,
       in that order, as a Bode plot stands. Rows of one kind share their strip; a
       bench of one kind is one strip. Multi-plot mode still gives every row its
       strip.}
  proof {[P_proc ::wviewer::apart_kinds] && [P_proc ::wviewer::strip_unit]
         && [wviewer::apart_kinds {0 1 2 0}] eq {0 2 1}
         && [ase::ui::plot_apart {v(out) {v(out) db20()} ph(out)}] eq {0 2 1}
         && [P_body ::wviewer::auto_plot_strips {lappend out [lindex $A [lsearch -exact $kinds [lindex $apart $i]]]}]}
}
# issue 2072: a plot under the destination Append is an undo step.
startup_quiz::add wv-append-plot-is-an-undo-step {
  type tf  kind myth  topic {Plot destinations}
  q   {After a plot of ASE-L's rows under the destination Append, u in the Waveforms
       window cannot take just the appended rows back.}
  ok  false
  why {A plot under Append is an undo step of its own, as a plot under Replace is: u
       takes off the rows it added, and a strip it made for them, and nothing done
       before it; U brings them back. Where the plot kept the same analysis in view,
       the strips come back on the windows they drew before it, a wheel zoom included;
       after a plot that brought another analysis into view their X follows the data
       in view.}
  proof {[P_body ::ase::ui::auto_plot {append    { catch {set ut2072 [wviewer::plot_undo_open $key]} }}]
         && [P_body ::ase::ui::auto_plot {wviewer::plot_undo_close $key $ut2072}]
         && [P_body ::ase::ui::auto_plot {wviewer::plot_step_mark $key}]
         && [P_proc ::wviewer::plot_step_mark]
         && [P_proc ::wviewer::plot_undo_open] && [P_proc ::wviewer::plot_undo_close]}
}
# issue 2140: under Replace the plot button into a viewer with none of ASE-L's rows is a step.
startup_quiz::add wv-replace-plot-into-an-emptied-viewer-is-a-step {
  type mc  kind howto  topic {Plot destinations}
  q   {Under the destination Replace you untick every Plot box and press the plot button:
       the strip is empty. You tick one row again and press the plot button: the row is
       drawn. What does one u in the Waveforms window show?}
  a   {{The empty strip: the sheet before the last plot}
       {The plot of before the emptying: two plots back}
       {Nothing changes: a plot is no undo step}
       {The row stays and its strip is removed}}
  ok  0
  why {Each press of the plot button that draws a row is one undo step, also where it finds
       none of ASE-L's rows to take out first. u takes that plot off and nothing more: a
       waveform plotted by hand and an edit made before the plot stay. Not a step: the
       plot that opens the Waveforms window, and a finished run's own plot into a viewer
       with none of ASE-L's rows.}
  proof {[P_body ::ase::ui::auto_plot {wviewer::plot_undo_close $key $ut2140}]
         && [P_body ::ase::ui::auto_plot {if {$none2140} { catch {set ut2140 [wviewer::plot_undo_open $key]} }}]
         && [P_body ::ase::ui::auto_plot {if {$dest eq {replace} && $wasup && !$run}}]}
}
# issue 2137: no Value cell reads wave beside a viewer with nothing in it.
startup_quiz::add ase-out-no-row-ticked-cells-read-no-curve {
  type mc  kind howto  topic {Plot destinations}
  q   {Under the destination Replace you untick the Plot box of every ASE-L output row and
       press the plot button: the Waveforms window is left with one empty strip. What do
       the Value cells of the rows that read wave show now?}
  a   {{no curve}
       {wave}
       {Nothing: the cells are empty}
       {The value at the last point}}
  ok  0
  why {With nothing in the viewer a cell does not read wave: it reads no curve, the words
       of a ticked row that the plot gave no curve. The row's Value itself is unchanged.
       The cells read wave again at the next plot that draws a row, and when u in the
       Waveforms window brings the waveforms back. A waveform plotted by hand that stays
       in the viewer keeps them on wave.}
  proof {[P_proc ::ase::ui::nowave_is] && [P_proc ::ase::ui::nowave_note]
         && [P_body ::ase::ui::value_cell {if {[ase::ui::nowave_is $key]} { return [ase::ui::lbl_value_nocurve] }}]
         && [P_body ::ase::ui::auto_plot {ase::ui::nowave_note $key 1}]
         && [P_body ::wviewer::history_step {::ase::ui::nowave_follow $token}]}
}
# issue 2073: a logarithmic strip made for a second results file shows that file's X.
startup_quiz::add wv-log-strip-of-a-second-file-shows-its-own-range {
  type mc  kind howto  topic {Waveform viewer X axis}
  q   {A transient is in view in the Waveform Viewer. You read a noise results file of
       1 kHz to 100 kHz beside it and plot its spectrum by name on a new strip. Which X
       window does that strip come up with?}
  a   {{The sweep of the noise file, 1 kHz to 100 kHz, on a logarithmic X}
       {The range of both files, from the transient's first time step to 100 kHz}
       {The transient's time axis}
       {0 to 100 kHz on a linear X}}
  ok  0
  why {A logarithmic strip that a plot makes for a result that is not the one in view
       takes the range of its own result's X and stores it, as a typed range is
       stored. The automatic strips still show the range of both files once a second
       file is read; Graph > Axes... types another range.}
  proof {[P_proc ::wviewer::made_strip_own_x] && [P_proc ::wviewer::db_xrange]
         && [P_body ::wviewer::add_trace {catch {set G [wviewer::made_strip_own_x $G $trdb]}}]
         && [wviewer::made_strip_own_x {traces {} logx 0 x1 {} x2 {}} {idx 0}] eq {traces {} logx 0 x1 {} x2 {}}}
}
# issue 2020: the legend's name of a row with no name.
startup_quiz::add wv-row-with-no-name-shows-its-expression {
  type tf  kind myth  topic {Waveform viewer strips}
  q   {An ASE-L output row db(vf(out)) with no name is listed as expr1 in the legend of
       the Waveform Viewer.}
  ok  false
  why {A row with no name is shown in the legend under its expression, db(vf(out)),
       so a Bode plot's two strips say which is the gain and which the phase. A name
       that has no room in the legend's line is cut in its middle with three dots;
       the readout bar shows it whole. A row whose name holds a blank is shown under
       that name.}
  proof {[P_proc ::ase::ui::plot_legend_name]
         && [P_body ::ase::ui::auto_plot {set lbl_ [ase::ui::plot_legend_name $o]}]
         && [P_body ::ase::ui::auto_plot {wviewer::expr_label_arm $key $lbl_}]
         && [P_body ::wviewer::regenerate {wviewer::legend_fit $G_}]
         && [wviewer::name_cut {vf(out)-vf(minus)} 13] eq {vf(ou...inus)}
         && [ase::ui::plot_legend_name {expr db(vf(out)) plot 1}] eq {db(vf(out))}}
}
# issue 2161: one key keeps only the strips of the selected waveforms.
startup_quiz::add wv-keep-selected-only {
  type mc  kind howto  topic {Waveform viewer strips}
  q   {A run has plotted every output of the setup in the Waveform Viewer, each on a
       strip of its own, and you care about one waveform. How do you take the other
       strips away in one go?}
  a   {{Click the waveform, then press Alt-Shift-D}
       {Press Ctrl-Shift-D}
       {Press Ctrl-D}
       {Press e}}
  ok  0
  why {Alt-Shift-D is Graph > Keep Selected Only: every strip of the tab with no
       selected waveform goes; a strip that holds one stays whole, with its zoom.
       One u brings them back. The next run plots the setup's outputs again
       and selects nothing, so click the waveform again. With no waveform selected
       the status line says so. Ctrl-Shift-D empties the target sub-window, Ctrl-D
       clears everything, e removes only empty strips.}
  proof {[P_proc ::wviewer::keep_selected_strips]
         && [P_has src/wave_viewer.tcl {bind WaveViewer <Alt-Shift-Key-D> {wviewer::keep_selected_strips_at %W; break}}]
         && [P_has src/wave_viewer.tcl {-label {Keep Selected Only} -accelerator Alt+Shift+D}]
         && [P_body ::wviewer::keep_selected_strips {wviewer::keep_strips $keep $token}]
         && [P_body ::wviewer::keep_strips {wviewer::regenerate $token [wviewer::view_keep $token $view}]}
}
startup_quiz::add wv-axes-eight-figures {
  type tf  kind shipped  topic {Waveform viewer axes}
  q   {Inside a zoom, a field of Graph > Axes... in the Waveform Viewer shows a limit
       in eight figures, and OK pressed without typing in that field leaves the limit
       exactly where it was.}
  ok  true
  why {The field is for reading: 2.6925545e3, not sixteen figures; more than eight
       only where eight cannot tell X min from X max. A field you did not type in
       is handed on as the number the strip stores, so OK moves nothing and an end
       typed alone leaves the other end where it was to the last figure. A figure
       you type is taken as typed. On a logarithmic and on a linear axis.}
  proof {[wviewer::field_num 2.692554483791785e3] eq {2.6925545e3}
         && [wviewer::field_num 50e-6] eq {50e-6}
         && [wviewer::field_pair 0.5249814184940527 0.5249814184942875 1] eq {0.5249814184941 0.5249814184943}
         && [P_body ::wviewer::axes_shown {wviewer::field_pair [lindex $vals 0] [lindex $vals 1]}]
         && [P_body ::wviewer::axes_ok {set f "10^$st"}]
         && [P_body ::wviewer::axes_ok {set f $st}]}
}
startup_quiz::add wv-axes-shared-x {
  type tf  kind shipped  topic {Waveform viewer zoom}
  q   {With Graph > Shared X Axis on, an X range typed in Graph > Axes... for any
       strip of a subwindow moves every strip of that subwindow, in one undo step.}
  ok  true
  why {The strips of a subwindow share one X, so the dialog of any of them sets it:
       all move together, one u puts all of them back, and each still shows that
       window when Shared X Axis is switched off. The Y fields typed in the same OK
       are that strip's alone. Another subwindow keeps its own X. A logarithmic
       and a linear strip in one subwindow both show the values typed.}
  proof {[P_body ::wviewer::axes_write {wviewer::x_unit [wviewer::dget $G x1 {}] $lgG $lgT}]
         && [P_body ::wviewer::axes_write {wviewer::sharedx_keep $gsn $keep 0 1}]
         && [P_body ::wviewer::axes_load {wviewer::shared_graphs [wviewer::layout_for $token]}]}
}
startup_quiz::add wv-axes-ok-undo {
  type mc  kind howto  topic {Waveform viewer zoom}
  q   {In the Waveform Viewer you zoom with a right-button box, then type a Y range
       for one strip in Graph > Axes... and press OK. What does one u take back?}
  a   {{The Y range alone: the box zoom stays, and the next u takes that back}
       {The Y range and the box zoom together}
       {Nothing: the OK of a dialog cannot be undone}
       {The box zoom alone: the Y range stays}}
  ok  0
  why {OK is an undo step of its own, and Shift+U gives it again. It changes only
       what you typed: an axis whose fields you left alone keeps its window, so a
       strip inside a box zoom stays lined up in time with the others. OK with
       nothing changed, Cancel and closing the dialog are no step.}
  proof {[P_body ::wviewer::axes_write {wviewer::push_undo $token}]
         && [P_body ::wviewer::axes_ok {wviewer::axes_write $token $gi [lindex $j 1] $asked}]
         && [P_body ::wviewer::axes_write {wviewer::view_keep $token $view $drop}]
         && [P_body ::wviewer::axes_write {if {!$eff} { return 0 }}]}
}
startup_quiz::add wv-zoom-on-log-strip-other-strips {
  type tf  kind myth  topic {Waveform viewer Log X}
  q   {In the Waveform Viewer, a zoom box dragged with the right button inside a
       strip on Log X leaves the linear strips beside it on the box's powers of
       ten, so they read seconds below zero and come up empty.}
  ok  false
  why {A box and a middle-button pan hand the strips on the pointed strip's
       span the same span in their own scale: the values on a linear X, their
       powers of ten on Log X. So do the wheel and the arrow keys. Log X has no
       place for a time of zero or less: a box, a pan or a wheel notch that
       reaches it starts that strip at its lowest time; a drag over the X
       numbers leaves it on its window.}
  proof {[P_has src/draw.c {int graph_x_hand(int from, int to, double *x1, double *x2)}]
         && [P_has src/callback.c {if(waves_put_x(i, xx1, xx2)) need_redraw = 1;}]
         && [P_has src/draw.c {if(!graph_x_hand(ilog, graph_rect_logx(k), &klo, &khi)) continue;}]
         && [P_proc ::wviewer::x_handed]}
}
# issue 2187: the wheel and the arrow keys where a logarithmic strip stands beside linear ones.
startup_quiz::add wv-wheel-on-two-scales-steps-pointed-strip {
  type mc  kind howto  topic {Waveform viewer Log X}
  q   {The Waveform Viewer shows a transient on three strips, one of them on Log X, with
       Shared X Axis off. With the pointer in a strip you turn the wheel with Shift held,
       or press the Right key. How do the strips move?}
  a   {{The strip under the pointer moves a twentieth of its window; the others show the same span in their own scale}
       {Each strip moves by a twentieth of its own window, so the logarithmic strip and the linear ones part}
       {Only the strip under the pointer moves}
       {Nothing moves until Shared X Axis is switched on}}
  ok  0
  why {Where a subwindow holds a logarithmic and a linear strip, a wheel notch or an arrow
       key steps the strip under the pointer and hands its window to the strips that
       showed its span: the values on a linear X, their powers of ten on Log X. A strip
       with a window of its own (typed in Axes..., or another result's) steps by itself.
       A Ctrl-wheel notch is still one undo step. Strips of one scale step as before.}
  proof {[P_proc ::wviewer::x_step_hands]
         && [P_proc ::wviewer::x_with]
         && [P_body ::wviewer::pan_x {set w [wviewer::x_handed $gs $stepper $t $handw [dict get $withs $t]]}]
         && [P_body ::wviewer::wheel_zoom {set w [wviewer::x_handed $gs $stepper $t $handw [dict get $withs $t]]}]}
}
# issue 2274: the engine's box and pan ask the wheel's question; a Log X strip that lost its place.
startup_quiz::add wv-box-on-time-strip-leaves-noise-strip {
  type tf  kind myth  topic {Waveform viewer Log X}
  q   {In the Waveform Viewer with Shared X Axis off, a zoom box dragged with the right
       button on a time strip also writes the box's times onto a noise spectrum that
       stands on a strip of its own beside it.}
  ok  false
  why {The box and the middle-button pan hand their window to the strips that showed
       the pointed strip's span before the gesture, as the wheel does: a strip of
       another result and a strip typed apart in Graph > Axes... stay (Shared X
       ticked: every strip takes it). A Log X strip left behind when the window goes
       left of its first point is marked, the status line says so, and it comes back
       with the others. f shows all.}
  proof {[P_proc ::wviewer::engine_hand]
         && [P_proc ::wviewer::x_lost_status]
         && [P_proc ::wviewer::x_shared_in]
         && [P_has src/callback.c {if(waves_hand_x(i, xx1, xx2)) need_redraw = 1;}]
         && [P_body ::wviewer::x_withs {[wviewer::x_lost_with $gs $gi $t $wg $wt $lowt]}]
         && [wviewer::engine_hand .no.viewer 0 1 0 1] eq {hand:as}}
}
# issue 2207: four small things of Graph > Axes..., the drag under the X axis and the pans.
startup_quiz::add wv-axes-form-smallest-size {
  type tf  kind shipped  topic {Waveform viewer forms}
  q   {The Waveform Viewer's Graph > Axes... form can be dragged wider and taller, but not
       smaller than the size it opens at.}
  ok  true
  why {Dragged shorter, the form used to cut OK and Cancel. It now has a smallest size, the
       one it asks for when it comes up. A refusal of several lines makes the form grow,
       also after you sized it by hand, and it goes back to your height when the sentence
       goes; the row of buttons never gives way.}
  proof {[P_proc ::wviewer::axes_minsize] && [P_proc ::wviewer::axes_fit]
         && [P_body ::wviewer::axes_dialog {bind $w <Map> [list wviewer::axes_minsize $w %W]}]
         && [P_body ::wviewer::axes_minsize {wm minsize $w [winfo reqwidth $w] [winfo reqheight $w]}]}
}
# issue 2272: a form stays above the window it belongs to.
startup_quiz::add wv-form-stays-above-its-window {
  type tf  kind shipped  topic {Waveform viewer forms}
  q   {With Graph > Axes... up in the Waveform Viewer, a click in the plot leaves the form
       above the window: its OK and Cancel stay in view.}
  ok  true
  why {Since issue 2272 Graph > Axes..., Add Trace... and Delete... are tied to the
       Waveforms window: the window manager keeps the form above it and takes it off the
       screen and back with it. The form is not modal: the plot still takes clicks and
       keys. A run that ends and plots while you type into the form leaves the keyboard
       in the form. Before, a click in the plot could bring the window over the form's
       buttons.}
  proof {[P_body ::wviewer::axes_dialog {catch {wviewer::form_tie $w}}]
         && [P_body ::wviewer::form_tie {wm transient $w $over}]
         && ![P_bodyre ::wviewer::form_tie {\mgrab\M}]
         && [P_body ::wviewer::open {if {[wviewer::forms_raise $top]}}]}
}
# issue 2272: where a form of the Waveforms window comes up.
startup_quiz::add wv-form-comes-up-beside-its-window {
  type mc  kind howto  topic {Waveform viewer forms}
  q   {You pick Graph > Add Trace... in the Waveform Viewer. Where does the form come up?}
  a   {{Beside the Waveforms window, level with its top edge, where the screen has room}
       {Centred over the plot}
       {At the upper left corner of the screen}
       {Where it stood when it was last closed}}
  ok  0
  why {Graph > Axes..., Add Trace... and Delete... come up at the right edge of the
       Waveforms window, level with its top edge, so the plot stays in view. With no
       room at the right the form comes up at the window's left edge; with room at
       neither side it lies flush with the edge of the screen on the side with more
       room, over a part of the window. It is always whole on the screen.}
  proof {[P_body ::wviewer::add_trace_dialog {catch {wviewer::form_place $w}}]
         && [wviewer::form_place_xy {61 90 687 680} 300 260 1366 768] eq {748 90}
         && [wviewer::form_place_xy {679 90 687 680} 300 260 1366 768] eq {379 90}
         && [wviewer::form_place_xy {61 90 687 680} 952 424 1366 768] eq {414 90}}
}
# issue 2307: a second form of one Waveforms window steps down and right.
startup_quiz::add wv-second-form-steps-down-and-right {
  type mc  kind howto  topic {Waveform viewer forms}
  q   {Graph > Axes... is up at the right of the Waveforms window. You pick Graph > Delete...
       Where does the Delete form come up?}
  a   {{One title bar's height to the right and down of Axes, so the title bar of Axes stays in view}
       {On the same corner as Axes, over its title bar}
       {Centred over the plot}
       {It does not come up until Axes is closed}}
  ok  0
  why {The forms of a Waveforms window are given one corner beside it. A form that would
       come up on the corner of one that is up steps a title bar's height to the right and
       down, whole on the screen; forms that stand by their right edge (at the window's
       left) step to the left and down. It still lies over most of the first form: a
       click on that form's title bar brings it forward. A first form keeps its corner.}
  proof {[P_proc ::wviewer::form_step_xy]
         && [P_body ::wviewer::form_place {wviewer::form_step_xy $xy $taken}]
         && [wviewer::form_step_xy {745 60} {{745 60}} 324 311 1366 768 20] eq {765 80}
         && [wviewer::form_step_xy {745 60} {} 324 311 1366 768 20] eq {745 60}
         && [wviewer::form_step_xy {330 0} {{160 0 494}} 324 311 1366 768 20] eq {310 20}}
}
startup_quiz::add wv-axes-form-strip-deleted {
  type mc  kind howto  topic {Waveform viewer forms}
  q   {Graph > Axes... is up on a strip of the Waveform Viewer, and you delete that strip
       before pressing OK. What does OK do?}
  a   {{The form moves to a strip there is and says: that strip was deleted: pick another in Graph:}
       {It writes the typed range into the strip that took the deleted one's place}
       {It answers no such graph and names nothing to do}
       {It brings the deleted strip back with the typed range}}
  ok  0
  why {The form stays up while you work in the viewer, so its strip can go. OK then writes
       nothing: what you typed was typed for the strip that is gone. The box Graph: lists
       the strips that are left and the fields show the strip the form moved to; pick your
       strip, type the range again and press OK. A strip deleted above the form's
       strip renumbers the others: OK writes nothing then either, and says the strips
       changed.}
  proof {[wviewer::axes_gone_text] eq {that strip was deleted: pick another in Graph:}
         && [wviewer::axes_gone_text moved] eq {the strips changed: pick the strip again in Graph:}
         && [P_body ::wviewer::axes_ok {if {![wviewer::axes_moved $token]}}]
         && [P_body ::wviewer::axes_moved {wviewer::axes_say $token $w [wviewer::axes_gone_text $why]}]}
}
startup_quiz::add wv-drag-under-log-x-axis-stays-on-the-run {
  type tf  kind myth  topic {Waveform viewer Log X}
  q   {In the Waveform Viewer, a middle-button drag under the X axis of a Log X strip of a
       transient empties the strip, because the run starts at time zero.}
  ok  false
  why {The drag under the X axis places the window along the run by where the pointer is.
       On a Log X strip the run is laid out from its first time above zero, where f starts
       the strip too, so the window stays on the run. Time zero has no place on a
       logarithmic axis; before, the strip's width stood for the decades far below the run.
       Over a sweep with no value above zero at all the drag leaves the window as it is.}
  proof {[P_has src/callback.c {if(v < wwx2) wwx1 = v;}]
         && [P_has src/callback.c {if(wwx1 == wwx2) place = 0;}]
         && [P_has src/callback.c {issue 2207: a sweep that starts at zero or below}]}
}
startup_quiz::add wv-pan-is-a-log-line-and-no-undo-step {
  type tf  kind shipped  topic {What the session log holds}
  q   {A pan in the Waveform Viewer (Shift+wheel, the arrow keys, the plain wheel, a
       middle-button drag) is written to the session log, and is still no step of u.}
  ok  true
  why {Each pan writes one line, as a zoom notch does, so a session log given again with
       Tools > Replay action log... ends on the windows the session ended on. A wheel
       notch or a key writes the step, a middle-button drag the windows it ended on with
       the word pan. None of them takes an undo step: u after a pan still takes back the
       edit before it.}
  proof {[P_body ::wviewer::pan_x {wviewer::log_action [list wviewer::pan_x $token $dir $gi]}]
         && [P_body ::wviewer::btn2_filter {catch {wviewer::pan_note $token $v_}}]
         && [P_body ::wviewer::pan_note {[wviewer::zoom_wins_mark $wins $gs_] pan]}]
         && [P_body ::wviewer::wheel {wviewer::log_action [list wviewer::apply_range $token $gi {} {} $y1 $y2 pan]}]
         && ![P_body ::wviewer::pan_note {push_undo}]}
}
# issue 2208: the strip of a noise spectrum is logarithmic in Y.
startup_quiz::add noise-spectrum-strip-log-y {
  type tf  kind shipped  topic {Noise plot}
  q   {A noise spectrum (onoise_spectrum, inoise_spectrum) comes into the Waveform Viewer
       on a strip that is logarithmic in Y as well as in X.}
  ok  true
  why {Two spectra of different size on one linear strip left the smaller one flat on the
       X axis. A strip whose first trace is a spectrum of a noise result is logarithmic in
       Y; right-click over its Y numbers and pick Linear Y to go back. A formula over a
       spectrum, such as its decibels, stays linear, and so do the other analyses and a
       share that is zero at every frequency.}
  proof {[wviewer::axis_hint_logy noise {onoise_spectrum inoise_spectrum}] == 1
         && [wviewer::axis_hint_logy noise {{onoise_spectrum db20()}}] == 0
         && [wviewer::axis_hint_logy ac {v(o)}] == 0
         && [wviewer::spectrum_name onoise_total] == 0
         && [P_body ::wviewer::axis_apply {[wviewer::axis_hint_logy $simtype $exs $sws] && $pos}]
         && [P_proc ::wviewer::above_zero]}
}
# issue 2188: the plot button, a Direct Plot and Alt-Shift-P with the selected saved result's folder gone.
startup_quiz::add plot-doors-say-the-selected-result-is-gone {
  type mc  kind howto  topic {Waveform viewer sentences}
  q   {A saved result is selected in Results > Select, and its folder is then moved away in
       a terminal. You press the plot button (~) in ASE-L. What happens?}
  a   {{The last run is plotted; one line says that the selected result is gone, and the title stops naming it}
       {The last run is plotted without a word, under a title that still names the saved result}
       {Nothing is plotted until the folder is back}
       {The selection is put back on the last run}}
  ok  0
  why {The plot button, a Direct Plot, a Plot Difference and Alt-Shift-P say the line
       Ctrl-R says when they read something else than the selected result: its name, the
       folder that is no longer there and what was read instead. The ASE-L title stops
       naming the saved result while the last run is in view. The selection stays: put
       the folder back and plot again, and the saved result is read and named again.}
  proof {[P_proc ::ase::ui::sel_away_say]
         && [P_body ::ase::result_view_reset {$painted ne {}}]
         && [P_body ::ase::ui::plot_outputs {ase::ui::sel_away_say $key $gone2188 $read}]
         && [P_body ::ase::ui::dp_finish {ase::ui::sel_away_say $key $gone2188 $rf $sim_t}]
         && [P_body ::wviewer::overlay_latest {::ase::ui::sel_away_say $token $gone2188 $rf $type}]
         && [P_body ::ase::ui::sel_away_say {catch {ase::ui::viewaway_note $key 1}}]}
}
startup_quiz::add wv-forms-open-on-strip-worked-on-last {
  type mc  kind howto  topic {Waveform viewer forms}
  q   {The Waveform Viewer shows three strips. You zoom into the second one with
       a right-button box and then open Graph > Axes.... Which strip does the
       form open on?}
  a   {{The second strip: the one you worked on last}
       {The first strip, always}
       {The last strip, always}
       {None: you must pick one before the fields can be typed in}}
  ok  0
  why {Graph > Axes... and Graph > Add Trace... open on the strip you worked on
       last: a press of any mouse button in it, a wheel notch over it, its axis
       menu, or the strip Graph > Add Graph just made. With no such strip (a
       viewer just opened, or after a tab switch) they open on the last strip.
       The box Graph: at the top of the form names the strip OK will write to:
       pick another strip there when you mean another.}
  proof {[P_proc ::wviewer::form_strip] && [P_proc ::wviewer::worked_strip]
         && [P_body ::wviewer::form_strip {set gi [wviewer::worked_strip $token]}]
         && [P_body ::wviewer::btn3_filter {wviewer::strip_worked $b3tok $b3gi}]
         && [P_body ::wviewer::strip_drag_press {wviewer::strip_worked $token $gi}]
         && [P_body ::wviewer::add_graph {wviewer::strip_worked $token $at}]
         && [P_body ::wviewer::axes_dialog {$w.graph set [wviewer::form_strip $token]}]
         && [P_body ::wviewer::add_trace_dialog {$w.graph set [wviewer::form_strip $token]}]}
}

# --------------------------------------------------------------- Waveform markers
startup_quiz::add wv-markers {
  type mc  kind howto  topic {Waveform markers}
  q   {With the pointer over a waveform, which key drops a marker that also shows the
       difference to the marker before it?}
  a   {{d} {m} {x} {Ctrl+M}}
  ok  0
  why {m drops a plain marker on the nearest sample; d drops one that also reads out the
       delta to the previous marker.}
  proof {[P_bind key 100 0 graph graph.forward] && [P_sub graph_marker]
         && [P_has src/callback.c {mousey), 1) > 0)}] && [P_has src/callback.c {mousey), 0) > 0)}]}
}
startup_quiz::add wv-resnap {
  type tf  kind upcoming  topic {Waveform markers}
  q   {After you re-run a simulation, one command moves the waveform markers onto the new
       traces.}
  ok  false
  why {Markers keep the values they were placed at, so after a re-run you place them again.
       A re-snap command is planned.}
  proof {[P_sub graph_marker] && ![P_has src/scheduler.c resnap] && ![P_has src/draw.c resnap]}
}
startup_quiz::add wv-logaxis {
  type mc  kind howto  topic {Waveform markers}
  q   {In the waveform viewer, how do you switch an axis between linear and logarithmic?}
  a   {{Right-click the axis numbers and pick Linear or Log}
       {Re-run the simulation with a logarithmic sweep}
       {Edit the axis line of the raw file}
       {You cannot: the axis follows the analysis}}
  ok  0
  why {Right-click in the number margin of the X or the Y axis. Graph > Axes... has the same
       two switches as checkboxes.}
  proof {[P_proc ::wviewer::axis_menu_build] && [P_proc ::wviewer::set_axis_scale]
         && [P_has src/wave_viewer.tcl {-text {Log X}}]}
}

# ----------------------------------------------------------------- Signal browser
startup_quiz::add sb-show {
  type tf  kind shipped  topic {Signal browser}
  q   {From the schematic, Ctrl+Alt+V shows where you are in the hierarchy, or the selected
       instance, in the waveform viewer's Signal Browser.}
  ok  true
  why {Also Tools > Show in Signal Browser. Inside the viewer, Ctrl+B shows and hides the
       browser, and its Descend to here takes the schematic window to the level picked there.}
  proof {[P_bind key 118 ctrl+alt canvas wave.show_in_signal_browser]
         && [P_has src/xschem.tcl {-label "Show in Signal Browser"}]
         && [P_has src/wave_viewer.tcl {bind WaveViewer <Control-Key-b> {wviewer::browser_toggle_at %W; break}}]
         && [P_has src/wave_viewer.tcl {-label {Descend to here}}]}
}

# --------------------------------------------------------------------- Calculator
startup_quiz::add calc-open {
  type mc  kind howto  topic {Calculator}
  q   {Where do you open the waveform Calculator?}
  a   {{Tools > Calculator}
       {Simulation > Calculator}
       {Press = on the schematic}
       {Waves > Calculator}}
  ok  0
  why {Tools > Calculator in the schematic window; it is also in the command palette and on
       ASE-L's Tools menu. The = key opens a Tcl command prompt instead.}
  proof {[P_has src/xschem.tcl {menubar.tools add command -label "Calculator" -command "calc::open"}]
         && [P_palette calc.open] && [P_bind key 61 0 canvas tools.execute_tcl_command]
         && [regexp -all -- {-label "Calculator"} [P_text src/xschem.tcl]] == 1}
}
startup_quiz::add calc-table {
  type tf  kind upcoming  topic {Calculator}
  q   {The Calculator's Table button lists the X and Y values of the expression in a
       scrollable table.}
  ok  false
  why {The Table button is there but not wired yet. Eval gives you a number and Plot a
       curve; the table is planned.}
  proof {[P_body ::calc::build_mode {calc::inert {Table} 10}]}
}
startup_quiz::add calc-memories {
  type tf  kind upcoming  topic {Calculator}
  q   {The Calculator's M+ and ME buttons store expressions in memories and recall them
       later.}
  ok  false
  why {Those two buttons are placeholders for now. The expression stack already works:
       Enter pushes the expression, and a double-click on a stack entry brings it back.}
  proof {[P_bodyre ::calc::build_buf {mplus\s+\{M\+\}\s+9\s+\{\}}] && [P_proc ::calc::stk_enter]}
}
startup_quiz::add calc-eye {
  type mc  kind upcoming  topic {Calculator}
  q   {Which of these Calculator functions is not built yet?}
  a   {{riseTime} {phaseMargin} {dutyCycle} {eyeDiagram}}
  ok  3
  why {riseTime, phaseMargin and dutyCycle all measure today. eyeDiagram is in the function
       list but still to come.}
  proof {[P_proc ::calc::meas_verb] && [calc::meas_verb riseTime] && [calc::meas_verb phaseMargin]
         && [calc::meas_verb dutyCycle] && ![calc::meas_verb eyeDiagram]}
}
startup_quiz::add calc-pick {
  type tf  kind shipped  topic {Calculator}
  q   {In the Calculator, after choosing vt you can click a net on the schematic instead of
       typing its name.}
  ok  true
  why {The selectors vt, vf, vdc and vs pick a net with a click. it, if, idc and is pick a
       current the same way: click a pin of a device for the current into that pin, or the
       body of a voltage source or an ammeter for its own current. A pin's current is
       inserted only if the loaded result holds it. To get it there, pick the pin in ASE-L
       under Outputs > To Be Plotted > Select On Design and run again.}
  proof {[P_proc ::calc::pick_click] && [P_proc ::calc::sel_click]
         && [lindex [calc::sel_rows] 0 0] eq {vt vf vdc vs} && [lindex [calc::sel_rows] 1 0] eq {it if idc is}
         && [P_body ::calc::pick_imeasure {ase::ui::sod_terminal_at}]
         && [P_body ::calc::pick_imeasure {ase::ui::sod_source_at}]
         && [P_body ::calc::pick_click {calc::pick_imeasure}]
         && [P_body ::calc::pick_msg {is not in this result; ASE-L Outputs: To Be Plotted}]
         && ![P_body ::calc::pick_msg {terminal currents not supported}]
         && [P_sub pin_at] && [P_body ::ase::ui::sod_click {ase::ui::sod_terminal_at}]}
}
startup_quiz::add calc-measure {
  type tf  kind shipped  topic {Calculator}
  q   {The Calculator can measure the rise time, delay, duty cycle, overshoot, bandwidth
       and phase margin of a waveform.}
  ok  true
  why {Pick the function in the Calculator's function list and fill in its small form;
       slewRate, settlingTime, frequency, gainMargin and gainBwProd are there too.}
  proof {[calc::meas_verb riseTime] && [calc::meas_verb delay] && [calc::meas_verb dutyCycle]
         && [calc::meas_verb overshoot] && [calc::meas_verb bandwidth] && [calc::meas_verb phaseMargin]
         && [calc::meas_verb slewRate] && [calc::meas_verb settlingTime] && [calc::meas_verb frequency]
         && [calc::meas_verb gainMargin] && [calc::meas_verb gainBwProd]}
}
startup_quiz::add calc-nested-number {
  type tf  kind shipped  topic {Measurements}
  q   {In a Calculator measurement, a number argument can itself be a measurement:
       value(vt(out), cross(vt(en), 0.6, 1, rising)) reads out at the moment en crosses
       0.6.}
  ok  true
  why {A number argument takes a measurement call, or arithmetic around one such as
       cross(...) + 80n, so the time of an event is never read off one row and typed into
       the next. A bare signal in that place is still refused: it is not one number.}
  proof {[P_proc ::calc::nest_resolve] && [P_body ::calc::aq_arg_invoke {calc::nest_resolve}]
         && [calc::arg_field_bad {X point} real {cross(vt(en), 0.6, 1, rising)}] eq {}
         && [calc::arg_field_bad {X point} real {cross(vt(en), 0.6, 1, rising) + 80n}] eq {}
         && [calc::arg_field_bad {X point} real {vt(en)}] ne {}}
}
startup_quiz::add calc-integ-between {
  type mc  kind howto  topic {Measurements}
  q   {Which Calculator expression gives the charge a supply delivers between an event and
       a later time, the current's area cut exactly at both limits?}
  a   {{integBetween(it(vdd), cross(vt(en), 0.6, 1, rising), 2.1u)}
       {integ(it(vdd)*(time>2u)*(time<2.1u))}
       {average(it(vdd))}
       {value(it(vdd), 2.1u)}}
  ok  0
  why {integBetween takes the wave's own value at each limit. Gating integ() with (time>t0)
       only drops samples, so the step that straddles each limit is counted as a triangle
       from zero, and at a sharp event that can lose half the area. valueWhen reads a wave
       at a crossing of another, and ymax, ymin, xmax and xmin give a wave's extremes and
       where they are, over the whole run or between two X values.}
  proof {[calc::meas_verb integBetween] && [calc::meas_verb valueWhen]
         && [calc::meas_verb ymax] && [calc::meas_verb ymin]
         && [calc::meas_verb xmax] && [calc::meas_verb xmin]
         && [lindex [calc::area_between {0 1 2 3} {0 2 2 0} 0.5 2.5] 1] == 3.5
         && [calc::meas_arity ymax] eq {1 to 3}}
}
startup_quiz::add calc-strobe {
  type mc  kind howto  topic {Measurements}
  q   {A chopped circuit runs on a 4 us clock. Which Calculator expression gives how far a
       node's settled value still moves from one clock period to the next?}
  a   {{strobe_pp(vt(vref), 100.5u, 4u, 70)}
       {ymax(vt(vref), 100u, 380u) - ymin(vt(vref), 100u, 380u)}
       {value(vt(vref), 380u) - value(vt(vref), 100u)}
       {average(vt(vref))}}
  ok  0
  why {strobe reads the wave once a period from a first X. Put that X where the node has
       settled, clear of both clock edges: a whole number of periods lands on an edge and
       reads the spike. strobe_pp is the largest sample minus the smallest, strobe_mean
       their mean; ymax minus ymin measures the spikes too. winavg averages each period in
       turn, and around shows the wave close to one edge.}
  proof {[calc::meas_verb strobe] && [calc::meas_verb strobe_pp]
         && [calc::meas_verb strobe_mean] && [calc::meas_verb winavg]
         && [calc::meas_verb around]
         && [calc::strobe_xs 0.5 1.0 3 0.0 8.0] eq {ok {0.5 1.5 2.5}}
         && [calc::grid_spread {3 1 4}] == 3.0 && [calc::grid_mean {1 2 6}] == 3.0
         && [regexp {grid_spread} [info body ::calc::strobe_pp]]
         && [calc::meas_arity strobe_pp] eq {3 to 4}}
}
startup_quiz::add ase-meas-in-measures {
  type mc  kind howto  topic {Measurements}
  q   {In ASE-L, a measurement set up in Outputs > Measurements is made by the simulator
       during the run. Where do you read its value afterwards?}
  a   {{In the Measures tab of the Outputs pane, where the By column names the simulator}
       {Only in the simulation log}
       {In the Saves tab of the Outputs pane}
       {Nowhere, until it is typed again as a Calculator expression}}
  ok  0
  why {The Measures tab lists the simulator's measurements under the Outputs rows. Its By
       column says who computes each row: the simulator for a measurement, the Calculator
       for an Outputs row. A double click opens the row's own editor, and a measurement
       changed after the run reads "not measured in this run" until the next run.}
  proof {[P_proc ::ase::ui::meas_tab_rows] && [P_body ::ase::ui::populate {ase::ui::meas_tab_rows}]
         && [P_body ::ase::ui::populate {ase::ui::measures_by}]
         && [P_has src/ase_window.tcl {outs {name value by plot save saveopts}}]
         && [ase::ui::lbl_out_by] eq {By} && [ase::ui::lbl_by_calc] eq {Calculator}
         && [ase::ui::measures_by no/such/session m0] eq {ngspice}
         && [P_body ::ase::ui::edit_measures_item {ase::ui::measurements_dialog}]
         && [ase::ui::lbl_meas_notrun] eq {not measured in this run}
         && [ase::meas_number_rows ngspice {measurements {{name a kind max} {name b kind fft}}}] eq {0}}
}

# ---------------------------------------------------------------- Operating point
startup_quiz::add rdw {
  type tf  kind shipped  topic {Operating point}
  q   {The Results Display Window shows a device's operating-point values as text that you
       can select and copy.}
  ok  true
  why {Tools > Results Display Window. Ctrl+C copies, and its Help button lists the keys
       that fill it.}
  proof {[P_has src/xschem.tcl {-label "Results Display Window" -command "rdw::open"}]
         && [P_has src/rdw.tcl {bind .rdw <Control-Key-c>}] && [P_proc ::rdw::help]}
}
startup_quiz::add annot-tran {
  type tf  kind shipped  topic {Operating point}
  q   {Node voltages from a transient run can be written onto the schematic for the moment
       a waveform cursor points at.}
  ok  true
  why {In ASE-L: Results > Annotate > Transient Node Voltages (at cursor). The same menu
       has Operating Point info and DC Node Voltages.}
  proof {[P_has src/ase_window.tcl {-label {Transient Node Voltages (at cursor)}}]
         && [P_has src/ase_window.tcl {-label {Operating Point info}}]}
}
# Issue 1953.
startup_quiz::add op-values-stay-on-way-up {
  type tf  kind myth  topic {Operating point}
  q   {With the operating-point values shown on a test bench that has an edit you have not
       saved, going down into a block and coming back up switches the values off.}
  ok  false
  why {They stay on, and Results > Annotate > Operating Point info stays ticked, at every
       way back up (issue 1953). Opening another design in the window still switches them
       off: the values belong to the design they were switched on for.}
  proof {[P_has src/actions.c {backup_file_name(bak, S(bak), xctx->annot_root)}]
         && [P_has src/ase_window.tcl {-label {Operating Point info}}]}
}
# The place of an instance's block of operating-point values.
startup_quiz::add op-values-block-place {
  type mc  kind howto  topic {Operating point}
  q   {The block of operating-point values of one transistor is printed over the symbol's
       own texts (the model, W and L). How do you put the block of that instance
       somewhere else?}
  a   {{Give the instance annot_dx and annot_dy in Edit Properties (key q)}
       {Drag the block with the mouse}
       {Rotate the instance: the block turns with it}
       {Nothing moves it: the place is fixed}}
  ok  0
  why {The block stands upright at the top right corner of the symbol's box, its texts
       left out. annot_dx and annot_dy of the instance are its offsets from that corner,
       in sheet units; when absent they are 5 and 0. y grows downward: annot_dx=-20
       annot_dy=78 puts the block under a transistor. The offsets go with the instance
       when it is moved.}
  proof {[P_has src/actions.c {pin_dtok(xctx->inst[n].prop_ptr, "annot_dx", ANNOT_OVERLAY_DX)}]
         && [P_has src/actions.c {pin_dtok(xctx->inst[n].prop_ptr, "annot_dy", ANNOT_OVERLAY_DY)}]
         && [P_hasre src/actions.c {#define ANNOT_OVERLAY_DX +5\.0}]
         && [P_hasre src/actions.c {#define ANNOT_OVERLAY_DY +0\.0}]}
}

# --------------------------------------------------------------------- PDF export
startup_quiz::add pdf-nav {
  type mc  kind howto  topic {PDF export}
  q   {The hierarchical PDF export can put a Back button and a list of parent sheets on
       every page. How do you switch that on?}
  a   {{Set ps_hier_nav to back, up or both in your rc file}
       {Tick Options > PDF navigation}
       {Add nav=1 to the top-level schematic}
       {Nothing to do: it is always on}}
  ok  0
  why {ps_hier_nav is none by default. Then use File > Image export > Hierarchical PDF/PS
       Export as usual.}
  proof {[P_default ps_hier_nav none] && [P_has src/psprint.c ps_hier_nav_strip]
         && [P_label file.im_exp.pdf_hier {Hierarchical PDF/PS Export}]
         && ![P_has src/xschem.tcl {PDF navigation}]}
}
# Issue 2004.
startup_quiz::add export-view-keeps-selection {
  type mc  kind howto  topic {Image export}
  q   {A device is selected (you just edited it with q and OK). You pick File > Image
       export > SVG Export. What is written?}
  a   {{The whole view; the device stays selected}
       {Only the selected device; nothing is selected afterwards}
       {Nothing: a box asks you to unselect first}
       {The whole sheet at full zoom, on one page}}
  ok  0
  why {SVG Export, PNG Export and PDF/PS Export write the view as the window shows it and
       leave the selection alone, as the print keys do. For a cut-out of what is selected
       use SVG, PNG, PDF or EPS Selection Export in the same menu; those refuse when nothing
       is selected. In a script, 'xschem print svg file' still takes the selection's area
       when something is selected; 'xschem print svg_view file' is the view.}
  proof {[P_label file.im_exp.svg {SVG Export}] && [P_label file.im_exp.svg_sel {SVG Selection Export}]
         && [P_label file.im_exp.png_sel {PNG Selection Export}]
         && [P_label file.im_exp.pdf_sel {PDF Selection Export}]
         && [P_has src/actions.csv {,xschem print svg_view,}] && [P_has src/actions.csv {,xschem print png_view,}]
         && [P_has src/actions.csv {,xschem print pdf_view,}] && [P_proc ::export_selection]
         && [P_has src/scheduler.c {!strcmp(argv[2], "svg_view")}]}
}

# ------------------------------------------------------------------------ Colours
startup_quiz::add color-key {
  type mc  kind howto  topic {Colours}
  q   {Which chord flips between the dark and the light colour scheme?}
  a   {{Shift+O} {Ctrl+O} {Alt+O} {Ctrl+Shift+O}}
  ok  0
  why {Shift+O, or View > Toggle colorscheme. Ctrl+O opens a file, Alt+O opens one in a new
       tab or window, and Ctrl+Shift+O reopens the most recent file.}
  proof {[P_bind key 79 0 canvas view.toggle_colorscheme] && [P_palette view.toggle_colorscheme]}
}
startup_quiz::add colors-session {
  type tf  kind myth  topic {Colours}
  q   {A layer colour you change is forgotten when you quit.}
  ok  false
  why {A colour picked with View > Change current layer color is saved to ~/.xschem/colors
       at once and read back at the next start. View > Reset all colors to default takes
       you back to the shipped colours.}
  proof {[P_has src/xschem.tcl {Change current layer color}] && [P_has src/xschem.tcl {Reset all colors to default}]
         && [P_body ::change_color {write_data $savedata ${USER_CONF_DIR}/colors}]
         && [P_body ::reset_colors {file delete ${USER_CONF_DIR}/colors}]}
}

# ------------------------------------------------------------------------ Options
startup_quiz::add cadence-compat {
  type mc  kind howto  topic {Options}
  q   {How do you turn on Cadence-compatible mouse and key behaviour in a running session?}
  a   {{Tick Options > Cadence Compatible}
       {Tick View > Cadence mode}
       {Restart XSCHEM with --cadence}
       {Open ASE-L, which turns it on}}
  ok  0
  why {Options > Cadence Compatible, or 'set cadence_compat 1' in an rc file. The full
       Cadence profile, with its extra keys, is the cadence_style_rc file passed with
       --script.}
  proof {[P_has src/xschem.tcl {menubar.option add checkbutton -label "Cadence Compatible"}]
         && [P_default cadence_compat 0] && ![P_has src/options.c {"cadence"}]
         && ![P_has src/xschem.tcl {-label "Cadence mode"}] && [P_file src/cadence_style_rc]}
}

# ---------------------------------------------------------------- Cadence profile
# Asked only where the profile's rc (src/cadence_style_rc, which every PDK's
# profile sources) has run: cadence::q_key is defined there and nowhere else. Not
# the cadence namespace, which utils/annot_mode.tcl creates in any session that
# opens ASE-L (ase::ui::annot_tran_helper). test_startup_quiz rows A21 and A22.
startup_quiz::add cad-hilight {
  type mc  kind howto  topic {Cadence profile}
  q   {In the Cadence profile, which keys highlight a net, remove one net's highlight, and
       remove every highlight?}
  a   {{9, 8 and 0} {1, 2 and 3} {4, 5 and 6} {Ctrl+1, Ctrl+2 and Ctrl+3}}
  ok  0
  why {9 highlights, stepping to the next style each time; 8 removes one net's highlight
       and 0 clears them all. In the waveform viewer the same three keys do it for traces.}
  only  {[llength [info commands ::cadence::q_key]] > 0}
  proof {[P_hasre src/cadence_style_rc {bind \.drw <Key-9>\s+\{xschem hilight_net_interactive;\s+break\}}]
         && [P_hasre src/cadence_style_rc {bind \.drw <Key-8>\s+\{xschem unhilight_net_interactive;\s+break\}}]
         && [P_hasre src/cadence_style_rc {bind \.drw <Key-0>\s+\{xschem unhilight_all;\s+break\}}]
         && [P_has src/wave_viewer.tcl {bind WaveViewer <Key-9> {wviewer::hilight_traces_at %W; break}}]}
}
startup_quiz::add cad-annot {
  type mc  kind howto  topic {Cadence profile}
  q   {In the Cadence profile, after a run, which key puts the devices' operating-point
       info on the schematic?}
  a   {{6} {7} {Ctrl+6} {Alt+6}}
  ok  0
  why {6 adds the device info, Alt+6 the node voltages, and Ctrl+6 clears both. 7 opens
       the OP Analyzer on the selected transistor.}
  only  {[llength [info commands ::cadence::q_key]] > 0}
  proof {[P_hasre src/cadence_style_rc {bind \.drw <Key-6>\s+\{cadence::annot_mode op;\s+break\}}]
         && [P_hasre src/cadence_style_rc {bind \.drw <Alt-Key-6>\s+\{cadence::annot_mode opvolt;\s+break\}}]
         && [P_hasre src/cadence_style_rc {bind \.drw <Control-Key-6>\s+\{cadence::annot_mode none;\s+break\}}]
         && ![P_hasre src/cadence_style_rc {bind \.drw <Key-7>[^\n]*annot_mode}]
         && [P_hasre src/cadence_style_rc {bind \.drw <Key-7> [^\n]*opaw::key}]}
}
startup_quiz::add cad-rdw {
  type tf  kind shipped  topic {Cadence profile}
  q   {In the Cadence profile, the keys 1, 2 and 3 send the selected device's
       operating-point values to the Results Display Window.}
  ok  true
  why {1 sends its annotation list, 2 its summary list and 3 everything the run holds; 4
       refreshes. With nothing selected, the key waits for you to click a device.}
  only  {[llength [info commands ::cadence::q_key]] > 0}
  proof {[P_has src/cadence_style_rc {rdw::key annotation}] && [P_has src/cadence_style_rc {rdw::key summary}]
         && [P_has src/cadence_style_rc {rdw::key all}] && [P_has src/cadence_style_rc {rdw::key refresh}]
         && [P_proc ::rdw::key]}
}
startup_quiz::add rdw-pick-ends-with-window {
  type tf  kind shipped  topic {Results Display Window}
  q   {In the Cadence profile, 1, 2 or 3 pressed with nothing selected lets you click
       devices to show them in the Results Display Window. Closing that window ends the
       clicking.}
  ok  true
  why {It also ends when the tab or schematic window of its sheet is closed, the first tab
       too, and when the main window is closed beside another schematic window; and with
       Esc, which keeps the window. Before, it outlived the window: the next click on the
       sheet built the window again. Press the key again to pick once more.}
  only  {[llength [info commands ::cadence::q_key]] > 0}
  proof {[P_has src/rdw.tcl {bind .rdw <Destroy> {::rdw::_window_gone %W}}]
         && [P_body ::rdw::_window_gone {rdw::pick_end}]
         && [P_body ::rdw::pick_ctx_gone {rdw::pick_end}]
         && [P_body ::delete_ctx {rdw::pick_ctx_gone}]
         && [P_body ::rdw::pick_ctx_moved {rdw::pick_end}]
         && [P_has src/xinit.c {::rdw::pick_ctx_moved}]}
}
startup_quiz::add cad-opa {
  type mc  kind howto  topic {OP Analyzer}
  q   {After a run with an operating point, how do you see what a longer L would do to
       one transistor's current and gm without running the bench again?}
  a   {{Select the transistor and press 7 (Tools > OP Analyzer)}
       {Press 2 for its summary list}
       {Change L in the property form and press 4}
       {Open the Calculator on the transistor}}
  ok  0
  why {The OP Analyzer opens on that one device at the simulation's bias. Click a field,
       then turn the wheel (Shift fast, Ctrl fine) or type a value: an ngspice that stays
       running solves the device again each time, and the change column shows what moved.}
  only  {[llength [info commands ::cadence::q_key]] > 0}
  proof {[P_proc ::opaw::key] && [P_proc ::opa::step]
         && [P_hasre src/cadence_style_rc {bind \.drw <Key-7> [^\n]*opaw::key}]
         && [P_has src/xschem.tcl {-label "OP Analyzer" -command "opaw::key"}]
         && [P_body ::opaw::field {Shift-$ev}] && [P_body ::opaw::field {Control-$ev}]}
}
startup_quiz::add opa-design {
  type mc  kind howto  topic {OP Analyzer}
  q   {In the OP Analyzer, how do you have the tool find the W that gives the
       transistor a vdsat of 0.15 V?}
  a   {{Tick Target in the Design row, choose vdsat and the knob W, and type 0.15}
       {Type 0.15 into the vdsat row of the operating point}
       {Type vdsat=0.15 into the W field}
       {Select the vdsat row and press Add}}
  ok  0
  why {The Design row takes a target (any row of the operating point) and a knob (a
       size, a count, VGS or ID, VDS). The tool finds the knob for the value you type
       or wheel, lands a size on its grid, and says how near it comes when the target
       is out of reach. Right-click on a row offers it as the target, on a field as
       the knob.}
  proof {[P_proc ::opa::design_on] && [P_proc ::opa::seek_next] && [P_proc ::opaw::build_design]
         && [P_body ::opaw::build_design {-text Target}] && [P_body ::opaw::build_design {-text Knob}]
         && [P_body ::opaw::row_menu_make {as target}] && [P_body ::opaw::field_menu_make {as knob}]
         && [P_has src/xschem.tcl {-label "OP Analyzer" -command "opaw::key"}]}
}
startup_quiz::add opa-stop {
  type mc  kind howto  topic {OP Analyzer}
  q   {In the OP Analyzer a search for the knob is taking long (the Design row says
       "searching ..."). What does the Stop button beside the knob do?}
  a   {{It ends the search at once and leaves the knob at the nearest value found so
        far}
       {It switches design mode off and puts every input back}
       {It ends ngspice, and Reset to sim starts it again}}
  ok  0
  why {Stop can be pressed while a search is under way, also while the models load
       again in the middle of one. No further trial is sent, the knob takes the nearest
       value found so far, and the status line says how near that is. Design mode stays
       on, and the stop holds: the button now reads Search, and nothing is searched for
       until you press it or change the target, its value or the knob.}
  proof {[P_proc ::opa::design_stop] && [P_proc ::opa::design_again] && [P_proc ::opaw::stop_button]
         && [P_body ::opaw::build_design {button $dz.stop -text Stop}]
         && [P_body ::opaw::build_design {-command [list opaw::do $w stop]}]
         && [P_body ::opaw::do {opa::design_stop $id}] && [P_body ::opaw::do {opa::design_again $id}]
         && [P_body ::opaw::stop_button {return [list Search normal]}]
         && [P_body ::opa::design_stop {opa::_seek_settle}]
         && [P_body ::opa::_restale {how] eq {halt}}]
         && [P_body ::opa::_seek_msg {the nearest so far is}]}
}
startup_quiz::add opa-put-back {
  type mc  kind howto  topic {OP Analyzer}
  q   {In the OP Analyzer you choose ID as the given quantity, and a moment later the
       window is back on VGS given. Where does it say why?}
  a   {{The status line says so until your next change: "... inputs put back to the
        last point that solved"}
       {Nowhere: the status line only says "solved in ..." again}
       {In the Design row}
       {In a dialog that has to be closed first}}
  ok  0
  why {When ngspice gives no answer within 5 s, or the models have no device of a size
       you set, the window puts your inputs back and, if it has to, loads the models
       again. The status line keeps the sentence that says so until you change an
       input. The values shown are solved: go on from them, with another value or the
       same choice again.}
  proof {[P_body ::opa::_solved {inputs put back to the last point that solved}]
         && [P_body ::opa::_solved {inputs put back, loading again ...}]
         && [P_body ::opa::_solved {$A($id,note) ne {} ? $A($id,note) : [opa::_summary $id $changed]}]
         && [P_has src/opa.tcl {variable solve_timeout_ms 5000}]
         && [P_body ::opa::set_input {set A($id,note) $note}]
         && [P_bodyre ::opa::set_drive {set A\(\$id,note\) \{\}}]
         && [P_body ::opaw::heard {set W($w,status) [opa::status $id]}]}
}
startup_quiz::add opa-apply {
  type mc  kind howto  topic {OP Analyzer}
  q   {In the OP Analyzer you found a W and an L you like. How do they get onto the
       schematic?}
  a   {{Press Apply to sheet in the window's toolbar}
       {They are already there: the window edits the schematic as you type}
       {Press Mark}
       {Press Reset to sim}}
  ok  0
  why {The window changes nothing on the schematic until you press Apply to sheet. It
       writes the sizes that differ, as one step of the schematic's undo, and leaves a
       size the sheet writes as a parameter name alone. Mark only copies the values into
       the ref column, and Reset to sim goes back to the sizes the window opened with.}
  proof {[regexp {\.apply -text "Apply to sheet"[^\n]*opaw::do \$w apply} [info body ::opaw::build]]
         && [regexp {apply\s+\{.*opaw::apply_text \$w} [info body ::opaw::do]]
         && [regexp {opa::apply_to_sheet \$id} [info body ::opaw::apply_text]]
         && [regexp {setprop instance \$inst allprops} [info body ::opa::apply_to_sheet]]
         && [regexp {lappend kept \$name} [info body ::opa::sheet_plan]]
         && [regexp {if \{abs\(\$v - \$cur\) > [^\n]*\n\s*if \{!\[opa::_sheet_seen[^\n]*\n\s*lappend changes \$name} [info body ::opa::sheet_plan]]
         && [regexp {opa::mark \$id} [info body ::opaw::do]]
         && [regexp {reset\s+\{\s*opa::reset \$id} [info body ::opaw::do]]
         && [regexp {set A\(\$id,in\) \$A\(\$id,in0\)} [info body ::opa::reset]]}
}
startup_quiz::add opa-commands {
  type mc  kind howto  topic {OP Analyzer}
  q   {Which command, typed in the CIW, finds the drain current at which transistor M1
       has a vdsat of 250 mV, without opening the OP Analyzer window?}
  a   {{op_design M1 measure=vdsat target=250m knob=id}
       {op_analyze M1 vdsat=250m}
       {op_design M1 vdsat=250m}
       {op_analyze M1 id=250m output=vdsat}}
  ok  0
  why {op_design takes the row to bring to a value (measure), the value (target) and the
       input the tool may change (knob). op_analyze sets inputs and reads rows:
       op_analyze M1 id=4u output=vgs,vdsat,gm. With no name both take the selected
       transistor. vdsat is a row, not an input, so it cannot be set directly.}
  proof {[regexp {opa::command design} [info body ::op_design]]
         && [regexp {opa::command analyze} [info body ::op_analyze]]
         && [opa::cmd_words {M1 measure=vdsat target=250m knob=id}] eq
            {inst M1 set {measure vdsat target 250m knob id} output {} quiet 0}
         && [regexp {foreach need \{measure target knob\}} [info body ::opa::_cmd_body]]
         && [regexp {opa::design_on \$id \$target \$knob \$want} [info body ::opa::_cmd_body]]
         && [regexp {is not an input of this device} [info body ::opa::_cmd_body]]
         && [regexp {rdw::_selected_instance} [info body ::opa::command]]}
}
startup_quiz::add opa-pair-mismatch {
  type mc  kind howto  topic {OP Analyzer, matching}
  q   {In the OP Analyzer, how do you find how wide a transistor must be for two of
       them to match within a mismatch you can live with?}
  a   {{Make the row sigma(dVGS) the target of the Design row, with W as the knob, and
        type the mismatch you want}
       {Run a Monte Carlo simulation for every width and read the spread of vth}
       {Read the row gm/id: the mismatch is the same at every size}
       {Tools > Mismatch Analyzer, with the two transistors selected}}
  ok  0
  why {The row sigma(dVGS), first under the computed rows, is the standard deviation
       of the difference of the gate voltages of two transistors of this size, each
       at this drain current (beside it: 2 FETs eq size). It comes from the model's
       own mismatch terms, with no Monte Carlo run. As a target it finds the size
       for the value you type. A model without a mismatch term gets words there,
       not a number.}
  proof {[P_proc ::opa::mm_scan] && [P_proc ::opa::mm_deck]
         && [lindex [set ::opa::derived] 0] eq {dvgs_sigma}
         && [opa::label dvgs_sigma] eq {sigma(dVGS)}
         && [set ::opa::mm_words] eq {2 FETs eq size}
         && [P_body ::opaw::refresh_rows {opa::row_note $id $name}]
         && [P_body ::opa::_mm_scan {applies no mismatch term}]}
}
startup_quiz::add opa-mm-corner-draw {
  type mc  kind howto  topic {OP Analyzer, matching}
  q   {In the OP Analyzer you choose the corner tt_mm, and the same transistor shows
       another drain current and another threshold than in tt. Why, and where does
       the window say so?}
  a   {{Such a corner draws the model's mismatch at random; a mark in the info line
        and the table's tip say so}
       {The solve has not converged: press Reset to sim until the figures settle}
       {In such a corner the row sigma(dVGS) is added to the drain current}
       {The window reads the bench's last Monte Carlo run, one sample after another}}
  ok  0
  why {The corners named ..._mm switch the model's own mismatch terms on. The device's
       ngspice then reads one random draw of them: id, vth and the rows worked out
       from them are those of one sample, not of the typical transistor.
       sigma(dVGS) is no such draw and reads as it does in tt. The info line shows
       (one random draw) beside the corner's name; the table's tip says it in full
       and names the corner that makes no draw.}
  proof {[P_proc ::opa::_mm_drawn]
         && [P_body ::opa::_mm_drawn_parts {is for one such draw of this transistor}]
         && [P_body ::opaw::rows_tip {lindex [opa::mm_note $W($w,id)] 2}]
         && [P_body ::opaw::refresh_info {(one random draw)}]}
}
startup_quiz::add opa-process-corner-no-sigma {
  type mc  kind howto  topic {OP Analyzer, matching}
  q   {In the OP Analyzer you choose sky130's corner mc, which draws the process
       terms at random. What does the row sigma(dVGS) show there?}
  a   {{No figure: the words `not in this corner`; the table's tip says why and names
        the corner that gives it}
       {The same figure as in tt: the row never reads the corner}
       {The spread of the bench's last Monte Carlo run}
       {Twice the figure of tt, for the two kinds of draw}}
  ok  0
  why {In such a corner the two transistors the row is worked out from would take the
       process draws too, and the result would be no mismatch of a pair. So the row
       shows words, a search for it as the Design row's target is refused with the
       corner to choose, and op_analyze answers no figure with the same reason. The
       info line shows (one random draw): the other rows are one draw of the process.}
  proof {[P_proc ::opa::_mm_process]
         && [P_body ::opa::_mm_process {not in this corner}]
         && [P_body ::opa::_mm_connect {opa::_mm_process $ctx}]
         && [P_body ::opa::design_on {dict get $A($id,mm) process}]
         && [P_body ::opa::_mm_drawn_parts {draws its process terms at random}]}
}
startup_quiz::add opa-tall-tip-place {
  type mc  kind howto  topic {OP Analyzer, tips}
  q   {The tip of the OP Analyzer's operating point is taller than the room under the
       table. Where does it show?}
  a   {{Beside the window where the screen has room; else above the table, where it
        has room there}
       {Always under the table, over the Design row: press Escape to take it away}
       {In the Command window, as lines of text}
       {In a pane of its own that takes the place of the device's picture}}
  ok  0
  why {A tall tip stands right of the window, or left of it. On a narrow screen with
       room on neither side it goes above the table, where the screen has room
       there, else under it; it is always whole on the screen. After `Set ... as
       target` from the right-click menu no tip comes while the pointer rests, so
       the answer in the Design row can be read. Move the pointer off the table
       and back for the tip.}
  proof {[P_body ::opaw::tip_place {return [list $tx [expr {$y - $gap - $th}] above]}]
         && [P_proc ::opaw::tip_after_menu]
         && [P_body ::opaw::tip_arm {opaw::tip_after_menu $wdg}]}
}
startup_quiz::add cad-find {
  type tf  kind shipped  topic {Cadence profile}
  q   {In the Cadence profile, Ctrl+Shift+G opens a Find Navigator that finds ports,
       instances or net labels by name and can rename them in bulk.}
  ok  true
  why {It works on the sheet in front of you: select, count or list the matches, or rename
       them all in one step.}
  only  {[llength [info commands ::cadence::q_key]] > 0}
  proof {[P_has utils/find_helper.tcl {bind .drw <Control-Shift-Key-G> {find_helper::show; break}}]
         && [P_has src/cadence_style_rc find_helper.tcl]}
}
startup_quiz::add plot-difference {
  type mc  kind howto  topic {Cadence profile}
  q   {In the Cadence profile, Alt+Shift+D on the schematic asks you to click one net and
       then another. What is plotted in the waveform viewer?}
  a   {{The second net's voltage minus the first's} {The first net's voltage minus the second's}
       {The two nets, as two traces} {The sum of the two voltages}}
  ok  1
  why {First minus second, as one trace, read from the transient analysis of the result;
       Esc before the second click cancels. For an AC or a DC sweep result, copy the
       Alt-Key-D bind line of cadence_style_rc to a key of your own and change the word
       tran to ac or dc. Ctrl+4 is Direct Plot, which plots each net you click.}
  only  {[llength [info commands ::cadence::q_key]] > 0}
  proof {[P_hasre src/cadence_style_rc {bind \.drw <Alt-Key-D>\s+\{ase::plot_difference_for_current tran;\s+break\}}]
         && [P_hasre src/cadence_style_rc {# bind \.drw <Alt-Key-A>\s+\{ase::plot_difference_for_current ac;\s+break\}}]
         && [P_hasre src/cadence_style_rc {# bind \.drw <Alt-Key-S>\s+\{ase::plot_difference_for_current dc;\s+break\}}]
         && [P_proc ::ase::plot_difference_for_current]
         && [P_body ::ase::diff_text {return "$a - $b"}]
         && [P_body ::ase::ui::pd_msg {click second net (first minus second)}]
         && [P_hasre src/cadence_style_rc {bind \.drw <Control-Key-4>\s+\{ase::direct_plot_for_current;\s+break\}}]}
}
# Issue 1737. A topic of its own: the topic ASE-L holds as many questions as a
# topic may.
startup_quiz::add ase-pane-dividers {
  type mc  kind howto  topic {ASE-L window}
  q   {The Outputs pane of the ASE-L window shows fewer rows than you have measures. How do
       you bring more of them into view?}
  a   {{Drag the gap between the Analyses and Outputs panes upward}
       {Delete analyses until the Outputs pane grows}
       {Set a pane height in the state file and load the state again}
       {You cannot: the three panes have a fixed split}}
  ok  0  last 3
  why {The gap between two panes is a divider. Over it the pointer turns into a double
       arrow; drag it with the left button. The one between Design Variables and the two
       panes at its right drags left and right. Resizing the window keeps the proportions,
       and a window closed and opened again in the same xschem comes back with your split.}
  proof {[P_body ::ase::ui::pane_layout {panedwindow $pw -orient $orient}]
         && [P_body ::ase::ui::pane_layout {-sashcursor $cur}]
         && [P_body ::ase::ui::pane_add {-stretch always}]
         && [P_body ::ase::ui::pane_drop {dict set panesplit($key)}]
         && [P_body ::ase::ui::build {ase::ui::pane_layout $key $top}]
         && ![P_bodyre ::ase::ui::close {unset\s+panesplit}]}
}
# Issue 1761; issue 1926 for its last sentence.
startup_quiz::add ase-design-window-readonly {
  type mc  kind howto  topic {ASE-L window}
  q   {You opened your design from an ASE-L window with Session > Design Window and now
       want to change a device in it. What do you do first?}
  a   {{Edit > Make Editable in the schematic window}
       {Close the ASE-L window: the design is locked while its session is open}
       {Save the state and open the design again from the Library Manager}
       {Nothing: the design opens ready to edit}}
  ok  0  last 3
  why {A design that ASE-L opens for you comes up read-only, and the Command window says
       so: you opened it to simulate, pick nets and read annotations, and a stray key must
       not change it. Edit > Make Editable (Ctrl-2) lifts that for the window. A design
       that was already open is raised as it is, editable if you were editing it. A
       netlist from ASE-L leaves it as it was.}
  proof {[P_body ::ase::ui::design_window {xschem load -gui -readonly $dpath}]
         && [P_has src/xschem.tcl {"Make Editable" : "Make Read Only"}]
         && [P_proc ::toggle_readonly]
         && [P_has src/xschem.tcl {Opened Read-Only. Use Edit > Make Editable (Ctrl-2) if needed}]
         && [P_proc ::quiet_walk_back]
         && [P_body ::op_annot::_restore {quiet_walk_back}]}
}
# Issue 1762.
startup_quiz::add ase-bar-names-own-simulator {
  type tf  kind shipped  topic {ASE-L window}
  q   {The Simulator name on the bottom bar of an ASE-L window is the program a run of that
       window's own state will start, from the moment the window opens, whichever
       simulator another window ran last.}
  ok  true
  why {Each state can ask for a registered simulator of its own (Setup > Simulators, "Use
       this one"), and that choice is saved with the state. The bar of a window reads the
       choice of its own state, and the choice is in force as soon as the window opens. A
       state that makes no choice names the installation default, and a name followed by
       "will not run" is a program that cannot be started.}
  proof {[P_proc ::ase::sim_session_label]
         && [P_body ::ase::ui::refresh_status {ase::sim_session_label $st}]
         && [P_body ::ase::ui::open {ase::ui::sim_enter $key 1}]
         && [P_body ::ase::sim_session_label {ase::sim_apply_choice $st 0}]}
}
# Issue 1763.
startup_quiz::add ase-save-state-browse {
  type mc  kind howto  topic {ASE-L window}
  q   {You want to save the state of an ASE-L session under another library and cell, and
       you would rather not type their names. What does Session > Save State offer?}
  a   {{A Browse button: pick the Library and the Cell in a browser, then name the View}
       {Drag the cell from the Library Manager onto the form}
       {Save the state first, then move the view in the Library Manager}
       {Nothing: the three names have to be typed}}
  ok  0  last 3
  why {Browse opens a browser of libraries, cells and each cell's saved states. OK copies
       your pick into the form. Library and Cell alone keep the View name you typed, which
       is the usual save under a new name. A saved state picked there is one you are about
       to replace, and the form still asks before it does. A View name that is the cell's
       schematic or symbol is refused: a state is never written over a drawing.}
  proof {[P_body ::ase::ui::save_state_dialog {-command [list ase::ui::saveas_browse $key]}]
         && [P_proc ::ase::ui::saveas_browse_ok]
         && [P_body ::ase::ui::saveas_browse_on_cell {ase::ui::state_views $lib $cell}]
         && [P_body ::ase::ui::save_state_ok {ase::ui::save_as_not_a_state $l $c $v}]
         && [P_body ::ase::ui::do_save_state_as {ase::ui::save_as_not_a_state $l $c $v}]}
}
# Issue 1764.
startup_quiz::add ase-run-key-on-design {
  type mc  kind howto  topic {ASE-L window}
  q   {You are two levels down in the schematic of a test bench that has an ASE-L session
       open, and you want its simulation run again. What is the shortest way?}
  a   {{Press Ctrl+Alt+Shift+R in the schematic window}
       {Go back up to the test bench, then press Netlist and Run in the ASE-L window}
       {Close the schematic and open it again with Session > Design Window}
       {Press N in the schematic to netlist, then Run in the ASE-L window}}
  ok  0
  why {In a schematic that belongs to an open ASE-L session, Ctrl+Alt+Shift+R is that
       session's Netlist and Run; Tools > Netlist and Run (ASE-L) is the same. The netlist
       is made from the test bench at the top wherever you stand, and you are left where
       you were. It works in a design opened read-only. With two sessions open on one
       bench it runs the one you used last and says which.}
  proof {[P_bind key 82 ctrl+alt canvas ase.netlist_and_run]
         && [P_palette ase.netlist_and_run]
         && [P_body ::ase::ui::run_for_current {after idle [list ase::ui::run_for_window $win]}]
         && [P_body ::ase::ui::run_for_window {ase::ui::do_run $key}]
         && [P_body ::ase::ui::run_for_window {set key [ase::ui::last_used $keys]}]
         && [P_has src/xschem.tcl {-accelerator Ctrl+Alt+Shift+R -command "ase::ui::run_for_current ${topwin}.drw"}]}
}
# Issue 1780, the user's ruling of 2026-11-27: the plot button reads a results
# file picked by path in Results > Select.
startup_quiz::add plot-button-reads-picked-file {
  type tf  kind shipped  topic {ASE-L window}
  q   {In Results > Select you picked a results file by its path. The plot button (~) of the
       ASE-L window then plots that file, until the next run.}
  ok  true
  why {The button reads the picked file in place of the session's own results, also when
       the session's last run failed or there is none. The Values in the Outputs pane are
       still read from the session's own run, and the Command window says so. Ctrl-R and
       Alt-Shift-P in the viewer read the picked file too, and so do a Direct Plot and a
       Plot Difference sent from the schematic.}
  proof {[P_proc ::ase::ui::plot_picked] && [P_proc ::ase::ui::plot_picked_gone]
         && [P_proc ::ase::ui::plot_picked_as]
         && [P_body ::ase::ui::dp_finish {lassign [ase::ui::plot_picked_as $key [ase::plot_sim_type $st]] pf sim_t}]
         && [P_body ::ase::ui::pd_finish {set pf [ase::ui::plot_picked $key]}]
         && [P_body ::ase::ui::auto_plot {set pf [ase::ui::plot_picked $key]}]
         && [P_body ::ase::ui::auto_plot {if {$pf ne {}} { set rf $pf }}]
         && [P_body ::ase::ui::plot_outputs {catch {::ase::echo [ase::ui::lbl_plot_picked $pf $own $dig] note}}]
         && [P_body ::ase::ui::lbl_plot_picked {the file picked in Results > Select; the Values are the last run's}]
         && [P_body ::ase::ui::rsel_kept_how {if {$type eq {} || $type eq [ase::plot_sim_type $st]} { return all }}]}
}
startup_quiz::add ase-replace-keeps-hand-plots {
  type mc  kind howto  topic {Plots after a run}
  q   {The viewer shows ASE-L's plotted outputs and a net you plotted yourself with Direct
       Plot. The plot destination is Replace, and the simulation finishes again. What does
       the net you plotted yourself show?}
  a   {{It stays, still showing the earlier run, until you press ~ or Ctrl-R in the viewer}
       {It is removed with everything else in the viewer}
       {It stays and shows the new run at once}
       {It stays, but empty, until you plot it again}}
  ok  0
  why {Replace takes out only the plots ASE-L made itself. After a finished run a plot of
       your own goes on showing the run it was plotted from, and its legend name ends in
       that run's time. The ~ button brings every trace to the result, and so does Ctrl-R
       in the viewer.}
  proof {[P_proc ::wviewer::owned_clear] && [P_proc ::wviewer::hold_manual]
         && [P_proc ::wviewer::hold_release]
         && [P_body ::ase::ui::auto_plot {replace   { wviewer::owned_clear $key }}]
         && [P_body ::ase::ui::auto_plot {if {$dest eq {replace}} { wviewer::hold_manual $key $rf $sim_t $vcds }}]
         && [P_body ::ase::ui::auto_plot_idle {ase::ui::auto_plot $key run}]
         && [P_body ::wviewer::held_cue {return "@[wviewer::held_end $name]"}]
         && [P_body ::wviewer::held_end {if {$kind eq {when}} { return $time }}]}
}
startup_quiz::add ase-auto-plot-after-sim {
  type mc  kind howto  topic {Plots after a run}
  q   {You want a finished simulation to leave the waveform viewer exactly as it is, and
       to plot only when you ask. Where do you say so?}
  a   {{Results > Auto Plot Outputs After Simulation, in the ASE-L window}
       {Untick Plot on every output}
       {Close the waveform viewer before each run}
       {Set the plot destination to New Win}}
  ok  0
  why {The entry is a tick, on unless you turn it off, and it is saved with the session
       state. Off, a finished run changes nothing in the viewer; the ~ button and Ctrl-R
       in the viewer then bring it up to the new run. 'set ase_plot_after_sim 0' in an rc
       file starts every new session with it off.}
  proof {[P_proc ::ase::ui::set_plot_after_sim] && [P_default ase_plot_after_sim {}]
         && [ase::ui::lbl_plot_after_sim_menu] eq {Auto Plot Outputs After Simulation}
         && [P_body ::ase::ui::auto_plot_idle {if {![ase::ui::plot_after_sim $key]} { return }}]
         && [P_has src/ase_window.tcl {$top.mb.results add checkbutton -label [ase::ui::lbl_plot_after_sim_menu]}]}
}
startup_quiz::add ase-find-variable-in-design {
  type tf  kind shipped  topic {ASE-L, Find in design}
  q   {In ASE-L, a right-click on a design variable offers Find in design: the design
       window comes up on the first element that uses the variable, with that element
       selected, and Find next goes on to the next use.}
  ok  true
  why {Find in design reads the whole hierarchy, descends to the sheet of the first use
       and says '1 of N' in the CIW. Leave the element selected and Find next (same
       menu, also Variables in the menu bar) takes you to the next one. A use through a
       symbol's default is found too, and when no element names the variable the
       design's netlist is asked.}
  proof {[P_proc ::ase::ui::var_find] && [P_sub hier_instances]
         && [ase::ui::lbl_find_in_design] eq {Find in design} && [ase::ui::lbl_find_next] eq {Find next}
         && [P_has src/ase_window.tcl {$pf.ctx add command -label [ase::ui::lbl_find_in_design]}]
         && [P_has src/ase_window.tcl {$top.mb.variables add command -label [ase::ui::lbl_find_next]}]
         && [P_body ::ase::ui::var_find_run {ase::ui::var_find_netlist $key $dpath}]}
}
startup_quiz::add wave-reload-ctrl-r {
  type mc  kind howto  topic {Plots after a run}
  q   {A simulation has run again, or you selected a saved result in ASE-L, and the
       waveform viewer still shows the earlier numbers. Which key in the viewer brings
       every plotted trace to that result?}
  a   {{Ctrl-R}
       {Ctrl-D}
       {f}
       {Ctrl-Shift-R}}
  ok  0
  why {Ctrl-R is File > Reload: the result is read again and every trace shows it, the
       ones a finished run left on an earlier run included. No trace is added (the later
       versions Alt-Shift-P drew go) and a zoom is kept. Ctrl-D clears the window, f fits
       it, and Ctrl-Shift-R does nothing there.}
  proof {[P_has src/wave_viewer.tcl {bind WaveViewer <Control-Key-r> {wviewer::reload_at %W; break}}]
         && [P_proc ::wviewer::reload] && [P_proc ::ase::ui::reload_source]
         && [P_has src/wave_viewer.tcl {$mb.file add command -label {Reload} -accelerator Ctrl+R}]
         && [P_body ::wviewer::reload {set back [wviewer::hold_release $token]}]
         && [P_body ::ase::ui::reload_source {set rf [ase::last_rawfile $key]}]}
}
# Issue 1780: the result in view drawn BESIDE what the waveforms show. Asked
# with the other plots-after-a-run questions because it is the answer to "I
# ran again (or selected a saved result) and want to compare".
startup_quiz::add wave-overlay-latest {
  type mc  kind howto  topic {Plots after a run}
  q   {You ran again with "Auto Plot Outputs After Simulation" off, or selected a saved
       result in ASE-L, and the waveform viewer still shows the earlier waveforms.
       Which key in the viewer draws the new result beside them?}
  a   {{Alt-Shift-P}
       {Ctrl-R}
       {Ctrl-V}
       {Alt-P}}
  ok  0
  why {Alt-Shift-P is File > Overlay Latest: each waveform that shows an earlier result
       gets a second trace in its strip, in a lighter shade of its colour; the earlier
       one stays, its legend name ending in the time of its run (OUT@14:02), a saved
       result's name or the name of a file you loaded by hand. Ctrl-R replaces instead,
       and goes back to one trace of each. Results > Select in ASE-L plots nothing by
       itself.}
  proof {[P_has src/wave_viewer.tcl {bind WaveViewer <Alt-Shift-Key-P> {wviewer::overlay_latest_at %W; break}}]
         && [P_proc ::wviewer::overlay_latest] && [P_proc ::wviewer::ovl_versions]
         && [P_proc ::wviewer::file_end] && [P_body ::wviewer::held_base {if {$f ne {}} { return [list file $f] }}]
         && [P_body ::wviewer::held_base {if {[string is integer -strict $w]} { return [list when [wviewer::when_text $w $now]] }}]
         && [P_has src/wave_viewer.tcl {$mb.file add command -label {Overlay Latest} -accelerator Alt+Shift+P}]
         && [P_body ::wviewer::overlay_latest {wviewer::hold_manual $token $rf $type $vcds 1}]
         && [P_body ::wviewer::ovl_versions {set new [dict replace [wviewer::held_plain_trace $tr] ovl $f ogen $ng]}]
         && [P_body ::wviewer::hold_release {set tidied($token) [wviewer::unpin_and_tidy $token [list wviewer::held_plain]]}]
         && [P_body ::ase::ui::rsel_commit {catch {set kn_ [wviewer::select_keep_post $key $keeppre]}}]
         && [P_has src/wave_viewer.tcl "set_ne wviewer_overlay_shades {40 -35 65 -60}"]}
}
# Issue 1780, the user's ruling of 2026-11-26: a Direct Plot after another run
# leaves the waveforms already in the viewer on the run they show.
startup_quiz::add direct-plot-keeps-waveforms {
  type tf  kind myth  topic {Plots after a run}
  q   {The waveform viewer shows OUT and IN from one run. You run again with "Auto Plot
       Outputs After Simulation" off and Direct Plot another net. OUT and IN now show
       the new run too.}
  ok  false
  why {A Direct Plot draws only the nets you click from the new run. The waveforms already
       in the viewer stay on the run they show, their legend names end in that run's time
       (OUT@14:02), and the Command window says how many stay and on which run.
       Alt-Shift-P then draws the new run beside them, Ctrl-R moves everything to it, and
       u takes the picked nets back out.}
  proof {[P_proc ::wviewer::plot_keep] && [P_proc ::wviewer::plot_keep_wanted]
         && [P_body ::ase::ui::dp_finish {if {$kept} { catch {ase::ui::plot_stay_say $key {Direct Plot}} }}]
         && [P_body ::ase::ui::plot_stay_text {In the viewer, Alt-Shift-P draws the new run}]
         && [P_body ::ase::ui::dp_finish {catch {set kept [wviewer::plot_keep $key $rf $sim_t $vcds [ase::ui::run_after_read $key]]}}]
         && [P_body ::ase::ui::dp_finish {if {$kept && ![wviewer::hold_settle $key]} { set kept 0 }}]
         && [P_body ::ase::ui::dp_finish {catch {set ut [wviewer::plot_undo_open $key]}}]
         && [P_proc ::wviewer::plot_undo_open] && [P_proc ::wviewer::held_cue]
         && [P_body ::wviewer::plot_keep {set n [wviewer::hold_manual $token $rawfile $sim_type $vcdfiles 1]}]
         && [P_body ::wviewer::plot_keep_wanted {if {[llength $cur] != 2 || $shows eq {1}} { return 0 }}]}
}
# Issue 1780, the user's rulings of 2026-11-27: the time in the name of a
# waveform left on an earlier run is hours and minutes; seconds by a setting,
# or by themselves where two earlier runs on screen would read the same.
startup_quiz::add legend-time-seconds {
  type mc  kind howto  topic {Plots after a run}
  q   {A waveform left on an earlier run is named with that run's time, like OUT@14:02.
       How do you have the seconds shown always?}
  a   {{Put 'set wviewer_legend_seconds 1' in an rc file}
       {Press Ctrl-R in the viewer}
       {Press f in the viewer}
       {Select the result again in ASE-L}}
  ok  0
  why {The time is hours and minutes. The seconds appear by themselves only where two
       earlier runs on screen in one viewer window would otherwise read the same
       (OUT@14:02:11, OUT@14:02:40). A result saved in ASE-L is named by its name, and a
       file you loaded by hand by its file name.}
  proof {[P_has src/wave_viewer.tcl {set_ne wviewer_legend_seconds 0}] && [P_proc ::wviewer::legend_seconds]
         && [P_body ::wviewer::when_text {set f [expr {$secs ? {%H:%M:%S} : {%H:%M}}]}]
         && [P_body ::wviewer::held_tell {set secs [wviewer::legend_seconds]}]
         && [P_body ::wviewer::held_tell {[wviewer::when_text $rw $now] eq [wviewer::when_text $w $now]}]
         && [P_body ::wviewer::held_end {if {$kind eq {file} && $twin && $time ne {}} { return "${text}_$time" }}]
         && [P_has src/cadence_style_rc {# set wviewer_legend_seconds 0}]}
}
# issue 1986: an output row that names a phase, and a ticked row that gets no curve.
startup_quiz::add ase-out-ph-column {
  type mc  kind howto  topic {ASE-L outputs}
  q   {On an AC bench an ASE-L output row reads ph(out) and is ticked for the plot.
       What is drawn?}
  a   {{The phase of out read from the results file: in degrees, wrapped}
       {The phase of out in radians, as ngspice prints ph(v(out))}
       {The unwrapped phase}
       {Nothing: ph is not a function of the Calculator}}
  ok  0
  why {ph(<signal>) is the phase read from the results file (degrees, wrapped): the
       reader works it out from every AC signal's real and imaginary part, and the
       row's Value reads 'wave'. For a phase that does not jump by 360 write
       phaseDegUnwrapped(vf(out)). Where a transient and a row of it are ticked too, the
       viewer shows the transient: this row's Value reads 'no curve', and the Command
       window says what to untick.}
  proof {[P_proc ::calc::ix_ph_tok] && [P_body ::calc::ix_lex {calc::ix_ph_tok}]
         && [P_body ::calc::et_plan {calc::et_ph_analysis}]
         && [P_body ::calc::ix_ph_tok {return [list sig "ph($net)"]}]
         && [P_body ::ase::ui::plot_row_refusal {calc::aq_msg plot ph $sim_t}]
         && [P_body ::ase::ui::plot_refusal_cure {and press ~ to plot the $word rows}]}
}
startup_quiz::add ase-out-phase-bode {
  type tf  kind shipped  topic {ASE-L outputs}
  q   {Two ASE-L output rows, db(vf(out)) and phaseDegUnwrapped(vf(out)), ticked for the
       plot, give a Bode plot after an AC run: with the viewer in multi-plot mode, one
       strip in dB and one in degrees.}
  ok  true
  why {Both rows are handed to the Waveform Viewer as the expressions it draws, and a
       strip whose waveforms share a unit carries it on its Y axis. In single-plot
       mode the phase gets a strip of its own under the other rows' strip, so the
       gain still reads dB and the phase deg.}
  proof {[P_body ::ase::ui::plot_map_expr {calc::ix_route $typed}]
         && [P_body ::ase::ui::plot_map_expr {return [calc::aq_strip [dict get $r rpn]]}]
         && [P_body ::wviewer::trace_yunit {if {$last eq {cph()}} { return deg }}]
         && [P_body ::wviewer::trace_yunit {if {$last eq {db20()}} { return dB }}]}
}
startup_quiz::add ase-out-left-out-named {
  type mc  kind howto  topic {ASE-L outputs}
  q   {An ASE-L output row is ticked for the plot. Its Value cell holds a sentence
       instead of a number or 'wave', and after the run no curve of it is in the
       Waveform Viewer. Where else is that said?}
  a   {{In the Command window: a line 'not plotted' names the row and repeats the sentence of its Value cell}
       {In a box that has to be answered before the plot is made}
       {In the simulator's log}
       {Nowhere else: the Value cell is the one place}}
  ok  0
  why {A ticked row whose Value is a sentence has no curve: db(out), which names no
       analysis, or a measurement with a wrong argument. Each plot names such rows
       once, with the sentence, which says what to write where the Calculator knows
       it. Rows that share one sentence share one line, with a count. A row of an
       analysis that is not in view gets its own line, 'cannot auto-plot', with what
       to untick.}
  proof {[P_proc ::ase::ui::plot_left_lines] && [P_body ::ase::ui::auto_plot {ase::ui::plot_left_lines}]
         && [P_body ::ase::ui::plot_left_lines {ase: not plotted:}]
         && [P_body ::ase::ui::plot_targets {lappend left [list [ase::state_get $o name] $ex [string trim $v]]}]
         && ![P_body ::ase::ui::plot_targets {calc::meas_split}]
         && [P_proc ::calc::ix_simfn_cure] && [P_proc ::ase::ui::plot_refused_line]
         && [P_body ::ase::ui::auto_plot {ase::ui::plot_refused_line}]}
}
# issue 2023: the line for a ticked row the viewer refuses ends with what the row needs.
startup_quiz::add ase-out-refused-row-says-what-to-write {
  type mc  kind howto  topic {ASE-L plot refusals}
  q   {After a run the Command window says of an ASE-L output row: cannot auto-plot
       'gain15' (gain): unknown token 'gain' ...; 'gain' names no vector of the
       results. What plots the row?}
  a   {{Its formula written in place of the name: double-click the row in the Measures tab}
       {Its Save ticked, and a run}
       {Ctrl-R in the Waveform Viewer}
       {Nothing: a row of the Measures tab is never plotted}}
  ok  0
  why {A bare name such as gain is a value that a script of another bench computed (a
       let of a .control block); this run wrote no such vector, so the row needs the
       formula itself, or its Plot unticked. The line for a refused row ends with what
       the row needs: for a net not in the results, Save and a run. A row that is a
       device's current alone, @device[id], needs nothing: it is drawn from the
       results' i(@device[id]).}
  proof {[P_proc ::ase::ui::plot_unknown_words] && [P_proc ::ase::ui::plot_unknown_vars]
         && [P_proc ::ase::ui::plot_params]
         && [P_body ::ase::ui::auto_plot {ase::ui::plot_unknown_vars $key $pf}]
         && [string match {the results hold it as 'i(@m.xm1?id?)', a plain current: add that in the Saves tab with Plot ticked (right-click there, Add*); keep this row and its Save, and untick its Plot} [ase::ui::plot_unknown_words {@m.xm1[id]} [dict create {i(@m.xm1[id])} {i(@m.xm1[id])}] 1]]
         && [ase::ui::plot_unknown_words {@m.xm1[id]} [dict create {i(@m.xm1[id])} {i(@m.xm1[id])}] 1 measures 0 0] eq {the results hold it as 'i(@m.xm1[id])': write that in the row (double-click it in the Measures tab)}
         && [ase::output_admit measures {i(@m.xm1[id])}] eq {refuse {i(@m.xm1[id]) is a save -- add it under Saves}}
         && [lindex [ase::output_admit saves {i(@m.xm1[id])}] 0] eq {ok}
         && [ase::ui::plot_unknown_words v(c) [dict create v(a) v(a)] 0] eq {'v(c)' is not in the results of this run: tick the row's Save and run again}
         && [string match {'gain' names no vector of the results*write the row's formula instead (double-click it in the Measures tab), or untick its Plot} [ase::ui::plot_unknown_words gain [dict create v(a) v(a)] 0]]}
}
# issue 2074: a row that is a device's parameter is drawn from the results' i(...).
startup_quiz::add ase-out-device-current-row-plots-as-saved {
  type tf  kind myth  topic {ASE-L plot refusals}
  q   {An ASE-L output row that names a transistor's current as a save line spells it,
       @m.xm1.<model>[id], cannot be plotted, because the results file holds it as
       i(@m.xm1.<model>[id]).}
  ok  false
  why {The plot hands such a row to the Waveform Viewer under the results' own name
       for it, i(@m.xm1.<model>[id]), as the Calculator reads it, and one line in the
       Command window says which spelling it plotted. The row keeps your text. This
       holds for a row that is the name alone; a formula over the current is told the
       spelling to write, it(@m.xm1.<model>[id]) over a transient.}
  proof {[P_proc ::ase::ui::plot_param_name] && [P_proc ::ase::ui::plot_params]
         && [P_body ::ase::ui::auto_plot {catch {set exs [ase::ui::plot_params $key $exs]}}]
         && [P_body ::ase::ui::plot_param_name {xschem raw index "i($ex)"}]
         && [P_body ::calc::et_resolve {xschem raw index "i($tok)"}]
         && [ase::ui::plot_params_line {{@m.xm1[id]} {i(@m.xm1[id])}}] eq {ase: plotting the row '@m.xm1[id]' as 'i(@m.xm1[id])', the results' own name for it}
         && [ase::ui::plot_param_name {v(a)}] eq {}}
}
# issue 2020: the Value cell of a ticked row that the plot gave no curve.
startup_quiz::add ase-out-value-cell-no-curve {
  type mc  kind howto  topic {ASE-L outputs}
  q   {An ASE-L output row of the AC analysis is ticked for the plot, and the Waveform
       Viewer shows the transient. What does the row's Value cell read after the plot?}
  a   {{no curve}
       {wave}
       {The row's value at the last point of the transient}
       {Nothing: the cell is empty until the AC analysis is in view}}
  ok  0
  why {A ticked row that the last plot gave no curve says so where you look: its
       Value cell reads 'no curve' instead of 'wave'. The Command window still has
       the line that says why and what to untick. The cell reads 'wave' again at
       the plot that draws the row; a row whose Plot box is not ticked reads 'wave',
       unless the last plot found no row ticked and left the viewer with nothing in it.}
  proof {[P_body ::ase::ui::lbl_value_nocurve {return "no curve"}]
         && [P_body ::ase::ui::value_cell {return [ase::ui::lbl_value_nocurve]}]
         && [P_body ::ase::ui::populate {ase::ui::value_cell $key $row $results}]
         && [P_body ::ase::ui::refresh_output_values {ase::ui::value_cell $key [lindex $rows $i] $results}]
         && [P_body ::ase::ui::auto_plot {ase::ui::nocurve_note $key $nocv_}]}
}
# issue 2043: a row that adds or subtracts AC signals holds the sum of the signals
# (the question of issue 2019, `ase-out-ac-difference-is-of-magnitudes`, said the
# opposite and left with the mark it named; its id is not used again).
startup_quiz::add ase-out-ac-difference-is-of-signals {
  type tf  kind myth  topic {ASE-L outputs}
  q   {An ASE-L output row vf(out)-vf(minus) on an AC bench is the difference of the two
       magnitudes: for two equal and opposite signals it reads 0.}
  ok  false
  why {The row is the difference of the signals themselves: each AC signal is taken
       with its phase, and the row shows the magnitude of the result. For two equal
       and opposite signals it reads twice either. db() of it is its dB, and
       1+vf(loop) is the magnitude of the sum as well. A row of an older state reads
       the new figures. For the difference of the magnitudes write
       mag(vf(out))-mag(vf(minus)).}
  proof {[P_proc ::calc::ix_cx_join]
         && [P_body ::calc::ix_expr {calc::ix_cx_join $lhs $rhs $op}]
         && [dict get [calc::ix_route {vf(out)-vf(minus)}] rpn] eq {vf(out) ph(out) re() vf(minus) ph(minus) re() - dup() * vf(out) ph(out) im() vf(minus) ph(minus) im() - dup() * + sqrt()}
         && [dict get [calc::ix_route {1+vf(loop)}] rpn] eq {1 vf(loop) ph(loop) re() + dup() * vf(loop) ph(loop) im() dup() * + sqrt()}
         && [dict get [calc::ix_route {mag(vf(out))-mag(vf(minus))}] rpn] eq {vf(out) abs() vf(minus) abs() -}
         && [dict get [calc::ix_route {vf(out)/vf(minus)}] rpn] eq {vf(out) vf(minus) /}
         && [ase::ui::plot_legend_name {expr vf(out)-vf(minus)}] eq {vf(out)-vf(minus)}
         && [ase::ui::plot_legend_name {name vd expr vf(out)-vf(minus)}] eq {}}
}
# issue 2043: a minus sign in front of a row, and a minus sign between two operands.
startup_quiz::add ase-out-minus-in-front-and-between {
  type tf  kind myth  topic {ASE-L AC rows}
  q   {On an AC bench the ASE-L output rows -(vf(a)-vf(b)) and 0-(vf(a)-vf(b)) are the
       same curve.}
  ok  false
  why {A minus sign in front flips the curve, as -vf(a) always was minus the magnitude:
       -(vf(a)-vf(b)) is minus the magnitude of the difference, drawn below zero. A minus
       sign between two operands subtracts the signals themselves, and the row shows a
       magnitude, never negative: 0-(vf(a)-vf(b)) is the magnitude of the difference.
       A row that starts with a minus sign is drawn like any other.}
  proof {[P_body ::ase::ui::plot_map_expr {ase::output_is_signal $rest_}]
         && [string match {* sqrt() -1 \*} [ase::ui::plot_map_expr {-(vf(a)-vf(b))}]]
         && [string match {* sqrt()} [ase::ui::plot_map_expr {0-(vf(a)-vf(b))}]]
         && [ase::ui::plot_map_expr {-i(v1)}] eq {i(v1) -1 *}
         && [ase::ui::plot_map_expr {-vf(a)}] eq {v(a) -1 *}
         && [calc::rpn_maxtokens] == 1998 && [P_has src/save.c {#define STACKMAX 2000}]}
}
# issue 2446: the analysis a plot shows follows the rows ticked Plot.
startup_quiz::add ase-plot-shows-what-the-rows-need {
  type mc  kind howto  topic {ASE-L AC rows}
  q   {In ASE-L a DC sweep and AC are ticked, and every row ticked Plot reads the DC
       sweep (is(...), vs(...)). What does the plot of a finished run show?}
  a   {{The DC sweep, with one line in the Command window that says why it is not AC}
       {Nothing: AC comes before a DC sweep, and each row is refused}
       {AC, with the DC rows drawn over frequency}
       {A box that asks which of the two to show}}
  ok  0
  why {The viewer shows one analysis at a time: a transient before AC, AC before a DC
       sweep. Where no row ticked Plot can be drawn from the first of them, it shows the
       highest ticked one that a row can. One row that AC draws, or curves of AC that
       stay in the viewer (Append), keep AC, and each DC row is refused with a line.}
  proof {[ase::plot_row_need is(v1)] eq {dc} && [ase::plot_row_need vf(out)] eq {ac} && [ase::plot_row_need v(out)] eq {any}
         && [ase::plot_sim_type [dict create simulator ngspice analyses {{type dc enabled 1} {type ac enabled 1}}]] eq {ac}
         && [P_body ::ase::plot_state_shown {return [ase::plot_state_needed $state $raw]}]
         && [P_body ::ase::ui::auto_plot {set low2446 [ase::ui::plot_lowered $key $st $sim_t}]}
}
# issue 2145: a measurement of an expression, typed into the Calculator window.
startup_quiz::add calc-measure-of-an-expression {
  type tf  kind myth  topic {ASE-L AC rows}
  q   {value(vf(out)-vf(minus),1e6) reads a figure as an ASE-L output row, but typed into
       the Calculator window it is refused: there a measurement takes one signal only.}
  ok  false
  why {The Calculator window reads a measurement's expression as an output row does, so
       for a text that names its analysis the same text gives the same figure in both
       places. value(), cross(), ymax() and the other measurements take an expression
       such as vf(out)-vf(minus) or db(vf(out)); a postfix argument is read as before.
       The status line and the stack keep the call as you typed it.}
  proof {[P_body ::calc::meas_eval {dict set g mvals [dict get $x vals]}]
         && [P_body ::calc::meas_apply {catch {set call [dict get $g mvals]}}]
         && [P_body ::calc::et_check_text {set p [calc::ix_meas_prep $m]}]
         && [dict get [calc::ix_meas_prep [calc::meas_split {value(vf(out)-vf(minus),1e6)}]] vals] eq [list rpn [dict get [calc::ix_route {vf(out)-vf(minus)}] rpn] x 1e6]}
}
# issue 2209: a device's parameter typed bare, in the Calculator window.
startup_quiz::add calc-device-parameter-typed-bare {
  type tf  kind myth  topic {Postfix texts}
  q   {The results of a run hold a transistor's current as i(@m1[id]). An ASE-L output row
       @m1[id] reads it, but the same text typed into the Calculator window is refused
       with 'unknown token'.}
  ok  false
  why {The Calculator window reads a device's parameter typed bare as an output row does:
       where the results hold it as i(@m1[id]), Eval of @m1[id], of 2*@m1[id] and of
       value(@m1[id], 1m) reads that vector. The answer names the analysis it was read
       from, for instance (transient, at the last point). The status line and the stack
       keep what you typed. A name the results hold in neither spelling is refused as
       typed.}
  proof {[P_body ::calc::eval_win {set rpn [calc::et_resolve $rpn]}]
         && [P_body ::calc::aq_arg_invoke {set vals [calc::et_resolve_vals $name $vals]}]
         && [P_body ::calc::et_resolve {xschem raw index "i($tok)"}]
         && [P_body ::calc::at_read {return [calc::analysis_word $::calc::aq_read]}]}
}
# issue 2235: the Measures tab follows a measurement that a row reads through v( ).
startup_quiz::add meas-tab-follows-v-name {
  type tf  kind myth  topic {Measures tab}
  q   {After a run, m1 is the Average of v(a) and d is the Expression 2*v(m1). You make
       m1 a Minimum and do not run again. The Measures tab of ASE-L now reads 'not
       measured in this run' under m1 and still shows the run's figure under d.}
  ok  false
  why {Both cells read 'not measured in this run'. Behind a measurement m1 the simulator
       reads v(m1) as that measurement's result, so d is made of m1 as 2*m1 is, and its
       figure of the last run belongs to the old m1. The Value column of the Measurements
       form reads the same. Run the bench again and both show their new figures.}
  proof {[P_proc ::ase::meas_v_front]
         && [P_body ::ase::meas_standing {foreach q [ase::meas_v_front $sim $state $runstate $row]}]
         && [P_body ::ase::meas_v_front {ase::meas_shadow_pair $sim $runstate $qr $rr * $how}]
         && [ase::ui::lbl_meas_notrun] eq {not measured in this run}}
}
# issue 2163: a token that begins with a number and is not one.
startup_quiz::add postfix-number-is-whole {
  type tf  kind myth  topic {Postfix texts}
  q   {In an ASE-L output row or the Calculator, the postfix text vt(out) 1k5 * multiplies
       the signal by 1500.}
  ok  false
  why {1k5 is no number here. A number is digits, then its scale and unit: 1.5k, 2ms,
       10pF, 1V/s, 100%. The row and the Calculator refuse the text and name the token:
       '1k5' is not a number and not a vector; write 1.5k or 2ms. It used to read 1000
       and drop the 5 with no word. Type 1.5k. A number glued to what follows it is
       refused the same way: for 2*vt(out) inside a postfix text write 2 vt(out) *.}
  proof {[P_proc ::wviewer::rpn_number] && ![wviewer::rpn_number 1k5] && [wviewer::rpn_number 1.5k]
         && [wviewer::rpn_number 2ms] && ![wviewer::rpn_number 2*vt(out)]
         && [wviewer::rpn_number 1V/s] && [wviewer::rpn_number 100%] && ![wviewer::rpn_number 3/4]
         && [wviewer::rpn_number_msg 1k5] eq {'1k5' is not a number and not a vector; write 1.5k or 2ms}
         && [P_has src/save.c {endptr) > n && rpn_number(n, endptr)}]}
}
# issue 2164: a running average with a negative window.
startup_quiz::add ravg-negative-window {
  type tf  kind myth  topic {Postfix texts}
  q   {A running average with a negative window, as in vt(out) -1u ravg(), averages over
       the microsecond ahead of each point.}
  ok  false
  why {ravg() looks back over its window, and the window must be above 0. With a negative
       window the row is 0 at every point and the Calculator answers 0, as del() does for
       a negative delay. It used to give the running integral divided by the window,
       which is no average, with no word.}
  proof {[P_has src/save.c {ravg() window must be >= 0}] && [P_has src/save.c {del() delay must be >= 0}]}
}
# issue 2043: the phase of a difference of AC signals.
startup_quiz::add ase-out-phase-of-a-difference {
  type mc  kind howto  topic {ASE-L AC rows}
  q   {On an AC bench, which ASE-L output row is the phase of the differential signal,
       out minus minus?}
  a   {{ph(vf(out)-vf(minus))}
       {ph(out)-ph(minus)}
       {ph(out-minus)}
       {atan(vf(out)-vf(minus))}}
  ok  0
  why {ph() of an expression of AC signals is the phase of its result, in degrees,
       wrapped: write each signal with vf(). phaseDegUnwrapped(vf(out)-vf(minus)) is
       the same curve without the jumps of 360. ph(out)-ph(minus) is the phase between
       the two signals. ph(out-minus) is refused: it may be one net called out-minus,
       and the sentence writes both forms. atan() takes one figure and answers in
       radians.}
  proof {[P_proc ::calc::ix_ph_call] && [P_body ::calc::ix_call {return [calc::ix_ph_call]}]
         && [P_has src/save.c {"atan2d()"}]
         && [dict get [calc::ix_route {ph(vf(out)-vf(minus))}] rpn] eq {vf(out) ph(out) im() vf(minus) ph(minus) im() - vf(out) ph(out) re() vf(minus) ph(minus) re() - atan2d()}
         && [string match {* atan2d() dup() -180 == 360 \* + cph()} [dict get [calc::ix_route {phaseDegUnwrapped(vf(out)-vf(minus))}] rpn]]
         && [dict get [calc::ix_route {ph(out)-ph(minus)}] rpn] eq {ph(out) ph(minus) -}
         && [dict get [calc::ix_route {ph(out-minus)}] mode] eq {refuse}
         && [dict get [calc::ix_route {ph(vf(out-minus))}] rpn] eq {ph(out-minus)}
         && [wviewer::trace_yunit {v(a) ph(a) im() v(a) ph(a) re() atan2d()}] eq {deg}}
}
# The double-click grow is the Cadence profile's (`set cadence_compat 1` in its rc),
# so this one is asked where the others above are.
startup_quiz::add dblclick-labels {
  type tf  kind myth  topic {Selection}
  q   {In the Cadence profile, double-clicking a wire to grow the selection along the net
       takes wires only: the net-name labels sitting on them are left out.}
  ok  false
  why {Each double click selects one more ring of connected wires, the third reaching the
       whole net, and with them the net-name labels on those wires. So Delete after the
       third removes the net with its labels. Ports, probes, devices and the global power
       symbols (vdd, gnd) are left.}
  only  {[llength [info commands ::cadence::q_key]] > 0}
  proof {[P_has src/cadence_style_rc {set cadence_compat 1}] && [P_sub select_grow_connected]
         && [P_has src/select.c {static int dblgrow_select_labels(void)}]
         && [P_has src/select.c {static int dblgrow_is_netname_label(int i)}]
         && [P_has src/callback.c {select_grow_connected_step(ax, ay, 1);}]}
}
startup_quiz::add dblclick-pin-label {
  type tf  kind myth  topic {Selection}
  q   {In the Cadence profile, double-clicking a device selects it with the wires at its
       pins, but a net-name label placed straight on one of its pins, with no wire in
       between, has to be picked separately.}
  ok  false
  why {The double click takes that label too, from the first one on: a net-name label
       whose pin sits on a pin of the device you double-clicked is selected with it, like
       the labels on the wires the grow reaches. Delete then removes the device, those
       wires and those labels. Ports and the global power symbols (vdd, gnd) on a pin
       are left, and so is a label that is only near the pin.}
  only  {[llength [info commands ::cadence::q_key]] > 0}
  proof {[P_has src/cadence_style_rc {set cadence_compat 1}] && [P_sub select_grow_connected]
         && [P_has src/select.c {static int dblgrow_selected_pins(int labels, double **pt)}]
         && [P_has src/select.c {npt = dblgrow_selected_pins(1, &pt);}]
         && [P_has src/select.c {if(!dblgrow_on_selected_wire(x0, y0) && !dblgrow_on_selected_pin(x0, y0, pt, n)) return 0;}]
         && [P_has src/select.c {if(pt[2 * k] == x && pt[2 * k + 1] == y) return 1;}]}
}

# ---------------------------------------------------------------- ASE-L run checks
startup_quiz::add rename-correction {
  type tf  kind shipped  topic {ASE-L run checks}
  q   {After you rename an instance, ASE-L can rewrite the outputs that still name the old
       instance path, so you do not have to edit them one by one.}
  ok  true
  why {Run stops before the simulator and lists each stale name with its correction, such
       as v(x1.a1) -> v(xdut.a1); Apply Corrections rewrites them. It is offered when
       exactly one instance makes every refused name resolve. .nodeset and .ic names in the
       session's include files are checked the same way and rewritten after asking; Setup >
       Include Files lists those files.}
  proof {[P_proc ::ase::preflight_rename_solve] && [P_proc ::ase::preflight_fix_session]
         && [P_body ::ase::preflight_apply_label {Apply Corrections}]
         && [P_proc ::ase::include_card_idents]
         && [P_proc ::ase::ui::lbl_include_files_menu] && [P_proc ::ase::ui::include_files_dialog]}
}

# Issue 1436; issue 1919, Open 3. A topic of its own: the topics ASE-L and ASE-L
# window hold as many questions as a topic may.
startup_quiz::add sens-ac-boxes-follow-mode {
  type tf  kind shipped  topic {ASE-L analyses}
  q   {In ASE-L's Choose Analyses, the sweep boxes of a sensitivity analysis (Sweep type,
       Points per decade, Start frequency, Stop frequency) are on the form only while its
       Mode is AC.}
  ok  true
  why {A DC sensitivity has no sweep, so with Mode on DC the four boxes are not offered and
       the line reads sens <output> dc. Choose AC and they appear, holding what you typed
       before. What a hidden box holds never reaches the netlist and never stops OK. Under
       Advanced, noise's Report every N points follows the Per-device contributor table
       box in the same way.}
  proof {[P_proc ::ase::ui::chana_depends_apply]
         && [P_body ::ase::ui::chana_depends_apply {grid remove}]
         && [P_body ::ase::ui::chana_show {chana_depends_apply}]
         && [P_body ::ase::ui::chana_mode_changed {chana_depends_apply}]
         && [ase::field_depends [ase::field_descriptor ngspice sens sweep]] eq {mode ac}
         && [ase::field_depends [ase::field_descriptor ngspice sens points]] eq {mode ac}
         && [ase::field_depends [ase::field_descriptor ngspice sens start]] eq {mode ac}
         && [ase::field_depends [ase::field_descriptor ngspice sens stop]] eq {mode ac}
         && [ase::field_default [ase::field_descriptor ngspice sens mode]] eq {dc}
         && [ase::field_caption ngspice sens points] eq {Points per decade}
         && [ase::field_depends [ase::field_descriptor ngspice noise ptssum]] eq {contributors 1}}
}

# Issue 1920.
startup_quiz::add campaign-no-seed {
  type tf  kind shipped  topic {ASE-L campaigns}
  q   {On a bench that sets no seed of its own, an ASE-L campaign with the Seed field left
       empty still gives every point its own mismatch sample, and the same samples again
       the next time it is run.}
  ok  true
  why {ASE-L seeds such a campaign itself: the first point carries seed 1, the next 2 and
       so on, and the note in the Campaign form says so. Type a Seed
       (Simulation > Campaign...) to choose another. A seed the bench sets is left as it
       is: a row in Simulation > Options..., a seed card on the sheet, or a setseed and
       reset in its control lines, as the sky130 Monte Carlo examples have. The note
       then says what the points draw.}
  proof {[P_proc ::ase::campaign_noseed_note] && [P_proc ::ase::campaign_seed_default]
         && [P_body ::ase::campaign_noseed_note {so ASE-L seeds its points from}]
         && [P_body ::ase::campaign_noseed_note {control lines seed the simulator themselves}]
         && [P_proc ::ase::run_seed_stream]
         && [P_body ::ase::campaign_noseed_note {drawn the same at every point and on every run}]
         && [P_body ::ase::campaign_shard_seed {ase::campaign_seed_default}]
         && [P_body ::ase::campaign_seed_default {ase::run_seed_line}]
         && [P_body ::ase::campaign_notes {ase::campaign_noseed_note}]
         && [P_body ::ase::campaign_notes {shard N is seeded}]
         && [ase::run_seed_default] == 1
         && [ase::ui::lbl_camp_seed] eq {Seed}
         && [P_has src/ase_window.tcl {$top.mb.sim add command -label [ase::ui::lbl_camp_menu]}]}
}

# Issue 1925. The last rows of a form stay in view.
startup_quiz::add form-buttons-stay-in-view {
  type tf  kind shipped  topic {ASE-L analyses}
  q   {In ASE-L's Choose Analyses, when the form is taller than the screen has room for (a
       noise source added under tran, Advanced open), Options..., OK and Cancel stay at the
       bottom of the dialog and the fields above them scroll.}
  ok  true
  why {The dialog grows with its rows while the screen has room, moving up no further than it
       must. Past that, Enable with the status line and the two button rows stay at its
       bottom edge and the form scrolls behind a scrollbar; the wheel scrolls it, and the
       fields a click brings, or one reached with Tab, come into view. A dialog dragged
       short does the same, and so do Campaign Axis, Convergence and Measurements.}
  proof {[P_proc ::ase::ui::fit_height] && [P_proc ::ase::ui::fit_room]
         && [P_body ::ase::ui::choose_analyses {ase::ui::fit_arm $w {2 8 9}}]
         && [P_body ::ase::ui::fit_enter {scrollbar $sb -orient vertical}]
         && [P_body ::ase::ui::chana_show {ase::ui::fit_height}]
         && [P_body ::ase::ui::nz_toggle {ase::ui::fit_height}]
         && [P_body ::ase::ui::nz_add {ase::ui::fit_height}]
         && [P_body ::ase::ui::fit_wheel {fit_yview}]
         && [P_body ::ase::ui::fit_see {fit_place}]
         && [P_body ::ase::ui::fit_height_do {ase::ui::fit_reveal}]
         && [P_body ::ase::ui::camp_axis_kind_changed {ase::ui::fit_height}]
         && [P_body ::ase::ui::conv_sync {ase::ui::fit_height}]
         && [P_body ::ase::ui::meas_show {ase::ui::fit_height}]}
}

# Issue 1928. A myth, so the answer is false (row A11 of test_startup_quiz).
startup_quiz::add ase-number-leading-zero {
  type tf  kind myth  topic {ASE-L analyses}
  q   {In an ASE-L form a number typed with a zero in front is read as octal: a
       stop time of 010u means 8u.}
  ok  false
  why {The digits are decimal whatever zeros lead them: 010u is 10u and 08u is 8u,
       to ASE-L and to the simulator, which reads the deck's text the same way. A
       number too large to hold, such as 1e400, is refused with a sentence in the
       form. (Until issue 1931 ASE-L itself read 010u as 8u while the run went to
       10u, and 08u raised an error.)}
  proof {[P_proc ::ase::si_decimal]
         && [P_body ::ase::si_parse {set num [ase::si_decimal $num]}]
         && [lindex [ase::si_parse 010 [ase::stat_suffixes]] 1] == 10
         && [ase::si_parse 08u [ase::stat_suffixes]] eq {ok 8e-6}
         && [ase::si_parse 1e400 [ase::stat_suffixes]] eq {bad notfinite}}
}
# Issue 1941. Two myths, so the answers are false.
startup_quiz::add ase-tran-stop-above-zero {
  type tf  kind myth  topic {ASE-L analyses}
  q   {The Tran form of ASE-L takes a negative stop time, and the run then fails
       in the simulator.}
  ok  false
  why {The form refuses it at OK, in its status line, with the field named, Enable on
       or off: the stop time and the time step must be above 0, the maximum time step
       not negative, the start time before the stop time. Those are the cards the
       simulator stops on. A saved state that already holds such a value is stopped
       at Netlist and Run before a deck is written, and the ASE-L window says why
       over its status bar.}
  proof {[P_body ::ase::analysis_emit_check {notabove}]
         && [P_body ::ase::analysis_emit_msg {notbefore}]
         && [P_proc ::ase::preflight_kept_why] && [P_body ::ase::ui::run_raised {ase::ui::kept_refusal $key $err}]
         && [P_body ::ase::ui::chana_ok {ase::analysis_door_offences $sim $_dpr}]
         && [lindex [ase::analysis_emit_check ngspice {type tran enabled 1 step 10n stop -5u}] 0 0] eq {notabove}
         && [lindex [ase::analysis_emit_check ngspice {type tran enabled 1 step 0 stop 5u}] 0 1] eq {step}
         && [ase::analysis_emit_check ngspice {type tran enabled 1 step 10n stop 5u}] eq {}}
}
startup_quiz::add ase-mc-number-leading-zero {
  type tf  kind myth  topic {ASE-L forms}
  q   {In the Campaign Axis form, a Monte Carlo distribution reads a mean typed 010
       as 8, the octal reading.}
  ok  false
  why {The numbers of a distribution and its sample count are decimal whatever zeros
       lead them, as in every ASE-L form: a mean of 010 draws around 10, and 010
       samples are ten. What a form refuses (0x10, inf, 1e400) is refused here too,
       with the sentence in the axis form. The digital supply of a co-simulation is
       read the same way. (Until issue 1941 a mean of 010 drew around 8 with no word.)}
  proof {[P_proc ::ase::mc_count]
         && [ase::mc_draw {dist normal mean 010 sigma 1} 3 1] eq [ase::mc_draw {dist normal mean 10 sigma 1} 3 1]
         && [llength [ase::mc_draw {dist uniform min 0 max 1} 010 1]] == 10
         && [catch {ase::mc_draw {dist normal mean 0x10 sigma 1} 3 1}]
         && [ase::cosim_supply {cosim {vsupply 08} variables {}}] eq {08}}
}
startup_quiz::add ase-cosim-supply-sentence-in-window {
  type tf  kind shipped  topic {ASE-L co-simulation}
  q   {When the design variable VDD of a co-simulation bench holds a text that is no
       plain number (3.3V), the ASE-L window says, over its status bar, that the
       default bridge models use 1.8 V.}
  ok  true
  why {The run goes on and its status word stays the run's, but the bridges between
       the digital and the analog side then switch at 1.8 V thresholds on a design
       of another supply. The sentence stands over the status bar from the run's
       start, names the cure, and goes when Variables > Edit... gives VDD a plain
       number such as 3.3. (Until issue 1949 it was in xschem's Command window
       alone, often under other windows.)}
  proof {[P_proc ::ase::cosim_supply_why]
         && [P_body ::ase::ui::nocards_show cosim_supply_why]
         && [P_body ::ase::ui::populate nocards_again]
         && [P_body ::ase::cosim_supply_say cosim_supply_keep]}
}
# Issue 1967: the same line for a campaign's points and for a point run again.
startup_quiz::add ase-cosim-supply-line-campaign-points {
  type tf  kind shipped  topic {ASE-L co-simulation}
  q   {The sentence about the 1.8 V of a co-simulation's default bridge models also
       goes up over the status bar of the ASE-L window when what the window runs is a
       campaign from Simulation > Campaign..., or Re-run Point.}
  ok  true
  why {Each point of a campaign is a run on the same bridges. The line goes up when
       the first point's simulator has started and stands when the campaign has
       ended; it ends at the window's next run, at a Load State, or when the supply's
       text is changed (Variables > Edit...). With an axis over VDD it names the
       point's value and the axis as the place for plain numbers. Until issue 1967
       only Netlist and Run and Run put it up.}
  proof {[P_proc ::ase::campaign_supply_told]
         && [P_body ::ase::campaign_step campaign_supply_told]
         && [P_body ::ase::campaign_supply_told cosim_supply_take]
         && [P_body ::ase::campaign_supply_told nocards_show]
         && [P_body ::ase::campaign_supply_told campaign_supply_axis_cure]}
}
startup_quiz::add ase-chana-status-line-wraps {
  type tf  kind myth  topic {ASE-L forms}
  q   {In Analyses > Choose..., a very long value typed as the stop time makes the
       form as wide as the sentence that refuses it, so OK can end up off the
       screen.}
  ok  false
  why {The status line of the form wraps: the form keeps the width it has and grows
       by a line, OK and Cancel stay in view, and the form goes back to its height
       when the sentence goes. A value with no blank in it is broken where the
       form ends. (Until issue 1949 the line did not wrap, and a stop time of 45
       characters nearly doubled the form's width.)}
  proof {[P_proc ::ase::ui::chana_status_wrap]
         && [P_body ::ase::ui::choose_analyses chana_status_wrap]
         && [P_body ::ase::ui::chana_status_wrap -wraplength]}
}
startup_quiz::add ase-rsel-status-line-wraps {
  type tf  kind myth  topic {ASE-L forms}
  q   {In Results > Select..., a mistyped path with a long file name makes the dialog
       as wide as the sentence that names the file, and Close can leave the screen.}
  ok  false
  why {The dialog keeps the width it has: its status line wraps, the sentence still
       names the file, and Select and Close stay in view. The browser of Session >
       Save State does the same with its hint, so it no longer changes its width at
       each library or cell clicked. (Until issue 1949 both lines stood on one line
       and set the dialog's width.)}
  proof {[P_proc ::ase::ui::status_wrap]
         && [P_body ::ase::ui::rsel_dialog status_wrap]
         && [P_body ::ase::ui::rdel_dialog status_wrap]
         && [P_body ::ase::ui::saveas_browse status_wrap]}
}
startup_quiz::add campaign-tick-needs-axis {
  type tf  kind myth  topic {ASE-L campaigns}
  q   {In Simulation > Campaign..., the box "Run this bench as a campaign" can be ticked
       before the campaign has an axis, and OK then stores the campaign as switched on.}
  ok  false
  why {A campaign needs an axis. With none the box cannot be set and the form says to press
       Add... first; deleting the last axis clears the box, the form says that it did, and
       the box is ticked again when an axis is back. A bench stored the old way, on with
       no axis, runs once as it always did, and OK in the form stores it as off.}
  proof {[P_proc ::ase::ui::lbl_camp_cleared]
         && [P_body ::ase::ui::camp_sync {$w.on configure -state disabled}]
         && [P_body ::ase::ui::camp_form_state {if {![llength $axes]} { set en 0 }}]
         && [P_body ::ase::ui::lbl_camp_noaxes {to add one}]
         && [P_body ::ase::ui::camp_note {ase::ui::lbl_camp_cleared}]
         && [P_body ::ase::ui::camp_sync {camp,want}]
         && [ase::campaign_enabled {sweep {enabled 1 axes {}}}] == 0
         && [ase::ui::lbl_camp_enabled] eq {Run this bench as a campaign}}
}

# Issue 1932, part A.
startup_quiz::add campaign-run-follows-axes {
  type tf  kind shipped  topic {ASE-L campaigns}
  q   {In ASE-L's Campaign form, Run Campaign runs the axes in the table after the same
       checks whether the box "Run this bench as a campaign" is ticked or clear.}
  ok  true
  why {The note under the table and the refusals follow the axes, not the box: with no run
       directory (Setup > Run Directory...) or an axis the simulator cannot sweep, Run
       Campaign is greyed and the note says why, ticked or not. With the box clear a
       sentence beside it says what the box is for. Netlist and Run and Run never run a campaign: they
       run the bench once.}
  proof {[P_proc ::ase::campaign_ticked]
         && [P_body ::ase::campaign_run {set state [ase::campaign_ticked $state]}]
         && [P_body ::ase::campaign_rerun {set state [ase::campaign_ticked $state]}]
         && [P_body ::ase::ui::camp_refusals {ase::campaign_ticked $st}]
         && [P_body ::ase::ui::camp_notes {ase::campaign_ticked $st}]
         && [P_body ::ase::ui::camp_note {ase::ui::lbl_camp_boxclear}]
         && [dict get [ase::campaign_ticked {sweep {enabled 0 axes {{kind var name r values {1 2}}}}}] sweep enabled] == 1
         && ![P_body ::ase::run {campaign_run}] && ![P_body ::ase::run {campaign_step}]
         && [ase::ui::lbl_camp_run] eq {Run Campaign}
         && [ase::ui::lbl_camp_enabled] eq {Run this bench as a campaign}}
}
# Issue 1932, part B.
startup_quiz::add campaign-results-follow-run {
  type tf  kind shipped  topic {ASE-L campaigns}
  q   {A Campaign Results window left open while Run Campaign runs again shows the points of
       the new run as they end, without being closed and opened again.}
  ok  true
  why {The window follows the run of its session. While it runs, a line above the table
       counts the points done and a point that has not run yet shows - after its
       coordinates; at the end the line says when the run was written and how many points
       ran and failed. The selected point, the Spec limits and the picks of Column, X and
       Y stay; a run with other axes or measurements gets its own columns.}
  proof {[P_proc ::ase::ui::campres_follow]
         && [P_body ::ase::ui::camp_run {ase::ui::campres_follow $key end}]
         && [P_body ::ase::ui::camp_run {ase::ui::campres_follow $key start}]
         && [P_body ::ase::ui::camp_step {ase::ui::campres_follow $key step}]
         && [P_body ::ase::ui::campres_refresh {ase::ui::campres_columns $key $rows}]
         && [P_body ::ase::ui::campres_refresh {ase::ui::campres_run_line $key $rows}]
         && [P_body ::ase::ui::campres_rows {ase::ui::campres_running_rows}]
         && [ase::ui::lbl_campres_title] eq {Campaign Results}}
}
# Issue 1939.
startup_quiz::add campaign-refuses-other-runs {
  type mc  kind howto  topic {ASE-L run checks}
  q   {An ASE-L campaign is running (Simulation > Campaign...). What does Simulation >
       Netlist and Run of the same session do when it is pressed now?}
  a   {{It starts nothing, and a line over the status bar says to wait or to press Stop}
       {It netlists the bench and runs it beside the points of the campaign}
       {It stops the campaign and runs the bench once}
       {It waits and starts by itself when the campaign has ended}}
  ok  0
  why {While a campaign runs, Netlist and Run, Run, Netlist > Recreate, a second Run
       Campaign and Re-run Point start nothing: each says why in the session window, and
       the campaign goes on. Also: campaign/index.tsv gives a point that did not run -
       for its exit code, results file and measurements, and an error line that many
       failed points share is said once, then counted in a closing line.}
  proof {[P_proc ::ase::campaign_blocking] && [P_proc ::ase::ui::camp_busy]
         && [P_body ::ase::run {ase::campaign_busy $state run}]
         && [P_body ::ase::run_existing {ase::campaign_busy $state existing}]
         && [P_body ::ase::netlist {ase::campaign_busy $state netlist}]
         && [P_body ::ase::ui::do_run {ase::ui::camp_busy $key run}]
         && [P_body ::ase::ui::do_run_existing {ase::ui::camp_busy $key existing}]
         && [P_body ::ase::ui::camp_run {ase::ui::camp_busy $key campaign}]
         && [P_body ::ase::ui::campres_rerun {ase::ui::camp_busy $key rerun}]
         && [P_body ::ase::ui::camp_busy {ase::ui::entry_refused $key $why}]
         && [P_body ::ase::campaign_index_row {set ran [expr {$exitcode ne {} && $started}]}]
         && [P_body ::ase::run_done {ase::campaign_reason_seen}]
         && [P_body ::ase::campaign_run {ase::campaign_reason_lines}]
         && [string match {ase: a campaign of this session is running, so Netlist and Run starts nothing now: wait for it to end, or press Stop in Simulation > Campaign*, then press Netlist and Run again} \
               [ase::campaign_busy_text [ase::campaign_busy_refusal {what campaign dir /r session k n 2 reasons {} form 1 mine 1} run]]]
         && [ase::ui::lbl_netlist_and_run] eq {Netlist and Run}}
}
# Issue 1947. Three things a designer meets while a campaign runs.
startup_quiz::add campaign-load-state-says-why {
  type mc  kind howto  topic {ASE-L during a campaign}
  q   {An ASE-L campaign is running (Simulation > Campaign...). You press Session >
       Load State in that session's window. What happens?}
  a   {{No state is loaded: a line over the status bar says a campaign is running, and to ask again when it ended}
       {The picked state is loaded under the campaign, after a question about unsaved edits}
       {The campaign is stopped and the state is loaded}
       {The state is loaded by itself when the campaign has ended}}
  ok  0
  why {A state loaded now would leave the Campaign form and Campaign Results on
       the campaign that runs and the session on another state. So Load State brings no
       browser up, and one that was already up loads nothing on OK. The status word
       stays Running. Ask again when the campaign has ended. Another session of the
       same xschem loads as before.}
  proof {[P_body ::ase::ui::load_state_dialog {ase::ui::camp_busy $key loadstate}]
         && [P_body ::ase::ui::load_state_ok {ase::ui::camp_busy $key loadstate}]
         && [P_body ::ase::ui::do_load_state_from {ase::ui::camp_busy $key loadstate}]
         && [P_body ::ase::session_load {loadstate $key}]
         && [P_body ::ase::ui::camp_busy {ase::ui::camp_busy_line $key $why}]
         && [P_body ::ase::campaign_blocking {if {!$mine && $entry in {loadstate revert}} { return {} }}]
         && [string match {ase: a campaign of this session is running, so the state is not loaded now: wait for it to end, or press Stop in Simulation > Campaign*, then ask for Load State again} \
               [ase::campaign_busy_text [ase::campaign_busy_refusal {what campaign dir /r session k n 2 reasons {} form 1 mine 1} loadstate]]]
         && [P_has src/ase_window.tcl "add command -label {Load State}"]}
}
startup_quiz::add campaign-viewer-says-why {
  type mc  kind howto  topic {ASE-L during a campaign}
  q   {A point of an ASE-L campaign is being simulated. You press Tools > Waveform
       Viewer in a session window whose viewer is not open. What happens?}
  a   {{No viewer opens: a line over the status bar says a campaign is running, and to ask again when it ended}
       {The viewer comes up with an error about a busy context}
       {The viewer opens, and the campaign waits until it is closed}
       {The campaign is stopped first}}
  ok  0
  why {The viewer's window is a window of the editor, which is busy while a point
       is simulated. The session window says why; so do the ~ button and the end of a
       Direct Plot. A viewer that is open is raised as before, and between two points
       it opens as before. Tools > OP Analyzer is not held back: it works during a
       campaign as without one.}
  proof {[P_body ::ase::ui::open_viewer {ase::ui::viewer_refused $key}]
         && [P_body ::ase::ui::auto_plot {ase::ui::viewer_refused $key}]
         && [P_body ::ase::ui::dp_finish {ase::ui::viewer_refused $key}]
         && [P_body ::ase::ui::viewer_refused {ase::ui::camp_busy $key viewer}]
         && [P_body ::ase::ui::viewer_refused {xschem get semaphore}]
         && [P_body ::ase::ui::viewer_refused {ase::ui::viewer_is_open $key}]
         && ![P_has src/opa_window.tcl {ase::campaign}]
         && [string match {ase: a campaign of this session is running, so the Waveform Viewer is not opened now: wait for it to end, or press Stop in Simulation > Campaign*, then ask for Waveform Viewer again} \
               [ase::campaign_busy_text [ase::campaign_busy_refusal {what campaign dir /r session k n 2 reasons {} form 1 mine 1} viewer]]]
         && [ase::ui::lbl_waveform_viewer] eq {Waveform Viewer}}
}
startup_quiz::add campaign-form-says-no-op-cards {
  type mc  kind howto  topic {ASE-L during a campaign}
  q   {The last netlist of a bench was written without its device OP save cards (the
       sheet has unsaved edits and the autosave is off). You open Simulation >
       Campaign... and press Run Campaign. Where do you read about the cards?}
  a   {{As the first line of the Campaign form's note and over the session window's status bar; the campaign runs}
       {Only in the Command window}
       {Nowhere: Run Campaign stays greyed until the sheet is saved}
       {In a box that must be answered before every point}}
  ok  0
  why {The notice says that the OP values of every point then read blank, and the
       cure: save the sheet (File > Save) first; Run Campaign then writes the netlist
       with the cards. A campaign of many points is where that costs most, so the form
       where Run Campaign is pressed says it too. Nothing is refused; the notice goes
       when a netlist of the sheet has its cards.}
  proof {[P_body ::ase::ui::camp_note {ase::op_cards_unsaved_note [ase::ui::design_path $key]}]
         && [P_proc ::ase::op_cards_unsaved_why]
         && [P_body ::ase::op_cards_unsaved_note {Save the sheet (File > Save) first}]
         && [P_body ::ase::ui::nocards_show {ase::op_cards_unsaved_why}]
         && [P_body ::ase::ui::nocards_show {ase::ui::camp_note_notice $key}]
         && [P_body ::ase::op_cards_capture {Save the sheet (File > Save), then}]}
}
# Issue 1940. A myth, so the answer is false (row A11 of test_startup_quiz).
startup_quiz::add campaign-form-follows-analyses {
  type tf  kind myth  topic {ASE-L campaigns}
  q   {An open Campaign form in ASE-L whose note says that no analysis is enabled has to be
       closed and opened again after you enable one, before Run Campaign comes live.}
  ok  false
  why {The open form follows the bench: enable an analysis in Analyses > Choose... or with
       a click in the Analyses pane, and the refusal leaves the note and Run Campaign comes
       live at once, as for a run directory set in Setup > Run Directory.... The axes, the
       Seed and the box of the form stay as you left them. In Campaign Results the Scatter
       shows its axis labels whole.}
  proof {[P_proc ::ase::ui::camp_follow]
         && [P_body ::ase::ui::session_changed {ase::ui::camp_follow $key}]
         && [P_body ::ase::ui::camp_follow {ase::ui::camp_sync $key}]
         && [P_body ::ase::ui::campres_scatter_draw {ase::ui::campres_label_w}]
         && [ase::ui::lbl_camp_run] eq {Run Campaign}}
}

# Issue 1933. A myth, so the answer is false (row A11 of test_startup_quiz).
startup_quiz::add ase-recreate-own-design-window {
  type tf  kind myth  topic {ASE-L netlist}
  q   {ASE-L's Simulation > Netlist > Recreate netlists whichever schematic window the
       pointer was over last, so the pointer has to be moved over the design first.}
  ok  false
  why {Recreate first brings in the session's own design window, as Netlist and Run and Run
       Campaign do, wherever the pointer was last (after Load State that is often the
       Waveforms window). When a door of the session window cannot do its work, the window
       shows Status: Error and a line over the status bar says why and what to do, as the
       Command window does.}
  proof {[P_body ::ase::ui::do_netlist_recreate {if {![ase::ui::route_design $key stay]} { ase::ui::run_entry_logged 0 do_netlist_recreate $key ; return {} }}]
         && [P_body ::ase::ui::campres_rerun {ase::ui::route_design $key}]
         && [P_body ::ase::ui::conv_highlight_door {ase::ui::route_design $key}]
         && [P_proc ::ase::ui::door_refused]
         && [P_body ::ase::ui::door_refused {ase::ui::status_why $key $msg}]
         && [P_body ::ase::ui::route_design {ase::ui::door_refused}]
         && [P_body ::ase::ui::set_status {ase::ui::status_why $key {}}]
         && [ase::ui::lbl_netlist_recreate] eq {Recreate}}
}

# Issue 1968: the run directory and the deck, and a delete that failed.
startup_quiz::add ase-recreate-refused-during-a-run {
  type tf  kind myth  topic {ASE-L run checks}
  q   {While a simulation of an ASE-L session runs, Simulation > Netlist > Recreate writes
       the netlist anew under that run.}
  ok  false
  why {Recreate is refused while a run of the session goes on, as Netlist and Run and Run
       are: the line over the status bar says that a simulation is running, so no netlist
       can be written now, and to wait for it to end or to stop it (Simulation > Stop).
       The status word stays Running and the files of the run are left as they are.
       After the run ends, Recreate works again.}
  proof {[P_proc ::ase::netlist_busy_msg]
         && [P_body ::ase::netlist_busy_msg {so no netlist can be}]
         && [P_body ::ase::ui::do_netlist_recreate {ase::netlist_busy_msg $busy}]
         && [P_body ::ase::ui::do_netlist_recreate {ase::ui::entry_refused $key $m 0 {} 1}]}
}
startup_quiz::add ase-refused-run-deletes-nothing {
  type tf  kind shipped  topic {ASE-L run directory}
  q   {When an ASE-L Run is refused (a read-only deck file, a deck that cannot be rendered,
       a co-simulation model that does not build), the results of the last run are still
       on disk afterwards.}
  ok  true
  why {The checks, the build of co-simulation models and the rendering of the deck are
       done before anything of the last run is deleted: the results file, the plot map,
       the effective values and the run state stay. The last run's files go only when the
       deck is about to be written. What can still fail after that is the write of the
       deck itself and the start of the simulator program.}
  proof {[P_proc ::ase::run_write_refusal]
         && [P_bodyre ::ase::run_deck {(?s)ase::run_write_refusal \$state.*ase::cosim_save_map \$state}]
         && [P_bodyre ::ase::run_deck {(?s)ase::cosim_build \$state \$cosim.*\$render_deck \$state \$netlist_text.*ase::cosim_save_map \$state \$cosim.*ase::runstate_path \$state.*open \$deckpath w}]
         && [P_bodyre ::ase::run {(?s)ase::run_write_refusal \$state.*ase::netlist \$state}]}
}
startup_quiz::add ase-campaign-point-that-did-not-start-says-why {
  type tf  kind shipped  topic {ASE-L run directory}
  q   {When a point of an ASE-L campaign does not start (its own folder cannot be written,
       for instance), the reason is said in the Campaign form and over the status bar of
       the session window, not in the Command window alone.}
  ok  true
  why {The first such point is named with the first line of its reason (and the cure,
       when that line holds it) as the first line of the Campaign form's note and on the
       line over the status bar; Re-run Point says it on the line above the table of
       Campaign Results too. The Command window has the whole reason of every point that
       did not start. The campaign goes on to its other points.}
  proof {[P_proc ::ase::campaign_nostart] && [P_proc ::ase::ui::camp_nostart_show]
         && [P_body ::ase::campaign_step {dict lappend campaign_nostart $session [list $tok $id]}]
         && [P_body ::ase::ui::camp_run {ase::ui::camp_nostart_show $key form}]
         && [P_body ::ase::ui::campres_rerun {ase::ui::camp_nostart_show $key rerun}]}
}
startup_quiz::add ase-display-with-no-netlist-during-a-run {
  type tf  kind shipped  topic {ASE-L run directory}
  q   {Netlist > Display asked in ASE-L while a simulation runs and no netlist is there
       says to wait for the run to end or to stop it, and then to use Netlist > Recreate.}
  ok  true
  why {Recreate is refused while a run of the session goes on, so the sentence names
       the way that works then. In a second session window on the same results file a
       line that says a simulation is running goes when that run ends.}
  proof {[P_body ::ase::ui::netlist_display_text {A simulation is running: wait for it to}]
         && [P_proc ::ase::ui::busy_line_lift]
         && [P_body ::ase::ui::run_finished {ase::ui::busy_line_lift}]}
}
startup_quiz::add ase-run-in-read-only-run-directory {
  type mc  kind howto  topic {ASE-L run directory}
  q   {The run directory of an ASE-L session was made read-only after a run, with the files
       of that run still writable in it. What does Simulation > Run do now?}
  a   {{It starts nothing and says that the run directory cannot be written, with the cure}
       {It runs and adds the new plots behind the old ones in the results file}
       {It runs in a temporary folder and copies the results back}
       {It asks for another run directory in a file dialog}}
  ok  0
  why {The old results file could not be deleted there, so a run would add its plots to
       it and the file would hold two runs. Run is refused with: the run directory ...
       cannot be written: make it writable, or set another in Setup > Run Directory. A
       read-only results file in a run directory that can be written is no obstacle: it
       is deleted and written anew.}
  proof {[P_body ::ase::run_write_refusal {ase::rundir_write_why $state {} $deck}]
         && [P_body ::ase::rundir_write_why {cannot be written: make it writable}]
         && [P_body ::ase::run_deck {ase::run_write_refusal $state}]}
}
startup_quiz::add ase-delete-of-saved-result-says-delete-failed {
  type tf  kind shipped  topic {ASE-L saved results}
  q   {When Results > Delete in ASE-L cannot remove a saved result, the dialog says that
       the delete failed and what to do about it.}
  ok  true
  why {With the folder of the saved results read-only the line reads: Delete failed: the
       result could not be removed and is still there, because the folder of the saved
       results cannot be written: make that folder writable, then press Delete again.
       Nothing of the result is removed. Of several asked, the ones that went are counted
       and the one that did not is named.}
  proof {[P_proc ::ase::ui::lbl_rdel_failed]
         && [P_body ::ase::ui::lbl_rdel_failed {Delete failed:}]
         && [P_body ::ase::saved_delete {ase::saved_say rdel_failed}]
         && ![P_body ::ase::saved_delete {rsave_failed}]}
}
# Issue 1984: Run with no netlist, a refused run under an older notice, Delete again.
startup_quiz::add ase-row-stays-selected-after-failed-delete {
  type tf  kind myth  topic {ASE-L saved results}
  q   {After Results > Delete in ASE-L has failed with 'press Delete again', you must
       click the result in the list once more before Delete does anything.}
  ok  false
  why {The results that could not be removed stay selected in the list. Make the folder
       writable and press Delete: it asks and deletes, with no click in between. Of
       several asked, the ones that went have no row any more and the one that is still
       there is the one selected.}
  proof {[P_proc ::ase::ui::rdel_reselect]
         && [P_body ::ase::ui::rdel_go {ase::ui::rdel_reselect $key $names}]}
}
# issue 2021: a row the reloaded result cannot draw.
startup_quiz::add wv-reload-says-a-row-with-no-curve {
  type mc  kind howto  topic {ASE-L saved results}
  q   {An AC plot shows a phase row. You select a saved transient in Results > Select and
       press Ctrl-R in the Waveform Viewer. What happens to the phase row?}
  a   {{Its name stays with no curve; the Command window and its Value cell say so}
       {It is drawn from the transient's data}
       {It is removed from the viewer for good}
       {The reload is refused until the row is unticked}}
  ok  0
  why {A transient holds no phase. The reload says 'no curve' for the
       row, with the sentence a run's own plot says of it, and does not count it among
       the traces that show the result again. Select a result that holds an AC
       analysis and press Ctrl-R, and the phase is drawn again; u takes the name off.}
  proof {[P_body ::wviewer::reload {wviewer::undrawn_say $token $dead $rf $type}]
         && [P_body ::wviewer::reload {incr back -1}]
         && [P_body ::ase::ui::reload_undrawn {ase: no curve for }]
         && [P_body ::ase::ui::reload_nocurve_why {then Ctrl-R}]}
}
# issue 2063: the `is empty` lines name a saved result by its name.
startup_quiz::add wv-is-empty-line-names-a-saved-result {
  type mc  kind howto  topic {Waveform viewer sentences}
  q   {You select the saved result 'tranres' in Results > Select and press Ctrl-R in the
       Waveform Viewer. The Command window says of an expression row: trace
       'db(vf(out))' is empty ... What does that line call the result?}
  a   {{tranres: the name it was saved under, as the reload's own line calls it}
       {The name of the file inside the saved result, which is the last run's file name}
       {The folder the saved result lies in}
       {Nothing: the line names no result}}
  ok  0
  why {The file inside a saved result bears the name of the last run's file, so a line
       that named the file read as if the last run were in view. Every 'is empty' line
       names a saved result by its name; a results file that is not a saved result
       keeps its file name.}
  proof {[P_proc ::wviewer::result_name]
         && [P_body ::wviewer::expr_lost_msg {wviewer::result_name $c}]
         && [wviewer::result_name /no/such/folder/x.raw] eq {x.raw}}
}
# issue 2064: the other doors onto another result say the rows with no curve.
startup_quiz::add wv-other-doors-say-a-row-with-no-curve {
  type mc  kind howto  topic {Waveform viewer sentences}
  q   {An AC plot shows a phase row. A Direct Plot, or a results file typed in the
       Waveform Viewer's own bar, brings the waveforms to a transient. How do you
       learn that the phase row has no curve now?}
  a   {{The Command window says 'no curve' for the row and its Value cell reads 'no curve', as after Ctrl-R}
       {Only Ctrl-R says it: these doors say nothing}
       {The row is removed from the Outputs pane}
       {A box asks whether the row is to be kept}}
  ok  0
  why {Whichever door brings another result in view says the rows with no curve: the
       reload, the plot button, a Direct Plot, a Plot Difference, a file typed in the
       viewer's bar. On the tab in front a row written for another analysis is taken
       out there and said too, as at Ctrl-R. Rows with one same cause share a line,
       which ends with what brings the curve back.}
  proof {[P_proc ::wviewer::door_undrawn]
         && [P_body ::ase::ui::dp_finish {wviewer::door_undrawn $key $rf $sim_t}]
         && [P_body ::ase::ui::pd_finish {wviewer::door_undrawn $key $rf $an}]
         && [P_body ::ase::ui::auto_plot {wviewer::door_undrawn $key $zrf $sim_t}]
         && [P_body ::wviewer::rawbar_load {wviewer::door_undrawn $token $path}]
         && [P_body ::ase::ui::auto_plot {ase::ui::plot_rows_out $key $sim_t}]
         && [P_body ::ase::ui::plot_rows_out {ase::ui::reload_refuse $key $type}]}
}
# issue 2064: Ctrl-R on a file that is gone or cut short.
startup_quiz::add wv-reload-says-a-file-cut-short {
  type mc  kind howto  topic {Waveform viewer sentences}
  q   {A results file was cut short (a disk that filled, a copy that stopped): its
       header is whole, its points are not all there. What does Ctrl-R in the
       Waveform Viewer do with it?}
  a   {{It reads the file and says that it ends early: the curves end where the file does}
       {It reads the file without a word}
       {It refuses the file and empties the strips}
       {It starts the simulation again}}
  ok  0
  why {The reload compares the points each header counts with the length of the file
       and says so when the file is shorter. And when the file is gone, the line says
       that it is no longer in its folder; it used to say that no file was attached.}
  proof {[P_proc ::wviewer::raw_short] && [P_proc ::wviewer::reload_gone]
         && [P_body ::wviewer::reload {wviewer::raw_short $rf}]
         && [P_body ::wviewer::reload {is no longer in}]
         && [wviewer::raw_short /no/such/folder/x.raw] == 0}
}
# issue 2065: a result of one point is said.
startup_quiz::add wv-result-of-one-point-is-said {
  type mc  kind howto  topic {Waveform viewer sentences}
  q   {A results file that holds a single point, the totals of a noise analysis for
       instance, is loaded in the Waveform Viewer. What do you get?}
  a   {{No curve, and a line in the Command window: the result holds one point}
       {A dot at the point's X, in view}
       {An error box, and the strips are removed}
       {A flat line across the strip}}
  ok  0
  why {A curve needs two points. A strip over a result of one point shows its names
       and nothing else, which read as a plot that failed; the load now says that the
       result holds one point. Nothing else about the strip changes.}
  proof {[P_proc ::wviewer::one_point] && [P_proc ::wviewer::one_point_say]
         && [P_body ::wviewer::attach_raw {wviewer::one_point_say $token}]
         && [P_body ::wviewer::rawbar_load {wviewer::one_point_say $token}]
         && [P_body ::wviewer::one_point_say {holds one point}]}
}
# issue 2066: every name of the legend is cut by its room.
startup_quiz::add wv-legend-cuts-a-long-signal-name {
  type mc  kind howto  topic {Waveform viewer legend}
  q   {Two signals, out_differential_positive and out_differential_negative, share a
       narrow strip of the Waveform Viewer with other waveforms. How does the legend
       show the two?}
  a   {{Each cut in its middle to the room it has, where the cut keeps them apart}
       {Whole, running into each other and into their neighbours}
       {Cut at the end, so that both read the same}
       {Not at all: a narrow strip has no legend}}
  ok  0
  why {Every name of the legend is cut by its share of the strip, a signal's as an
       expression's: head, three dots, tail. Where no cut within the room would keep
       two names apart, both stay whole: two curves never share one name. The whole
       name stays in the saved state, and a wider window shows it again.}
  proof {[P_body ::wviewer::legend_fit {wviewer::trace_label $tr}]
         && [P_body ::wviewer::legend_fit {dict lappend same $cut}]
         && [wviewer::name_cut out_differential_positive 20] eq {out_diffe...positive}
         && [wviewer::name_cut out_differential_negative 20] eq {out_diffe...negative}}
}
# issue 2067: a row of another kind than the result in view is told the true cause.
startup_quiz::add ase-out-row-of-another-kind-is-told-the-true-cause {
  type mc  kind howto  topic {ASE-L plot refusals}
  q   {A row v(out), its Save ticked, is plotted while a noise result is in view. The
       Command window says: cannot auto-plot ... 'v(out)' is not in a noise result,
       which holds noise spectra and no nets or currents. What plots the row?}
  a   {{A result of another analysis in view: select one in Results > Select and press the plot button}
       {Checking the net's name against the design}
       {Ticking the row's Save and running again}
       {Writing a formula in the row}}
  ok  0
  why {A noise result holds the noise spectra alone, so a net's row over it is not a
       misspelt name, however the net is written (out with its Save ticked, v(out)).
       The other way round, a row that names onoise_spectrum over an AC or a transient
       result is told that it needs a noise result in view.}
  proof {[string match {'v(out)' is not in a noise result, which holds noise spectra and no nets or currents*} [ase::ui::plot_unknown_words v(out) [dict create onoise_spectrum onoise_spectrum] 1 measures 0 1 {} {} noise]]
         && [string match {'onoise_spectrum' is a vector of a noise result and the viewer shows an AC analysis*} [ase::ui::plot_unknown_words onoise_spectrum [dict create v(a) v(a)] 0 measures 0 1 {} {} ac]]
         && [P_body ::ase::ui::auto_plot {[dict get $look2023 iq] $sim_t}]}
}
startup_quiz::add ase-run-with-no-netlist-says-why-over-the-bar {
  type mc  kind howto  topic {ASE-L run directory}
  q   {Simulation > Run in ASE-L shows Status: Error at once, and the line over the status
       bar says there is no netlist to run. What gets the simulation going?}
  a   {{Simulation > Netlist and Run, or Netlist > Recreate and then Run}
       {Pressing Run a second time}
       {Session > Load State}
       {Setup > Run Directory, to the same folder}}
  ok  0
  why {Run simulates the netlist that is in the run directory and writes none, so a hand
       edit of that file survives. With no file there it starts nothing, and the session
       window says so over its status bar with the file's name and both ways on: Netlist
       and Run writes the netlist and runs; Netlist > Recreate writes it, and Run then
       runs it.}
  proof {[P_proc ::ase::run_no_netlist_why]
         && [P_body ::ase::run_no_netlist_why {Netlist and Run}]
         && [P_body ::ase::run_existing {ase::run_no_netlist_why $nl}]
         && [P_body ::ase::ui::run_raised {ase::ui::door_refused $key $err}]}
}
startup_quiz::add ase-refused-run-says-its-own-sentence-not-the-older-notice {
  type tf  kind shipped  topic {ASE-L Run and the sheet}
  q   {When Netlist and Run in ASE-L is refused before it writes a netlist, the line over
       the status bar is that refusal's own sentence, also when a notice about an earlier
       netlist stood there.}
  ok  true
  why {A notice such as 'The netlist was written, without the cards' is about the last
       netlist of the sheet. A press that wrote none puts its own reason and cure over
       the status bar, under Status: Error. When an entry then works and that sentence
       goes, the notice comes back for as long as the sheet's last netlist was written
       without its cards: the next netlist of the sheet that has them ends it.}
  proof {[P_body ::ase::ui::run_raised {ase::preflight_is_name_refusal $err}]
         && [P_body ::ase::ui::run_raised {ase::ui::door_refused $key $err}]
         && [P_body ::ase::ui::line_back {ase::ui::nocards_show $key}]
         && [P_body ::ase::ui::nocards_show {$up eq {} ||}]
         && [P_body ::ase::op_cards_unsaved_why {dict exists $op_cards_whyd $s}]}
}
startup_quiz::add ase-run-refused-for-output-name-says-short-sentence {
  type tf  kind shipped  topic {ASE-L Run and the sheet}
  q   {When a run in ASE-L is refused because an output asks for something the netlist on
       disk does not have, the session window names that output over its status bar and
       says what to press.}
  ok  true
  why {The line names the output and what the netlist on disk does not have. When ASE-L
       knows the sheet to be newer it says to press Simulation > Netlist and Run.
       Otherwise it names Netlist and Run first, for a sheet changed since that netlist,
       then the correction of the name in the Outputs pane. Apply Corrections, when
       offered under the line, takes the line down. The long reason is in the Command
       window, once.}
  proof {[P_proc ::ase::preflight_names_short]
         && [P_body ::ase::preflight_names_short {the run was not started}]
         && [P_body ::ase::preflight_names_short {The sheet is newer than that netlist}]
         && [P_body ::ase::preflight_names_short {if the sheet changed since}]
         && [P_body ::ase::ui::run_raised {ase::ui::names_refused_why $key}]
         && [P_body ::ase::ui::names_refused_why {ase::preflight_names_short}]
         && [P_body ::ase::ui::repair_apply {ase::ui::names_refused_done $key}]
         && [P_body ::ase::ui::repair_confirm_ok {ase::ui::names_refused_done $key}]}
}
# Issue 1948: four things the ASE-L window says over its status bar.
startup_quiz::add ase-run-directory-unwritable-sentence {
  type tf  kind shipped  topic {ASE-L netlist}
  q   {When the run directory of an ASE-L session cannot be written, Netlist > Recreate,
       Netlist and Run, Run and Run Campaign say so in the session window and name the
       cure: make it writable, or set another in Setup > Run Directory.}
  ok  true
  why {The line over the status bar reads "the run directory ... cannot be written: make
       it writable, or set another in Setup > Run Directory...". A netlist says it where
       its write fails, in place of the system's error; a Run asks before it deletes
       anything of the last run. Export for Optimizer writes into its own folder.}
  proof {[P_proc ::ase::rundir_write_why] && ![P_proc ::ase::rundir_unwritable_why]
         && [P_body ::ase::rundir_write_why {Setup > Run Directory}]
         && [P_body ::ase::netlist_in_place {ase::rundir_write_why $state}]
         && [P_body ::ase::run_deck {ase::rundir_write_why $state}]
         && [P_body ::ase::ui::run_raised {ase::rundir_write_said $err}]}
}
startup_quiz::add ase-entry-that-works-keeps-failed-run-word {
  type tf  kind myth  topic {ASE-L netlist}
  q   {After a run that failed, a Netlist > Display or Recreate that works turns the red
       Status: Error of the ASE-L window back to Status: Ready.}
  ok  false
  why {An entry that works takes down only the sentence of its own refusal. The status
       word is the run's: after a failed run the bar still reads Status: Error in red,
       and after a good run Status: Ready in green, until the next run.}
  proof {[P_proc ::ase::ui::door_note] && [P_proc ::ase::ui::door_back]
         && [P_body ::ase::ui::door_refused {ase::ui::door_note $key $msg}]
         && [P_body ::ase::ui::door_done {ase::ui::door_back $key $under}]}
}
startup_quiz::add ase-export-during-run-says-it-over-status {
  type tf  kind shipped  topic {ASE-L run checks}
  q   {Export for Optimizer, Netlist and Run or Run asked in the ASE-L window while a
       simulation of the session runs is not done; the window says why on the line over
       its status bar and leaves the status word as it was.}
  ok  true
  why {The sentence names the run and Simulation > Stop, and is in the Command window
       too. The word stays Running, or the Error of a refusal that already stood over
       the run. The line goes when the run ends, and the bar then reads the run's own
       end: Ready, or Error for a run that failed.}
  proof {[P_proc ::ase::ui::busy_said]
         && [P_body ::ase::ui::busy_said {ase::ui::entry_refused $key $m 0 {} 1}]
         && [P_body ::ase::ui::optexport {ase::ui::busy_said $key $busy}]
         && [P_body ::ase::ui::do_run_existing {ase::ui::busy_said $key $busy}]
         && [P_body ::ase::ui::do_run {ase::ui::busy_said $key $busy}]
         && [P_body ::ase::ui::door_refused {if {!$keep}}]
         && [P_body ::ase::ui::entry_refused {ase::ui::door_refused $key $msg 1 $keep}]}
}
startup_quiz::add ase-refusal-brings-session-window-forward {
  type tf  kind shipped  topic {ASE-L run checks}
  q   {When an entry of an ASE-L session is refused and says why over the status bar,
       the session window comes to the front, so the sentence is not left behind the
       schematic window.}
  ok  true
  why {Only the window is brought forward: the keyboard stays in the form you type in,
       the session's own forms (the Campaign form with its Stop) stay over it, and a
       box that asks a question is not covered. A change of the status alone, as when
       a run starts or ends, moves no window.}
  proof {[P_proc ::ase::ui::status_front]
         && [P_body ::ase::ui::door_refused {ase::ui::status_front $key}]
         && [P_body ::ase::ui::kept_refusal {ase::ui::status_front $key}]
         && [P_body ::ase::ui::status_front {raise $top}]
         && ![P_body ::ase::ui::status_front {focus}]
         && ![P_body ::ase::ui::set_status {status_front}]}
}

# Issue 1937. A myth, so the answer is false (row A11 of test_startup_quiz).
startup_quiz::add ase-netlist-refused-in-edited-block {
  type tf  kind myth  topic {ASE-L netlist}
  q   {You go down into a block, make it editable, change it and do not save. Netlist and
       Run pressed in the ASE-L window then simulates the block as the sheet shows it.}
  ok  false
  why {A netlist of the test bench reads every block from its saved file. So when the
       block on screen, or one between it and the bench, holds unsaved edits, Netlist >
       Recreate, Netlist and Run, Run Campaign, Re-run Point, Export for Optimizer and
       Find in design refuse before anything moves and name the sheet to save with
       File > Save. An unsaved edit on the bench itself is in the netlist.}
  proof {[P_proc ::ase::block_edits_refusal]
         && [P_body ::ase::netlist {set why [ase::block_edits_refusal $path]}]
         && [P_body ::ase::block_edits_refusal {xschem get unsaved_levels}]
         && [P_body ::ase::block_edits_refusal {xschem get modified}]
         && [P_body ::ase::ui::var_find_netlist {ase::block_edits_refusal $dpath}]
         && [P_body ::ase::ui::optexport {ase::block_edits_refusal}]}
}

# Issue 1950: three places where a sheet with unsaved edits was passed over.
startup_quiz::add ase-netlist-names-block-edited-elsewhere {
  type tf  kind shipped  topic {ASE-L netlist}
  q   {A block of the test bench is open in a second tab with unsaved edits. A netlist asked
       from ASE-L on the bench's tab is written, and the Command window names that sheet.}
  ok  true
  why {The netlist reads every block from its saved file, so it is without the edits made in
       the other tab or window. It is written all the same, and a line in the Command window
       names the sheet: save it in its own tab with File > Save, then netlist again.}
  proof {[P_proc ::ase::edited_elsewhere_say]
         && [P_body ::ase::netlist_in_place {ase::edited_elsewhere_say $nl}]
         && [P_body ::ase::edited_elsewhere_say {xschem get unsaved_elsewhere}]
         && [P_has src/scheduler.c {"unsaved_elsewhere"}]}
}
startup_quiz::add ase-run-says-unsaved-block-edits {
  type tf  kind myth  topic {ASE-L netlist}
  q   {Simulation > Run in the ASE-L window, pressed from inside a block with unsaved edits, is
       refused like Netlist and Run.}
  ok  false
  why {Run writes no netlist: it simulates the one written last, so it goes ahead. It says
       that the sheet has unsaved edits the netlist does not hold, in the Command window and
       over the status bar of the ASE-L window. To simulate with them, save the sheet with
       File > Save and press Netlist and Run. It says so too when the test bench itself was
       edited after its netlist was written.}
  proof {[P_proc ::ase::run_stale_why] && [P_proc ::ase::run_stale_bench_why]
         && [P_body ::ase::ui::do_run_existing {ase::run_stale_why}]
         && [P_body ::ase::ui::nocards_show {ase::ui::runstale_why $key}]
         && [ase::ui::lbl_run] eq {Run} && [ase::ui::lbl_netlist_and_run] eq {Netlist and Run}}
}
startup_quiz::add save-on-read-only-names-make-editable {
  type mc  kind howto  topic {Files}
  q   {A sheet with unsaved edits was made read-only again, and File > Save does not write it.
       Its file on the disk can be written. What does its message tell you to do?}
  a   {{Edit > Make Editable, then File > Save}
       {Close the window and open the file again}
       {Type xschem saveas in the Command window}
       {Turn the autosave off}}
  ok  0
  why {On a read-only sheet that holds unsaved edits, File > Save, the toolbar button and
       Ctrl-s write nothing and say so with the cure: make the sheet editable with Edit >
       Make Editable, then save. The edits stay in the window meanwhile. File > Save as
       writes a copy under another name. Where the file cannot be written on the disk the
       message names File > Save as with another Library instead (issue 1960).}
  proof {[P_proc ::save_readonly_sentence] && [P_proc ::save_door]
         && [P_body ::save_door {save_readonly_case}]
         && [P_body ::save_readonly_sentence {(Edit > Make Editable)}]
         && [P_has src/xschem.tcl {"Make Editable" : "Make Read Only"}]
         && [P_has src/scheduler.c {save_readonly_sentence {xschem save: }}]
         && [P_has src/callback.c {save_readonly_say}]
         && [P_label file.save Save] && [P_label file.save_as {Save as}]}
}

# Issue 1969: Run says when the netlist is older than a saved sheet, and names a block
# edited in another tab.
startup_quiz::add ase-run-says-netlist-older-than-saved-sheet {
  type tf  kind shipped  topic {ASE-L Run and the sheet}
  q   {You delete a device on the test bench and press File > Save. Simulation > Run in the
       ASE-L window then simulates the netlist written before, and says that the netlist is
       older than the saved sheet.}
  ok  true
  why {Run writes no netlist: it simulates the one written last. When a sheet the netlist
       was made from was edited and saved after that netlist was written, Run goes ahead and
       says so, in the Command window and over the status bar of the ASE-L window, until the
       next netlist. Press Netlist and Run to simulate the sheet as saved. A netlist written
       from the edited sheet holds the edit, so a save after it brings no line.}
  proof {[P_proc ::ase::run_stale_saved_why] && [P_proc ::ase::netlist_sheets]
         && [P_proc ::ase::sheet_mark_event]
         && [P_body ::ase::run_stale_saved_why {was edited and saved after the netlist was written}]
         && [P_body ::ase::ui::do_run_existing {ase::ui::runsaved_ask $key}]
         && [P_body ::ase::ui::runsaved_ask {ase::run_stale_saved_why}]
         && [P_body ::ase::run_stale_saved_why {the netlist is older than the saved}]
         && [ase::ui::lbl_run] eq {Run} && [ase::ui::lbl_netlist_and_run] eq {Netlist and Run}}
}
startup_quiz::add ase-run-names-block-edited-in-another-tab {
  type mc  kind howto  topic {ASE-L Run and the sheet}
  q   {Simulation > Run in the ASE-L window says that a block has unsaved edits in another
       tab or window. How do you get those edits into the simulation?}
  a   {{Save the block in its own tab with File > Save, then press Netlist and Run}
       {Press Run a second time}
       {Close the other tab}
       {Turn the autosave off}}
  ok  0
  why {Run simulates the netlist written last, and a netlist reads every block from its saved
       file. So the edits made in the other tab are in neither. Run goes ahead and names the
       sheet; save it in its own tab, then press Netlist and Run.}
  proof {[P_proc ::ase::run_elsewhere_why]
         && [P_body ::ase::ui::runstale_ask {ase::run_elsewhere_why $dpath $nl $win}]
         && [P_body ::ase::run_elsewhere_why {has unsaved edits in another tab or window that}]
         && [P_body ::ase::run_elsewhere_why {xschem get unsaved_elsewhere}]
         && [ase::ui::lbl_netlist_and_run] eq {Netlist and Run}}
}
# Issue 1970: a notice is said in the Simulation Log too; a sentence of the schematic
# window's OP Analyzer entry is said in that window's status line too.
startup_quiz::add ase-notice-in-simulation-log {
  type tf  kind shipped  topic {Simulation Log}
  q   {A notice that stands over the status bar of the ASE-L window after a run is said at
       the end of the Simulation Log window too.}
  ok  true
  why {Right after a run that plots, the Waveforms window and the Simulation Log stand over
       the ASE-L window. So the notice about that run is said in the log window as well, under
       a line that says the words are ASE-L's: first while the run goes on, and at the end of
       the log once it is over. The log file on the disk does not hold it.}
  proof {[P_proc ::ase::ui::log_notice]
         && [P_body ::ase::ui::run_finished {ase::ui::log_notice $key}]
         && [P_body ::ase::ui::run_started {ase::ui::log_notice $key}]
         && [P_body ::ase::ui::log_notice_put {asenote}]
         && [P_proc ::ase::ui::log_notice_again]
         && [P_has src/ase_window.tcl {wm title $lw "Simulation Log}]}
}
# Issue 2325: a line of the simulator's run log is never quoted as the reason of a failure.
startup_quiz::add run-log-line-is-never-the-reason {
  type tf  kind myth  topic {Simulation Log}
  q   {An ngspice build that keeps a run log prints lines that begin "Run: " before a
       deck and round each analysis. When a run fails, the line xschem quotes as the
       simulator's first error can be one of them.}
  ok  false
  why {They are passed over: such a line is never the first error line in the Command
       window and never the OP Analyzer's reason. An error line that ends in a colon is
       joined to the next line that is not passed over, and a log line that names a folder
       such as error_amp is not taken for an error. Such a build prints the log in batch
       mode by itself, and on its pipe server where the start-up file turns the log on.}
  proof {[ase::run_first_error ngspice "Error: x:\nRun: end tran\nthe line it means\n" 1]
         eq {Error: x: the line it means}
         && [P_body ::ase::backend::ngspice::run_error_line {[regexp {^Run: } [lindex $lines $j]]}]
         && [P_body ::opa::_gist {-not -regexp [split $t \n] {^Run: }}]}
}
startup_quiz::add opa-no-selection-says-it-in-status-line {
  type mc  kind howto  topic {Status line}
  q   {You press 7 (Tools > OP Analyzer) with no transistor selected. Where does the
       schematic window tell you what to do?}
  a   {{In its status line, with the whole sentence in the Command window}
       {Only in the Command window}
       {In a box you have to close}
       {Nowhere: nothing happens}}
  ok  0
  why {The status line of the schematic window says the short form: select one transistor,
       then press 7. The Command window keeps the whole sentence as the record. The next
       click, or the next thing the editor says, takes the line down.}
  proof {[P_proc ::xschem::field_say]
         && [P_body ::xschem::field_say {xschem statusmsg -hold}]
         && [P_body ::opaw::say {xschem::field_say $field}]
         && [P_body ::opaw::key {Select one transistor, then press 7}]
         && [P_body ::rdw::_ciw {xschem::field_say $field}]
         && [P_body ::alt2_toggle_view {xschem::field_say}]
         && [P_body ::make_symbol_dialog {xschem::field_say}]}
}

# Issue 1988. Two more doors of the schematic window say a short form in its status line.
startup_quiz::add prop-form-master-unchanged-in-status-line {
  type mc  kind howto  topic {Status line}
  q   {In the property form you empty the Cell row, or name a cell that has no symbol
       view, and press Apply. The master stays as it was. Where are you told?}
  a   {{In the schematic window's status line, with the whole sentence in the Command window}
       {Only in the Command window}
       {In a box you have to close}
       {Nowhere: the form just closes}}
  ok  0
  why {The status line says what to do first: fill Library, Cell and View, all three; name
       a cell and a view that exist; or name a symbol view in the View row. The Command
       window keeps the whole sentence. The next click, the next thing the editor says, or
       an Apply that the form takes, takes the line down.}
  proof {[P_proc ::xschem::field_say]
         && [P_body ::slickprop::lcv_field_say {xschem::field_say $short}]
         && [P_body ::slickprop::lcv_compose_symbol {Fill Library, Cell and View, all three: master unchanged}]
         && [P_body ::slickprop::lcv_compose_symbol {Name a cell and a view that exist}]
         && [P_body ::slickprop::lcv_compose_symbol {Name a symbol view in the View row}]}
}
startup_quiz::add descend-no-new-tab-in-status-line {
  type mc  kind howto  topic {Status line}
  q   {In the Descend form you choose New tab and press OK, and no new tab can be opened
       because every place is taken. What does the schematic window's status line say?}
  a   {{To close a window or a tab, or to choose Current window}
       {Nothing: the reason is only in the Command window}
       {The coordinates of the pointer, as always}
       {That the block was opened read-only}}
  ok  0
  why {A way down that you pressed and that is refused says a short form in the status
       line, the way out first. The Command window keeps the whole sentence. A way down
       typed as a command is answered in the Command window alone.}
  proof {[P_proc ::hi_descend_field]
         && [P_body ::hi_descend_field {xschem::field_say $short}]
         && [P_body ::hi_descend_no_place {Close a window or tab, or choose Current window: no new one could be opened}]
         && [P_body ::hi_descend_newwin {if {[hi_descend_house_full]} { return [hi_descend_no_place] }}]
         && [P_body ::hi_descend_dialog {set ::hi_descend_pressed 1}]}
}

# Issue 1934. A myth, so the answer is false (row A11 of test_startup_quiz).
startup_quiz::add ase-wheel-leaves-dropdowns {
  type tf  kind myth  topic {ASE-L forms}
  q   {In an ASE-L form, a turn of the mouse wheel with the pointer over a drop-down steps
       it to its next value.}
  ok  false
  why {The wheel never changes a drop-down of an ASE-L window: in a form that scrolls it
       scrolls the form, otherwise nothing happens. Change a value with a click on the
       arrow and on a row of the list, or with the keyboard: Down opens the list, the
       arrows move in it, Return takes the row. The list of an opened drop-down still
       scrolls with the wheel. Drop-downs elsewhere in xschem behave as before.}
  proof {[P_proc ::ase::ui::wheel_guard] && [P_proc ::ase::ui::wheel_ours]
         && [P_body ::ase::ui::_theme_widget {if {[ase::ui::wheel_ours $w]} { ase::ui::wheel_guard $w }}]
         && [P_body ::ase::ui::wheel_guard {bindtags $w [linsert $bt 0 AseFitWheel]}]
         && [regexp -all {break} [info body ::ase::ui::fit_wheelbind]] >= 3
         && ![P_body ::ase::ui::fit_wheelbind {bind TCombobox}]
         && ![P_has src/ase_window.tcl {bind TCombobox <}]}
}

# Issue 1946: a campaign's own run. A topic of its own (ASE-L campaigns is full).
startup_quiz::add campaign-stop-is-not-failed {
  type mc  kind howto  topic {A campaign under way}
  q   {You press Stop in the Campaign form of ASE-L while a point's simulator runs. How
       does that point read afterwards?}
  a   {{As not run: - in Campaign Results and in the index file, counted as stopped}
       {As failed, with the simulator's exit code}
       {It is taken out of the table}
       {As run, with the values of the run before}}
  ok  0
  why {A point you stopped is stopped, not failed: its row shows -, the line above the
       table of Campaign Results and the form count it as stopped, and the session
       window reads Error only when a point really failed. Re-run Point runs it again.}
  proof {[P_proc ::ase::campaign_stop] && [P_proc ::ase::campaign_index_stopped]
         && [P_body ::ase::ui::camp_stop {ase::campaign_stop $key}]
         && [string match {*0 failed, 1 stopped} [ase::ui::lbl_camp_stopped 1 4 1]]
         && [string match {*0 failed, 1 stopped while it ran (shown as -).} [ase::ui::lbl_campres_of x 1 4 0 1]]
         && [ase::ui::lbl_campres_of x 1 4 0] eq [ase::ui::lbl_campres_of x 1 4 0 0]}
}
startup_quiz::add campaign-form-stays-in-front {
  type tf  kind shipped  topic {A campaign under way}
  q   {Run Campaign in ASE-L brings the schematic window forward, and the Campaign form,
       with its Stop button, then stays above it.}
  ok  true
  why {The form is raised again after the windows its run raises, so Stop and the
       progress stay in reach. It does not take the keyboard, and a window you bring
       over it by hand stays there.}
  proof {[P_proc ::ase::ui::camp_front] && [P_body ::ase::ui::camp_run {ase::ui::camp_front $key}]
         && [P_body ::ase::ui::door_refused {ase::ui::camp_front_later $key}]
         && ![P_body ::ase::ui::camp_front {focus}]}
}
startup_quiz::add campaign-close-asks {
  type mc  kind howto  topic {A campaign under way}
  q   {An ASE-L campaign is running and you press the close button of xschem's main
       window. What happens?}
  a   {{A box asks: Let it finish, or Stop it and close}
       {xschem closes at once and the campaign ends with it}
       {Nothing: the button is dead until the campaign has ended}
       {The campaign is paused and goes on at the next start}}
  ok  0
  why {Let it finish closes nothing and the campaign goes on; close again when it has
       ended. Stop it and close stops the campaign as Stop does, then closes. File > Quit
       asks the same; xschem exit in a script is not held.}
  proof {[P_proc ::campaign_close_ask] && [P_proc ::ase::ui::campquit_ask]
         && [P_body ::main_window_close {campaign_close_ask main_window_close}]
         && [P_body ::quit_xschem {campaign_close_ask $again}]
         && [ase::ui::lbl_campquit_finish] eq {Let it finish}
         && [ase::ui::lbl_campquit_close] eq {Stop it and close}}
}
# Issue 1965: Simulation > Stop and the form's Stop reach the session's campaign and a
# point that is run again; three things of Re-run Point.
startup_quiz::add campaign-simulation-stop {
  type mc  kind howto  topic {A campaign under way}
  q   {An ASE-L campaign of this session is running. What does Simulation > Stop in the
       menu of the session window do?}
  a   {{It stops the campaign, as Stop in the Campaign form does}
       {It says that no simulation is running, and the campaign goes on}
       {It ends the point under way, and the campaign goes on with the next one}
       {It asks which of the points to stop}}
  ok  0
  why {Simulation > Stop (and the ! button) stops what runs for the session: a single
       run, its campaign, or a point that Re-run Point runs again. The point under way
       reads as stopped (-), not as failed. In another session's window it stops that
       session's own run only.}
  proof {[P_body ::ase::ui::do_stop {ase::campaign_under_way}]
         && [P_body ::ase::ui::do_stop {ase::ui::camp_stop $key}]
         && [P_body ::ase::ui::camp_stop {ase::campaign_stop $key}]}
}
startup_quiz::add rerun-point-form-stop {
  type tf  kind shipped  topic {A campaign under way}
  q   {While Re-run Point of Campaign Results runs a point again, Stop in the Campaign
       form (Simulation > Campaign...) is live and stops that point.}
  ok  true
  why {The form's Stop is live for as long as the point runs, also in a form you open
       meanwhile; an open form is kept in front, so Stop is in reach, and its line
       names the point. The stopped point reads as every stopped point: - in the
       table, counted as stopped, in the form's line too. A sentence that refuses
       another entry meanwhile names this Stop.}
  proof {[P_proc ::ase::ui::camp_rerun_mark]
         && [P_body ::ase::ui::campres_front {ase::ui::camp_front $key}]
         && [P_proc ::ase::ui::camp_line_of_table]
         && [P_body ::ase::ui::camp_sync {ase::ui::camp_rerunning $key}]
         && [P_body ::ase::ui::campres_rerun {ase::ui::camp_rerun_mark $key 1}]
         && [string match {*or press Stop in Simulation > Campaign*} [ase::campaign_busy_text [ase::campaign_busy_refusal {what point dir {} session s n 2 form 1 mine 1} run]]]}
}
startup_quiz::add rerun-point-results-in-front {
  type tf  kind shipped  topic {A campaign under way}
  q   {Re-run Point brings the schematic window forward, and Campaign Results then stays
       above it while its point runs.}
  ok  true
  why {Campaign Results is raised again after the windows the run raises, so the table
       and its buttons stay in view. It does not take the keyboard, and a window you
       bring over it by hand stays there. While the point runs, the line above the
       table says how to stop it: Simulation > Stop, or Stop in the Campaign form.}
  proof {[P_proc ::ase::ui::campres_front]
         && [P_body ::ase::ui::camp_rerun_mark {ase::ui::campres_again_line $key 1}]
         && [string match {*to stop it pick Simulation > Stop in the session window*} [ase::ui::lbl_campres_again 1 2]]
         && [P_body ::ase::ui::campres_rerun {ase::ui::campres_front $key}]
         && ![P_body ::ase::ui::campres_front {focus}]}
}
startup_quiz::add rerun-point-status-follows-table {
  type mc  kind howto  topic {ASE-L during a campaign}
  q   {A campaign ended with one failed point and the ASE-L window reads Status: Error.
       You select that point in Campaign Results and press Re-run Point; this time it
       ends well. What does the status read now?}
  a   {{Ready: it follows the table, which now counts 0 failed}
       {Error, until the whole campaign is run again}
       {Error, until Netlist and Run is pressed}
       {Running, until Campaign Results is closed}}
  ok  0
  why {After every Re-run Point the status word follows the table: Error while a point
       of it failed, else Ready. A point you stopped is not a failed one.}
  proof {[P_body ::ase::ui::campres_rerun {in {stopped done}}]
         && [P_body ::ase::ui::campres_rerun {ase::ui::set_status $key [expr {$bad ? {fail} : {ok}}]}]}
}
startup_quiz::add rerun-point-not-in-campaign {
  type mc  kind howto  topic {ASE-L during a campaign}
  q   {Campaign Results shows a table of 4 points that an earlier session ran; the
       campaign of this session has 1 point. You select the second row and press
       Re-run Point. What happens?}
  a   {{Nothing runs; a sentence says to set the campaign up as it ran, or to press Run
        Campaign for a new table}
       {The point runs with the values of the table's row}
       {The second row is taken out of the table}
       {The whole campaign of 4 points is run again}}
  ok  0
  why {Re-run Point runs a point of the campaign the session holds now (Simulation >
       Campaign...). A row past its last point is refused, counted as the table counts
       it, with the cure: set the campaign up as it ran and press OK, or Run Campaign for a
       new table and select a point of it.}
  proof {[P_proc ::ase::ui::lbl_campres_nopoint]
         && [P_body ::ase::ui::campres_rerun {ase::ui::lbl_campres_nopoint}]
         && [string match {ase: the table's point 2 is not a point of this session's campaign, which has 1 point now*} [ase::ui::lbl_campres_nopoint 2 1 4]]}
}
# Issue 1985: Re-run Point: Running while the point runs, its row reads - from the
# start, a re-run over the table of a larger campaign is refused.
startup_quiz::add rerun-point-status-running {
  type tf  kind shipped  topic {ASE-L during a campaign}
  q   {While Re-run Point of Campaign Results runs its point, the status bar of the
       ASE-L window reads Status: Running.}
  ok  true
  why {As during Run Campaign: Running on orange for as long as the point's simulator
       runs. When the point has ended, failed or was stopped, the word follows the
       table: Error while a point of it failed, else Ready. Load State refused
       meanwhile says why over the bar and leaves Running. A Re-run Point that is
       refused before anything ran gives back the word that stood.}
  proof {[P_body ::ase::ui::campres_rerun {ase::ui::set_status $key running}]
         && [P_body ::ase::ui::status_resting {ase::ui::camp_rerunning $key}]
         && [P_body ::ase::ui::campres_rerun {ase::ui::campres_word_back $key $word}]}
}
startup_quiz::add rerun-point-row-dash-from-start {
  type mc  kind howto  topic {ASE-L Re-run Point}
  q   {You press Re-run Point for a point of a finished campaign. What does its row in
       Campaign Results read while the point runs again?}
  a   {{A - in its exit code, results file and measurements, from the moment it is started}
       {Its earlier exit code and results file, until the point has ended}
       {Exit code 0, since the point ran well before}
       {Nothing: the row is taken out of the table until the point has ended}}
  ok  0
  why {The point's earlier results file is removed when its run starts, so the row
       reads - at once, in the table and in the index file of the run directory;
       Histogram and Scatter leave the point out. If xschem is ended meanwhile the
       table is still true: the point reads -, named as stopped while it ran. When
       the point ends, the row holds its new figures.}
  proof {[P_proc ::ase::campaign_rerun_dash]
         && [P_body ::ase::ui::campres_rerun {ase::ui::campres_refresh $key}]
         && [P_order src/ase.tcl {set pre [ase::campaign_rerun_dash $sim $state $idx $n $old $unst $stp]} {set rc [catch {ase::campaign_step $sim $state $netlist_text $idx $session} r opts]}]}
}
startup_quiz::add rerun-point-larger-table-refused {
  type mc  kind howto  topic {ASE-L Re-run Point}
  q   {Campaign Results shows a table of 3 points. Since it was run, the campaign of
       this session was set to 2 points. You select the first row and press Re-run
       Point. What happens?}
  a   {{Nothing runs; a sentence says that the table's point 3 would be dropped, and names two cures}
       {The point runs, and the table is left with two rows}
       {The point runs, and the third row reads -}
       {All three points of the table are run again}}
  ok  0
  why {Re-run Point writes the table anew with the points of the campaign the session
       holds now, so over the table of a larger campaign the other rows would go. It
       is refused before anything is written: set the campaign up as it ran in
       Simulation > Campaign... and press OK, then press Re-run Point again; or press
       Run Campaign there for a new table. A table of fewer points than the campaign
       still takes a re-run.}
  proof {[P_proc ::ase::ui::lbl_campres_larger]
         && [P_body ::ase::ui::campres_rerun {ase::ui::lbl_campres_larger}]
         && [P_body ::ase::campaign_rerun {ase::campaign_rerun_dropped $n $nt}]
         && [string match {ase: the table has 3 points and this session's campaign has 2 now*would drop the table's point 3: set the campaign up as it ran*} [ase::ui::lbl_campres_larger 1 2 3]]}
}
startup_quiz::add rerun-point-other-values-refused {
  type mc  kind howto  topic {ASE-L Re-run Point}
  q   {A campaign over rload = 1 and 2 ran. You then set the axis to 50 and 60, press OK,
       select the first row of Campaign Results and press Re-run Point. What happens?}
  a   {{Nothing runs; a sentence says the table was run with other values, and names two cures}
       {The point runs at 50, and the second row reads 60 over the results simulated at 2}
       {The point runs at 1, the value of the table's row}
       {Both points are run again, at 50 and at 60}}
  ok  0
  why {Re-run Point writes every row of the table with the values of the campaign the
       session holds now, so the other rows' results would be filed under values they
       were not run with. It is refused before anything is written: set the campaign up
       as it ran and press OK, then Re-run Point again; or Run Campaign for a new table.
       A value typed another way (1.0 for 1) is the same value.}
  proof {[P_proc ::ase::campaign_rerun_other]
         && [P_body ::ase::ui::campres_rerun {ase::ui::lbl_campres_other}]
         && [P_body ::ase::campaign_rerun {ase::campaign_rerun_other $sim $state}]
         && [string match {ase: the table was run with rload=1 at its point 1 and this session's campaign has rload=50 there now*} [ase::ui::lbl_campres_other 1 {values 1 rload 1 50}]]}
}

# Issues 2016, 2017 and 2018: a point folder that takes no netlist, a measurement added
# since the campaign ran, and a press from inside a block that runs no point.
startup_quiz::add rerun-point-empty-folder-names-cure {
  type mc  kind howto  topic {ASE-L Re-run Point}
  q   {A point's folder under the run directory holds no file and is read-only. You
       select its row in Campaign Results and press Re-run Point. What is said over the
       status bar and above the table?}
  a   {{That the point did not start because its folder cannot be written, with the cure}
       {The system's own line, couldn't open ... permission denied, and nothing more}
       {Nothing; the point is run in a temporary folder instead}
       {That the whole campaign must be run again}}
  ok  0
  why {The point is filed as one that did not start, with the sentence of a point's own
       folder: the point's folder ... cannot be written: make it writable. That is the
       one cure it names (another run directory would start a new table that holds this
       point alone). Press Re-run Point again after the cure and the point runs. Run
       Campaign over such a folder files that point the same way and goes on.}
  proof {[P_body ::ase::campaign_step {ase::rundir_write_why $sst $werr $nlpath}]
         && [P_body ::ase::campaign_step {started 0}]
         && [P_body ::ase::rundir_write_why {cannot be written: make it writable}]
         && [P_body ::ase::rundir_write_why {the point's folder}]
         && [P_body ::ase::rundir_write_why {ase::campaign_get $state point}]}
}
startup_quiz::add rerun-point-no-start-names-the-bench {
  type mc  kind howto  topic {ASE-L Re-run Point}
  q   {You press Re-run Point from inside a block. The bench above has unsaved edits, its
       autosave file cannot be written, and the point does not start. Where does ASE-L say
       that the schematic window was left on the bench?}
  a   {{On the line above the table, in front of the reason, and in the Command window}
       {Nowhere; the window is taken back down into the block}
       {In a box that must be answered before the reason is shown}
       {Only in the title bar of the schematic window}}
  ok  0
  why {The trip for the netlist ended on the bench, so the line above the table of
       Campaign Results starts with the short way-home words (File > Save first, where
       the window is) and then gives the reason. The line over the status bar keeps the
       reason of the point with its cure. A click on a point gives the line back to the
       table.}
  proof {[P_proc ::ase::ui::campres_home_front]
         && [P_body ::ase::ui::campres_rerun {ase::ui::campres_home_front $key $home}]
         && [P_body ::ase::ui::campres_rerun {after idle [list catch [list ase::ui::campres_home_front $key $home]]}]
         && [P_body ::ase::ui::campres_home_front {ase::ui::campres_say}]}
}
startup_quiz::add campres-above-form-after-point {
  type mc  kind howto  topic {Campaign Results}
  q   {You press Re-run Point in Campaign Results while the Campaign form is open, and the
       two windows overlap. Which of them is in front where they overlap?}
  a   {{The form while the point runs, to keep its Stop in reach; Campaign Results once the point has ended}
       {The form, until you click Campaign Results}
       {Campaign Results, also over the Stop of a point that is running}
       {Neither: the schematic window covers both}}
  ok  0
  why {While the point runs the form is in front where Campaign Results would lie over
       its Stop, so that Stop is in reach. When the point has ended (run to its end, or
       stopped) no Stop is live any more, and Campaign Results comes back above the form:
       the line above the table says how the point ended. A window you brought in front
       meanwhile stays in front, and a click on the form brings the form back.}
  proof {[P_proc ::ase::ui::campres_above_form]
         && [P_bodyre ::ase::ui::campres_rerun {ase::ui::campres_refresh \$key\s+(##[^\n]*\s+)*catch \{ase::ui::campres_above_form \$key\}\s+return \$res\s*$}]}
}
startup_quiz::add campres-second-beside-first {
  type mc  kind howto  topic {Campaign Results}
  q   {Two ASE-L session windows are open and the first shows its Campaign Results. You
       open Campaign Results in the second, and it would come up exactly where the first
       one lies. Where does it go?}
  a   {{Beside the first where the screen has the width, else a step off it}
       {Exactly on the first, covering it whole}
       {Nowhere: the first one is raised instead}
       {It comes up minimized}}
  ok  0
  why {Two windows of the same size and title, one exactly on the other, read as one. A
       Campaign Results that comes up on another session's is moved once, inside the
       screen: beside it, or by a step so that both title bars show. Nothing is raised,
       and a place you drag a window to afterwards is kept.}
  proof {[P_proc ::ase::ui::campres_aside]
         && [P_body ::ase::ui::campaign_results {ase::ui::campres_aside_arm $key $w}]
         && [ase::ui::campres_aside_place {679 0 671 720} {{679 0 671 720}} {0 0 1350 720}] eq {8 0}}
}
startup_quiz::add campaign-paints-other-windows {
  type tf  kind myth  topic {Campaign Results}
  q   {Two ASE-L session windows share one run directory, each with Campaign Results open.
       After Run Campaign in one of them, the other goes on showing the table of the
       campaign before until you close Campaign Results and open it again.}
  ok  false
  why {The table is the run directory's one file. When a campaign has ended, every
       session window on that run directory paints its Campaign Results anew, as after
       Re-run Point, where it stands: nothing is raised, and a minimized one stays
       minimized. A session window on another run directory keeps its own table. One
       that showed no table yet gets it in the window that is there.}
  proof {[P_proc ::ase::ui::campres_others_repaint]
         && [P_body ::ase::ui::camp_run {catch {ase::ui::campres_others_repaint $key $rdir}}]}
}
startup_quiz::add way-home-words-come-down {
  type tf  kind shipped  topic {Campaign Results}
  q   {After a Re-run Point from inside a block, the line above the table can start with
       the words that the schematic window was left on the bench. When you take the window
       back down into the block, those words come down and the reason stays.}
  ok  true
  why {The words say where the window is, so they go when it is no longer there: at a
       way down, a way up, the way into a symbol, another sheet opened in that window,
       or when that window is closed. The reason stays until a point is clicked or its
       cause is cured. The same holds for the Campaign form's note after Run Campaign and
       for the line over the status bar after Netlist > Recreate.}
  proof {[P_proc ::ase::ui::home_words_down]
         && [P_has src/actions.c {ase::ui::home_words_down}]
         && [P_body ::ase::ui::campres_home_front {ase::ui::home_mark $key campres $home $msg}]}
}
# Issue 2127.
startup_quiz::add way-home-sentence-comes-down {
  type tf  kind myth  topic {ASE-L from inside a block}
  q   {After Netlist > Recreate from inside a block, the ASE-L window can say over its
       status bar that the schematic window was left on the bench. That sentence stays
       until the next run, also after you took the window back down into the block.}
  ok  false
  why {The sentence names the sheet the window was left on, so it comes down when that
       window is no longer on that sheet: at a way down, a way up, another sheet opened
       there, or when the window is closed. The status word stays as it was, and a notice
       that stood under the sentence shows again. While the window is on that sheet the
       sentence stays.}
  proof {[P_body ::ase::ui::left_above_said {ase::ui::home_mark $key whole $m}]
         && [P_body ::ase::ui::home_words_down {[ase::ui::status_why_up $key] eq $home}]}
}
startup_quiz::add recreate-in-block-names-the-bench {
  type mc  kind howto  topic {ASE-L from inside a block}
  q   {You pick Netlist > Recreate from inside a block. The bench above has unsaved edits,
       its autosave file cannot be written, and the run directory is read-only. What does
       the line over the status bar of the session window say?}
  a   {{Where the schematic window was left (on the bench), then why no netlist was written}
       {Only why no netlist was written}
       {Nothing; a box asks you to save the bench first}
       {That the netlist was written without the block}}
  ok  0
  why {The trip for the netlist ended on the bench, and that door has one line in view. It
       starts with the short way-home words (File > Save first, where the window is) and
       then gives the reason with its cure. The Command window has the whole sentence.
       Recreate pressed again once the run directory can be written takes the line down.}
  proof {[P_body ::ase::ui::do_netlist_recreate {ase::ui::left_above_failed_short}]
         && [P_body ::ase::ui::do_netlist_recreate {ase::ui::door_refused $key "$home $nl" 1 1}]}
}
# Issues 2177 and 2178, under the same topic.
startup_quiz::add ase-trip-home-takes-its-sheet {
  type tf  kind myth  topic {ASE-L from inside a block}
  q   {You go into a block's symbol through the form Descend into (View: symbol) and edit
       nothing. Simulation > Netlist > Recreate in ASE-L then leaves the design window in
       the block's schematic.}
  ok  false
  why {ASE-L takes the window up to the design and back, and the way home takes the sheet
       each level stood on: the block's symbol, or a second schematic of the cell picked in
       the form's View list, read-only or editable as you left it. Before, the window came
       home on the block's default schematic and only the title bar showed it.}
  proof {[P_proc ::ase::hier_level_road]
         && [P_body ::ase::hier_redescend {xschem descend_symbol -inst $n}]
         && [P_body ::ase::hier_redescend {set ::hi_descend_view_path $s}]}
}
startup_quiz::add ase-trip-home-into-the-copy-of-a-bussed-block {
  type tf  kind shipped  topic {ASE-L from inside a block}
  q   {A block is placed as xb[1:0]. You go into its second copy (the path reads .xb[0].)
       and pick Simulation > Netlist > Recreate in ASE-L. The design window is in that
       same copy afterwards, and no form asks for the copy's number.}
  ok  true
  why {ASE-L takes the window up to the design and back, and the way home leads the
       path's name of a copy back to the block on the sheet above and to the copy's
       number. Before, the trip ended on the bench with 'could not put you back where you
       were', and an edit not yet saved in the copy was left in its autosave file alone.}
  proof {[P_proc ::ase::hier_level_inst]
         && [P_body ::ase::hier_redescend {ase::hier_level_inst $n}]
         && [P_body ::ase::hier_redescend {xschem select instance $iname fast}]}
}
startup_quiz::add undo-says-why-after-ase-trip {
  type tf  kind shipped  topic {ASE-L from inside a block}
  q   {Inside a block that holds no unsaved edit a copy hangs on the pointer after Ctrl-v.
       You pick Simulation > Netlist > Recreate in ASE-L. The copy is given up, and the next
       u tells you so in the status line.}
  ok  true
  why {ASE-L takes the design window up to the design and back, and a thing in hand does
       not come back. u then finds nothing to take back and says why: 'Undo: nothing to
       take back after ASE-L went up and back: a thing in hand was given up.' The same when
       the sheet came back otherwise or the undo was switched meanwhile, and still after a
       second press of Recreate. The Command window (Alt+F5) has the whole sentence.}
  proof {[P_has src/save.c {Undo: nothing to take back after ASE-L went up and back: %s.}]
         && [P_has src/save.c {a thing in hand was given up}]
         && [P_has src/save.c {static void undo_trip_note(int why)}]
         && [P_has src/save.c {static int undo_trip_carry = 0;}]}
}
startup_quiz::add rerun-point-keeps-rows-after-new-measurement {
  type tf  kind shipped  topic {Measurements}
  q   {After a campaign has run you add a measurement, select one row of Campaign Results
       and press Re-run Point. The other rows keep their exit codes and results files and
       read - in the new measurement's column.}
  ok  true
  why {Only the point that is run again takes the new measurement; the rows that were not
       run again stay as they were, with - under a measurement their runs never took. Run
       Campaign fills the column for every point. A campaign with other axes or axis
       values than the table's is still refused.}
  proof {[P_proc ::ase::campaign_index_same_points]
         && [P_body ::ase::campaign_index_exits {ase::campaign_index_same_points $sim $state $hdr}]
         && [P_body ::ase::campaign_index_unstarted {ase::campaign_index_same_points $sim $state $hdr}]}
}

# Issues 2055 and 2056: an axis of any name, and a measurement's name given to another thing.
startup_quiz::add campaign-axis-may-be-called-exit {
  type tf  kind myth  topic {Campaign table}
  q   {A campaign of ASE-L cannot sweep a design variable whose name is also a column of
       its results table, such as exit: Re-run Point is then refused.}
  ok  false
  why {An axis may carry any name the bench has. The table's own columns are found by
       their place (the point's name, the axes, exit, raw, then the measurements), not by
       the first column of that name, so a variable called exit is an axis like any
       other: Campaign Results counts its points, and Re-run Point runs the row you
       selected and keeps the others.}
  proof {[P_proc ::ase::campaign_index_exit_col]
         && [P_body ::ase::campaign_rerun_other {ase::campaign_index_exit_col $hdr $na}]
         && [P_body ::ase::campaign_index_same_points {ase::campaign_index_exit_col $hdr $na}]}
}
startup_quiz::add campaign-value-only-under-its-own-meaning {
  type mc  kind howto  topic {Campaign table}
  q   {A campaign ran with the measurement vavg. You change what vavg measures (or rename
       it and give its name to a new measurement), select one row of Campaign Results and
       press Re-run Point. What do the other rows show under vavg?}
  a   {{A dash (-), until their own point is run again}
       {The value their run took under that name, beside the new meaning}
       {The new measurement, worked out from their kept results files}
       {Nothing: the rows are removed from the table}}
  ok  0
  why {A value stands under a name only when the name means what it meant when the point
       ran: each point's folder keeps the definitions it ran with (measurements.defs). A
       row whose point ran under another definition reads - there, also under a
       measurement made of the changed one; the Command window says how many rows. Press
       Re-run Point on such a row, or Run Campaign. A campaign run before this was kept
       reads as it did.}
  proof {[P_proc ::ase::campaign_point_defs]
         && [P_body ::ase::campaign_index_row {ase::campaign_point_def_how $defs $r $mrows}]
         && [P_body ::ase::campaign_rerun {ase::campaign_changed_line $k}]
         && [P_body ::ase::campaign_step {ase::campaign_point_defs_write $state $idx}]
         && [P_body ::ase::campaign_point_defs_name {measurements.defs}]}
}

# Issues 2134 to 2136: an axis called like a column in the pick lists, the count of cells
# that read -, a measurement called like its net.
startup_quiz::add campaign-results-axis-called-like-a-column {
  type mc  kind howto  topic {Campaign table}
  q   {A campaign runs over a design variable called exit, so the table of Campaign Results
       has two columns called exit: the axis, and the exit code of each point. How do you
       pick the exit codes for the Distribution?}
  a   {{In the list beside Column the axis reads 'exit (axis)' and the exit codes read 'exit':
        pick 'exit'}
       {You cannot: whichever exit you pick, the Distribution reads the axis}
       {Rename the design variable and run the campaign again}
       {Pick the second exit and press Re-run Point}}
  ok  0
  why {Where two columns of the table share a name, the lists beside Column, X and Y tell
       them apart: the table's own column keeps its name, an axis so called reads
       '<name> (axis)' and a measurement '<name> (measurement)', and each picks its own
       column. The table's headings and an exported file keep the names as they are.}
  proof {[P_proc ::ase::ui::campres_pick_names]
         && [P_body ::ase::ui::campres_pick_names {? {axis} : {measurement}}]
         && [P_body ::ase::ui::campres_refresh {ase::ui::campres_pick_rows $rows}]}
}
startup_quiz::add campaign-dash-count-on-the-line-above-the-table {
  type tf  kind myth  topic {Campaign table}
  q   {You change what a measurement measures and press Re-run Point on one row of Campaign
       Results. The other rows now read - under it, and only the Command window says so:
       the line above the table counts the points that ran, nothing else.}
  ok  false
  why {The press writes its count into the table's file, and the line above the table reads
       it in every session window on that run directory: '1 point reads -: press Re-run
       Point on that row, or Run Campaign (a measurement's meaning changed since it ran).'
       It stands behind the table's own line and goes when the points have run again. A
       refusal still takes the whole line.}
  proof {[P_proc ::ase::campaign_index_changed]
         && [P_body ::ase::ui::campres_run_line {ase::campaign_index_changed [ase::session_state $key]}]
         && [P_body ::ase::campaign_rerun {ase::campaign_changed_count $sim $state $rows $idx $n}]}
}
startup_quiz::add measurement-called-like-its-net {
  type mc  kind howto  topic {Measurements}
  q   {In Outputs > Measurements the first row is vbg, the average of v(vbg), and a row below
       it takes the maximum of v(vbg). What does the row below read?}
  a   {{Not the net: behind a measurement called vbg, v(vbg) is that measurement;
        the form says so at the row vbg}
       {The maximum of the net vbg, as it is written}
       {Nothing: the form refuses a measurement called like a net}
       {The maximum of the net, but only after the measurements are sorted by name}}
  ok  0
  why {A measurement's result is a vector called by its name, and v(x) reads the
       vector called x: the row below gets nothing or a figure of vbg, and ASE-L shows - for
       it with the cause. The name is not refused (the commonest naming); where vbg is a net
       of the bench (by its netlist, or before the first one by the drawn sheet) the note
       under the form names the row below and the cure: give the measurement another name.}
  proof {[P_proc ::ase::meas_name_shadows]
         && [P_body ::ase::ui::meas_note {ase::ui::meas_shadows $key [ase::ui::meas_sim $key]}]
         && [P_body ::ase::ui::meas_shadows {ase::meas_name_shadows $sim $state $sel}]
         && [P_body ::ase::ui::meas_shadows {ase::ui::meas_sheet_nets $key}]
         && [P_body ::ase::meas_name_shadow_line {give this measurement another name}]
         && [P_body ::ase::meas_results {ase::meas_name_shadowed_line $front}]}
}

# Issues 2179 to 2182: the row behind a measurement called like its net shows no figure on
# any simulator; the form's note is written anew; a row in front keeps its figure at
# Re-run Point; a table that cannot be written says its cure.
startup_quiz::add row-behind-a-measurement-called-like-its-net-reads-a-dash {
  type mc  kind howto  topic {Campaign table}
  q   {vbg is the average of v(vbg), and a row top below it takes the maximum of v(vbg). On a
       stock ngspice the simulator files the average under top. What does the campaign's
       table show under top?}
  a   {{A dash (-), on every simulator: the row's cell in the Measures tab says why and names
        the cure}
       {The average, under a green Ready}
       {The net's maximum: ASE-L renames the measurement in the deck}
       {The average on a stock ngspice and a dash on other builds}}
  ok  0
  why {Behind a measurement called like a net of the bench, v(<that net>) and the bare name
       (in an AC analysis vdb( ), vm( ) and vp( ) too) are the measurement, not the net.
       ASE-L shows no figure for such a row, whatever the simulator filed: - in the
       campaign's table, its Distribution and its Scatter, and in the Measures tab the dash
       with the cause. To read the net there, give the measurement another name.}
  proof {[P_proc ::ase::meas_name_shadowed]
         && [P_body ::ase::meas_row_reads_v {v(?:db|m|p|r|i)?}]
         && [P_body ::ase::meas_shadow_pair {ase::meas_deck_group $sim $behind}]
         && [P_body ::ase::meas_results {ase::meas_name_shadowed $sim $state $mi snets}]
         && [P_body ::ase::campaign_index_row {ase::meas_name_shadowed $sim $state $mj snets}]
         && [P_body ::ase::meas_name_shadowed_line {to read the net here}]}
}
startup_quiz::add measurements-note-written-at-every-click {
  type tf  kind myth  topic {ASE-L outputs}
  q   {In Outputs > Measurements the note under the form is written only when another row is
       shown: a click on the row already shown, or leaving its Signal field, leaves the note
       as it was.}
  ok  false
  why {The note is written anew at every click of a row, the row already shown too, and when
       the Name field or a field of the row's kind (Signal, Value, ...) is left for another
       field of the form. So a refusal goes when you have typed what it asked for, and the
       sentence about a measurement called like its net follows the sheet the editor is on
       when you click.}
  proof {[P_proc ::ase::ui::meas_row_clicked]
         && [P_has src/ase_window.tcl {<ButtonRelease-1> [list ase::ui::meas_row_clicked $key]}]
         && [P_body ::ase::ui::meas_show_rows {bind $w.form.f$fn <FocusOut> [list ase::ui::meas_name_left $key %W]}]}
}
startup_quiz::add rerun-point-row-in-front-keeps-its-figure {
  type mc  kind howto  topic {ASE-L Re-run Point}
  q   {pre is the maximum of v(vbg) and stands in FRONT of a measurement called vbg. You change
       the Kind of vbg and press Re-run Point on one row of Campaign Results. What do the
       other rows read under pre?}
  a   {{Their figure: in front of vbg, v(vbg) is the net, and nothing pre reads has changed}
       {A dash, like every row that names vbg}
       {The new meaning of vbg}
       {Nothing: the rows are removed until Run Campaign}}
  ok  0
  why {The simulator gets the rows of an analysis in the order of the list, so a row reads a
       measurement only where that measurement stands in front of it. The rows behind vbg
       read - until their point is run again; a row in front keeps its figure. Move a row
       across a measurement it names and it reads - too: its meaning changed.}
  proof {[P_proc ::ase::campaign_def_reads]
         && [P_body ::ase::campaign_point_def_table {if {$tf != $rf} { dict set bad $n 1 ; break }}]}
}
startup_quiz::add campaign-table-cannot-be-written {
  type mc  kind howto  topic {ASE-L run directory}
  q   {Re-run Point ends with: ase: the campaign's table .../campaign/index.tsv cannot be
       written, so how its points ended is not filed in it. What do you do?}
  a   {{Make that file writable, then press Re-run Point on the row again}
       {Delete the run directory and start over}
       {Nothing: the table was written all the same}
       {Set another run directory and press Re-run Point}}
  ok  0
  why {The point ran, but its end could not be filed: the table still reads - for it. The
       sentence names the file and the cure. Before, the press ended with the system's own
       words (couldn't open ...: permission denied). A campaign whose table turns read-only
       under it says the same sentence.}
  proof {[P_proc ::ase::campaign_index_write_why]
         && [P_body ::ase::campaign_index_write {ase::campaign_index_write_why $p $err}]
         && [P_body ::ase::campaign_index_write_why {so how its points ended is not filed in it}]}
}

# Issue 1966: the Campaign form's buttons, a box above the form, the close button.
startup_quiz::add campaign-form-buttons-in-view {
  type tf  kind shipped  topic {ASE-L forms}
  q   {The Campaign form of ASE-L keeps Run Campaign, Stop, OK and Cancel in view when
       its note grows by several sentences on a small screen, and when you drag the
       form short.}
  ok  true
  why {The form is never made taller than the screen has room for: the table of the
       axes gives its lines first. A form shorter than its rows keeps the two button
       rows at its lower edge and scrolls the rest above them (the wheel works; over
       the table of the axes it stays the table's). Until issue 1966 a 1366x768 screen cut OK and Cancel when the note held the
       notice about missing OP cards.}
  proof {[P_body ::ase::ui::campaign_dialog {ase::ui::fit_arm $w {4 5}}]
         && [P_proc ::ase::ui::fit_arm]}
}
startup_quiz::add box-that-asks-comes-above {
  type tf  kind shipped  topic {ASE-L forms}
  q   {A box of xschem that asks something, such as "UNSAVED data: want to exit?",
       comes up above the Campaign form of ASE-L even when the form was the window
       you clicked last.}
  ok  true
  why {A window manager may put a new window under the one that holds the keyboard,
       so the question came up under the form and nothing of it showed. A box or
       dialog of xschem is now brought to the top when it comes up while a window of
       xschem holds the keyboard. While you type in another program it is left under
       that program's window, and it comes above xschem's windows when you come back
       to xschem. (Issue 1966.)}
  proof {[P_proc ::box_asks_above] && [P_proc ::box_asks_top]
         && [P_body ::box_asks_top {focus -displayof}]
         && [P_has src/xschem.tcl {bind Dialog <Map> {+box_asks_above %W}}]}
}
startup_quiz::add close-button-asks-save-state {
  type mc  kind howto  topic {Leaving xschem}
  q   {An ASE-L session has unsaved changes (its title ends in a star) and you press
       the close button of xschem's main window, with no other tab open. What happens?}
  a   {{Save State? is asked, as File > Quit Xschem asks it}
       {xschem closes at once and the setup of the session is lost}
       {The state is saved under its old name without a question}
       {The button does nothing while an ASE-L window is open}}
  ok  0
  why {Yes opens Save State, No goes on, Cancel stops the close and leaves everything as
       it was. The close button of the last window takes the road of File > Quit Xschem
       (issue 1997): the questions about unsaved edits of the sheets come before it.
       Until issue 1966 this button ended xschem with one click. xschem exit run by a
       script is not asked Save State?.}
  proof {[P_proc ::session_close_ask] && [P_proc ::ase::ui::close_ask_sessions]
         && [P_body ::session_close_ask quit_xschem]
         && [P_body ::main_window_close session_close_ask]
         && [P_body ::session_close_ask close_ends]
         && ![P_body ::ase::ui::close_ask_sessions {ase::ui::close $key}]}
}
# Issues 1978 and 1979.
startup_quiz::add quit-asks-first-closes-after {
  type mc  kind howto  topic {Leaving xschem}
  q   {Two tabs hold unsaved edits. You press File > Quit Xschem, answer No at the
       first question and Cancel at the second. What is left?}
  a   {{Everything: both tabs, both edits and both autosave files, as before the press}
       {Only the second tab; the first was closed at No}
       {Both tabs, but the first has lost its edit}
       {Nothing: xschem ends at the first No}}
  ok  0
  why {Quit asks all its questions first and closes nothing meanwhile. A No is only
       noted, and Cancel at any question leaves every window, tab, session and autosave
       file as it was. A Yes saves: at once for the sheet a tab shows; for a sheet above
       it when the closing starts, after a check that its file can be written. A sheet
       edited while a question was up is asked about too. (Issue 1978.)}
  proof {[P_proc ::quit_ask_all] && [P_proc ::quit_carry] && [P_proc ::hierarchy_ask]
         && [P_order src/xschem.tcl {set plan [quit_ask_all]} {[quit_carry $plan]}]
         && ![P_body ::hierarchy_ask {xschem backup drop}]
         && ![P_body ::quit_ask_all {new_schematic destroy}]
         && [P_body ::quit_carry hierarchy_saves_can_write]
         && [P_order src/xschem.tcl {hierarchy_carry_saves quit $answers later} {hierarchy_carry_drops quit $answers}]
         && ![P_bodyre ::hierarchy_carry_saves {xschem backup drop\M}]
         && [P_body ::quit_ask_all hierarchy_answer_stands]}
}
startup_quiz::add quit-edited-tab-can-be-saved {
  type tf  kind shipped  topic {Leaving xschem}
  q   {At File > Quit Xschem a tab with unsaved edits that is not in front comes to the
       front and is asked with the box Ask Save: Yes, Cancel, No.}
  ok  true
  why {Yes saves that sheet at once. Before issue 1978 such a tab got a box with OK and
       Cancel only, "UNSAVED data: want to exit?", from which nothing could be saved.
       After a Cancel the tab Quit was pressed in is in front again.}
  proof {[P_body ::quit_ask_all {xschem get unsaved_elsewhere}]
         && [P_body ::quit_ask_all {hierarchy_ask quit}]
         && [P_body ::hierarchy_ask ask_save]}
}
startup_quiz::add close-from-block-cancel-keeps-level {
  type tf  kind myth  topic {Leaving xschem}
  q   {Ctrl+W from inside a block, with unsaved edits on the sheet above: Cancel at the
       question about that sheet leaves the window one level further up.}
  ok  false
  why {Ctrl+W and File > Quit Xschem ask about every sheet of the window that holds
       unsaved edits where the window stands, the one on screen first, and walk up only
       when no question was cancelled. Cancel leaves the window on the sheet and the
       level it was on. Before issue 1978 the walk was made while asking.}
  proof {[P_body ::hierarchy_close hierarchy_ask] && [P_body ::hierarchy_close hierarchy_carry]
         && ![P_body ::hierarchy_ask go_back] && [P_body ::hierarchy_carry_drops {xschem go_back 0}]}
}
startup_quiz::add save-state-box-names-its-session {
  type tf  kind shipped  topic {Leaving xschem}
  q   {With two ASE-L sessions open on one cell, each Save State? box says which session
       it asks about: the name of its state and the number of its ASE-L window.}
  ok  true
  why {The number is the one that stands first in the status bar of the session window.
       Before issue 1978 both boxes read the same sentence, and a No given to the wrong
       one gave up that session's unsaved setup.}
  proof {[P_proc ::ase::ui::askclose_words] && [P_body ::ase::ui::ask_save_close askclose_words]
         && [P_body ::ase::ui::askclose_words {ASE-L window}]}
}
startup_quiz::add quit-during-a-run-asks {
  type mc  kind howto  topic {Leaving xschem}
  q   {Netlist and Run of an ASE-L session is under way and you press File > Quit Xschem
       (or the close button of the last window). What happens?}
  a   {{A box, A simulation is running, with Let it finish and Stop it and close}
       {xschem ends at once and the simulator is cut with it, with nothing said}
       {xschem ends and the simulator runs on by itself to the end}
       {Quit is refused until the run has ended}}
  ok  0
  why {Let it finish closes nothing and the run goes on; nothing closes later by itself,
       so quit again when it has ended. Stop it and close stops the run as Simulation >
       Stop does (its log closes as stopped), then the close goes on with its questions.
       Before issue 1979 the run was cut with xschem: no results, no closing line in its
       log. xschem exit run by a script is not asked.}
  proof {[P_proc ::run_close_ask] && [P_proc ::ase::ui::runquit_ask]
         && [P_body ::quit_xschem {run_close_ask $again}]
         && [P_body ::session_close_ask run_close_ask]
         && [ase::ui::lbl_runquit_title] eq {A simulation is running}}
}

# Issues 1997 and 1998. The topic {Leaving xschem} is full; these three have one of their own.
startup_quiz::add close-button-last-window-can-save {
  type mc  kind howto  topic {Quit and the close button}
  q   {One window is open and its sheet has unsaved edits. You press the window's close
       button and then Return. What happens to the edits?}
  a   {{They are saved: the box is Ask Save with Yes, Cancel and No, and Return is Yes}
       {They are dropped: the box has OK and Cancel only, and Return is OK}
       {They stay in the window: the box has no default button}
       {xschem ends at once, with nothing asked}}
  ok  0
  why {When the close button would end xschem it takes the road of File > Quit Xschem:
       Ask Save for each sheet with unsaved edits, then Save State? for each unsaved
       session; Cancel at any of them leaves all as it was. Before issue 1997 that
       button brought a box with OK and Cancel that could not save, and its first
       button dropped the edits. A tab's own Close tab and File > Close schematic
       still ask with that box.}
  proof {[P_body ::session_close_ask quit_xschem] && [P_body ::session_close_ask close_ends]
         && [P_body ::main_window_close session_close_ask]
         && [P_body ::hierarchy_ask ask_save]
         && [P_body ::ask_save {bind .dialog <Return> {ask_save_key .dialog.f1.b1 %K %t 0}}]}
}
startup_quiz::add quit-asks-again-after-no {
  type tf  kind shipped  topic {Quit and the close button}
  q   {At File > Quit Xschem you answer No for a sheet, and while a later question of
       the same Quit is up (the form Save State leaves the editor free) you edit that
       sheet again. Quit asks about that sheet a second time before it closes anything.}
  ok  true
  why {The second box reads: Schematic "<cell>" has changed since you answered No for
       it. Each window's own count of its edits is noted beside each No and looked at
       again when the last question is answered, so an undo counts too, with the
       autosave on or off. Cancel at the second question keeps everything. Before issue
       1998 the later edit went with the No. An ASE-L session is asked again as well.}
  proof {[P_has src/scheduler.c {!strcmp(argv[2], "edit_marks")}] && [P_proc ::hierarchy_edit_mark]
         && [P_body ::hierarchy_answer_stands hierarchy_edit_mark]
         && [P_body ::hierarchy_ask {dict set answers mark,$l}]
         && [P_body ::hierarchy_ask_head {has changed since you answered No for it.}]}
}
startup_quiz::add quit-asks-about-simulate-button-run {
  type mc  kind howto  topic {Quit and the close button}
  q   {A simulation started with the editor's own Simulate button runs in the background
       and you press File > Quit Xschem. What happens?}
  a   {{The box A simulation is running comes up, with Let it finish and Stop it and close}
       {xschem ends at once and the simulator is cut at its next line of output}
       {xschem waits by itself until the simulator has ended, then closes}
       {Quit is refused until the Simulate button is green again}}
  ok  0
  why {It is the box that asks about a run of ASE-L; it names the sheet and the button.
       Let it finish closes nothing and the run goes on; Stop it and close stops the
       run as a second press of the Simulate button does, then the quit goes on with
       its questions. A run in a terminal window is not asked about: the terminal and
       its simulator go on when xschem has ended, as before. (Issue 1998.)}
  proof {[P_proc ::simulate_runs_under_way]
         && [P_body ::ase::ui::runs_under_way {foreach r [simulate_runs_under_way]}]
         && [P_body ::ase::ui::lbl_runquit_text {started with the Simulate button}]
         && [P_body ::ase::ui::runquit_answer {kill_running_cmds $id -15}]
         && [P_body ::simulate_runs_under_way {lindex $terminal 0}]}
}

# Issues 2050, 2051 and 2053: the topic {Quit and the close button} is full with these.
startup_quiz::add close-button-on-a-tab-asks-as-ctrl-w {
  type mc  kind howto  topic {Quit and the close button}
  q   {Two tabs are open and the tab in front has unsaved edits. You press the close
       button of the window. What are you asked?}
  a   {{Ask Save with Yes, Cancel and No, as Ctrl+W asks; Yes saves and then closes that tab}
       {A box with OK and Cancel only, whose OK drops the edits of that tab}
       {Ask Save for every tab, and then xschem ends}
       {Nothing: the tab closes and its edits wait in the autosave file}}
  ok  0
  why {With another tab open the close button closes the tab in front and xschem stays.
       It takes the road of Ctrl+W: Ask Save for each sheet of that tab with unsaved
       edits; Yes saves and then the tab closes; Cancel, and a Yes whose save does not
       happen, leave the tab. Before issue 2050 the box there had OK and Cancel only and
       could not save. A tab's own Close tab and File > Close schematic still ask with
       that box.}
  proof {[P_body ::main_window_close close_schematic_window]
         && [P_body ::close_schematic_window {hierarchy_close close}]
         && [P_body ::hierarchy_close hierarchy_ask] && [P_body ::hierarchy_ask ask_save]}
}
startup_quiz::add quit-second-press-asks-again {
  type tf  kind myth  topic {Quit and the close button}
  q   {While the form Save State of a Quit is up, a second press of File > Quit Xschem
       asks about every sheet and every session once more.}
  ok  false
  why {A Quit that is under way answers a second press, of File > Quit Xschem or of the
       main window's close button, with its own form: the form or box of the first press
       comes to the front with the keyboard, and nothing new is asked. Answer it and the
       first Quit goes on. Before issue 2051 the second press asked everything again,
       and its answers were carried out with the first press's form still up.}
  proof {[P_proc ::quit_second_press] && [P_body ::quit_xschem quit_second_press]
         && [P_body ::main_window_close quit_second_press]
         && [P_body ::quit_xschem {incr ::quit_under_way -1}]}
}
# Issues 2104 to 2107.
startup_quiz::add quit-question-names-its-tab {
  type tf  kind shipped  topic {Quit: runs and sessions}
  q   {One bench is open in two tabs, each with an edit of its own. File > Quit Xschem asks
       about it twice, and each box says which tab it is about.}
  ok  true
  why {Under its first sentence each question has a line with the number of its tab, the
       one the title bar shows in brackets while that tab is in front (xschem [4] - bench).
       For a tab that is inside a block the line names the block the tab shows. So a Yes
       saves the bench of the tab you mean. With the bench in one tab only, the question
       reads as it always did.}
  proof {[P_proc ::hierarchy_tab_words]
         && [P_body ::hierarchy_ask {[hierarchy_tab_words $action $l $f]}]
         && [P_body ::hierarchy_tab_words {(the title bar has its number).}]}
}
startup_quiz::add ctrl-w-under-quits-form-closes-tab {
  type tf  kind myth  topic {Quit: runs and sessions}
  q   {A Quit waits with its form Save State open. Ctrl+W pressed in the editor meanwhile
       closes the tab in front.}
  ok  false
  why {While a Quit is under way and one of its forms is up, Ctrl+W, File > Close
       schematic, a tab's Close tab and the window's close button all answer with that
       form: it comes to the front with the keyboard and nothing is closed. Answer the
       form and the Quit goes on as it was answered. Before issue 2105 the tab closed, and
       the Quit then asked about the bench again and did not end.}
  proof {[P_body ::close_schematic_window {if {[quit_second_press]} return}]
         && [P_proc ::close_schematic_entry] && [P_body ::close_schematic_entry quit_second_press]
         && [P_body ::tab_ctx_cmd {if {[quit_second_press]} { return 0 }}]
         && [P_has src/actions.csv {close_schematic_entry,,,Close the current schematic window}]}
}
startup_quiz::add quit-xschem-in-script-without-display {
  type tf  kind shipped  topic {Scripts}
  q   {In a session with no display (--nogui) a script calls quit_xschem while nothing is
       unsaved in its window. xschem ends.}
  ok  true
  why {It does now. Until issue 2106 quit_xschem asked Tk for a window after its questions
       and raised invalid command name "winfo" where there is no display: the other tabs
       were closed and xschem went on running. A sheet with unsaved edits cannot be asked
       about there: save it first (xschem save), or end with quit_xschem force.}
  proof {[P_body ::quit_xschem {[info commands winfo] ne {} && [winfo exists .ins]}]}
}
# Issue 2173.
startup_quiz::add exit-without-display-keeps-autosave-file {
  type mc  kind howto  topic {Scripts}
  q   {A script runs xschem with no display (--nogui). The last tab holds unsaved edits,
       the autosave is on, and the script calls xschem exit. What happens to the autosave
       file of those edits?}
  a   {{It stays beside the cell, as it does after quit_xschem force}
       {It is removed together with the sheet}
       {It is written over the saved cell}
       {xschem asks on the terminal whether to keep it}}
  ok  0
  why {Without a display nothing can be asked, so the sheet is cleared and its autosave
       file stays beside the cell: the edits are still in a file, and File > Open of the
       cell on a display offers them. Before issue 2173 the file was removed with nothing
       asked. xschem exit force, the form a door uses after it has asked, still removes the
       file of a discard that was answered.}
  proof {[P_sub exit] && [P_has src/scheduler.c {if(!has_x && !force && hierarchy_modified() && !sheet_never_saved())}]
         && [P_has src/scheduler.c {AN `xschem exit` THAT ASKED NOTHING KEEPS THE}]}
}
startup_quiz::add close-entries-in-block-tab-name-block-alone {
  type mc  kind howto  topic {Closing a tab}
  q   {You edit a bench, open one of its blocks in a second tab and edit the block there.
       File > Close schematic in that tab: which sheets does its box name?}
  a   {{The block alone: the bench is asked about in the tab that holds its edit}
       {The block and the bench}
       {The bench alone}
       {None: the tab closes without a word}}
  ok  0
  why {File > Close schematic and a tab's Close tab follow the rule of Ctrl+W: a sheet
       above that the tab only carries, while another tab still holds it with its edits,
       is left out. Their box still has OK and Cancel only, and OK drops the block's
       edit: File > Save first keeps it. A block's tab with nothing of its own closes
       without a box.}
  proof {[P_has src/save.c {int carried_levels_release_wide(void)}]
         && [P_has src/save.c {if(close_own_sheets_only && carried_level(i)) continue;}]
         && [P_has src/scheduler.c {!carried_levels_release_wide()) close_names_own_sheets(1);}]}
}
startup_quiz::add ask-save-says-the-file-is-gone {
  type mc  kind howto  topic {Quit and the close button}
  q   {You edit a sheet whose file was removed from the disk after you opened it, and
       press File > Quit Xschem. What does Ask Save tell you?}
  a   {{That the file is no longer on the disk: Yes writes it anew, No leaves nothing of the sheet}
       {Nothing more than for any sheet: it has unsaved changes}
       {That the sheet can no longer be saved}
       {It does not come up: a sheet with no file is not asked about}}
  ok  0
  why {No at that question leaves neither the saved file, nor the edits, nor the autosave
       file, so the box says so before you answer; Yes writes the file anew. The same
       paragraph comes at Ctrl+W and at the close button. A new sheet that never had a
       file is asked about as before. (Issue 2053.)}
  proof {[P_proc ::hierarchy_gone_words] && [P_body ::hierarchy_ask hierarchy_gone_words]
         && [P_has src/scheduler.c {!strcmp(argv[2], "file_gone")}]
         && [P_body ::hierarchy_gone_words {no longer on the disk}]}
}
# Issues 2052 and 2054, in a topic of their own.
startup_quiz::add quit-asks-again-about-a-changed-session {
  type tf  kind shipped  topic {Quit: runs and sessions}
  q   {At File > Quit Xschem you answer No at Save State? for one ASE-L session and change
       that session while the form Save State of another session is up. Quit asks about
       the first session a second time.}
  ok  true
  why {What a session is at its No is noted, and when the last question is answered Quit
       looks again: a session that changed since is asked about once more, and its box
       says that it has changed since you answered No for it. Cancel there keeps
       everything. A change that is taken back again is not asked about. Before issue
       2052 the change went with the No.}
  proof {[P_proc ::ase::ui::askclose_no_stands] && [P_body ::quit_ask_all askclose_no_stands]
         && [P_body ::ase::ui::close_ask_each askclose_no]
         && [P_body ::ase::ui::askclose_words {has changed since you answered No for it.}]}
}
startup_quiz::add stopped-simulate-run-leaves-a-line {
  type mc  kind howto  topic {Quit: runs and sessions}
  q   {A run started with the Simulate button is under way. At the close button you
       choose Stop it and close, then Cancel at the next question, so xschem stays open.
       Where does it say what stopped the run?}
  a   {{In one line of the Command window, and of the action log, that names the sheet and the door}
       {Nowhere: only the red Simulate button shows it}
       {In the Simulation Log window of ASE-L}
       {In a box that must be answered before the next question}}
  ok  0
  why {The line says that the simulation of that sheet, started with the Simulate button,
       stopped: this run was ended with Stop it and close, at the close button. At File >
       Quit Xschem it names that door. A run of ASE-L has the same words as the last line
       of its Simulation Log window. Let it finish says nothing. (Issue 2054.)}
  proof {[P_proc ::ase::ui::lbl_button_run_stopped]
         && [P_body ::ase::ui::runquit_close_when_ended runquit_say_stopped]
         && [P_body ::ase::ui::runquit_say_stopped {::ase::echo}]
         && [string match {*Stop it and close, at the close button.} [ase::ui::lbl_button_run_stopped tb close]]}
}
# Issue 2128.
startup_quiz::add loaded-state-reads-unchanged {
  type tf  kind myth  topic {Quit: runs and sessions}
  q   {You start ASE-L with Tools > Launch ASE-L, load a saved state with Session > Load
       State and change nothing. File > Quit Xschem then asks Save State? for that session.}
  ok  false
  why {A session with no state name of its own reads as unchanged right after a load: its
       title has no * and Quit does not ask. After a change of the setup made by hand it
       asks, as before. Work in the Waveforms window alone is not such a change, as for a
       session with a state name: a Save State keeps it. A session with a state name that
       loads another state's content still reads as changed.}
  proof {[P_proc ::ase::session_loaded]
         && [P_body ::ase::ui::do_load_state_from {catch {ase::session_loaded $key}}]
         && [P_body ::ase::session_loaded {if {[dict get $sessions $key path] ne {}} { return 0 }}]}
}

# Issue 1963. A myth, so the answer is false.
startup_quiz::add wait-marks-same-window {
  type tf  kind myth  topic {Busy windows}
  q   {If you open a sheet in another tab while an ASE-L campaign runs, the tab the
       campaign was started in is stuck afterwards: Ctrl+E and File > Quit Xschem do
       nothing there until you type xschem set semaphore 0 in the Command window.}
  ok  false
  why {It was so until issue 1963. A campaign marks its window busy while a point is
       simulated, and it took the mark off whatever window was current when the point
       ended. Now the mark comes off the window it was put on, whatever tab you are in
       by then, and a tab you closed meanwhile is left alone. After the campaign the
       first tab goes up, quits and switches as always. The same holds for a run that a
       script waits for.}
  proof {[P_sub wait_mark] && [P_sub wait_unmark]
         && [P_body ::ase::campaign_wait {xschem wait_unmark $mark}]
         && ![P_body ::ase::campaign_wait {xschem set semaphore}]
         && [P_body ::ase::wait {xschem wait_unmark $mark}]
         && [P_body ::execute_wait {xschem wait_unmark $waitmark}]}
}
# Issue 2078. A myth, so the answer is false.
startup_quiz::add key-mark-own-window {
  type tf  kind myth  topic {Busy windows}
  q   {If you make a new tab while the form of a key waits (the Text input of Shift+B,
       the Enter text form of t), the tab you pressed the key in is dead once the form is
       closed: Ctrl+E does nothing there and a click selects nothing.}
  ok  false
  why {It was so until issue 2078. A key marks its window busy while its command runs,
       and a form that waits marks it once more; both took the mark off whatever tab was
       in front at the end, so the first tab kept it for good. Now each mark comes off
       the window that got it, whatever is in front by then: after the form is closed
       both tabs take keys and clicks. The same holds for the Ask Save box and the other
       forms that wait.}
  proof {[P_has src/callback.c {window_mark_lower(marked);}]
         && [P_has src/xinit.c {void window_mark_lower(Xschem_ctx *ctx)}]
         && [P_has src/actions.c {window_mark_lower(own);}]
         && [P_body ::ask_save {xschem wait_unmark $busy_mark_}]
         && ![P_body ::ask_save {xschem set semaphore}]}
}
startup_quiz::add form-answer-in-its-own-tab {
  type tf  kind shipped  topic {Busy windows}
  q   {You open the property form of a wire, make a new tab while the form waits, and
       press the form's OK with that other tab in front. Nothing is changed in either
       tab, and one sentence says so.}
  ok  true
  why {Since issue 2078. A form is opened for one window. Confirmed after another tab came
       in front, its answer is dropped: no sheet is written or marked edited, and the Command
       window says so. The form of a device stays up: go back to its tab and press OK there.
       Before, the global property typed for one sheet went into the file just opened in
       the other tab, and q on a text could end xschem.}
  proof {[P_proc ::form_other_tab_say]
         && [P_has src/xinit.c {int window_form_elsewhere(int own_number, int confirmed, const char *what)}]
         && [P_has src/editprop.c {window_form_elsewhere(own_n, strcmp(form_rcode(),"") != 0, "Edit text")}]
         && [P_body ::update_schematic_header {form_other_tab_say {Header text}}]
         && [P_body ::slickprop::do_apply {slickprop::home_away $nav(home)}]
         && [P_body ::slickprop::home_away {[xschem get window_number] ne $win}]}
}
# Issue 2165.
startup_quiz::add propform-typed-stays-other-tab {
  type tf  kind shipped  topic {Property form}
  q   {The property form (q) of a device holds a value you typed and did not apply. You
       click another tab and a device there. The form stays on its own device with what
       you typed, and one sentence says where to go.}
  ok  true
  why {Since issue 2165. With something typed the form does not follow a click in another
       tab: no question is asked and nothing is written. Go back to the form's own tab and
       press OK or Cancel there. With nothing typed the form follows the click as before.
       Before, a box asked about a device of the other tab, and Yes and No both dropped
       what was typed.}
  proof {[P_body ::slickprop::maybe_apply_then {set st [slickprop::stays_elsewhere]}]
         && [P_body ::slickprop::stays_elsewhere {that are not applied. Go back to its $w and press OK or Cancel there.}]}
}
# Issue 2166.
startup_quiz::add text-form-second-door {
  type tf  kind myth  topic {Property form}
  q   {The form Enter text of a text is up and you typed a new size. Properties > Edit
       from the menu now opens a second form for the text.}
  ok  false
  why {Since issue 2166 a second door into the properties does nothing while the form of a
       text is up: Properties > Edit, Edit with editor and View, and Ctrl+Shift+Q. The
       status line and the Command window say: Close the form that is open first. What you
       typed stays, and OK writes it. Before, the size field went back to the stored size.}
  proof {[P_proc ::form_up_say]
         && [P_has src/editprop.c {"form_up_say view" : x == 1 ? "form_up_say editor" : "form_up_say edit")[0] == '1') return 1;}]
         && [P_body ::form_up_say {set line {Close the form that is open first}}]
         && [P_body ::form_up_say {[wm title .dialog] ne {Enter text}}]}
}
# Issue 2349.
startup_quiz::add insert-text-while-a-form-is-up {
  type tf  kind myth  topic {Property form doors}
  q   {The form of Tools > Search is up and a resistor is selected. You click the toolbar's
       Insert Text. The resistor is no longer selected, and no form for the text comes.}
  ok  false
  why {Since issue 2349 the button, Tools > Insert text, the key t and the right-click menu's
       Insert text change nothing while a form of the text form's own window is up (Search,
       Text input, a property form). The status line names the form to close first; the
       Command window has the whole sentence. Before, the button let the selection go and
       opened nothing, without a word.}
  proof {[P_proc ::text_door_form_up_say]
         && [P_has src/callback.c {r = !strcmp(tcleval("text_door_form_up_say"), "1");}]
         && [P_order src/callback.c {if(text_door_refused()) break;} {leave_wire_draw_for("Insert text");}]
         && [P_order src/callback.c {leave_wire_draw_for("Insert text");} {if(text_door_refused()) break;}]
         && [P_has src/scheduler.c {if(text_door_refused())}]
         && [P_body ::text_door_form_up_say {set short "Close $form first: no text was inserted"}]}
}
# Issue 2263.
startup_quiz::add other-form-door-says-line {
  type tf  kind myth  topic {Property form doors}
  q   {The form Edit Properties of a device is up. You select a text and press q. The form
       of the text opens beside it.}
  ok  false
  why {The two forms are one window, so the form of a text, a wire or a shape cannot come
       while Edit Properties is up. Since issue 2263 the form's own line, the status line
       and the Command window say: Close the form that is open first. Before, nothing came
       and nothing was said. Press OK or Cancel in the form, then q.}
  proof {[P_has src/editprop.c {return tcleval("form_up_say edit 1")[0] == '1';}]
         && [P_body ::form_up_say {!$other && [info exists ::slickprop_form_open] && $::slickprop_form_open}]
         && [P_body ::form_up_say {if {$other} { catch {slickprop::limits_line $line} }}]}
}
# Issue 2264.
startup_quiz::add edit-prop-scope-asks-door-first {
  type tf  kind myth  topic {Property form doors}
  q   {The form Enter text of a text is up and you type xschem edit_prop selected in the
       Command window. The next Edit Properties form of a device comes up with Apply to on
       All Selected.}
  ok  false
  why {Since issue 2264 the command asks the door first: while a form is up it does nothing,
       says Close the form that is open first, and leaves Apply to as it was. Before, the
       setting changed although the door did nothing, and the next form wrote into every
       selected device. With the device's own form up the command still sets its Apply to.}
  proof {[P_has src/scheduler.c {if(edit_property_refused(0)) { Tcl_ResetResult(interp); return TCL_OK; }}]
         && [P_order src/scheduler.c {if(edit_property_refused(0))} {tclsetvar("slickprop_apply_scope", argv[2]);}]}
}
# Issue 2165, the form of a pin placed on the sheet.
startup_quiz::add pin-form-ok-other-tab {
  type tf  kind myth  topic {Property form}
  q   {The form Edit Pin (q on a pin placed on the sheet) holds a name you typed. You
       click another tab and press OK in the form. The pin of the same name in the tab in
       front is renamed.}
  ok  false
  why {Since issue 2165 nothing is written with another tab in front: one sentence says to
       go back to the form's own tab and press OK there, and the form stays up with the
       name you typed. The same holds one level down in a block and for a sheet loaded in
       place. Before, the name went into the other sheet's pin of the same name, and nothing
       was said.}
  proof {[P_body ::schpin::apply {slickprop::refused_say {Edit Pin}}]
         && [P_body ::schpin::edit_form {if {[schpin::apply] ne {-1}} { destroy .dialog }}]}
}
# Issue 2079.
startup_quiz::add status-line-follows-tab {
  type tf  kind shipped  topic {Status line}
  q   {The schematic window has one status line for all its tabs. When another tab
       comes in front (a click on the tab, Ctrl+Right, a new tab, the tab in front
       closed), the line shows that tab's own last line at once.}
  ok  true
  why {Since issue 2079. Each tab keeps a record of its own line, and the label is
       painted from the record of the tab that comes in front. Before, the label kept
       the line of the tab you left until the pointer moved in the sheet. A new tab that
       has said nothing yet shows an empty line.}
  proof {[P_has src/scheduler.c {void statusmsg_front_paint(void)}]
         && [P_order src/xinit.c {statusmsg_front_paint();} {statusmsg_owed_show();}]}
}
# Issues 2080 and 2081.
startup_quiz::add run-end-keeps-tab-in-view {
  type tf  kind myth  topic {The end of a run}
  q   {When an ASE-L run ends well while you work in another tab of the schematic
       window, the window turns to the design's tab by itself and the wire you were
       drawing is left behind in a tab that is no longer shown.}
  ok  false
  why {It was so until issue 2080. The end of a run refreshes the annotation on the
       design's sheet; that refresh visits the design's tab and now puts the tab you had
       in view back in front. The numbers on the design are the new ones when you go to
       its tab, and a wire or a move begun in the other tab is still in hand.}
  proof {[P_proc ::ase::ui::annot_front_back]
         && [P_body ::ase::ui::annot_refresh_after_run {ase::ui::annot_front_back $front $cur}]}
}
startup_quiz::add run-end-back-to-pointer-window {
  type tf  kind shipped  topic {The end of a run}
  q   {After a run that plots into the Waveforms window, with the pointer left resting
       in the sheet all the while, the status line of the schematic window follows the
       next move of the pointer.}
  ok  true
  why {Since issue 2081. The plot leaves the editor on the Waveforms window; after it
       the editor goes back to the sheet the pointer rests in, so its status line
       follows the pointer again. Before, the line stood still until the pointer left
       the sheet and came back. With the pointer in no sheet nothing is changed.}
  proof {[P_proc ::ase::ui::back_to_pointer_win]
         && [P_body ::ase::ui::run_finished {ase::ui::back_to_pointer_win}]
         && [P_body ::ase::ui::back_to_pointer_win {xschem callback_key_window $w}]}
}
startup_quiz::add run-key-keyboard-stays {
  type mc  kind howto  topic {The end of a run}
  q   {You press the run key (Ctrl+Alt+Shift+R) on the sheet and leave the pointer at
       rest, clear of where the Waveforms window stands. The Simulation Log window comes
       up; at the end of the run the plot comes forward. Where does the next key go?}
  a   {{To the sheet: the keyboard stays where it was}
       {To the Simulation Log window during the run, to the Waveforms window after it}
       {To the Command window}
       {Nowhere, until you click in a window}}
  ok  0
  why {Since issue 2121. Both windows come forward as before, and the keyboard is given
       back to where it was: the sheet after the run key, the ASE-L window after its own
       Netlist and Run. Before, the keys typed next were lost. Where the plot comes up
       over the pointer, the keys are the plot's: the pointer decides between the windows
       of xschem. A left or right click in a window that came forward keeps it there.}
  proof {[P_body ::ase::ui::run_started {ase::ui::kbd_back $kw2121 {} 0 0 [list $lw2121]}]
         && [P_body ::ase::ui::auto_plot_idle {ase::ui::kbd_back $kw2121 {} 0 0 [list [wviewer::window_for $key]]}]
         && [P_body ::ase::ui::kbd_back {[winfo toplevel $f] ni $from}]
         && [P_body ::ase::ui::kbd_back {ase::ui::kbd_went_there [winfo toplevel $f]}]
         && [P_body ::ase::ui::kbd_went_there {$kbdclick($w) >= $kbdsince}]
         && ![P_body ::ase::ui::plot_outputs {kbd_back}]}
}
startup_quiz::add ase-noise-run-plots-spectra {
  type mc  kind howto  topic {ASE-L analyses}
  q   {In ASE-L a noise analysis is ticked, and neither AC nor a transient. What does
       the plot of a finished run show in the Waveform Viewer?}
  a   {{The ticked rows that name a noise spectrum (onoise_spectrum, inoise_spectrum), on a logarithmic X}
       {Nothing: a noise analysis has only its totals, which read as Values}
       {The operating point, as one point on every strip}
       {The curves of the run before, drawn again from the new file}}
  ok  0
  why {Noise is shown where a row ticked Plot names a spectrum the result holds and none
       is drawn from S-parameters, AC or a transient: one strip in single plot mode, a strip
       each in multi. With no such row a DC sweep beside noise is drawn as before, and
       noise alone leaves the viewer as it was and says one sentence, as a transfer
       function alone does. The totals (onoise_total, inoise_total) read as Values.}
  proof {[ase::plot_sim_type [dict create simulator ngspice analyses {{type noise enabled 1} {type op enabled 1}}]] eq {noise}
         && [ase::plot_sim_type [dict create simulator ngspice analyses {{type noise enabled 1} {type ac enabled 1}}]] eq {ac}
         && [ase::plot_sim_type_reason [dict create simulator ngspice analyses {{type tf enabled 1}}]] eq {no-viewer-mapping}
         && [ase::plot_shown_type [dict create simulator ngspice analyses {{type noise enabled 1} {type dc enabled 1}} outputs {{name o expr out plot 1}}] {}] eq {dc}
         && [P_proc ::ase::ui::plot_shown]
         && [P_body ::ase::ui::plot_shown {lassign [ase::noise_plot_rows $st $raw] held absent n}]
         && [P_body ::ase::noise_plot_rows {set have [ase::noise_plot_vars $raw]}]
         && [P_body ::ase::noise_plot_vars {[calc::analysis_of_plot [lindex $p 0]] eq {noise}}]
         && [P_proc ::ase::ui::noplace_line]
         && [P_body ::ase::ui::auto_plot {set np2147 [ase::ui::noplace_line $st [ase::last_rawfile $key]]}]
         && [P_body ::ase::ui::plot_unknown_words {tick AC or a transient beside noise and run to plot the row}]}
}
startup_quiz::add ase-noise-direct-plot-of-a-net {
  type mc  kind howto  topic {ASE-L analyses}
  q   {The Waveform Viewer shows the spectra of a noise run of ASE-L. With Direct
       Plot you pick the net out on the sheet. What happens?}
  a   {{Nothing is drawn; the Command window says a noise result holds no nets, and how to see the net}
       {The net is drawn over the spectra, against frequency}
       {The viewer moves to the run's DC sweep by itself and draws the net there}
       {The spectra are taken out and the run is made again}}
  ok  0
  why {A noise result holds noise spectra and no nets or currents. The refusal says
       so and what to do: with a DC sweep ticked beside noise, untick the Plot of
       the spectrum rows and run; else tick AC or a transient and run; then make
       the Direct Plot again. With a saved result of another analysis selected in
       Results > Select the Direct Plot reads that analysis and draws the net.}
  proof {[P_proc ::ase::ui::dp_noise_words]
         && [P_proc ::ase::ui::dp_noise_look]
         && [P_body ::ase::ui::dp_finish {set nz2148 [ase::ui::dp_noise_words $key $pf $err $look2148]}]
         && [P_body ::ase::ui::dp_finish {if {$nt_ in $holds_ && ($sim_t ni $holds_ || $sim_t eq {noise})} { set sim_t $nt_ }}]
         && [P_body ::ase::ui::dp_noise_words {if {![string match {*is not in a noise result*} $w]} { return {} }}]
         && [P_body ::ase::ui::dp_noise_words {append w {; then make the Direct Plot again}}]
         && [P_body ::ase::ui::dp_noise_look {set own [list noise [lindex $r 3] dp]}]}
}
startup_quiz::add temp-typed-taken-at-run {
  type mc  kind howto  topic {ASE-L Run and the sheet}
  q   {You type a new figure into the ASE-L window's Temp field, press no Return, and
       start a run with the strip's button `N&>`. At which temperature is the run made?}
  a   {{At the figure you typed: it is taken when the run is started}
       {At the old figure; the new one is taken when the run ends}
       {At 27, whatever the field says}
       {No run starts until you press Return}}
  ok  0
  why {Since issue 2121. Every door that starts a run of the session (Netlist and Run,
       Run, the run key, Run Campaign, Re-run Point) takes the field's text first, as
       leaving the field does: the deck and the window say one figure. Before, the deck
       had the old figure and the window showed the new one a moment later. A text that
       is no number is refused with its line; the run is made at the figure shown.}
  proof {[P_proc ::ase::ui::temp_take]
         && [P_body ::ase::ui::temp_take {ase::ui::temp_commit $key}]
         && [P_body ::ase::ui::do_run {ase::ui::temp_take $key}]
         && [P_body ::ase::ui::do_run_existing {ase::ui::temp_take $key}]
         && [P_body ::ase::ui::camp_run {ase::ui::temp_take $key}]
         && [P_body ::ase::ui::campres_rerun {ase::ui::temp_take $key}]}
}
# Issues 2122 to 2125.
startup_quiz::add run-from-ase-windows-stay {
  type mc  kind howto  topic {A run from the ASE-L window}
  q   {A loaded state has brought the Waveforms window up. You click the ASE-L window
       and pick Simulation > Netlist and Run. What happens to the schematic window?}
  a   {{It stays where it is: the ASE-L window stays in front of it and keeps the keyboard}
       {It comes in front of the ASE-L window and takes the keyboard}
       {It is minimized until the run ends}
       {It is closed and opened again}}
  ok  0
  why {Since issue 2122. The netlist is still made from the schematic window, which
       becomes the editor's current one, but a window that is on the screen is no longer
       raised or given the keyboard, as long as all sheets stand in one window (with
       separate windows or a tab taken out into its own window the design's window still
       comes in front). The same holds for Run Campaign and Re-run Point.}
  proof {[P_body ::ase::ui::do_run {ase::ui::route_design $key stay}]
         && [P_body ::ase::ui::route_design {if {$how eq {stay} && [ase::ui::sheets_in_more_than_one_window]} { set how ifhidden }}]
         && [P_body ::ase::ui::sheets_in_more_than_one_window {if {$tok ne {}} { continue }}]
         && [P_body ::ase::ui::camp_run {ase::ui::route_design $key stay}]
         && [P_body ::ase::ui::campres_rerun {ase::ui::route_design $key stay}]
         && [P_body ::ase::ui::raise_window_entry {if {$raise_mode eq {stay} && $vis} { return 1 }}]}
}
# Issues 2194, 2213 and 2214.
startup_quiz::add ase-run-entries-log-line {
  type mc  kind howto  topic {A run from the ASE-L window}
  q   {While a simulation runs you pick Simulation > Netlist and Run in the ASE-L window
       again, and it is refused. What does the session log hold for that pick?}
  a   {{A comment, `# refused: ase::ui::do_run <session>`: a replay starts no run there}
       {The live line `ase::ui::do_run <session>`: a replay starts a run there}
       {Nothing at all}
       {The refusal's sentence, as a line that a replay runs}}
  ok  0
  why {Since issue 2194 the run entries of the ASE-L window (Netlist and Run, Run, the
       strip's N&> and >) write their line by the run key's rule: a live line that names
       the session when the simulator was started, a comment when the press was refused.
       Given again, the live line starts nothing either (issue 2257): it says one
       sentence, and the run is yours to press.}
  proof {[P_proc ::ase::ui::run_entry_logged]
         && [P_body ::ase::ui::do_run {ase::ui::run_entry_logged 1 do_run $key}]
         && [P_body ::ase::ui::do_run_existing {ase::ui::run_entry_logged 1 do_run_existing $key}]
         && [P_body ::ase::ui::run_entry_logged {ase::ui::run_line_logged $took $line $key}]
         && [P_body ::ase::ui::do_run {ase::ui::replay_run_held $key {Netlist and Run}}]}
}
# Issues 2257 and 2258.
startup_quiz::add ase-load-state-line-in-session-log {
  type mc  kind howto  topic {ASE-L in the session log}
  q   {In the ASE-L window you pick Session > Load State, choose a state and press OK.
       What does the session log hold for it?}
  a   {{One line, written at OK: `ase::ui::load_state_replay <session> <state file>`}
       {The line of the pick, `ase::ui::load_state_dialog <session>`: a replay opens the
        browser and leaves it open}
       {Two lines, the pick's and the load's}
       {Nothing: a replay never loads a state}}
  ok  0
  why {Since issue 2257 the pick of Session > Load State and of Setup > Run Directory...
       writes no line; what you answered does: the state's file at OK (also at the OK of
       'Discard unsaved edits ...?'), the folder at OK on another folder. Cancel writes
       nothing. Given again with Tools > Replay action log..., the line loads that state
       with no dialog; where the file is not there the replay stops at that line and says
       so.}
  proof {[P_proc ::ase::ui::load_state_replay]
         && [P_body ::ase::ui::load_state_answered {ase::ui::answer_logged [list ase::ui::load_state_replay $key [file normalize $path]]}]
         && [P_body ::ase::ui::load_state_dialog {ase::ui::menu_opening_unlogged [list ase::ui::load_state_dialog $key]}]
         && [P_body ::ase::ui::rundir_dialog {ase::ui::menu_opening_unlogged [list ase::ui::rundir_dialog $key]}]
         && [P_body ::ase::ui::load_state_replay {Put it back and give the log again in a fresh xschem.}]}
}
startup_quiz::add ase-launched-session-kept-state-replays {
  type tf  kind myth  topic {ASE-L in the session log}
  q   {You start ASE-L with Tools > Launch ASE-L, set the bench up and keep it with
       Session > Save State. Given again from the session log, the session is left named
       (unsaved), with none of that setup.}
  ok  false
  why {Not since issue 2258. The first Save State of such a session writes a line that
       names its state file, `ase::ui::state_kept_replay ...`. A replay reads that file
       into the session (it writes no state file), and the session carries the state's
       name. The session's runs are not started again (issue 2257).}
  proof {[P_proc ::ase::ui::state_kept_replay]
         && [P_body ::ase::ui::do_save_state_as {ase::ui::answer_logged [list ase::ui::state_kept_replay $key [file normalize $target] $l $c $v]}]
         && [P_body ::ase::ui::state_kept_replay {ase::session_adopt $key $path}]}
}
# Issue 2257: a replayed log starts no simulation
# of an ASE-L session and writes no netlist for one.
startup_quiz::add ase-replay-starts-no-simulation {
  type tf  kind myth  topic {ASE-L in the session log}
  q   {A session log holds Load State and two runs of an ASE-L session. Given again with
       Tools > Replay action log... in a fresh xschem, both simulations are started
       again, one after the other.}
  ok  false
  why {A replayed log starts no simulation of an ASE-L session, stops none and writes
       no netlist for one (issue 2257): the log does not hold all a run was made of, and
       a run of the replay would write over your results. Each such line says one
       sentence in the ASE-L window's status bar and the Command window. The state is
       loaded and the run directory set. Press Simulation > Netlist and Run to run.}
  proof {[P_proc ::ase::ui::replay_run_held]
         && [P_body ::ase::ui::do_run {ase::ui::replay_run_held $key {Netlist and Run}}]
         && [P_body ::ase::ui::do_run_existing {ase::ui::replay_run_held $key {Run}}]
         && [P_body ::ase::ui::replay_run_held {a replay starts no simulation}]
         && [P_body ::ase::ui::do_stop {a replay stops no simulation}]
         && [P_body ::ase::ui::do_netlist_recreate {a replay writes no netlist}]
         && [P_proc ::ase::ui::unsaved_session_did]
         && [P_body ::ase::ui::replay_setup_held {a replay changes no setup under a run}]}
}
startup_quiz::add ase-results-save-line-in-session-log {
  type mc  kind howto  topic {ASE-L in the session log}
  q   {In the ASE-L window you pick Results > Save..., type a name and press OK. The
       session's log is given again later, with the saved result of that name still on
       the disk. What does the replay do at that line?}
  a   {{It writes nothing: one sentence says a saved result of that name is there}
       {It writes the results in view over the saved result}
       {It opens the Save dialog and leaves it open}
       {It stops with an error}}
  ok  0
  why {Since issue 2257 the pick of Results > Save... and of Results > Select... writes
       no line; the save that was done does, with its name, Directory, comment and the
       results file it copied. Given again, the line saves only the same results under
       a name that is free; it never writes over a saved result. The line holds the
       Directory as a whole path.}
  proof {[P_proc ::ase::ui::rsave_replay]
         && [P_body ::ase::ui::rsave_ok {ase::ui::answer_logged [list ase::ui::rsave_replay $key $name $ldir $src [split $comment \n]]}]
         && [P_body ::ase::ui::rsave_dialog {ase::ui::menu_opening_unlogged [list ase::ui::rsave_dialog $key]}]
         && [P_body ::ase::ui::rsel_dialog {ase::ui::menu_opening_unlogged [list ase::ui::rsel_dialog $key]}]
         && [P_body ::ase::ui::rsave_replay {a replay writes over none}]}
}
startup_quiz::add ase-recreate-export-windows-stay {
  type tf  kind myth  topic {A run from the ASE-L window}
  q   {With all sheets in one window and the schematic window on the screen, Simulation >
       Netlist > Recreate picked in the ASE-L window brings the schematic window in front
       of the ASE-L window and gives it the keyboard.}
  ok  false
  why {Not since issue 2213. Recreate and Tools > Export for Optimizer leave the windows as
       a run does: the netlist is still made from the schematic window, which becomes the
       editor's current one, but it is not raised and the keyboard stays in the ASE-L
       window. A schematic window that is minimized is still put back on the screen.}
  proof {[P_body ::ase::ui::do_netlist_recreate {if {![ase::ui::route_design $key stay]} { ase::ui::run_entry_logged 0 do_netlist_recreate $key ; return {} }}]
         && [P_body ::ase::ui::optexport {if {![ase::ui::route_design $key stay]} { ase::ui::entry_own $key $tok ; return }}]}
}
startup_quiz::add ase-transient-in-pieces-that-fails {
  type mc  kind howto  topic {A run from the ASE-L window}
  q   {A transient of 200,000 points is run in pieces with a checkpoint between them, and
       the simulator gives up in a later piece (timestep too small). What does ASE-L show?}
  a   {{Status: Error in the session window; the simulator's own line that says why in the Command window}
       {Status: Ready, with the short transient plotted as a finished one}
       {Status: Ready, and a caution that the plot is short}
       {It starts the transient again from the last checkpoint}}
  ok  0
  why {Since issue 2353. Stock ngspice says nothing of a piece it gave up, so its deck
       compares the time the transient reached with its stop time and fails a run that fell
       short, with every point written to the checkpoint file; a build that states its
       features fails it by its own status. The Command window says where the transient
       ended and quotes the simulator's line. A bench with autostop or a stop line has no
       such test.}
  proof {[P_proc ::ase::backend::ngspice::ckpt_end_test]
         && [P_proc ::ase::backend::ngspice::ckpt_ends_itself]
         && [P_body ::ase::backend::ngspice::render_deck {foreach _cke [ckpt_end_test $a $ckplan $state $netlist_text $lines}]
         && [P_body ::ase::backend::ngspice::ckpt_end_test {echo [ase::ckpt_marker short]}]
         && [P_body ::ase::ckpt_report {its transient ended at}]
         && [P_body ::ase::backend::ngspice::run_error_line {doAnalyses: pause requested}]}
}
startup_quiz::add ase-noise-under-klu-caution {
  type mc  kind howto  topic {ASE-L Choose Analyses}
  q   {A bench has klu among its simulator options and a noise analysis ticked. What does
       Netlist and Run do?}
  a   {{It runs, after one line of caution in the Command window}
       {It is refused before the simulator starts}
       {It switches to the sparse solver for the noise analysis}
       {It leaves the noise analysis out of the deck}}
  ok  0
  why {Since issue 2214. Stock ngspice 45.2 refuses a noise analysis under the KLU solver;
       a newer build runs it. ASE-L no longer refuses the run for every simulator: it says
       one line that is true of both, and if the run fails at the noise analysis you
       select the sparse solver. Pole-zero under KLU is still refused: both refuse it.}
  proof {[P_has src/ase.tcl {"stock ngspice 45.2 refuses a noise analysis under the KLU solver; ASE-L does not hold the run back for it"}]
         && [P_has src/ase.tcl {"if the run fails at the noise analysis, select the `sparse` solver"}]
         && [P_has src/ase.tcl {"ngspice does not support pole-zero analysis under the KLU solver"}]}
}
startup_quiz::add ciw-names-waveforms-window {
  type mc  kind howto  topic {The end of a run}
  q   {The Waveforms window becomes the active one, as after a run's plot, and the
       Command window says `window 5 activated:`. Which name follows?}
  a   {{The window's own title, `Waveforms` with the cell and the state}
       {`untitled.sch`}
       {The name of the bench's schematic}
       {None: the line ends at the colon}}
  ok  0
  why {Since issue 2123. The Waveforms window is an editor window with a sheet of no
       name, so the line used to read `untitled.sch`, a sheet nobody made. It is now
       named as its title names it, at every door that makes the window the active one.}
  proof {[P_body ::notify_window_active {set name [wviewer::title_for $tok]}]
         && [P_body ::notify_window_active {wviewer::token_for_canvas [xschem get current_win_path]}]
         && [P_body ::wviewer::open {set ::wviewer::making [list $token $before]}]}
}
startup_quiz::add ase-run-then-viewer-key-no-click {
  type mc  kind howto  topic {The end of a run}
  q   {You press N&> in the ASE-L window; the run ends and its plot is in the Waveforms
       window. You take the pointer onto the plot and, without clicking, press Ctrl+G.
       What happens?}
  a   {{The grid of the Waveforms window is switched: the key is handed on to the viewer under the pointer}
       {Nothing: the keyboard is still on the ASE-L window, so the key is lost}
       {The keyboard moves to the Waveforms window, and the next press switches the grid}
       {The ASE-L window comes in front}}
  ok  0
  why {Since issue 2220. A run started in the ASE-L window leaves the keyboard there, and
       the ASE-L window now hands a key on to the Waveforms window the pointer rests in, as
       the schematic window does: u, f, Ctrl+G, Alt+Shift+D answer with no click. The
       keyboard is not moved, and a key typed into the Temp entry or a pane stays there.}
  proof {[P_proc ::ase::ui::viewer_keys]
         && [P_body ::ase::ui::viewer_keys {wviewer::key_door_attach $top}]
         && [P_body ::ase::ui::build {ase::ui::viewer_keys $top}]}
}

startup_quiz::add run-key-says-when-busy {
  type mc  kind howto  topic {Run key on the sheet}
  q   {A campaign is under way and you press the run key (Ctrl+Alt+Shift+R) on the
       sheet. What answers the key?}
  a   {{The campaign's sentence, in the Command window and over the ASE-L status bar, as for the menu entry}
       {Nothing: the key is passed over while the editor is busy}
       {A second run starts beside the campaign}
       {The campaign is stopped}}
  ok  0
  why {Since issue 2124. The key says the sentence of the state it is pressed in: the
       editor busy, a campaign under way, a point being run again. Until then only Tools >
       Netlist and Run (ASE-L) said it, and the key did nothing without a word. The
       keyboard stays on the sheet, and a key that is held down says its sentence once.}
  proof {[P_has src/callback.c {static int key_chord_answers_busy(int code, int mods, int ctx)}]
         && [P_has src/callback.c {!(key_chord_carries_run((int)key, kmods) &&}]
         && [P_body ::ase::ui::run_for_current {if {$now - $last < 1000}}]}
}
startup_quiz::add run-key-refused-log-comment {
  type mc  kind howto  topic {Run key on the sheet}
  q   {You press the run key while a run is under way, and the press is refused. What
       does the session log hold for that press?}
  a   {{A comment, `# refused: ase::ui::run_for_current`: a replay starts no run there}
       {The live line `ase::ui::run_for_current`: a replay starts a run there}
       {Nothing at all}
       {The line `xschem netlist`}}
  ok  0
  why {Since issue 2125. The line is live only when the press starts the session's run (it
       then names the session, issue 2194); a refused press, of the key or of Tools >
       Netlist and Run (ASE-L), is a comment. Before, every press was a live line, and
       Tools > Replay action log... started a run where the session had refused one. A log
       written before replays as it did.}
  proof {[P_body ::ase::ui::run_for_current {xschem log_action -nothing}]
         && [P_body ::ase::ui::run_key_logged {xschem log_action -noecho "# refused: $line"}]
         && [P_body ::ase::ui::run_for_window {if {$took && $mine ne {}} { set mine [list ase::ui::do_run $key] }}]
         && [P_body ::ase::ui::run_for_window {ase::ui::run_line_logged $took $mine $key}]}
}
# Issues 2013, 2014, 2015.
startup_quiz::add run-key-refused-minimized-ciw {
  type mc  kind howto  topic {Run key on the sheet}
  q   {The ASE-L window is minimized. You press the run key (Ctrl+Alt+Shift+R) on the
       sheet and the run is refused. What answers the key on the screen?}
  a   {{The Command window comes in front of the sheet, with the sentence}
       {The ASE-L window opens again by itself}
       {A box with an OK button}
       {Nothing: the sentence waits in the minimized window}}
  ok  0
  why {The refusal is said in the Command window, and that window comes forward, as it
       does for this key while a run is under way. The keyboard stays on the sheet, so
       the key pressed again is answered again. The ASE-L window stays minimized, as you
       left it; when you bring it back the sentence stands over its status bar. With the
       ASE-L window in view it is that window that comes over the sheet, as before.}
  proof {[P_proc ::ase::ui::refusal_ciw_front]
         && [P_body ::ase::ui::door_refused {ase::ui::refusal_ciw_front $key}]
         && [P_body ::ase::ui::kept_refusal {ase::ui::refusal_ciw_front $key}]
         && [P_body ::ase::ui::refusal_ciw_front {ase::ui::ciw_front}]
         && [P_body ::ase::ui::ciw_front {ase::run_ciw_raise}]
         && [P_body ::ase::ui::ciw_front {ase::ui::ciw_raise_plain $kw}]
         && [P_body ::ase::ui::ciw_front {ase::ui::kbd_back $kw}]
         && [P_body ::ase::ui::kbd_back {focus -force $kw}]
         && [P_body ::ase::ui::refusal_ciw_front {$st ne {iconic}}]
         && [P_body ::ase::ui::refusal_ciw_front {$runfrom ne {sheet}}]
         && ![P_body ::ase::ui::refusal_ciw_front {deiconify}]}
}
startup_quiz::add stopped-log-names-the-door {
  type tf  kind myth  topic {Stopping a run}
  q   {A run ended with 'Stop it and close', in the box File > Quit Xschem shows while a
       simulation runs, closes its Simulation Log window with a line that says it was
       ended with Simulation > Stop.}
  ok  false
  why {The window's last line names the door that was used: Simulation > Stop, or Stop it
       and close at File > Quit Xschem, or Stop it and close at the main window's close
       button. You can read it when the quit is then cancelled at the question
       about unsaved changes. The log file ends with === stopped after ... s === in all
       three cases; a run that failed or was killed from outside is not called stopped.}
  proof {[ase::ui::lbl_run_stopped_log quit] eq {=== stopped: this run was ended with Stop it and close, at File > Quit Xschem ===}
         && [ase::ui::lbl_run_stopped_log close] eq {=== stopped: this run was ended with Stop it and close, at the close button ===}
         && [P_proc ::ase::run_stop_how]
         && [P_body ::ase::ui::runquit_answer {::ase::run_stop_mark $id $by}]
         && [P_body ::ase::ui::do_stop {::ase::run_stop_mark $id $stopby}]
         && [P_body ::ase::ui::run_finished {ase::ui::lbl_run_stopped_log $_how}]
         && [string match {=== stopped after * s ===*} [string trim [ase::run_log_footer {} 1 1]]]}
}
startup_quiz::add delete-result-already-gone {
  type mc  kind howto  topic {ASE-L saved results}
  q   {In Results > Delete... you select a saved result that another ASE-L window has just
       deleted, and press Delete. What does the dialog say?}
  a   {{That the result is already gone, and that nothing was deleted now}
       {That it exists and is not a saved result}
       {Delete failed, press Delete again}
       {Deleted 1 saved result}}
  ok  0
  why {The list was filled before the other window removed the result. The line says it
       is already gone; the row leaves the list and nothing stays selected. A folder that
       is still there but is no saved result any more (its description file is missing)
       is said as before: it exists and is not a saved result.}
  proof {[P_proc ::ase::saved_gone]
         && [P_body ::ase::saved_unlisted_why {ase::saved_gone $key $name $root}]
         && [P_body ::ase::saved_delete {ase::saved_unlisted_why $key $n $root $listed}]
         && [P_body ::ase::ui::rdel_go {ase::saved_delete $key $names $dir 1}]
         && [ase::ui::lbl_rdel_gone fourth] eq {fourth is already gone: it was removed somewhere else after this list was filled, and nothing was deleted now.}
         && [ase::ui::lbl_rsave_notsaved x] eq {x exists and is not a saved result.}}
}
# Issues 2068, 2069, 2070.
startup_quiz::add run-key-during-run-keyboard-stays {
  type mc  kind howto  topic {Run key on the sheet}
  q   {A run is under way and you press the run key (Ctrl+Alt+Shift+R) on the sheet once
       more. The key is refused. Where is the keyboard afterwards?}
  a   {{On the sheet: the Command window comes forward with the sentence and leaves the keyboard where it was}
       {On the Command window, so the next key is typed there}
       {On the Simulation Log window}
       {On the ASE-L window}}
  ok  0
  why {The Command window comes in front of the sheet and says that a simulation is
       already running, with the way to stop it. The keyboard stays on the sheet, so the
       next key you press there is taken by the sheet. Where the window has to be shown
       anew (you closed or minimized it), the keyboard is given back a moment later.
       Other entries refused during a run bring the Command window forward the same way.}
  proof {[P_proc ::ase::ui::ciw_front]
         && [P_body ::ase::run_refuse {::ase::ui::ciw_front}]
         && [P_body ::ase::ui::ciw_front {ase::ui::ciw_raise_plain $kw}]
         && [P_body ::ase::ui::ciw_front {ase::ui::kbd_back $kw}]
         && ![P_body ::ase::ui::do_netlist_recreate {ase::run_ciw_raise}]
         && [P_bind key 82 ctrl+alt canvas ase.netlist_and_run]}
}
startup_quiz::add run-key-editor-busy-ciw-front {
  type tf  kind myth  topic {Run key on the sheet}
  q   {When Tools > Netlist and Run (ASE-L) of a schematic window is asked while the editor
       is in the middle of something, the sentence 'the editor is busy' is said in the
       Command window only, which stays under the sheet.}
  ok  false
  why {The sentence is said in the Command window, and that window comes in front of
       the sheet, so the entry is answered on the screen. The keyboard stays on the
       sheet: when the editor is idle again, press the run key again, as the sentence
       says. While a box that asks something holds the pointer and the keys, nothing is
       brought forward.}
  proof {[P_body ::ase::ui::run_for_window {the editor is busy; Netlist and Run was not}]
         && [P_body ::ase::ui::run_for_window {catch {ase::ui::ciw_front}}]
         && [P_body ::ase::ui::ciw_front {grab current}]}
}
# The join of issues 2068 and 2079 (the tenth round): the entry with tabs.
startup_quiz::add run-entry-with-tabs-asks-tab-in-front {
  type tf  kind myth  topic {Run key on the sheet}
  q   {The schematic window has two tabs and the second one is in front. Tools > Netlist
       and Run (ASE-L) chosen there runs the bench of the window's first tab.}
  ok  false
  why {The entry is asked of the tab in front, as the run key is: the session of the
       sheet that tab shows is run, or the Command window says that the sheet has no
       session. The tab in view stays in view. Tools > Show in Signal Browser follows
       the same rule.}
  proof {[P_proc ::ase::menu_win]
         && [P_body ::ase::menu_win {xschem get drw_front_win}]
         && [P_body ::ase::ui::run_for_current {set win [ase::menu_win $win]}]
         && [P_body ::ase::show_in_browser_for_current {set win [ase::menu_win $win]}]}
}
startup_quiz::add results-delete-box-over-dialog {
  type mc  kind howto  topic {ASE-L saved results}
  q   {In Results > Delete... you select the row r10a and press Delete. Where does the
       box 'Delete r10a?' come up?}
  a   {{Over the Delete Results dialog, centred on it and kept inside the screen}
       {Where the window manager puts it, often a corner of the screen}
       {At the pointer}
       {Over the schematic window}}
  ok  0
  why {The question comes up on its dialog and stays above it, with the keyboard on
       Cancel. Cancel, Escape, the close button and Return there delete nothing. The box goes away with its dialog. 'exists. Overwrite?' of Results >
       Save... comes up over the Save dialog the same way. With another name typed in
       the dialog, its OK writes over nothing: it asks about that name if it
       exists, and saves if it is new.}
  proof {[P_proc ::ase::ui::confirm_over]
         && [P_body ::ase::ui::confirm {ase::ui::confirm_over $key $w $over}]
         && [P_body ::ase::ui::confirm_over {wm transient $w $over}]
         && [P_body ::ase::ui::confirm {bind $w.btns.cancel <Return>}]
         && [P_body ::ase::ui::rsave_ok {ase::ui::rsave_ok $key 1 $name $dir}]
         && [P_body ::ase::ui::rsave_ok {$name ne $asked || $dir ne $askdir}]
         && [P_body ::ase::ui::rdel_delete {ase::ui::rdel_win $key}]
         && [P_body ::ase::ui::confirm_over {ase::ui::confirm_drop $over $w %W}]
         && [P_body ::ase::ui::confirm_over {wm geometry $w +$x+$y}]
         && [ase::ui::lbl_rdel_confirm {r10a}] eq {Delete r10a?}}
}
# -------------------------------------------------------------------- ASE-L boxes
startup_quiz::add delete-box-names-what-it-deletes {
  type mc  kind howto  topic {ASE-L boxes}
  q   {In Results > Delete... you select five saved results and press Delete. What does
       the box ask?}
  a   {{The count and the first three names: 'Delete 5 saved results: a, b, c and 2 more?'}
       {'Delete 5 saved results?', with no name}
       {Five boxes, one for each result}
       {Nothing: several results are deleted without a question}}
  ok  0
  why {The box names what its OK deletes. One result is named alone ('Delete r10a?');
       several get the count and the first three names. OK deletes the results the box
       named, also when you click another row in the dialog under it meanwhile.}
  proof {[P_body ::ase::ui::rdel_delete {[ase::ui::lbl_rdel_confirm $names]}]
         && [ase::ui::lbl_rdel_confirm {a b c d e}] eq {Delete 5 saved results: a, b, c and 2 more?}
         && [ase::ui::lbl_rdel_confirm {r10a}] eq {Delete r10a?}}
}
startup_quiz::add results-boxes-start-on-cancel {
  type tf  kind myth  topic {ASE-L boxes}
  q   {In Results > Save... of ASE-L, a name that exists typed in Save As, Return, and
       Return once more writes over the saved result.}
  ok  false
  why {The first Return raises 'exists. Overwrite?' with the keyboard on Cancel, so the
       second Return cancels and nothing is written. The box of Results > Delete...
       starts on Cancel too: Return right after Delete deletes nothing. OK is one click
       away, or one Tab and then Return or the space bar.}
  proof {[P_body ::ase::ui::rsave_ok {ase::ui::confirm_safe_default $cw}]
         && [P_body ::ase::ui::rdel_delete {ase::ui::confirm_safe_default $cw}]
         && [P_body ::ase::ui::confirm_safe_default {focus $w.btns.cancel}]}
}
startup_quiz::add state-boxes-over-their-window {
  type mc  kind howto  topic {ASE-L boxes}
  q   {Session > Load State on an ASE-L session with unsaved changes asks 'Discard unsaved
       edits of this session and load ...?'. Where does that box come up?}
  a   {{Over the session window, centred on it and kept inside the screen}
       {Where the window manager puts it, often a corner of the screen}
       {Over the schematic window}
       {Over the Load State browser, which stays open under it}}
  ok  0
  why {The browser has closed by then, so the box stands on the session window and stays
       above it. The overwrite question of Session > Save State comes up over the Save
       State dialog the same way. Both are kept whole inside the screen, as the box of
       Results > Delete... is, and come up in front of the other windows.}
  proof {[P_body ::ase::ui::load_state_ok {set over [dict get $wins $key]}]
         && [P_body ::ase::ui::load_state_ok {[list ase::ui::load_state_answered $key $path] $over}]
         && [P_body ::ase::ui::confirm_over {catch {raise $w}}]
         && [P_body ::ase::ui::save_state_ok {[ase::ui::lbl_overwrite_state $l $c $v] $go $w]}]
         && [P_body ::ase::ui::save_state_ok {[ase::ui::lbl_overwrite_readonly $l $c $v] $go $w]}]}
}
startup_quiz::add saved-results-folder-unreadable {
  type tf  kind shipped  topic {ASE-L saved results}
  q   {When the folder of the saved results cannot be read, Results > Delete... still opens:
       its list is empty and its line names the folder and says to make it readable and
       choose the entry again.}
  ok  true
  why {The three Results dialogs each say one sentence instead of an error box. Select...
       lists Last run alone, Delete... lists nothing, and Save... refuses at OK and writes
       nothing, because whether the name is taken there cannot be known. Make the folder
       readable (or, for Save..., name another Directory) and do what the sentence says:
       the list, or the save, is back.}
  proof {[P_proc ::ase::saved_unreadable]
         && [P_body ::ase::ui::rdel_fill {ase::ui::saved_unreadable_say $key rdel}]
         && [P_body ::ase::ui::rsel_fill {ase::ui::saved_unreadable_say $key rsel}]
         && [P_body ::ase::saved_save_body {ase::saved_say rsave_unreadable $root}]
         && [ase::ui::lbl_saved_unreadable /x rdel] eq "The folder of the saved results, /x, cannot be read, so its saved results are not listed: make that folder readable, then choose Results > [ase::ui::lbl_rdel_menu] again."
         && [ase::ui::lbl_rsave_unreadable /x] eq {The folder of the saved results, /x, cannot be read, so nothing can be saved there: make that folder readable, or name another Directory, then press OK.}}
}
# Issue 1964.
startup_quiz::add run-stopped-reads-stopped {
  type mc  kind howto  topic {Stopping a run}
  q   {You end an ordinary ASE-L run with Simulation > Stop. What does the session
       window read afterwards?}
  a   {{Status: Stopped, on the panel's own colour}
       {Status: Error, on red}
       {Status: Ready, on green}
       {Status: Running, until the next run}}
  ok  0
  why {A run you stopped is stopped, not failed. The Simulation Log closes with a line
       that says so, the log file ends with === stopped after ... s ===, and the
       Command window says simulation stopped with no first error line of the simulator
       that was ended. A run that failed by itself still reads Status: Error on red.}
  proof {[P_proc ::ase::run_stop_mark] && [P_proc ::ase::run_stop_take]
         && [P_body ::ase::ui::do_stop {::ase::run_stop_mark $id}]
         && [P_body ::ase::ui::set_status {set txt Stopped}]
         && [P_body ::ase::ui::run_finished {ase::ui::set_status $key stopped}]
         && [P_body ::ase::run_done {ase::run_stop_take $logpath $meta}]
         && [string match {=== stopped after * s ===*} [string trim [ase::run_log_footer {} 1 1]]]
         && [ase::ui::lbl_run_stopped_log] eq {=== stopped: this run was ended with Simulation > Stop ===}}
}
startup_quiz::add exit-ends-point-simulator {
  type tf  kind shipped  topic {Stopping a run}
  q   {When a script ends xschem (xschem exit closewindow force, or exit) while a point
       of an ASE-L campaign is being simulated, that point's simulator is ended too.}
  ok  true
  why {At such an end the simulator of the point under way is ended as Stop ends it, the
       point's log closes with stopped and the index file names the point as stopped.
       When xschem is ended with kill, or its terminal is closed, the point's simulator
       is ended too and nothing more is written. Nothing can be done after kill -9.}
  proof {[P_proc ::ase::campaign_end_at_exit]
         && [P_has src/xinit.c {::ase::campaign_end_at_exit}]
         && [P_has src/main.c {waitpid(p, &st, WNOHANG) == 0}]
         && [P_has src/main.c {signal(SIGHUP, hup_handler)}]
         && [P_body ::ase::campaign_live_point {exit_kill_add $id}]
         && [P_body ::execute_fileevent {exit_kill_forget $id}]
         && [P_body ::ase::campaign_end_at_exit {ase::campaign_stop_note}]}
}

# Issue 1929. A myth, so the answer is false (row A11 of test_startup_quiz).
startup_quiz::add campaign-relative-include {
  type tf  kind myth  topic {ASE-L campaigns}
  q   {Each point of an ASE-L campaign runs in a folder of its own, so a netlist line such
       as .include par.cir fails there unless par.cir is named by its full path.}
  ok  false
  why {The point's simulator is told where the bench's run directory is (for ngspice the
       variable NGSPICE_INPUT_DIR, set for that process only), so a relative .include,
       .lib or Includes row is found there as in an ordinary run; a file of the same name
       in the point's own folder wins. When a run fails, the Command window quotes the
       simulator's first error line above the line that names the log.}
  proof {[P_proc ::ase::run_env] && [P_proc ::ase::campaign_bench_dir]
         && [P_body ::ase::run_deck {ase::run_env_set $runenv}]
         && [P_body ::ase::backend::ngspice::run_env_var {NGSPICE_INPUT_DIR}]
         && [P_body ::ase::backend::ngspice::run_env {run_env_var}]
         && [P_body ::ase::run_done {ase::run_first_error}]
         && [ase::run_input_dirs {rundir /b/campaign/shard-0001 sweep {point 27}}] eq {/b}
         && [ase::run_input_dirs {rundir /b}] eq {}
         && [ase::lbl_run_first_error x] eq {ase: the simulator's first error line: x}}
}

# Issue 1920, the close pass. A myth, so the answer is false: row A11 of
# test_startup_quiz wants a third of the true/false questions to be false.
startup_quiz::add run-default-seed {
  type tf  kind myth  topic {ASE-L run checks}
  q   {With no seed set anywhere, an ordinary ASE-L run draws RTS noise and random sources
       afresh every time, so two runs of the same bench differ.}
  ok  false
  why {ASE-L adds ".options seed=1" to the deck of a run whose bench sets no seed, so they
       repeat exactly, and the line under the Tran form's noise table says so. Set seed in
       Simulation > Options... to choose another; with seed set to random there they are
       drawn afresh on every run, and the line says that instead. The points of a campaign
       carry the campaign's Seed, or this one counted on from point to point.}
  proof {[P_proc ::ase::seed_source] && [P_body ::ase::seed_source {ase::run_seed_line}]
         && [P_body ::ase::stimuli_seed_report {ase::seed_source}]
         && [P_body ::ase::backend::ngspice::noise_seed_sentences {exactly under the seed ASE-L adds to the deck}]
         && [P_body ::ase::backend::ngspice::noise_seed_sentences {drawn afresh on every run}]
         && [ase::run_seed_default] == 1
         && [P_has src/ase_window.tcl {ase::stimuli_seed_report $sim $st $row $nlt}]}
}

# ------------------------------------------------------------------ sky130 symbols
startup_quiz::add sky-pin-voltages {
  type tf  kind shipped  topic {sky130 symbols}
  q   {On the sky130 FET symbols, node-voltage annotation shows the voltage right at the
       drain, gate and source pins.}
  ok  true
  why {After an operating-point run, turn the node voltages on (Alt+6 in the Cadence
       profile, or ASE-L: Results > Annotate > DC Node Voltages).}
  only  {[llength [info commands ::sky130_fet_drc]] > 0}
  proof {[P_has sky130A/xschem_libs/sky130_fd_pr/nfet_01v8/symbol/nfet_01v8.sym {T {@#D:spice_get_voltage}}]
         && [P_has sky130A/xschem_libs/sky130_fd_pr/nfet_01v8/symbol/nfet_01v8.sym {T {@#G:spice_get_voltage}}]
         && [P_has sky130A/xschem_libs/sky130_fd_pr/nfet_01v8/symbol/nfet_01v8.sym {T {@#S:spice_get_voltage}}]
         && [P_has sky130A/xschem_libs/sky130_fd_pr/sky130_limits.tcl {proc sky130_fet_drc}]}
}
startup_quiz::add sky-res-series {
  type tf  kind shipped  topic {sky130 symbols}
  q   {A sky130 resistor can be drawn once and netlisted as several resistors in series, by
       setting its ns property.}
  ok  true
  why {ns is 1 by default. With ns greater than 1 the one symbol netlists as a chain of
       that many segments.}
  only  {[llength [info commands ::sky130_fet_drc]] > 0}
  proof {[P_has sky130A/xschem_libs/sky130_fd_pr/res_high_po/symbol/res_high_po.sym {ns=@ns}]
         && [P_has sky130A/xschem_libs/sky130_fd_pr/res_high_po/symbol/res_high_po.sym sky130_res_series]}
}
startup_quiz::add sky-res-count-ceiling {
  type tf  kind myth  topic {sky130 symbols}
  q   {A sky130 resistor's ns takes any whole number: set ns to 100000 in the property
       form and the netlist writes a hundred thousand segments.}
  ok  false
  why {The limits table gives the count a ceiling of 1000: a count typed too large by a
       slip made a netlist that did not end. A count above it is set to 1000, in the
       property form (q) and by xschem setprop, with one sentence: ns=100000 must be a
       whole number from 1 to 1000; ns set to 1000. A count above 1000 that is already in
       a file is left as it is; the check at the load of the sheet names it.}
  only  {[llength [info commands ::sky130_fet_drc]] > 0}
  proof {[P_hasre sky130A/xschem_libs/sky130_fd_pr/sky130_geometry_limits.txt {(?n)^res_\*\s+ns\s+count\s+1\s+1000\s}]
         && [P_has sky130A/xschem_libs/sky130_fd_pr/sky130_limits.tcl {lappend rules [list $tok $a $b {} count]}]
         && [P_body ::devlim::whole_text {a whole number from $lo to $max}]}
}
startup_quiz::add propform-count-corrected-said {
  type mc  kind howto  topic {Property form}
  q   {In the property form (q) you type abc into a sky130 resistor's ns and press OK. The
       count is put back to what it was. Where is that said?}
  a   {{In the Command window, and in the schematic window's status line}
       {In the Command window alone}
       {In a box that waits for OK}}
  ok  0
  why {The count is still corrected: what is no number goes back to what the count held,
       and a count above 1000 becomes 1000. The warning stays in the Command window, and
       the schematic window's status line says a short form, what the count now is first:
       ns set to 2 on R1: ns=abc must be a whole number from 1 to 1000. A typed xschem
       setprop instance R1 ns abc is not taken at all, and says so.}
  only  {[llength [info commands ::sky130_fet_drc]] > 0}
  proof {[P_body ::devlim::say {catch {xschem::field_say $short}}]
         && [P_body ::devlim::corrections {lappend fix "$tok set to $v on $inst: $must"}]
         && [P_body ::slickprop::limits_check {set short "In the form: $short"}]}
}
startup_quiz::add propform-limits-line-in-form {
  type mc  kind howto  topic {Property form}
  q   {In the property form (q) you type 5000 into a sky130 resistor's ns and press Tab. The
       field now shows 1000. Where do you read why, without looking away from the form?}
  a   {{In one line of the form itself, under its fields}
       {Only in the schematic window's status line, which the form may cover}
       {In a box that waits for OK}}
  ok  0
  why {The form says the sentence the status line was given, under its fields and above Prev
       and Next: In the form: ns set to 1000 on R1: ns=5000 must be a whole number from 1 to
       1000. The form grows down by that line. Every OK or Return that itself corrects a
       value keeps the form up: the field shows the value, the line the sentence without In
       the form: (it is written). An OK with nothing to correct closes.}
  only  {[llength [info commands ::sky130_fet_drc]] > 0}
  proof {[P_body ::slickprop::limits_check {slickprop::limits_line $line $about}]
         && [P_body ::slickprop::limits_line {-after .dialog.fnav}]
         && [P_body ::slickprop::ok {slickprop::after_apply $did $press ; return}]
         && [P_body ::slickprop::after_apply {devlim::press_say $press $shown}]}
}
# ------------------------------------------------------------------------ Apply to
# Issue 2201.
startup_quiz::add propform-word-count-own {
  type tf  kind myth  topic {Apply to}
  q   {Five sky130 resistors are selected, Apply to is on All Selected, and you type abc into
       ns and press Return there. Every one of them now has the count of the resistor the
       form shows.}
  ok  false
  why {What is no number is not written as a count: each resistor is put back to the count
       it held itself (to the largest count allowed, if it held more), and each is told in
       the Command window. The form stays up with the sentence in its line; one u gives
       everything back. A number you type (7, or 2.5, which becomes 3) still goes to every
       selected resistor.}
  only  {[llength [info commands ::sky130_fet_drc]] > 0}
  proof {[P_body ::devlim::corrections {set v [string trim [xschem get_tok $own $tok]]}]
         && [P_has src/editprop.c {devlim_clamp_own(*ii, new_prop, old_prop, own);}]}
}
# Issue 2226.
startup_quiz::add propform-all-selected-says-unwritten {
  type tf  kind myth  topic {Apply to}
  q   {In Edit Properties with Apply to on All Selected you click on the empty sheet, type a
       value and press OK. The form closes and the value is gone.}
  ok  false
  why {All Selected writes the selected devices of the cell the form shows. With none
       selected nothing is written: the form stays with what you typed and says so in its
       own line. Set Apply to to Only Current and press OK to write the device it shows.
       Selected devices of another cell are not written either: the form stays and its
       line counts them; OK again closes it.}
  proof {[P_body ::slickprop::do_apply {slickprop::unwritten_say}]
         && [P_body ::slickprop::unwritten_say {set short "Nothing was written: }]
         && [P_body ::slickprop::left_out_say {selected devices $were not written}]
         && [P_body ::slickprop::ok {catch {slickprop::limits_line $left}}]}
}
# Issue 2266.
startup_quiz::add propform-empty-count-says {
  type tf  kind myth  topic {Apply to}
  q   {Five sky130 resistors are selected, Apply to is on All Selected, you empty the ns field
       and press OK. The form closes without a word.}
  ok  false
  why {An emptied field takes the attribute off, and All Selected takes it off every selected
       device of the cell. Since issue 2266 one sentence says so, in the Command window and
       in the status line (at Apply also in the form's own line), with the number of devices
       that lost the attribute and the first names. The same for any field left empty:
       mult, nf, m. One u puts it back. What is written is as it was.}
  only  {[llength [info commands ::sky130_fet_drc]] > 0}
  proof {[P_body ::slickprop::do_apply {slickprop::count_emptied_say $lost}]
         && [P_body ::slickprop::count_emptied_say {was taken off $n $dev}]
         && [P_body ::slickprop::count_emptied {xschem list_tokens $old 0}]}
}
# Issue 2280.
startup_quiz::add propform-word-count-after-tab {
  type tf  kind myth  topic {Apply to}
  q   {Five sky130 resistors are selected, the form shows one whose ns is above the limit,
       and Apply to is on All Selected. You type abc into ns, press Tab and then OK. All
       five now have the largest count allowed.}
  ok  false
  why {The Tab puts the limit into the field, because the resistor the form shows held more.
       That number was not typed: OK hands the word on, as it does with the keyboard still
       in the field, and each resistor keeps its own count (the one above the limit comes
       down to it). Each is told in the Command window and the form stays up with the
       sentence. A number you type yourself still goes to every selected resistor.}
  only  {[llength [info commands ::sky130_fet_drc]] > 0}
  proof {[P_body ::slickprop::limits_check {slickprop::word_note $tok $typed $value}]
         && [P_body ::slickprop::do_apply {set newprop [slickprop::result_typed]}]
         && [P_body ::slickprop::result_typed {set v [lindex $cur(word,$tok) 0]}]}
}
# Issue 2281.
startup_quiz::add propform-yes-writes-named {
  type tf  kind myth  topic {Apply to}
  q   {Edit Properties is up on RA with Apply to on All Selected. You type a value and click
       another device, RD. At Apply your changes to RA before switching? you answer Yes.
       The value is written into RD.}
  ok  false
  why {Yes writes the device the question names: RA has the value, RD keeps its own,
       then the form goes to RD. It was the other way round, because the click had already
       changed what is selected. Devices that were selected with RA are left as they were,
       and the form's line says how many. No writes nothing; Cancel stays on RA. At Prev
       or Next, Yes writes as Apply does, and the box says how many devices it will write.}
  proof {[P_body ::slickprop::on_selection_changed {set ::slickprop::selmoved 1}]
         && [P_body ::slickprop::maybe_apply_then {set ::slickprop::switching [expr {$atsel ? 2 : 1}]}]
         && [P_body ::slickprop::do_apply {$switching == 2 && $scope eq {selected}}]
         && [P_body ::slickprop::maybe_apply_then {slickprop::alone_say $nm $others}]
         && [P_body ::slickprop::switch_question {$n selected devices (Apply to: All Selected) before switching?}]}
}
startup_quiz::add limits-size-said-status-line {
  type tf  kind myth  topic {Typed commands}
  q   {You type xschem setprop instance R1 L 0.1 for a sky130 poly resistor whose length may
       not be below 0.5. The length is set to 0.5, and the only word of it is the warning in
       the Command window.}
  ok  false
  why {Every correction of the limits is said in the schematic window's status line too, a
       size as a count: L set to 0.5 on R1: L=0.1 is below the minimum 0.5. The Command
       window keeps the whole warning. In the property form (q) the same sentence stands in
       one line under the fields.}
  only  {[llength [info commands ::sky130_fet_drc]] > 0}
  proof {[P_body ::devlim::corrections {set short "[join $said {, }] on $inst: $what"}]
         && [P_hasre sky130A/xschem_libs/sky130_fd_pr/sky130_geometry_limits.txt {(?n)^res_high_po\*,res_xhigh_po\*\s+L\s+range\s+0\.5\s}]}
}
startup_quiz::add sky-npn-multiplier {
  type tf  kind shipped  topic {sky130 symbols}
  q   {The sky130 npn (npn_05v5) shows its multiplier on the sheet only when it is not 1:
       with m=1 it shows no m= at all.}
  ok  true
  why {Set m in the property form (q) and the npn reads, for example, m=4; set it back to
       1 and the line is gone, as a resistor shows no ns=1. An npn that carries no m of its
       own, or a blank one, gets the symbol's default, 1, in the netlist and shows nothing.
       A parameter name or an expression shows as typed. The pnp (pnp_05v5) still shows
       m=1.}
  only  {[llength [info commands ::sky130_fet_drc]] > 0}
  proof {[P_hasre sky130A/xschem_libs/sky130_fd_pr/npn_05v5/symbol/npn_05v5.sym {(?n)^T .tcleval\(.*@m.*m=@m}]
         && [P_hasre sky130A/xschem_libs/sky130_fd_pr/npn_05v5/symbol/npn_05v5.sym {(?n)^T .@model. }]
         && [P_has sky130A/xschem_libs/sky130_fd_pr/pnp_05v5/symbol/pnp_05v5.sym {T {m=@m}}]
         && [P_hasre sky130A/xschem_libs/sky130_fd_pr/npn_05v5/symbol/npn_05v5.sym {template="[^"]*\mm=1\M}]
         && [P_hasre sky130A/xschem_libs/sky130_fd_pr/pnp_05v5/symbol/pnp_05v5.sym {template="[^"]*\mm=1\M}]}
}
startup_quiz::add sky-npn-multiplier-place {
  type mc  kind howto  topic {sky130 symbols}
  q   {A sky130 npn (npn_05v5) has m=4. Where on the sheet does it say so?}
  a   {{After the model name, on the model's line}
       {Left of the bar, under the base, on a line of its own}
       {Nowhere: open the property form to read it}}
  ok  1
  why {m=4 stands close to the transistor, left of the bar and under the base line; on a
       flipped npn it is the mirror image, on the base's side of the bar. A label on the s
       pin with its text outward, and a wire that leaves any pin straight out, stay clear
       of it.}
  only  {[llength [info commands ::sky130_fet_drc]] > 0}
  proof {[P_hasre sky130A/xschem_libs/sky130_fd_pr/npn_05v5/symbol/npn_05v5.sym {(?n)^T .tcleval\(.*m=@m.*\). -2\.5 5 0 1 }]}
}

# Issue 1972.
startup_quiz::add stray-brace-text-said {
  type mc  kind howto  topic {Symbol texts}
  q   {You click a sky130 npn, press q and type into m a value with an opening curly brace
       that is never closed. Its multiplier is no longer drawn. How do you learn why?}
  a   {{The status line names the instance and the attribute; the Command window has the whole sentence}
       {A box comes up at every redraw until the value is repaired}
       {Nothing says so: compare the sheet with the netlist}}
  ok  0
  why {A symbol's text that starts with tcleval is worked out at every redraw; a curly brace
       without its partner in a value stops that, so the text is left out. The editor says so
       once: a short line on the status bar and the whole sentence in the Command window. A
       sheet with many such texts (values that came with its file) gets one sentence and one
       line with the count. Select the instance, press q and pair the brace.}
  proof {[P_has src/token.c {text_unworked_say(inst)}] && [P_proc text_unworked_new]
         && [P_proc text_unworked_rest] && [P_proc text_unworked_list]
         && [P_has src/token.c {has a brace without its partner}]
         && [P_has src/token.c {(see the Command window)}]}
}

startup_quiz::add netlist-lacks-device-said {
  type mc  kind howto  topic {Netlist}
  q   {A sky130 resistor came with a sheet whose file holds ns with a closing curly brace that
       has no partner. Its netlist line cannot be worked out. What does the netlist do?}
  a   {{A comment marks the resistor's place in the netlist, and one sentence names it, ns and the value}
       {The netlist is refused until the value is repaired}
       {The resistor is left out and nothing says so}}
  ok  0
  why {A curly brace without its partner in a value stops the line from being worked out. The
       netlist is still written: a comment that starts NOT IN THIS NETLIST marks the place and
       one sentence says so in the Command window, with a count for several devices. The
       simulator runs without the device. Select it, press q, pair the brace
       (a read-only sheet needs Edit > Make Editable first, File > Save after), then netlist
       again.}
  proof {[P_has src/token.c {netlist_unworked_note(FILE *fd, int inst}] && [P_proc netlist_unworked_end]
         && [P_proc netlist_unworked_marker] && [P_body netlist_unworked_comment {netlist_unworked_marker}]
         && [P_body netlist_unworked_words_for {then netlist again}]
         && [P_body netlist_unworked_words_for {Edit > Make Editable first and File > Save after}]
         && [P_has src/scheduler.c {netlist_unworked_end();}]}
}

startup_quiz::add netlist-lacks-device-ase-line {
  type tf  kind shipped  topic {Netlist}
  q   {A netlist that lacks a device for a stray curly brace was written yesterday. Today, in a
       new xschem, you press Run in ASE-L without a new netlist. The session window says over
       its status bar that the netlist lacks the device.}
  ok  true
  why {ASE-L asks the netlist file it is about to run: the comment the netlister left there
       travels with the file. So Run, Netlist and Run, Re-run Point and the run key all say the
       sentence over the status bar and in the Simulation Log, in any xschem and in every
       session window that runs that file. It goes when a netlist into that file holds every
       device again.}
  proof {[P_proc netlist_unworked_file_why] && [P_body ase::ui::netlist_lacks_why {netlist_unworked_file_why}]
         && [P_body ase::ui::nocards_show {netlist_lacks_why}]
         && [P_body ase::ui::do_run_existing {netlist_lacks_why}]}
}

startup_quiz::add netlist-lacks-device-campaign {
  type tf  kind shipped  topic {Netlist}
  q   {A campaign whose netlist lacks a device because of a curly brace without its partner
       says so in the Campaign form's note and on the Campaign Results line, and Export for
       Optimizer says it on its last line.}
  ok  true
  why {Every point of such a campaign runs without the device and still ends as ran, not failed.
       The form's note gets a line that starts campaign: and names the device and the cure;
       the Results line and the export's last line say that the circuit is without it.}
  proof {[P_body ase::ui::camp_note {netlist_lacks_why $key campaign}]
         && [P_body ase::ui::campres_run_line {netlist_unworked_file_why}]
         && [P_body ase::ui::optexport {netlist_unworked_file_why}]
         && [P_body ase::ui::optexport {[lindex [dict get $r files] 0]] export]}]}
}

# Issues 2011 and 2012 (the topic Netlist has room).
startup_quiz::add netlist-lacks-said-at-run-end {
  type tf  kind shipped  topic {Netlist}
  q   {A netlist lacks a resistor for a curly brace without its partner. You run the
       simulation from ASE-L and move the pointer in the sheet meanwhile. At the end of the
       run the schematic window's status line says again that the netlist lacks it.}
  ok  true
  why {The short form (The netlist lacks R12: ...) is said in the schematic window's status
       line when the netlist is written and again at the end of the run: after Netlist and
       Run, the run key and Run of an earlier netlist, whichever window the editor is on.
       One line, with a count for several devices. A newer sentence the editor still holds
       there is left standing.}
  proof {[P_proc ase::ui::lacks_field_again]
         && [P_body ase::ui::run_finished {ase::ui::lacks_field_again $key}]
         && [P_body ase::ui::lacks_field_again {xschem statusmsg -hold -polite}]
         && [P_body ase::ui::lacks_field_again {netlist_lacks_why $key brief}]
         && [P_has src/scheduler.c {!strcmp(argv[ti], "-polite")}]}
}

startup_quiz::add netlist-device-line-script-fails {
  type mc  kind howto  topic {Netlist}
  q   {The netlist line of a device is worked out by a script in its symbol's format, and the
       script fails: it reads a variable that is not set. What does the netlist do?}
  a   {{A comment with Tcl's words stands before the line that reads ?, and one sentence names the device}
       {It writes a line that reads ? and says nothing}
       {The netlist is refused until the variable is set}}
  ok  0
  why {For a device (a symbol with pins) a line that comes out as ? is said as a stray brace
       is: a comment that starts NOT IN THIS NETLIST gives Tcl's words, one sentence says so
       in the Command window, and ASE-L says it at every run of that netlist. Correct the
       attribute the line reads (select the device, press q) or set the variable, then
       netlist again. The corner's .lib line is no device's and stays as before.}
  proof {[P_has src/token.c {netlist_unworked_device(inst)}] && [P_proc netlist_unworked_err]
         && [P_body netlist_unworked_comment {Tcl says}]
         && [P_body netlist_unworked_words_for {Tcl says: $err}]
         && [P_body netlist_unworked_words_for {then netlist again}]}
}

# Issue 2028.
startup_quiz::add netlist-or-save-in-mid-move {
  type mc  kind howto  topic {Netlist}
  q   {You click a block, press m, move the pointer, and with the block still on the pointer
       you press n for a netlist (or Ctrl-s). What is netlisted (or saved)?}
  a   {{The sheet as drawn: the move is given up first, as with Escape}
       {The sheet with the block where the pointer is}
       {Nothing: the key waits until the block is put down}}
  ok  0
  why {A netlist or a save you ask for while a move or a copy is under way gives it up first:
       the block goes back, no undo step is left, and the status line says "Move given up,
       as Escape does". ASE-L's Netlist and Run does the same, so no run is made of a
       circuit you did not draw. To keep the move, click to put the block down first. On a
       sheet with no unsaved edit Ctrl-s writes nothing and the move goes on.}
  proof {[P_has src/callback.c {int door_gives_up_in_hand(const char *what, int all)}]
         && [P_has src/scheduler.c {gave_up = door_gives_up_in_hand("Netlist", 0);}]
         && [P_has src/actions.c {int gave_up = door_gives_up_in_hand("Save", 1);}]
         && [P_has src/callback.c {%s given up, as Escape does}]
         && [P_bind key 110 0 canvas toolbar.netlist]}
}

# Issues 2113, 2114 and 2115 (a topic of their own).
startup_quiz::add move-in-hand-at-quit-or-way-up {
  type mc  kind howto  topic {Something in hand}
  q   {You click a block, press m, move the pointer, and with the block still on the pointer
       you press the window's close button (or File > Quit Xschem, or Ctrl-e in a block).
       The sheet has an earlier edit. What does Yes in the box save?}
  a   {{The sheet as drawn before the move: the move is given up before the box comes}
       {The sheet with the block where the pointer was}
       {Nothing: the box only asks whether the block should be put down}}
  ok  0
  why {Every door that asks about unsaved edits (Quit, the close button, Ctrl-w, Close tab,
       the way up, Open or Clear in place) gives a move or a copy up first, as a netlist
       and a save do: the block goes back, no undo step is left, and the status line says
       "Move given up, as Escape does". The box then asks only about edits made before the
       move; with none, no box comes. To keep the move, click to put the block down first.}
  proof {[P_has src/actions.c {gave_up = door_before_box("Go up", &with_move);}]
         && [P_body ::hierarchy_ask {catch {xschem give_up_under_way door}}]
         && [P_body ::tab_ctx_cmd {catch {xschem give_up_under_way door}}]
         && [P_has src/callback.c {%s given up, as Escape does}]}
}
startup_quiz::add wire-begun-at-the-way-up {
  type mc  kind howto  topic {Something in hand}
  q   {One level down in a block you press w and click once: a wire hangs on the pointer.
       Now you press Ctrl-e to go back up. What happens to the wire?}
  a   {{It is given up when the block is left, and the status line says so}
       {It stays on the pointer, and the next click on the sheet above ends it there}
       {It is ended where the pointer is and saved with the block}}
  ok  0
  why {A wire, a line or a shape begun in a block starts at a point of that block, so the way
       up gives it up: nothing of it is stored, and the status line says "Wire given up, as
       Escape does: it was begun on the sheet below". Pieces you had already put down stay, and
       the box asks about them as about any edit; Cancel there leaves the wire on the pointer.}
  proof {[P_has src/actions.c {door_gave_up_say(gave_draw, "it was begun on the sheet below");}]
         && [P_has src/callback.c {"Placement", "Paste", "Wire", "Line"}]}
}
startup_quiz::add wire-key-with-a-line-begun {
  type mc  kind howto  topic {Something in hand}
  q   {You press Shift-L and click once: a line hangs on the pointer. Then you press w for a
       wire instead. What is on the pointer after your next two clicks?}
  a   {{Only a wire: w gave the line up, and the status line said so}
       {Both a wire and a line, until you press Escape}
       {Only the line: w is refused while a line is begun}}
  ok  0
  why {The wire command and the line command give each other up, as every other pair of
       drawing commands does: the status line says "Wire: in-progress line abandoned" (or
       "Line: in-progress wire abandoned"). A piece that was already put down stays, and one
       Escape then lets go of the one thing in hand.}
  proof {[P_has src/callback.c {int leave_other_draw_for(const char *what, int line)}]
         && [P_has src/callback.c {leave_other_draw_for("Wire", 1);}]
         && [P_has src/scheduler.c {leave_other_draw_for("Line", 0);}]}
}
startup_quiz::add delete-gives-up-a-placement {
  type mc  kind howto  topic {Something in hand}
  q   {You press t and type a text: it hangs on the pointer. You change your mind and press
       the Delete key. What happens?}
  a   {{The placement is given up, as with Escape: no text, no undo step, and your next
        click is an ordinary click}
       {The text is deleted as an edit: the title gets its star and u brings the text
        onto the sheet}
       {Nothing: Delete is refused while a text is on the pointer}
       {The text is put down where the pointer is and then deleted}}
  ok  0
  why {Delete with a text or a symbol on the pointer is the give-up and nothing else, as it
       is for a copy in hand since issue 2005. The same for Edit > Cut and the two entries
       of the right-button menu. Before, the text went as a delete and the click after it
       did nothing (issue 2260).}
  proof {[P_has src/callback.c {unsigned int hand = STARTMERGE | PLACE_SYMBOL | PLACE_TEXT;}]
         && [P_has src/callback.c {if(paste_in_hand_given_up()) break; /* issues 2005, 2260}]}
}
startup_quiz::add paste-gives-up-a-move {
  type mc  kind howto  topic {Something in hand}
  q   {A device hangs on the pointer after m. You press Ctrl+V to paste what you copied
       before. What happens to the device?}
  a   {{The move is given up: the device is back at its place with its wires, and the copy
        comes on the pointer}
       {It is put down where the pointer is, and the copy comes on the pointer}
       {It stays on the pointer together with the copy}
       {Nothing: Ctrl+V is refused until you press Escape}}
  ok  0
  why {The status line and the Command window say Paste: move given up, as Escape does.
       Edit > Paste and the right-button menu do the same; a merged file does too, and its
       sentence begins Merge:. A copy under way (c) is given up as well. Before, the device
       stayed where the pointer had it, neither put down nor given up, and no u gave the
       sheet back (issue 2286).}
  proof {[P_has src/paste.c {leave_move_copy_for(selection_load == 2 ? "Paste" : "Merge");}]}
}

# Issue 2285 (a topic of its own: Selection and Editing are at their cap).
startup_quiz::add stretch-wait-given-up {
  type mc  kind howto  topic {Escape and the selection}
  q   {You click a device and pick Edit > Move objects stretching attached wires: the move
       waits for your click, with the wire ends on the device's pins selected too. You press
       Escape (escape_deselects off, as shipped). What is selected now?}
  a   {{The device alone: the wire ends the command took are let go}
       {The device and the wire ends, as while the move waited}
       {The wires on its pins, whole, and not the device}
       {The device and every wire of its nets}}
  ok  0
  why {Where a stretch move that waits is given up (Escape, u, another command), everything
       its command raised goes down: the wire ends leave the selection, and the next move or
       copy is the one you ask for. Before, the wire ends stayed selected, the next plain
       move took them, and a copy by c after Move objects adding wires to connected pins and
       Escape was put down wired to its source (issue 2285).}
  proof {[P_has src/select.c {int stretch_wait_given_up(int dr)}]
         && [P_has src/callback.c {stretch_wait_given_up(0);}]
         && [P_has src/xschem.tcl {-label "Move objects stretching attached wires"}]}
}
startup_quiz::add escape-keeps-selection-live {
  type tf  kind shipped  topic {Escape and the selection}
  q   {With escape_deselects off (as shipped) you click a device, press Escape and then the
       Delete key. The device is deleted.}
  ok  true
  why {Escape leaves the selection, and what is shown selected is live. Three things ask
       that: the Delete key, the right-button menu's Delete selection, and Ctrl+Shift+F,
       which zooms to the selection. Before, those three did nothing after Escape until the
       next click; every other key acted already (issue 2285). With escape_deselects on,
       Escape lets the selection go and Delete then finds nothing.}
  proof {[P_has src/callback.c {static void selection_stays_live(void)}]
         && [P_order src/callback.c {/* full zoom selection */} {if(xctx->ui_state == SELECTION)}]
         && [P_has src/xschem.tcl {-text {Delete selection}}]
         && [P_default escape_deselects 0]}
}
startup_quiz::add escape-twice-deselects {
  type mc  kind howto  topic {Escape and the selection}
  q   {With the Cadence key file (or double_escape_deselects_ms set above 0), which key lets
       the whole selection go?}
  a   {{Escape pressed twice quickly}
       {Escape pressed once}
       {Escape held down for a second}
       {BackSpace}}
  ok  0
  why {A second Escape within the setting's milliseconds (400 in the Cadence key file, 0 = off
       as shipped), in the same window and with nothing under way, does what xschem
       unselect_all does and writes that line to the session log. One Escape gives up what
       is under way and keeps the selection; a key held down is no double press; BackSpace
       goes back to the parent schematic (issue 2388).}
  proof {[P_default double_escape_deselects_ms 0]
         && [P_has src/cadence_style_rc {set double_escape_deselects_ms 400}]
         && [P_has src/callback.c {static int double_esc_press(unsigned long t, int state)}]
         && [P_has src/keys.help {BackSpace    Back to parent schematic}]}
}

# Issue 2304 (a topic of its own: Selection is at its cap, Wires has one place left).
startup_quiz::add drag-out-and-back-gives-wire-ends-back {
  type mc  kind howto  topic {Wires on a dragged device}
  q   {With a drag that takes the wires on a device's pins along (the Cadence profile's
       drag), you drag a device away, change your mind and let it go exactly where it
       began. What is selected now?}
  a   {{The device alone, as after a click on it}
       {The device and the wire ends on its pins}
       {The device and the wires on its pins, whole}
       {Nothing}}
  ok  0
  why {A drag that ends where it began gives back the wire ends its press took: the
       device stays selected, and what you had selected WITH the device (Shift and a
       click, a rectangle) is selected as it was; a press on a device that was not
       selected leaves that device alone selected, as a click does. Before, the wire
       ends stayed selected; the next move selected those wires whole, and the Delete
       key took them too (issue 2304).}
  proof {[P_has src/move.c {if(stretch_wait_given_up(0)) { xctx->movelastsel = xctx->lastsel; end_was_dirty = 1; }}]
         && [P_has src/select.c {int stretch_wait_given_up(int dr)}]
         && [P_has src/cadence_style_rc {set cadence_compat 1}]}
}

# Issue 2304, the middle of a held drag.
startup_quiz::add wheel-in-the-middle-of-a-drag {
  type mc  kind howto  topic {Wires on a dragged device}
  q   {You are dragging a device with the left button held and turn the mouse wheel one
       notch. What happens?}
  a   {{The view moves and the drag goes on: only the left button ends it}
       {The device is put down where it is}
       {The drag is given up and the device goes back}
       {Nothing: the wheel waits until the button is let go}}
  ok  0
  why {In a held drag only the button that began it ends it. The wheel scrolls or
       zooms as in a move begun by its key, the middle button pans, the right button
       does nothing. A key that is not the drag's own (Delete, q, i ...) gives the drag
       up first, then does its work. Before, the release of any button ended the drag,
       and a notch is a press and a release: the device was put down (issue 2304).}
  proof {[P_has src/callback.c {if(button != Button1 && held_drag(state))}]
         && [P_has src/callback.c {static int held_drag(int state)}]
         && [P_has src/callback.c {int held_drag_key(KeySym key, int state)}]}
}

# Issue 2326.
startup_quiz::add free-end-stays-when-its-device-is-dragged {
  type mc  kind howto  topic {Wires on a dragged device}
  q   {A resistor has a net label on a pin and one wire you drew from that pin to
       nowhere: its far end is free. You drag the resistor two grid steps along that wire,
       with the drag that takes the wires on its pins along. What happens to the wire?}
  a   {{It stays: copper still joins the pin to the free end}
       {The part beyond the pin's new place is removed as redundant}
       {It is removed whole, and the Command window says so at every step of the drag}
       {It is left where it was, no longer on the pin}}
  ok  0
  why {An end that was free before the drag is your drawing: the press notes which wire
       ends it takes hang free, and the cleanup after a move leaves a wire whose free end
       is one of those. A stub the move itself leaves is still removed, and the Command
       window says so once. A block moved by the distance between its pins keeps such a
       wire too. A limit: a flip in mid-drag can still lose the wire; since issue 2352 that
       is said.}
  proof {[P_has src/move.c {if(was_free) continue;}]
         && [P_has src/move.c {static int fluid_run_is_users_free(}]
         && [P_has src/select.c {xctx->stretch_grabbed_nfree++;}]
         && [P_has src/move.c {if(orph && has_x) }]}
}
startup_quiz::add drag-there-and-back {
  type mc  kind howto  topic {Moving with the wires}
  q   {You drag a block 40 down, its wires bend to follow, and you do not like it. You drag the
       same block 40 back up. What do the wires look like now?}
  a   {{As they were before the first drag, every one of them}
       {They bend once more, from where the first drag left them}
       {The wires stay below and the pins leave them}}
  ok  0
  why {A drag that brings the same objects back to where they stood gives the wires of before
       again, also in several steps (40 down, 20 up, 20 up), as long as nothing else was
       changed in between. You see it under the pointer when you are back at the place. The
       drag back is one more undo step.}
  proof {[P_has src/move.c {static int move_back_is_home(void)}]
         && [P_has src/move.c {if(commit_now && move_back_is_home()) { move_back_apply(); goto live_step_laid; }}]
         && [P_has src/move.c {if(wires_along && !placing && move_back_is_home()) }]}
}
startup_quiz::add label-on-a-slanted-wire {
  type mc  kind howto  topic {Moving with the wires}
  q   {With the stock settings and "Enable stretch" on you drag a resistor up, and the level wire
       on its pin becomes slanted. A net label sits in the middle of that wire. Where is the
       label after the drag?}
  a   {{On a grid point of the slanted wire, or on one of its ends: the net keeps its name}
       {Where it was, beside the wire: the net loses its name}
       {Between grid points, as near to its old place on the wire as can be}}
  ok  0
  why {A label names a net only while its pin is exactly on the wire. A slanted wire passes few
       grid points, or none, so the label goes to the nearest one it does pass, and with none
       to an end of the wire. Turn on orthogonal wiring to have wires laid level and
       upright instead.}
  proof {[P_has src/move.c {static void label_ride_settle(}]
         && [P_has src/move.c {if(found && (!(tx == nx && ty == ny) || label_ride_joins(r, wi, tx, ty)))}]
         && [P_file tests/headless/test_label_on_a_slanted_wire_2434.tcl]}
}
startup_quiz::add port-inside-a-wire-that-is-bent {
  type mc  kind howto  topic {Moving with the wires}
  q   {With the settings of a first start and "Enable stretch" on, a level wire ties two resistors. In
       its middle stand an input pin of the cell and the end of a wire to a third device. You
       drag one resistor up. What happens to the wire?}
  a   {{It is slanted from the moved resistor to that place; from there on it stays level, all on one net}
       {It is slanted from end to end, and the pin and the third device are left beside it}
       {The pin and the third device go along to the slanted wire}
       {It is taken away and you draw it again}}
  ok  0
  why {What rests on the inside of a wire stays where it is and keeps its net: the wire bends there. Only
       a net label goes along with the part that is slanted. With orthogonal wiring the wire gets a
       level and an upright piece instead of the slanted one.}
  proof {[P_has src/move.c {static void wire_rest_split(int ties)}]
         && [P_has src/move.c {wire_rest_split(ties);}]
         && [P_file tests/headless/test_tap_on_a_slanted_wire_2439.tcl]}
}
startup_quiz::add drag-that-would-change-the-nets-is-refused {
  type mc  kind howto  topic {Wires on a dragged device}
  q   {You drag a block down by the pitch of its pins, and the wires on its pins bend to
       follow. You drag it down once more, and this time the tool finds no way to lay the
       wires that keeps every pin on its net. What do you get?}
  a   {{The move is refused: the sheet stays as it was, and the status line says so}
       {The block moves and two of its pins end on a neighbour's net, with nothing said}
       {The block moves without its wires}
       {A box asks whether the nets may change}}
  ok  0
  why {A move that takes the wires along (a plain drag, with the Cadence keys the key m,
       Control-M, the Edit menu's stretching entry) leaves every pin on the net it had, or
       is refused: the sheet stays as it was. The status line says so; the Command window
       says what to try. Control-M adds no wire: a device moved off a label on its pin
       leaves it, and that is said. A drag with Ctrl held leaves the wires and is not
       refused.}
  proof {[P_has src/move.c {"Move made: %sa pin left its net"}]
         && [P_has src/move.c {static int fluid_nets_changed(int armed)}]
         && [P_has src/move.c {enf_armed = (xctx->connect_by_kissing != 0) || (xctx->stretch_select && xctx->stretch_grab_sel);}]
         && [P_has src/move.c {static void fluid_own_partition(void)}]
         && [P_has src/move.c {xschem::short_say {Move refused: it would change the nets}}]
         && [P_has src/move.c {to undo the move before it and make the whole distance in one drag}]
         && [P_has src/move.c {Edit > Move objects: the wires stay}]
         && [P_has src/xschem.tcl {add command -label "Move objects" -command "xschem move_objects"}]
         && [P_body ::xschem::short_say {see the Command window}]
         && [P_default fluid_enforce_invariants 1]}
}
# issue 2357: the click of a move that waits takes the wires of what it picks.
startup_quiz::add waiting-move-takes-the-wires-of-its-pick {
  type mc  kind howto  topic {Wires on a dragged device}
  q   {Nothing is selected. You press Control-M (Edit > Move objects stretching attached
       wires), click a device, and click where it goes. What moves?}
  a   {{The device with the wires on its pins: the click that picks it up takes them}
       {The device alone: its wires stay where they are, and nothing is said}
       {Nothing: the command asks for a selection first}
       {The device, and a box asks whether its wires go along}}
  ok  0
  why {The click of a move that waits picks the device up and takes the wires on its pins,
       as when you select it first. The move keeps every pin on its net or is refused: the
       status line says so, the Command window says what to try. Before issue 2357 the
       device went alone, its pins off their nets, nothing said. Edit > Move objects is
       the move that leaves the wires.}
  proof {[P_has src/callback.c {else if(xctx->stretch_select && !xctx->stretch_grab_sel)}]
         && [P_has src/select.c {xctx->stretch_grab_sel = xctx->lastsel > 0;}]
         && [P_has src/move.c {enf_armed = (xctx->connect_by_kissing != 0) || (xctx->stretch_select && xctx->stretch_grab_sel);}]
         && [P_has src/xschem.tcl {-label "Move objects stretching attached wires"}]
         && [P_has src/xschem.tcl {add command -label "Move objects" -command "xschem move_objects"}]
         && [P_default enable_stretch 0]
         && [P_default fluid_enforce_invariants 1]}
}

startup_quiz::add move-that-took-a-drawn-wire-says-so {
  type mc  kind howto  topic {Wires on a dragged device}
  q   {You drew a wire from a pin to a free end, to connect it later. You drag the device and
       flip it with Shift-F while the button is down. The move is made and every pin keeps
       its net, but the wire you drew is gone. What tells you?}
  a   {{The status line says the move took a wire, and the Command window names the place of its free end}
       {Nothing: a wire to a free end is on no net, so it is not looked at}
       {The move is refused and the sheet stays as it was}
       {A box asks whether the wire may go}}
  ok  0
  why {A wire drawn to a free end is on no net yet, so a move that takes it changes no net and
       is not refused. Where a move leaves such a free end with no wire on it, the status
       line says that the move took a wire and that Undo brings it back, and the Command
       window names the place of the end. Not every such loss is seen: a net label flipped
       on its wire can leave a piece of it and say nothing.}
  proof {[P_has src/move.c {static int fluid_lost_free_ends(double *fx, double *fy)}]
         && [P_has src/move.c {xschem::short_say {The move took a wire: Undo brings it back}}]
         && [P_has src/move.c {the move took a drawn wire: its free end at %g,%g has no wire on it any more}]
         && [P_has src/move.c {if(lost && has_x) fluid_lost_end_said(lost, lost_x, lost_y);}]
         && [P_body ::xschem::short_say {see the Command window}]}
}

# Issues 2091, 2092 and 2093 (a topic of their own: Netlist is near its cap).
startup_quiz::add netlist-block-definition-left-out {
  type mc  kind howto  topic {Netlist names and notes}
  q   {The format of a block's symbol is worked out by tcleval( and holds a curly brace
       without its partner. What do the SPICE and Spectre netlists do with the block's
       definition?}
  a   {{A comment stands where it would be, and one sentence names the block and its symbol}
       {They leave it out and say nothing: the simulator stops with unknown subckt}
       {They write it from the format as typed}}
  ok  0
  why {The definition (.subckt, body, .ends) cannot be written. A comment that starts NOT IN
       THIS NETLIST names the block and its symbol, the netlist's one sentence says so in
       the Command window, and ASE-L says it at every run of that netlist. Go down into the
       symbol, correct its format attribute, save it, come back up and netlist
       again. A format that works out to nothing on purpose still leaves the block out.}
  proof {[P_has src/token.c {void netlist_unworked_block(FILE *fd, int symbol, const char *lead)}]
         && [P_has src/spice_netlist.c {netlist_unworked_block(split_f ? NULL : fd, i, "*");}]
         && [P_has src/spectre_netlist.c {netlist_unworked_block(split_f ? NULL : fd, i, "//");}]
         && [P_body netlist_unworked_comment {the definition of block}]
         && [P_body netlist_unworked_more_words {lacks the definition of block}]}
}

startup_quiz::add netlist-attribute-script-fails {
  type mc  kind howto  topic {Netlist names and notes}
  q   {A voltage source has value=tcleval(...) and that script fails, so its SPICE line
       reads V1 net1 net2 ? in the netlist. What is said?}
  a   {{A comment before the line gives Tcl's words, and one sentence names the device and the attribute}
       {Nothing: the ? in the line is all there is}
       {The device is left out of the netlist}}
  ok  0
  why {The device is in the netlist with ? for that attribute, as before. Now a comment
       that starts NOT IN THIS NETLIST stands before its line with Tcl's words, the
       netlist's one sentence names the device and the attribute (with a count for several),
       and ASE-L says it at every run of that netlist. Correct the attribute (select the
       device, press q) or set the variable its script reads, then netlist again.}
  proof {[P_has src/token.c {netlist_unworked_value(fd, inst, "*", token + 1)}]
         && [P_has src/token.c {netlist_unworked_value(fd, inst, "//", token + 1)}]
         && [P_body netlist_unworked_comment {A question mark is written for it}]
         && [P_body netlist_unworked_more_words {attributes of devices}]}
}

startup_quiz::add generator-name-no-tail {
  type tf  kind myth  topic {Netlist names and notes}
  q   {A sheet places a generator symbol whose argument is an attribute, such as
       tier.tcl(@lab). The name the netlist writes for it depends on the folder the tree
       stands in.}
  ok  false
  why {It did: the name came out followed by the tail of the sheet's path
       (tier_tcl(VDD)chem_libs/...), more or less of it with the length of that path, so two
       copies of one tree gave two netlists. The text is now read from a copy, and the name
       is tier_tcl_VDD wherever the tree stands.}
  proof {[P_has src/token.c {s = s_own;}] && [P_has src/token.c {my_free(_ALLOC_ID_, &s_own);}]}
}

# Issues 2149 and 2150.
startup_quiz::add netlist-last-token-before-wrapper-paren {
  type mc  kind howto  topic {Netlist names and notes}
  q   {A voltage source of your own has value=1 and the format
       tcleval(@name @pinlist @value), with no blank before the closing parenthesis.
       What is its line in the SPICE netlist?}
  a   {{V1 A 0 1: the value is on the line}
       {V1 A 0: the value is left out, and the simulator runs the source as 0 V}
       {A comment says that the line cannot be worked out}}
  ok  0
  why {It used to be V1 A 0: the closing parenthesis was read as the last letter of the
       token's name, nothing was written for it and nothing was said, so the run ended
       well on 0 V. The last token is now parted from the wrapper's parenthesis where the
       line is written, in SPICE, Spectre, and the Verilog and VHDL formats of a
       primitive. A token inside a Tcl command still wants a blank:
       [expr (@value)] is not worked out.}
  proof {[P_has src/token.c {static void format_part_wrapper(int inst, char **format)}]
         && [regexp -all {format_part_wrapper\(inst, &format\); /\* issue 2149 \*/} [P_text src/token.c]] == 4}
}

startup_quiz::add verilog-generator-name-worked-out {
  type mc  kind howto  topic {Netlist names and notes}
  q   {A sheet places the generator symbol tier.tcl(@lab) with lab=VDD. What does a
       Verilog netlist call the module of that instance?}
  a   {{tier_tcl_VDD, as the SPICE, Spectre and VHDL netlists do}
       {tier_tcl_@lab, with the token as it was typed}
       {tier.tcl(VDD), with the parentheses}}
  ok  0
  why {It used to be tier_tcl_@lab and a backslash: the Verilog writer took the name
       without working the token out, so for a generator that makes a block the instance
       named a module the netlist defines under another name. It now works the name out
       as the other three writers do. A Verilog netlist of a sheet with such a symbol
       changes in those lines, once.}
  proof {[P_has src/token.c {my_strcat(_ALLOC_ID_, &symname, translate(inst, get_sym_name(inst, 0, 0, 0)));}]
         && [P_has src/token.c {my_strdup(_ALLOC_ID_, &symname, translate(inst, get_sym_name(inst, 0, 0, 0)));}]}
}

startup_quiz::add sky-geometry-guards {
  type mc  kind howto  topic {sky130 symbols}
  q   {You type W=1 for a sky130 precision poly resistor (res_high_po) and leave the field.
       What happens?}
  a   {{W stays 1}
       {W becomes 0.69, and the CIW says why}
       {The form refuses to close}
       {The netlist stops}}
  ok  1
  why {The process has five widths and no other: 0.35, 0.69, 1.41, 2.85 and 5.73 um. The
       button beside the field lists them, and a number off the list goes to the nearest.
       Sheets that already hold such sizes are named when they are loaded or netlisted;
       sky130_geometry_cleanup.py in the sky130_fd_pr library corrects them, preview first.}
  only  {[llength [info commands ::sky130_fet_drc]] > 0}
  proof {[P_has sky130A/xschem_libs/sky130_fd_pr/sky130_geometry_limits.txt {res_high_po,res_xhigh_po        W  pick    0.35 0.69 1.41 2.85 5.73}]
         && [P_body ::devlim::judge {is not one of}]
         && [P_body ::slickprop::limit_widgets menubutton]
         && [P_has sky130A/xschem_libs/sky130_fd_pr/sky130_limits.tcl {pick    { lappend rules [list $tok {} {} {} pick $v] }}]
         && [P_has src/property_form.tcl {slickprop::limit_widgets $parent $r $tok $val}]
         && [P_has src/save.c {drc_check(-1);}]
         && [P_has src/spice_netlist.c {drc_check_cell();}]
         && [P_has sky130A/xschem_libs/sky130_fd_pr/res_high_po/symbol/res_high_po.sym {drc="sky130_drc }]
         && [P_file sky130A/xschem_libs/sky130_fd_pr/sky130_geometry_cleanup.py]
         && [P_has sky130A/xschem_libs/sky130_fd_pr/sky130_geometry_cleanup.py {preview, nothing is changed}]}
}

# ----------------------------------------------------------------- User interface
startup_quiz::add voice {
  type tf  kind upcoming  topic {User interface}
  q   {XSCHEM can be driven by voice commands such as 'run sim' or 'plot vbg'.}
  ok  false
  why {Voice control is a plan on paper and nothing more yet. Until then, the command
       palette (Ctrl+Shift+P) is the quickest way to run a command by name.}
  proof {![P_file src/voice.tcl] && [llength [info commands ::voice::*]] == 0
         && [llength [info commands ::recipe::*]] == 0}
}

# Issue 2000. The topic {Windows and tabs} is full.
startup_quiz::add full-house-plus-says-so {
  type mc  kind howto  topic {User interface}
  q   {Every place for a tab is taken and you press the + at the end of the tab row. What
       happens?}
  a   {{Nothing opens; the status line says 'Close a window or tab: no new one could be opened'}
       {The oldest tab is closed to make room}
       {The tab in front is replaced by an empty sheet}
       {A second xschem is started}}
  ok  0
  why {The editor has a fixed number of places for windows and tabs together. With all of
       them taken, a door that would make a new one says so before it asks, writes or
       unselects anything: the +, File > Create new window/tab, 'Open selected schematic in
       new window' and the Descend form. A tab that already shows the sheet is still gone
       to. The Command window keeps the whole sentence. Close a tab and press again.}
  proof {[P_proc newwin_no_place]
         && [P_body newwin_no_place {Close a window or tab: no new one could be opened}]
         && [P_has src/xinit.c {if(say) tcleval("catch {newwin_no_place}");}]
         && [P_order src/xinit.c {if(no_place_left(1))} {if(!loaded && confirm && fname && fname[0] && !already_open_ask(fname, 1)) return;}]
         && [P_body open_sub_schematic {[hi_descend_house_full] && [newwin_shown_elsewhere $f] eq {}}]}
}
# Issue 2001.
startup_quiz::add full-tab-row-names-cut {
  type tf  kind shipped  topic {User interface}
  q   {With more tabs than fit the window, the names in the tab row are cut short so that
       every tab and the + stay inside the window.}
  ok  true
  why {While the names fit, the row looks as ever. When they do not, every tab drops its
       '.sch' and the names are cut in the middle: the first letters, '..', the last
       letters. A symbol keeps its '.sym', and the '*' of an unsaved edit stays at the end.
       Rest the pointer on a tab for the whole path, or make the window wider: the names
       grow again.}
  proof {[P_proc tabs_fit] && [P_proc tabs_fit_short]
         && [P_body set_tab_names tabs_fit] && [P_body delete_tab tabs_fit]
         && [P_body setup_tabbed_interface {bind .tabs <Configure>}]
         && [P_body set_tab_names {balloon .tabs$tabname $currsch}]
         && [tabs_fit_short tb_amplifier.sch* 6] eq {tb..er*}
         && [tabs_fit_short bandgap_opamp.sym 6] eq {ba..mp.sym}}
}

# -------------------------------------------------------------------------- Undo
# Issue 1976. Asked where a plain press starts a connected drag (the Cadence profile).
startup_quiz::add undo-click-leaves-nothing {
  type tf  kind shipped  topic {Undo}
  q   {You click a device once and move nothing. That click leaves no step in the undo list:
       U after it draws nothing, and what you could redo before the click you still can.}
  ok  true
  why {A press on a device may become a drag that keeps its pins connected, so it prepares a
       short wire where a pin sits on another pin. When nothing is moved, the wire and the
       step are taken back: the title stays clean and no autosave file is written.}
  only  {[llength [info commands ::cadence::q_key]] > 0}
  proof {[P_has src/move.c {static void kiss_take_back(int old_way)}]
         && [P_has src/move.c {if(!undo_gesture_drop(GEST_UNDO_KISS) && old_way) pop_undo(0, 0);}]
         && [P_has src/actions.c {undo_gesture_note(GEST_UNDO_KISS);}]}
}
# Issue 1977.
startup_quiz::add undo-paste-given-up {
  type tf  kind myth  topic {Undo}
  q   {You press Ctrl-c, Ctrl-v and then Escape to give the paste up. A later u puts the copy
       you gave up on the sheet.}
  ok  false
  why {A thing in hand that you give up leaves no undo step: a paste, a text, a symbol, a pin
       or a label of a form, a graph, an image. That holds for Escape, for u and for U. u then
       takes back the edit you made before it, and what you could redo you still can.}
  proof {[P_has src/paste.c {undo_gesture_note(GEST_UNDO_PASTE);}]
         && [P_has src/callback.c {if(undo_gesture_holds(GEST_UNDO_PASTE))}]
         && [P_has src/callback.c {undo_gesture_drop(GEST_UNDO_PLACE);}]
         && [P_has src/scheduler.c {static int undo_gives_up_gesture(const char *what)}]}
}
# Issue 1976, second pass.
startup_quiz::add undo-key-gives-up-a-move {
  type mc  kind howto  topic {Undo}
  q   {You have picked a device up with m, or you are dragging it, and you press u before you
       put it down. What happens?}
  a   {{The move is given up, as with Escape, and nothing else is undone}
       {The move is given up and your last edit is undone as well}
       {The device is put down where the pointer is}
       {Nothing: u waits until the move is finished}}
  ok  0
  why {u with a move, a copy or a drag under way gives it up the way Escape does. The edit you
       made before it stays, U afterwards moves nothing and draws no wire, and what you could
       redo before the move you still can.}
  proof {[P_has src/scheduler.c {static int undo_gives_up_gesture(const char *what)}]
         && [P_has src/scheduler.c {if(undo_gives_up_gesture(redo ? "Redo" : "Undo")) return TCL_OK;}]
         && [P_has src/scheduler.c {abort_operation(tclgetboolvar("escape_deselects")); /* what Escape does for it */}]}
}
# Issue 1977.
startup_quiz::add escape-after-text-keeps-devices {
  type mc  kind howto  topic {Undo}
  q   {Devices are selected. You press t, type a text, and then press Escape instead of
       putting the text down. What becomes of the selected devices?}
  a   {{They stay on the sheet, still selected}
       {They are deleted with the text, and u brings them back}
       {They stay on the sheet but are no longer selected}
       {They move to where the pointer was}}
  ok  2
  why {t drops the selection when it starts, as a symbol does, so the text is in hand alone.
       Escape gives up the text; the devices stand where they stood and nothing is selected.}
  proof {[P_has src/select.c {int select_placement_created(void)}]
         && [P_has src/callback.c {(riders ? select_placement_created() : select_placement_preview()) > 0}]
         && [P_has src/callback.c {void placed_alone(void)}]
         && [regexp -all {placed_alone\(\);} [P_text src/callback.c]] == 2}
}
# Issue 2006.
startup_quiz::add text-placed-alone {
  type tf  kind shipped  topic {Texts}
  q   {Devices are selected. You press t, type a text and click to put it down. The devices
       stay where they are: only the text is placed.}
  ok  true
  why {The t key and the context menu's Insert text drop the selection when they start, as
       Tools > Insert text and a symbol do. A screen grab does the same when the picture is
       taken. Select the devices again afterwards if you still need them.}
  proof {[P_has src/callback.c {void placed_alone(void)}]
         && [regexp -all {placed_alone\(\);} [P_text src/callback.c]] == 2
         && [P_has src/draw.c {placed_alone();}]}
}
# Issue 2008.
startup_quiz::add undo-kept-across-a-look {
  type tf  kind shipped  topic {Undo}
  q   {You delete a device, go down into a block to look at it and come back up without
       changing anything there. u then brings the deleted device back.}
  ok  true
  why {The undo list of the sheet you leave is put aside on the way down and comes back with
       the sheet, with what you could redo. It is empty, as it always was, after an edit
       saved below, or when the sheet that comes back is not the one you left because its
       file was written meanwhile.}
  proof {[P_has src/save.c {void undo_park_level(const char *below, int titled)}]
         && [P_has src/save.c {void undo_park_back(void)}]
         && [P_has src/actions.c {undo_park_leave();}]
         && [P_has src/actions.c {undo_park_back();}]}
}

# Issues 2047, 2048 and 2049, under a topic of their own ({Undo} is full).
startup_quiz::add undo-kept-after-edit-below-taken-back {
  type tf  kind shipped  topic {Undo and blocks}
  q   {You delete a device on the bench, go down into a block, try a change there and take
       it straight back with u (or answer No at the way up). Back on the bench, u still
       brings the deleted device back.}
  ok  true
  why {The block is compared with what it was when you went down, not its star: a change
       that was taken back or given up leaves the block's file as it was, and the bench
       keeps its undo list. A change you SAVE in the block writes that file, and then the
       bench's list is empty, as before.}
  proof {[P_has src/save.c {changed = strcmp(now, p->below_stamp) ? 1 : 0;}]
         && [P_has src/save.c {void undo_park_leave(void)}]}
}
startup_quiz::add undo-says-why-after-a-way-up {
  type tf  kind myth  topic {Undo and blocks}
  q   {You save a change inside a block and come back up. u on the bench then does nothing,
       and nothing tells you why.}
  ok  false
  why {u does nothing, because the bench's undo list was given up when the block changed,
       but the status line says so: 'Undo: nothing to take back after going down and up: a
       sheet below, or its file, was changed.' The Command window has the same sentence with
       the sheet's name. Edits made from then on can be undone as usual.}
  proof {[P_has src/save.c {void undo_park_say(void)}]
         && [P_has src/save.c {Undo: nothing to take back after going down and up: %s.}]
         && [P_has src/save.c {a sheet below, or its file, was changed}]
         && [P_has src/scheduler.c {if(redo == 0) undo_park_say();}]}
}
startup_quiz::add undo-in-hand-costs-one-step {
  type tf  kind myth  topic {Undo and blocks}
  q   {With a new symbol still hanging on the pointer you go down into a block and come back
       up. The edits you made before you picked the symbol up can no longer be undone.}
  ok  false
  why {The symbol in hand is given up by the way down and does not come back, and only the
       one undo step it took is taken back with it. Everything before it is still on the
       list: u walks it as if the symbol had never been picked up. The same for a text
       being placed and for a copy that hangs after Ctrl-v.}
  proof {[P_has src/save.c {undo_gesture_drop(xctx->gest_undo_kind)}]
         && [P_has src/save.c {static int undo_park_in_hand(void)}]}
}
# Issue 2118, under the same topic.
startup_quiz::add undo-kept-across-ase-trip {
  type tf  kind shipped  topic {Undo and blocks}
  q   {Inside a block you made editable you draw a wire. Then ASE-L's Results > Highlight
       Non-Converged Nodes takes the design window up to the bench and back down. u still
       takes the wire back.}
  ok  true
  why {ASE-L puts the block's undo list aside before it moves the window and gives it back
       when the window shows the block again as you left it. If the block did not come back
       as it was, or something was in hand when the entry was used, the list is given up, u
       finds nothing to take back, and the status line says why.}
  proof {[P_sub undo_trip] && [P_body ::ase::with_design_current {xschem undo_trip park}]
         && [P_has src/save.c {int undo_trip_back(void)}]}
}
startup_quiz::add undo-after-netlist-in-a-block {
  type tf  kind shipped  topic {Undo and blocks}
  q   {Inside a block you draw a wire, pick File > Save, and then Simulation > Netlist >
       Recreate in ASE-L, which takes the design window up to the design and back. u still
       takes the wire back.}
  ok  true
  why {A netlist writes each net's name into the wires of the sheet. ASE-L does not count
       those names when it checks that the block came back as you left it, so the undo list
       is kept and u works as before the netlist. A wire that moved, another attribute of
       a wire or a device's text changed meanwhile still give the list up, and u says why.}
  proof {[P_has src/save.c {static char *undo_trip_wire_text(const char *prop)}]
         && [P_has src/save.c {subst_token(prop, "lab", NULL)}]
         && [P_has src/save.c {xctx->wire[i].prop_ptr = undo_trip_wire_text(own[i]);}]}
}
# Issues 2117, 2119 and 2120, under a topic of their own ({CIW and action log} is full).
startup_quiz::add replay-keeps-edit-after-copy-given-up {
  type tf  kind shipped  topic {Replaying the session log}
  q   {You draw a wire, copy a device with Ctrl-c and Ctrl-v, and give the copy up with u.
       Tools > Replay action log... on that session's log keeps the wire.}
  ok  true
  why {The paste by its keys has no line in the log, so the u that only gave the copy up is
       written as a comment, not as an undo. Asked in the Command window or picked in the
       Edit menu, the paste has its line, and the u stays an undo that gives the copy up in
       the replay too.}
  proof {[P_has src/scheduler.c {undo_only_gave_up = !redo && !hand_start_in_log();}]
         && [P_has src/save.c {int hand_start_in_log(void)}]}
}
startup_quiz::add replay-after-yes-at-own-schematic {
  type tf  kind myth  topic {Replaying the session log}
  q   {You answer Yes at 'Do you want to open this cell's own schematic instead?'. A replay
       of that session's log goes down into the file that is not there and ends on an empty
       sheet.}
  ok  false
  why {The log says that the cell's own schematic was taken: its line is 'xschem descend
       -own -inst <name>', and given again it opens the cell's own schematic with no
       question. A log written before this still goes down into the missing file.}
  proof {[P_has src/actions.c {descend_log_line("descend -own", n, descend_logname, descend_logcopy, NULL)}]
         && [P_has src/scheduler.c {!strcmp(argv[a], "-own")}]}
}
startup_quiz::add replay-reads-the-result-selected {
  type tf  kind myth  topic {Replaying the session log}
  q   {A pick in ASE-L's Results > Select writes nothing to the session log, so a replay
       with a Ctrl-R in the Waveforms window reads whatever result is selected then.}
  ok  false
  why {A pick that is taken writes one line, 'ase::ui::rsel_replay ...', with the file and
       the analysis; a replay makes the same pick with no dialog before the Ctrl-R. If the
       result is gone by then, one sentence in the Command window says so and the replay
       goes on. A pick that was refused or given up writes nothing.}
  proof {[P_proc ::ase::ui::rsel_replay]
         && [P_body ::ase::ui::rsel_commit {ase::ui::rsel_replay $key $abs $ltype $ckind}]}
}
# Issues 2168 and 2169.
startup_quiz::add replay-form-ok-keeps-the-cell {
  type tf  kind myth  topic {Replaying the session log}
  q   {You change a resistor's value in Edit Properties and press OK. Tools > Replay action
       log... on that session's log, in a fresh xschem, leaves the resistor with no symbol.}
  ok  false
  why {The line of an OK or an Apply keeps the device's own cell: the cell is the instance's
       own unless the line names another. The form's line names the cell the device has
       after the form, and the cell it had behind -of: where both are the same the device
       keeps its symbol. In a log written before, the line of an OK that left the cell
       alone replays right too.}
  proof {[P_body ::slickprop::do_apply {if {$cellnamed} { lappend line $symbol }}]
         && [P_has src/scheduler.c {else if(!cell) cell = argv[w];}]}
}
startup_quiz::add replay-quit-line-asks {
  type tf  kind shipped  topic {Replaying the session log}
  q   {You have an unsaved edit and give Tools > Replay action log... the whole log of a
       session that ended with File > Quit Xschem. xschem asks about your edit before it
       ends.}
  ok  true
  why {The log's last line is that session's quit. Met by the replay it asks as File > Quit
       Xschem does, once. Cancel stops the replay there: xschem stays open and the Command
       window says so. With nothing unsaved xschem ends, as the session did.}
  proof {[P_proc ::replay_quit_line] && [P_body ::replay_action_log_run {replay_quit_arm}]
         && [P_has src/scheduler.c {::replay_quit_line [info level]}]}
}

# Issues 2195, 2196, 2227, 2229, 2230 and 2233. The topic {Replaying the session log} is full,
# and so are {CIW and action log}, {The way down} and {The box Ask Save}.
startup_quiz::add replay-says-refused-run-lines {
  type tf  kind shipped  topic {The replay door}
  q   {You give Tools > Replay action log... the log of an ASE-L session that ran the
       bench four times. No simulation is started; each run line says one sentence, and
       afterwards the Command window says how many requests were not carried out.}
  ok  true
  why {Since issue 2257 a replay starts no simulation of an ASE-L session: each of its
       run lines says so in one sentence. The door counts what it did not carry out by
       kind and says one sentence after its own 'replayed' line, for example '4
       simulations of ASE-L were not started (their lines above say what to press)',
       and that the results in the run directory are those of earlier runs (issue
       2299).}
  proof {[P_proc ::replay_run_refused] && [P_body ::ase::run_refuse {::replay_run_refused}]
         && [P_body ::ase::ui::replay_held_said {::replay_run_refused}]
         && [P_body ::replay_runs_say {simulations of ASE-L were not started (their lines above say what to press)}]
         && [P_body ::replay_runs_say {The results in the run directory are those of earlier runs, not of this replay.}]}
}
startup_quiz::add replay-chooser-lists-session-logs {
  type tf  kind myth  topic {The replay door}
  q   {In the chooser of Tools > Replay action log... the file type 'Action logs' lists
       Xschem.log only: a session log named Xschem.log.3 has to be typed, or 'All files'
       picked.}
  ok  false
  why {The file type holds *.log and *.log.*, so the session logs Xschem.log.1,
       Xschem.log.2 and so on are listed beside Xschem.log. If the chooser itself fails,
       the Command window says why, and how to give the file by name:
       replay_action_log_run <file>.}
  proof {[P_body ::replay_action_log_filetypes {.log .log.*}]
         && [P_body ::replay_action_log_dialog {replay_action_log_filetypes}]
         && [P_body ::replay_action_log_dialog {the file chooser failed}]}
}
startup_quiz::add replay-quit-box-takes-keys {
  type tf  kind shipped  topic {The replay door}
  q   {A replayed session log reaches its quit line over an unsaved edit and the box 'Ask
       Save' comes up. The log's first line raised the Library Manager; all the same y, n,
       Return and Escape answer the box.}
  ok  true
  why {The box 'Ask Save' takes the keyboard itself and gives it back when it has gone.
       Only with the cursor in a line of text (the Command window's line, a form's field)
       it does not: there it answers to clicks and what you type goes on into that line.
       Escape is Cancel: the replay stops there.}
  proof {[P_body ::ask_save {catch {focus .dialog}}]
         && [P_body ::ask_save {ask_save_kbd_back %W $kbd_was_}] && [P_proc ::ask_save_kbd_back]
         && [P_body ::ask_save {if {![ask_save_kbd_in_text $kbd_was_]}}] && [P_proc ::ask_save_kbd_in_text]}
}
startup_quiz::add replayed-exit-force-keeps-unsaved-work {
  type tf  kind shipped  topic {The replay door}
  q   {The sheet holds an unsaved edit of yours, and you replay a log (Tools > 'Replay
       action log...') that holds the line 'xschem exit force'. The replay stops at that
       line and your edit stays on the sheet.}
  ok  true
  why {'xschem exit force' closes the tab or clears the sheet with no question. A replay
       notes the tabs that hold unsaved work when it begins; over one of them the line is
       not carried out, and a red sentence in the Command window names the file and the
       line. A sheet that was saved when the replay began is closed as the line says.}
  proof {[P_proc ::replay_quit_line_force]
         && [P_body ::replay_quit_arm {set ::replay_unsaved_at_start [replay_unsaved_windows]}]
         && [P_body ::replay_quit_line_force {held unsaved work before the replay began}]}
}
startup_quiz::add replay-door-asks-over-unsaved-work {
  type tf  kind shipped  topic {Replay over unsaved work}
  q   {A sheet of your session holds unsaved work and you pick Tools > 'Replay action
       log...' and a file. Before the first line of the file runs, xschem asks whether to
       replay here.}
  ok  true
  why {A replayed log runs in this session and can load other sheets over yours. The door
       asks once, naming up to three unsaved sheets: Yes replays as always; No, Return or
       Escape runs nothing and says so in the Command window. 'replay_action_log <file>'
       typed in the Command window asks too; 'source' and scripts do not.}
  proof {[P_proc ::replay_unsaved_ask]
         && [P_body ::replay_action_log_run {if {[replay_door_by_hand [info level]] && ![replay_unsaved_ask $path]} { return 0 }}]
         && [P_body ::replay_unsaved_words {A replayed log can load other sheets over it. Replay here anyway?}]}
}
startup_quiz::add typed-replay-asks-at-quit-line {
  type tf  kind myth  topic {The replay door}
  q   {replay_action_log <file> typed in the Command window ends xschem at the file's quit
       line without a question, even over an unsaved edit.}
  ok  false
  why {Typed by hand it asks as Tools > Replay action log... does: every question of File
       > Quit Xschem, once; Cancel stops the replay there. A script that calls
       replay_action_log, and a file given to source, still end xschem as the line says.}
  proof {[P_proc ::replay_action_log_asks] && [P_body ::replay_action_log {replay_quit_arm $src}]}
}
startup_quiz::add session-ending-in-replay-keeps-line {
  type tf  kind shipped  topic {The replay door}
  q   {You type replay_action_log_run <file> and the file's quit line ends xschem. The
       session's own log still holds the line you typed, so that log, given again, runs
       the file again and asks its Quit again.}
  ok  true
  why {Where the Quit of a replayed quit line is about to end xschem, the line under way is
       written into the session's log first, as a typed exit is. It is written as
       replay_action_log_run with the file and the record of its bytes, for the menu's
       entry too. Before, the log held no line of the replay.}
  proof {[P_proc ::replay_quit_write_first] && [P_body ::replay_quit_line {replay_quit_write_first}]
         && [P_body ::replay_quit_line_under_way {replay_door_line $::replay_dialog_file $::replay_dialog_rec}]}
}
startup_quiz::add own-schematic-box-title {
  type tf  kind myth  topic {Titles of boxes}
  q   {The box that asks 'Do you want to open this cell's own schematic instead?' has the
       title 'Ask Save'.}
  ok  false
  why {Nothing is saved there: its title bar reads 'Open the cell's own schematic?'. The
       boxes that ask about unsaved changes are still titled 'Ask Save'.}
  proof {[P_has src/actions.c {tclsetvar("ask_save_title", "Open the cell's own schematic?");}]
         && [P_body ::ask_save {$::ask_save_title}]}
}

# Issue 2002. The topic {Undo} is full with issue 2008's question; {Windows and tabs} is full too.
startup_quiz::add last-tab-closed-undo-empty {
  type tf  kind myth  topic {User interface}
  q   {You close the last tab with Ctrl-w and answer No at 'Save changes before closing?'.
       In the empty window that is left, u brings the closed sheet back.}
  ok  false
  why {The close of the last tab gives the sheet up: the window is an empty new sheet, its
       undo list is empty, and u does nothing there. No at the question meant that the edits
       go; the sheet as it was saved is opened again with File > Open.}
  proof {[P_has src/actions.c {void last_sheet_given_up(void)}]
         && [P_has src/actions.c {if(xctx) xctx->delete_undo();}]
         && [P_order src/scheduler.c {clear_schematic(0, 0);} {last_sheet_given_up(); /* issue 2002 */}]}
}
# Issue 2031. {Undo} and {User interface} are full; with issue 2029's under {Typed commands}
# this one has a topic of its own.
startup_quiz::add clear-schematic-undo-empty {
  type tf  kind myth  topic {New sheet}
  q   {You press File > Clear Schematic and answer No at "save file?". On the empty new
       sheet, u brings the sheet you cleared back.}
  ok  false
  why {Clear Schematic and Clear Symbol give the sheet up: its undo list is emptied, as at
       the close of the last tab, and u and Shift-u do nothing on the new sheet. A sheet
       cleared by mistake is opened again from its file with File > Open. Cancel at the
       question clears nothing and keeps the undo list.}
  proof {[P_has src/actions.c {void last_sheet_given_up(void)}]
         && [P_order src/actions.c {void clear_schematic(int cancel, int symbol)} {last_sheet_given_up();}]
         && [P_label file.clear_schematic {Clear Schematic}] && [P_label file.clear_symbol {Clear Symbol}]}
}

# Issue 2075.
startup_quiz::add refusal-before-already-open {
  type tf  kind shipped  topic {The way down}
  q   {The bench is edited and its autosave file cannot be written. File > Open selected
       schematic in new window on a block is refused at once, before the Already open box
       is asked.}
  ok  true
  why {The new tab could not go down, so the question is not asked for it. The status line
       says 'Not going down: File > Save first (autosave file not writable).' and nothing is
       asked, written or unselected. So does New tab of the Descend form. With every place
       for a tab taken, a door goes to the tab that already shows the sheet, or says that
       every place is taken, with no box either.}
  proof {[P_proc newwin_refused_first]
         && [P_body open_sub_schematic {[newwin_refused_first {} {Open in new window}] || ![already_open_beside_ask]}]
         && [P_body hi_descend_newwin {newwin_refused_first}]
         && [P_body newwin_refused_first {xschem backup unwritable $verb}]
         && [P_has src/save.c {int door_unwritable_check(const char *verb)}]
         && [P_has src/xinit.c {sheet_open_where(fname, wp, &level, &shown, &same, &sh) && shown && !same}]}
}
# Issue 2076.
startup_quiz::add second-tab-door-speaks-of-other-tab {
  type tf  kind shipped  topic {Two tabs on one bench}
  q   {Two tabs hold unsaved edits of one bench, and the first tab's autosave file cannot
       be written. From the second tab, File > Open selected schematic in new window is
       refused in the words the key e says there, about the other tab.}
  ok  true
  why {One state, one set of words: 'Not going down: save in the other tab and Reload here,
       or close it and Save here.' The door used to say 'File > Save first', and a save in
       the second tab removes the file that holds the other tab's edits. Only one of the two
       tabs can keep the sheet.}
  proof {[P_body newwin_refused_first {xschem backup unwritable $verb}]
         && [P_has src/save.c {return carry_check(verb, 3);}]
         && [P_has src/save.c {if(!r) xctx->backup_carried = carried;}]
         && [P_has src/save.c {Not going down: save in the other tab and Reload here, or close it and Save here.}]}
}
# Issue 2077.
startup_quiz::add ctrl-w-in-block-tab-asks-about-bench {
  type tf  kind myth  topic {Two tabs on one bench}
  q   {You edit a bench and open one of its blocks in a second tab. Ctrl-w in that second tab
       asks whether to save the bench.}
  ok  false
  why {The tab that holds the edit asks. The block's tab closes without a word while the
       first tab still shows the bench with its edits; the bench keeps its * and its
       autosave file there, and is asked about when that tab is closed or at Quit. The
       block's tab does ask about the bench when it edited the bench itself or when the
       first tab is gone. An edited block is asked about alone.}
  proof {[P_proc close_without_a_word]
         && [P_body close_schematic_window {if {[close_without_a_word]} { xschem exit force ; return }}]
         && [P_body close_without_a_word {xschem backup carried_release}]
         && [P_has src/save.c {int carried_levels_release(void)}]
         && [P_body hierarchy_ask {[hierarchy_level_carried $action $l]}]
         && [P_body hierarchy_level_carried {xschem backup carried_level $l}]
         && [P_has src/save.c {int carried_level(int l)}]
         && [P_has src/save.c {(xctx->sch_backup_tab[l] == 3 && xctx->sch_backup_from_tab[l] == 2)}]
         && [P_has src/actions.c {if(took && carried && xctx->backup_shared) xctx->backup_from_tab = 2;}]}
}

# Issues 2032, 2033, 2035 and 2036: a never-saved sheet answered Yes, the read-only mark, the box
# Ask Save and a held key, the save's last look at the name.
startup_quiz::add never-saved-sheet-yes-opens-save-as {
  type mc  kind howto  topic {Save as}
  q   {A sheet you never saved holds a design. At File > Open you answer Yes to the question
       "save file?". What happens?}
  a   {{The Save as form opens first; the open goes on once the sheet is saved under the name you gave}
       {The sheet is written as untitled.sch in the folder xschem was started from}
       {Nothing is saved: Yes only lets the open go on}
       {The open is refused until you use File > Save as yourself}}
  ok  0
  why {A never-saved sheet is untitled.sch in the folder xschem was started from. Before issue
       2032 Yes wrote it there, with no form. Now every question that saves at its Yes (Open,
       Clear Schematic, a close, Quit) brings the Save as form for such a sheet; Cancel in it
       stops the door and all is as it was. File > Save and the toolbar's Save open the form
       there too, as Ctrl-s does.}
  proof {[P_has src/actions.c {if(!never_saved_form()) return -1;}]
         && [P_has src/actions.c {int sheet_never_saved(void)}]
         && [P_body ::hierarchy_ask {xschem save asked}]
         && [P_has src/scheduler.c {else if(asked && has_x && sheet_never_saved())}]
         && [P_proc ::save_never_saved_door] && [P_body ::save_door save_never_saved_door]
         && [P_body ::menu_action_logged {&& [save_never_saved_door]}]}
}
startup_quiz::add save-as-form-keeps-its-tab {
  type tf  kind myth  topic {Save as}
  q   {While the Save as form is up, a click on another tab brings that tab in front, and the
       form's Save then writes that tab's sheet.}
  ok  false
  why {It did, at File > Save as: the form has no grab, the click was taken, and the sheet of
       the other tab was written under the name you gave while the one you meant stayed
       unsaved. Since issue 2032 the window is busy while the form is up: no tab click and
       no key is taken. A menu pick can still bring another tab in front; Save then writes
       nothing and says so.}
  proof {[P_order src/actions.c {tok = window_wait_mark();} {window_wait_unmark(tok);}]
         && [P_hasre src/actions.c {tok = window_wait_mark\(\);\s+tcleval\(name\);}]
         && [P_has src/actions.c {tcl_call("save_other_tab_alert", asked_name, NULL, NULL);}]
         && [P_proc ::save_other_tab_alert]}
}
startup_quiz::add reload-keeps-a-read-only-sheet-read-only {
  type tf  kind shipped  topic {Read-only files}
  q   {File > Reload on a sheet that is read-only in the window gives it back read-only.}
  ok  true
  why {A reload reads the same sheet again, so its mode stays: a sheet you made read-only, one
       opened read-only, a block shown in browse mode. Before issue 2033 it came back editable
       whenever its file could be written, with nothing said. The mode is yours to change:
       Edit > Make Editable and Edit > Make Read Only.}
  proof {[P_has src/actions.c {void reload_keeps_readonly(int was_readonly)}]
         && [P_has src/scheduler.c {reload_keeps_readonly(was_readonly);}]
         && [P_has src/callback.c {reload_keeps_readonly(was_readonly);}]
         && [P_body ::toggle_readonly {xschem set readonly $v}]}
}
startup_quiz::add cancelled-save-as-does-not-make-read-only {
  type tf  kind myth  topic {Save as}
  q   {Cancelling the File > Save as form on an untitled sheet makes the sheet read-only.}
  ok  false
  why {It did before issue 2033: the title then read (read-only), and edits and File > Save
       were refused, though nothing had been saved or opened read-only. Now a Save as that
       writes nothing leaves the mode and the title as they were; after one that writes, the
       window is on the new file and can be edited.}
  proof {[P_hasre src/scheduler.c {if\(xctx && saved\) \{\s+xctx->readonly = !file_writable}]}
}
startup_quiz::add ask-save-held-key-is-no-answer {
  type tf  kind myth  topic {The box Ask Save}
  q   {While the question "save file?" is up, holding Ctrl-n down answers it No.}
  ok  false
  why {With the stock keys Ctrl-n is File > Clear Schematic, and before issue 2035 the Ctrl-n
       that opened the question, held or pressed once more, was taken as the box's n: the
       sheet was cleared. Now the box takes n, y, Return and Escape only when pressed afresh;
       a key that is held and a letter with Control or Alt do nothing while it is up.}
  proof {[P_proc ::ask_save_key] && [P_proc ::ask_save_key_up]
         && [P_body ::ask_save {bind .dialog <n> {ask_save_key .dialog.f1.b3 %K %t %s}}]
         && [P_body ::ask_save {bind .dialog <KeyRelease> {ask_save_key_up %K %t}}]
         && [P_body ::ask_save_key {$state & 12}]}
}
startup_quiz::add save-asks-after-another-tabs-save {
  type tf  kind shipped  topic {The box Ask Save}
  q   {With one bench open in two tabs, a save in one tab asks first when the other tab has
       saved the file since this tab read it.}
  ok  true
  why {Each tab holds a sheet of its own. Before issue 2096 the later save wrote over the
       other tab's edit with nothing asked. Now the box Ask Save names the file and says that another tab saved it: Save
       anyway writes this tab's sheet; Reload from disk shows what the other tab saved;
       Cancel, Escape or the box's corner write nothing and the tab keeps its sheet and its
       *. File > Save as under another name keeps both.}
  proof {[P_proc ::save_saved_elsewhere_ask]
         && [P_body ::save_saved_elsewhere_words {has saved '[file tail $f]' since this $w}]
         && [P_has src/save.c {static void save_tell_other_tabs(const char *schname)}]}
}
startup_quiz::add save-over-another-tabs-save-return-is-no {
  type tf  kind myth  topic {The box Ask Save}
  q   {In the box that asks whether to save this tab's sheet over what another tab saved, the
       Return key answers Yes, as in every Ask Save box.}
  ok  false
  why {In that box Return answers Cancel and the default ring is on it: the box comes right
       after the question of the door you pressed, and a second Return wrote this tab's sheet
       over the other tab's save, the box unread. Press y, or Save anyway, to write it.
       In every other Ask Save box Return is still Yes.}
  proof {[P_body ::ask_save {bind .dialog <Return> {ask_save_key .dialog.f1.b3 %K %t 0}}]
         && [P_body ::save_changed_file_box {set ::ask_save_return_is_no 1}]}
}
startup_quiz::add clean-tab-shows-what-another-tab-saved {
  type tf  kind shipped  topic {Tabs}
  q   {One sheet is open in two tabs. You change and save it in one of them; the other, which has
       no unsaved edit, shows the change when you go to it.}
  ok  true
  why {The tab reads the file again by itself, with its place in the hierarchy, its view and its
       highlights as they were, and one line says so; u brings the older sheet back. The same
       after Upd in the Hierarchy window. A tab with unsaved edits is left alone: its save asks
       (Save anyway, Reload from disk, Cancel).}
  proof {[P_has src/save.c {int sheet_take_saved(int busy, int now)}]
         && [P_has src/callback.c {took = sheet_take_saved(1, 0)}]
         && [P_body ::ask_save {-text {Reload from disk}}]}
}
startup_quiz::add save-anyway-no-stops-the-door {
  type tf  kind myth  topic {The box Ask Save}
  q   {A sheet with unsaved edits whose file another program changed: File > Clear Schematic
       asks about the file, and after Cancel the sheet is cleared.}
  ok  false
  why {Cancel there means that the file is not written over, and since issue 2096 it stops the
       door: the sheet stays with its * and its edits, at File > Clear Schematic and File >
       Open as at Ctrl-s, Ctrl-w and Quit. Before, the sheet was cleared and the edit was in
       no file. Escape and Return answer Cancel in that box too.}
  proof {[P_has src/save.c {save_did_fail = 4;}]
         && [P_body ::ask_save {$::ask_save_escape_is_no}]}
}
startup_quiz::add no-at-a-save-writes-the-autosave-file {
  type tf  kind shipped  topic {The box Ask Save}
  q   {After No at a save's question (another tab saved the file, or Save anyway?) a tab that
       made an edit of its own has its sheet written to its autosave file when none stands
       beside the cell.}
  ok  true
  why {The other tab's save removes the autosave file, so after a No the edit you kept was in
       the window alone: a crash there lost it. Since issue 2098 the No writes the file at
       once, at Quit, Ctrl-w, Ctrl-s and File > Save alike. A file that stands there already
       is left as it is. A tab that only carried another tab's sheet and made no edit of its
       own writes nothing: its sheet is older than the saved cell.}
  proof {[P_has src/save.c {static void backup_after_declined_save(void)}]
         && [P_has src/save.c {if(xctx == asked_in) backup_after_declined_save(); /* issue 2098 */}]
         && [P_has src/save.c {if(sheet_only_carried(bak)) return;}]}
}
startup_quiz::add way-up-not-made-leaves-a-live-log-line {
  type tf  kind myth  topic {The box Ask Save}
  q   {Cancel at the question of Edit > Pop leaves the line xschem go_back in the session
       log, so a replay of that log runs the way up once more.}
  ok  false
  why {Since issue 2098 a way up that was not made is a comment in the session log: after
       Cancel, after a Yes whose save did not happen (a No at the save's own question, a
       write that failed) and after an answer given once another tab came in front. A replay
       stays in the block with its edits, where the session ended.}
  proof {[P_has src/actions.c {static void go_back_stop_log(int what)}]
         && [P_has src/actions.c {go_back_stop_log(what); /* issue 2098: a Cancel leaves no live line */}]}
}
startup_quiz::add way-down-of-a-tab-that-only-carried {
  type tf  kind myth  topic {Two tabs, one autosave file}
  q   {A block's tab that went up to the bench and made no edit there writes the bench's
       autosave file anew at its next way down, also after the other tab has saved the bench.}
  ok  false
  why {That tab only carries the other tab's sheet. Since issue 2097 its way down writes no
       autosave file once the other tab's save has removed it: its close asks nothing about
       the bench, and its next way up shows the bench as saved and says so in one sentence.
       A tab that edited the bench itself writes the file and is asked, as before.}
  proof {[P_has src/save.c {static int only_carried_and_no_file(void)}]
         && [P_has src/save.c {else if(walk == 0 && only_carried_and_no_file()) return 1;}]
         && [P_has src/save.c {is shown as it is saved: this tab only carried}]}
}
startup_quiz::add save-looks-at-the-name-once-more {
  type tf  kind shipped  topic {File permissions}
  q   {A save is called good only when, after the new file is put in place, the cell's name
       leads to the file that was just written.}
  ok  true
  why {A save writes a hidden file beside the cell and renames it into place. In a folder
       that others can write, a link swapped in at that instant used to take the cell's place
       while the save answered 1. Since issue 2036 the name is looked at once more: when it is
       not that file, the save answers 0, the title keeps its *, nothing is removed, and the
       alert names File > Save as with another name.}
  proof {[P_has src/save.c {static int save_name_holds_it(const char *name, const Beside_write *w)}]
         && [P_has src/save.c {if(ok && !save_name_holds_it(schname, &bw))}]
         && [P_proc ::save_not_in_place_alert] && [P_body ::save_not_in_place_words {File > Save as}]}
}

# Issue 2094 (a topic of its own).
startup_quiz::add netlist-one-level-says-it {
  type tf  kind shipped  topic {Netlist of one level}
  q   {You press Shift-N at the top of a bench that holds a block, then Run in an ASE-L session
       with no run directory of its own. The run fails, and the session window says that the
       netlist is of one sheet alone and names Netlist and Run.}
  ok  true
  why {That key writes the sheet on screen alone into the netlist folder, under the whole
       netlist's name: the file such a session runs. The file
       says what it is in a comment line at its head; when its run fails, the sentence stands
       over the status bar, in the Simulation Log and in the Command window. Netlist and Run
       writes the whole netlist again. A run of such a file that ends well says nothing.}
  proof {[P_proc netlist_one_level_file_why] && [P_body ase::ui::netlist_lacks_why {ase::ui::one_level_why}]
         && [P_body ase::ui::one_level_why {netlist_one_level_file_why}]
         && [P_body ase::ui::one_level_why {ase::run_failed}]
         && [P_has src/spice_netlist.c {if(!global) netlist_one_level_note(fd, lvs_ignore);}]
         && [P_body netlist_one_level_words_for {Simulation > Netlist and Run writes the}]}
}
# Issue 2126.
startup_quiz::add netlist-notice-asked-when-netlist-written {
  type tf  kind shipped  topic {Netlist of one level}
  q   {An ASE-L window reads the red Error of a failed Run and, over its status bar, the
       sentence that the netlist is of one sheet alone. You press Netlist in the schematic
       window's menu bar. The sentence goes down at once; the red Error stays.}
  ok  true
  why {The sentence is about the netlist file, so it is asked of the file again when a
       netlist is written anew: by the menu bar's Netlist, or by Netlist and Run in another
       session window of the same cell. The red Error is about the last run and stays until
       the next one. The notice that the netlist lacks a device follows the same rule.
       Nothing new goes up at a netlist: that waits for the window's next change of status.}
  proof {[P_proc ::ase::ui::netlist_written]
         && [P_has src/token.c {::ase::ui::netlist_written}]
         && [P_body ::ase::ui::netlist_written_ask {catch {ase::ui::nocards_show $key}}]}
}

# Issue 2151 (a topic of its own).
startup_quiz::add netlist-reads-symbol-saved-elsewhere {
  type tf  kind myth  topic {Netlist and saved symbols}
  q   {A bench places a block. You correct the block's symbol in another tab and save it
       there. Back in the bench's tab, the first netlist still has the instance line of the
       symbol as the bench read it; only the next netlist is right.}
  ok  false
  why {It was so. Now a netlist first looks at the file of every symbol the sheet holds, and
       one saved elsewhere (another tab, another xschem, an editor) since the sheet read it
       is read again: the first netlist has the saved symbol in the instance line and in the
       definition, a netlist of one level too. An embedded symbol is the sheet's own copy
       and stays; with keep_symbols set nothing is read again.}
  proof {[P_has src/save.c {state[j] = (char)reread_file_state(j, &path, &buf);}]
         && [P_has src/scheduler.c {netlist_reread_changed_symbols();}]
         && [P_has src/callback.c {netlist_reread_changed_symbols();}]}
}

# Issue 2176.
startup_quiz::add netlist-sheet-takes-cell-symbol-pin-order {
  type tf  kind myth  topic {Netlist and saved symbols}
  q   {A bench places a block as its sheet (blk.sch), not as its symbol. You swap two pins
       of blk.sym in another tab and save it. The first netlist of the bench then has the
       instance line in the old pin order and the .subckt line in the new one.}
  ok  false
  why {It was so, and nothing was said about the two crossed nets. A sheet placed as a
       symbol takes its pin order from the cell's symbol, so xschem now notes that file with
       the sheet's copy and reads the sheet again before a netlist when the symbol was saved
       elsewhere: the first netlist has both lines in the saved order, a netlist of one
       level too, with the undo on disk or in memory.}
  proof {[P_has src/save.c {dep = (state[j] && sym_hangs(j)) ? reread_dep_changed(j, &gone) : NULL;}]
         && [P_has src/save.c {if(dep_collect_on) sym_dep_note(symname, name, fd);}]}
}

# Issue 2175 (a topic of its own).
startup_quiz::add flat-netlist-own-name-parameter-ends {
  type tf  kind myth  topic {Flat netlist}
  q   {With Options > Netlist format / Symbol mode > Flat netlist on, the netlist of a sheet
       that hands a parameter down under its own name (VTH=VTH on a block, as the library
       example sr_flop does) never ends, and the window stops answering.}
  ok  false
  why {It was so: the step that puts the parameters' values into the flat netlist searched
       its own replacement again, for ever. Now it scans forward and replaces each place
       once, so the flat netlist is written. A parameter that nothing above gives a value
       keeps its name in it, as in the hierarchical netlist.}
  proof {[P_has src/flatten.awk {s = substr(s, RSTART + RLENGTH - 1)}]
         && ![P_has src/flatten.awk {i = match(s, "[^a-zA-Z0-9_]" p "[^=a-zA-Z0-9_]")}]
         && [P_has src/xschem.tcl {add checkbutton -label "Flat netlist" -variable flat_netlist}]}
}

startup_quiz::add flat-netlist-block-value-said {
  type tf  kind myth  topic {Flat netlist}
  q   {A block is placed with W=3k, and a resistor inside it has the value {W*2}. With Flat
       netlist on, the netlist always simulates to the same value as the hierarchical one.}
  ok  false
  why {A flat netlist has no blocks left. The block's value is put in where a field is the
       parameter's name alone and inside some value fields; an expression given as the bare
       value keeps the name, and the simulator reads it at the top level: another value, or a
       refused file. The netlist says so: a comment line ahead of each such line and one
       sentence in the Command window (or on the terminal). Cure: untick Flat netlist.}
  proof {[P_has src/flatten.awk {flat_held_end() # issue 2247}]
         && [P_has src/flatten.awk {" of its block " blk "."}]
         && [P_has src/xschem.tcl {flat_netlist_say $flat_said}]}
}

startup_quiz::add flat-netlist-last-word-gets-value {
  type tf  kind shipped  topic {Flat netlist}
  q   {A block is placed with LL=0.5u, and a transistor inside it ends its line with L=LL.
       With Flat netlist on, that transistor's line in the netlist has L=0.5u.}
  ok  true
  why {The step that makes the flat netlist puts the block's value in where the parameter's
       name stands as a word of a value field it works on. It once left a name that was the
       last word of the line, and the simulator read that name at the top level: another
       length, or a refused file. Now the last word gets the value like any other.}
  proof {[P_has src/flatten.awk {while(match(s " ", pat))}]
         && [P_has src/flatten.awk {pat = "[^a-zA-Z0-9_]" p "[^=a-zA-Z0-9_]"}]}
}

# Issue 2248.
startup_quiz::add flat-netlist-lib-line-keeps-path {
  type tf  kind myth  topic {Flat netlist}
  q   {A code block has a .lib line with a blank ahead of it (the usual models block of a
       sky130 bench has one). With Flat netlist on, the netlist has that line's path in
       capitals, and the simulator does not find the file.}
  ok  false
  why {It was so, and for every .inc line too: the flat netlist is put in capitals, and a
       line that names a file was known only where .lib or .include was the first character
       of the line. Now a .lib, .include or .inc line keeps its path as typed, with blanks
       or tabs ahead of it too, as the hierarchical netlist always did.}
  proof {[P_has src/flatten.awk {!~/^[ \t]*(\.INC|\.LIB|\.WRITE|WRITE)/}]
         && [P_has src/xschem.tcl {add checkbutton -label "Flat netlist" -variable flat_netlist}]}
}

# Issue 2287.
startup_quiz::add flat-netlist-holds-text-outside-cells {
  type tf  kind myth  topic {Flat netlist}
  q   {With Flat netlist on, the netlist leaves out the code blocks placed at the end (the
       commands of a bench, a .temp or .ic line) and the models your symbols carry.}
  ok  false
  why {It was so: the flat netlist held the sheet and the blocks it places and nothing of what
       xschem writes outside them, so the simulator stopped on a missing model or ran another
       circuit with nothing said. Now it holds every line that stands outside the blocks, in
       its order: a code block placed at the head ahead of the sheet's lines; behind them the
       .GLOBAL lines, the code blocks placed at the end and the models.}
  proof {[P_has src/flatten.awk {flat_outside(j, flat_level) # issue 2287}]
         && [P_has src/xschem.tcl {add checkbutton -label "Flat netlist" -variable flat_netlist}]}
}

startup_quiz::add flat-netlist-self-placing-subcircuit-stops {
  type tf  kind myth  topic {Flat netlist}
  q   {With Flat netlist on, a subcircuit that places itself makes Netlist write its file
       without end, until the disk is full.}
  ok  false
  why {It was so. Now the step stops at a depth no design has: the instance is left as it is,
       a comment line in the netlist names it, and one sentence in the Command window (or on
       the terminal) says that the flat netlist is not complete. Make the hierarchical
       netlist, or take the subcircuit out of itself.}
  proof {[P_has src/flatten.awk {if(flat_depth < flat_maxdepth) return 0}]
         && [P_has src/flatten.awk {flat_too_deep_hit = 1}]
         && [P_has src/xschem.tcl {flat_netlist_say $flat_said}]}
}

# Issue 2095 (a topic of its own).
startup_quiz::add ase-save-device-current-spelling {
  type tf  kind myth  topic {ASE-L saves}
  q   {In ASE-L, a Saves row typed as the results name a device's current, i(@m1[id]), saves
       nothing when its Save is ticked: the simulator does not take that spelling on a save
       line.}
  ok  false
  why {The simulator takes only @m1[id] on a save line, so that is what ASE-L writes for such a
       row: .save @m1[id]. The current is then in the results under the name i(@m1[id]), the
       one the row has. A row typed @m1[id] is written as before, and both rows save the same
       current.}
  proof {[P_proc ase::output_card_spelling]
         && [P_body ase::output_card_sources {[ase::output_card_spelling [ase::output_signal $ex]] plain}]}
}
# Issue 2129.
startup_quiz::add bus-instance-device-current-says-it {
  type tf  kind shipped  topic {ASE-L saves}
  q   {A block is placed as a bus, x1[1:0]. In ASE-L you tick Save on the row
       i(@m.x1[1].m1[id]), the current of a device inside one instance. ASE-L says in the
       Command window and in the row's Save Options cell that the row will hold nothing.}
  ok  true
  why {The simulator reads a device's name up to its first bracket, so it saves no current of
       a device under an instance of a bus, in any spelling. The sentence names two ways
       that work: a 0 V source in series with the device inside the block, whose current is
       saved, or the instances placed one by one under names of their own. It is said once
       per row; the cell shows 'not saved:' and its tip the whole sentence.}
  proof {[P_proc ::ase::output_bus_current]
         && [P_body ::ase::ui::pane_click {catch {ase::ui::bus_saves_say $key}}]
         && [P_body ::ase::ui::populate {[ase::ui::bus_save_cell $st $row]}]
         && [P_body ::ase::bus_save_why {the simulator saves no current of a device under an instance of a bus}]}
}
# Issue 2183.
startup_quiz::add tip-wider-than-screen-wraps {
  type mc  kind howto  topic {ASE-L saves}
  q   {In ASE-L's Saves tab a row's Save Options cell shows 'not saved:' and the start of a
       long sentence. You hold the pointer over the cell. How does the tip show a sentence
       that is wider than the screen?}
  a   {{In several lines, each no wider than the screen, with the whole sentence in view}
       {On one line that runs off the right edge of the screen}
       {It shows the first words and three dots}
       {No tip comes up for a sentence that long}}
  ok  0
  why {A tip of the ASE-L window that is wider than the screen is wrapped at blanks to the
       screen's width, so the end of the sentence, with its second cure, can be read. A tip
       that fits looks as it did. The Command window holds the whole sentence too.}
  proof {[P_proc ::ase::ui::tip_wrapped]
         && [P_body ::ase::ui::tip_show {[ase::ui::tip_wrapped $W $txt]}]}
}
# Issue 2184.
startup_quiz::add device-placed-as-bus-saves-nothing {
  type tf  kind myth  topic {ASE-L saves}
  q   {A transistor is placed as a bus, M9[1:0]. In ASE-L you tick Save on the row
       i(@m9[1][id]) and run: the current of that instance is in the results.}
  ok  false
  why {The simulator reads a device's name up to its first bracket, so it saves no value of
       a device whose name holds one: not the current of m9[1], and not gm or vth of a
       device under an instance of a bus (@m.xb[1].m1[gm]). ASE-L says so when the row's
       Save is ticked, in the Command window and in the row's Save Options cell, and names
       the cure: place the instances one by one under names of their own.}
  proof {[P_proc ::ase::output_bracket_device]
         && [ase::output_bracket_device {i(@m9[1][id])}] eq {m9[1]}
         && [P_body ::ase::bracket_save_why {the simulator saves no value of a device whose name holds a bracket}]
         && [P_body ::ase::ui::bus_saves_say {[ase::bracket_save_why $newo]}]}
}
# Issue 2185.
startup_quiz::add choose-analyses-ok-applies-all-changed {
  type tf  kind myth  topic {ASE-L Choose Analyses}
  q   {In Analyses > Choose... of ASE-L you click op and untick Enable, click ac and untick
       it, and press OK. Only ac, the analysis shown at OK, is switched off.}
  ok  false
  why {OK applies every analysis you changed in that opening of the form: op and ac are
       both off, in the Analyses pane and in the saved state. If one of them cannot be
       stored (an enabled analysis with a field left empty), the form stays, shows that
       analysis with the reason, and nothing is written. Cancel writes nothing.}
  proof {[P_proc ::ase::ui::chana_changed]
         && [P_body ::ase::ui::chana_ok {[ase::ui::chana_ok_others $key]}]}
}
# Issue 2185, the repair pass: a form that is out of date writes nothing.
startup_quiz::add choose-analyses-out-of-date-writes-nothing {
  type tf  kind myth  topic {ASE-L Choose Analyses}
  q   {With Analyses > Choose... of ASE-L up and a stop time typed in it, you load a state
       whose analyses are other ones with Session > Load State. The form's OK would then write the typed stop time
       into the loaded state.}
  ok  false
  why {The form is closed when a state is loaded or a row is deleted in the Analyses pane
       under it, and the session window says that nothing of the form was applied. A form
       that is out of date writes nothing: if the bench's analyses changed by any road while
       it was up, its OK writes nothing, closes it and says so. Open Analyses > Choose...
       again.}
  proof {[P_proc ::ase::ui::chana_bench_moved]
         && [P_body ::ase::ui::chana_ok {[ase::ui::chana_bench_moved $key]}]
         && [P_body ::ase::ui::do_load_state_from {ase::ui::chana_bench_gone $key}]}
}
# Issue 2186.
startup_quiz::add load-state-box-starts-on-cancel {
  type tf  kind myth  topic {ASE-L boxes}
  q   {Session > Load State on an ASE-L session with unsaved edits: you choose a state and
       press OK, then Return. The Return answers the box 'Discard unsaved edits of this
       session and load ...?' with OK and the edits are gone.}
  ok  false
  why {That box starts with the keyboard on Cancel, as the overwrite boxes and the box of
       Results > Delete... do: the Return cancels and the unsaved edits are still there.
       To load, click OK, or press Tab and then Return.}
  proof {[P_body ::ase::ui::load_state_ok {ase::ui::confirm_safe_default $cw}]}
}
startup_quiz::add box-return-answers-focused-button {
  type mc  kind howto  topic {ASE-L boxes}
  q   {The box 'Delete r10a?' of Results > Delete... is up with the keyboard on Cancel. You
       press Tab, so that OK holds the keyboard, and then Return. What happens?}
  a   {{The result is deleted: Return presses the button that holds the keyboard}
       {Nothing is deleted: Return always cancels in this box}
       {The box asks once more}
       {Nothing: only the space bar presses a button}}
  ok  0
  why {In the boxes that start on Cancel (Delete, exists. Overwrite?, Overwrite State,
       Discard unsaved edits), the first Return cancels. Once you have taken the keyboard
       to OK with Tab, Return presses OK, as the space bar does.}
  proof {[P_body ::ase::ui::confirm_safe_default {bind $w.btns.proceed <Return>}]}
}

# ---------------------------------------------------------------------- Menu key texts
# Issue 2059.
startup_quiz::add menu-polygon-key {
  type mc  kind howto  topic {Menu key texts}
  q   {Which key starts a polygon, as Tools > Insert polygon does?}
  a   {{Shift+P} {P} {Ctrl+P} {Shift+L}}
  ok  0
  why {Shift+P, and the menu entry says so. P places a symbol pin, Ctrl+P a schematic input
       port, and Shift+L inserts a line. Options > Enable orthogonal wiring shows no key: no
       key toggles it in the key table as it ships.}
  proof {[P_bind key 80 0 canvas tools.insert_polygon] && [P_bind key 112 0 canvas sym.place_symbol_pin]
         && [P_bind key 76 0 canvas tools.insert_line]
         && [P_has src/xschem.tcl {-label "Insert polygon" -command "xschem polygon" -accelerator Shift+P}]
         && [P_has src/xschem.tcl {-command "xschem net_label 2" -accelerator Ctrl+P}]
         && ![P_has src/xschem.tcl {-accelerator Shift-L}]}
}
# Issue 2060.
startup_quiz::add export-no-folder-said {
  type tf  kind myth  topic {Image export}
  q   {File > Image export > PNG Export with a name in a folder that does not exist makes
       the folder and writes the picture there.}
  ok  false
  why {No export makes a folder. PNG Export, PDF/PS Export and SVG Export look first and say
       'Nothing was written: the folder ... is not there. Export again and choose another
       folder' in the Command window, with a short form on the status line. The next press
       asks for a file again.}
  proof {[P_proc ::export_refused] && [P_body ::export_refused export_not_written]
         && ![P_body ::export_refused {file mkdir}] && ![P_body ::export_not_written {file mkdir}]
         && [P_has src/draw.c {tcl_call("export_refused", xctx->plotfile, NULL, NULL)}]
         && [P_has src/psprint.c {tcl_call("export_refused", xctx->plotfile, NULL, "1")}]
         && [P_body ::export_not_written {Export again and choose another folder}]}
}
# Issue 2061.
startup_quiz::add simulate-no-terminal {
  type mc  kind howto  topic {Simulate button}
  q   {The Simulate button says that the terminal program (xterm, as shipped) was not found.
       What gets the run started?}
  a   {{Another simulator chosen in Simulation > Configure simulators and tools}
       {The terminal program installed}
       {Another terminal program named with 'set terminal' in your xschemrc}
       {Any of these}}
  ok  3
  last 3
  why {The first simulator of the list opens a terminal window for ngspice. Where no
       terminal program is installed, choose a simulator whose command does not begin with
       $terminal, install the program, or name the one you have. The box says so; before,
       it only said that it could not execute the command.}
  proof {[P_proc ::simulate_no_terminal] && [P_body ::simulate {simulate_no_terminal $sim($tool,$def,cmd) $cmd}]
         && [P_body ::simulate_no_terminal {Configure simulators and tools}]
         && [P_has src/xschem.tcl {-label {Configure simulators and tools} -command {simconf}}]
         && [P_default terminal xterm]}
}
# Issue 2157.
startup_quiz::add file-dialog-tilde-is-home {
  type tf  kind shipped  topic {Image export}
  q   {In the file dialog of File > Image export, the name ~/pics/x.png typed in the File
       field and OK writes the picture in the folder pics of your home folder.}
  ok  true
  why {A ~ at the start of the typed name is your home folder, at the OK button as at Return
       in the File field, and at every door that uses this dialog. Before, OK read it as a
       folder called ~ under the folder in view, and the export said that this folder was
       not there.}
  proof {[P_body ::file_dialog_getresult {![catch {set typed [file normalize $typed]}] && [file isdirectory $typed]}]
         && [P_proc ::file_dialog_ok_goes_in]
         && [P_body ::file_dialog_entry_enter {if { [file_dialog_typed_home $p] } { catch {set p [file normalize $p]} }}]}
}
startup_quiz::add export-name-with-a-brace-said {
  type tf  kind myth  topic {Image export}
  q   {File > Image export > PDF/PS Export writes its file under any name the folder takes,
       a name with a single opening brace in it included.}
  ok  false
  why {A name with a brace that has no pair cannot be handed to the PDF and PostScript
       writer. Nothing is written, and the export says so: 'Nothing was written: the name
       ... holds a brace or a backslash that a PDF or PostScript export cannot write. Export
       again and choose a name without them'. PNG Export takes such a name. A picture
       exported onto a link into a folder that is not there says what the name is.}
  proof {[P_proc ::export_name_braces] && [P_body ::export_refused {$folder && [export_name_braces $file]}]
         && [P_body ::export_not_written {holds a brace or a backslash that a PDF or PostScript export cannot write}]
         && [P_body ::export_not_written {is a link to $to, and the folder}]}
}
# Issue 2158.
startup_quiz::add export-that-writes-takes-line-away {
  type tf  kind shipped  topic {Image export}
  q   {After an export that wrote nothing, the status line says 'Nothing was written ...
       (export)'. The next export that writes its file takes that line away.}
  ok  true
  why {The line said that nothing was written over a file that was just written. An export
       that writes now takes it down, in the tab whose line it is; a sentence of another
       door that stands there stays, and so does the line of another tab.}
  proof {[P_proc ::export_wrote] && [P_body ::export_wrote {Nothing was written: * (export)}]
         && [P_has src/draw.c {if(wrote) tcleval("if {[info procs ::export_wrote] ne {}} {export_wrote}");}]
         && [P_body ::convert_to_pdf {catch {export_wrote}   ;# issue 2158}]}
}
# Issue 2159.
startup_quiz::add terminal-doors-no-terminal {
  type mc  kind howto  topic {Simulate button}
  q   {No terminal program is installed and you pick Simulation > Shell [simulation path].
       What comes up?}
  a   {{A box titled 'Shell [simulation path]: no terminal program' that names the program and the ways on}
       {A box with no title: Can not execute 'xterm'}
       {Nothing at all}}
  ok  0
  why {The doors that start the terminal program show the box of the Simulate button, each
       in its own words: this entry, a tab's 'Open circuit dir. term.' and 'Open sim. dir.
       term.', and Waves > External viewer where the viewer's command begins with $terminal.
       The ways on: install the program, or name the one you have with 'set terminal' in
       your xschemrc.}
  proof {[P_body ::get_shell {simulate_no_terminal {$terminal} $terminal {Shell [simulation path]}}]
         && [P_body ::waves {simulate_no_terminal $sim($tool,$def,cmd) $cmd {Waves > External viewer}}]
         && [P_body ::tab_ctx_cmd {simulate_no_terminal {$terminal} [list $terminal] {Open sim. dir. term.} $netlist_dir}]
         && [P_body ::simulate_no_terminal {-title "$door: no terminal program"}]}
}
# Issue 2160.
startup_quiz::add working-folder-put-back {
  type tf  kind myth  topic {Simulate button}
  q   {A press of Simulate that fails to start its command can leave xschem working in the
       netlist folder, so that a relative path typed afterwards starts from there.}
  ok  false
  why {Simulate, Waves > External viewer, Simulation > Shell [simulation path] and a tab's
       two terminal entries go to their folder, start the command and come back. The folder
       xschem works in is put back also when the start raises, as with a terminal setting
       that names a variable that does not exist.}
  proof {[P_body ::simulate {set rc [catch {eval execute $st $cmd} id opts]   ;# Start simulation process}]
         && [P_body ::get_shell {set rc [catch {eval execute 0 $terminal} res opts]}]
         && [P_body ::waves {if {$rc} { return -options $opts $id }}]}
}
# Issues 2189 and 2190 (a topic of their own).
startup_quiz::add start-line-png-svg-with-a-window {
  type tf  kind shipped  topic {Start line}
  q   {'xschem -q --png --plotfile pics/top.png top.sch' in a makefile, on a machine with a
       display, writes the picture and ends.}
  ok  true
  why {--png and --svg with --plotfile write their file from the start line; with -q
       xschem then ends, without it the window stays. Before, both waited for the drawing to
       come into view, which it already was: no file was written and xschem never ended.
       Without a display --pdf prints the sheet, --svg its devices, wires and texts but
       not its graphs (it says so; before: an empty background), and --png cannot.}
  proof {[P_has src/xinit.c {tcleval("if {![winfo viewable .drw]} {tkwait visibility .drw}");}]
         && [P_has src/xinit.c {print_image();}]
         && [P_has src/xinit.c {zoom_full(0, 0, 1 + 2 * tclgetboolvar("zoom_full_center"), 0.97);}]}
}
startup_quiz::add start-line-print-of-a-sheet-that-is-not-there {
  type tf  kind myth  topic {Start line}
  q   {A makefile line 'xschem -q --pdf --plotfile top.pdf tpo.sch' with the sheet's name
       misspelt prints an empty sheet, or waits at a box when there is a window.}
  ok  false
  why {A start line that asks a print and names a sheet that is not there (or that cannot be
       read) writes no file, says one line on the standard error with the sheet's whole path
       ('Nothing was written: the sheet ... is not there or cannot be read. Check its name
       and the folder xschem is started in') and ends with 1. With no print, a start line
       with -n, or with -q and no --script or --command, says a line of its own.}
  proof {[P_has src/xinit.c {fprintf(stderr, "Nothing was written: the sheet %s is not there or cannot be read. "}]
         && [P_has src/xinit.c {file_loaded = load_schematic(1, fname, !cli_opt_do_netlist, !(cli_opt_do_print || start_line_batch));}]}
}
startup_quiz::add start-line-print-wrote-nothing-ends-with-1 {
  type tf  kind myth  topic {Start line}
  q   {A makefile line 'xschem -q --pdf --plotfile out/top.pdf top.sch' whose folder out is
       not there ends with exit code 0, like a print that wrote its file.}
  ok  false
  why {A print of the start line that wrote nothing ends with 1, and its sentence
       ('Nothing was written: the folder ... is not there ...') goes where the standard
       error goes, a makefile's log included. A print that wrote its file ends with 0; a
       netlist with an error still ends with 10.}
  proof {[P_has src/xinit.c {if(!exit_code && (!mark || strcmp(mark, "wrote"))) exit_code = 1;}]
         && [P_body ::export_wrote {set ::export_start_line wrote}]
         && [P_has src/main.c {cli_opt_print_stderr = fcntl(STDERR_FILENO, F_DUPFD_CLOEXEC, 3);}]}
}
# Issue 2238.
startup_quiz::add start-line-png-svg-with-no-plotfile {
  type tf  kind shipped  topic {Start line}
  q   {'xschem -q --png top.sch' in a makefile, on a machine with a display and with no
       --plotfile, writes plot.png in the folder xschem was started in, and ends.}
  ok  true
  why {With no --plotfile the start line's --png and --svg write plot.png and plot.svg in
       the folder xschem was started in, as --svg and --pdf do without a display; with -q
       xschem then ends. Before, such a start never ended and wrote nothing. --pdf with a
       window and no --plotfile still asks for a name in a dialog.}
  proof {[P_has src/xinit.c {"%s/plot.png", pwd_dir);}]
         && [P_has src/xinit.c {"%s/plot.svg", pwd_dir);}]}
}
startup_quiz::add start-line-netlist-of-a-sheet-that-is-not-there {
  type tf  kind myth  topic {Start line}
  q   {A makefile line 'xschem -q -n -o out tpo.sch' with the sheet's name misspelt ends
       without a word, or waits at the box 'Unable to open file' when there is a window.}
  ok  false
  why {A start line with -n, or with -q and nothing that runs after the load, that names a
       sheet that is not there says one line on the standard error ('No netlist was written:
       the sheet ... is not there or cannot be read. Check its name and the folder xschem is
       started in') and ends with 1, with no box. Where a --script or a --command runs after
       the load, it works on the empty sheet of that name, as before.}
  proof {[P_has src/xinit.c {cli_opt_do_netlist ? "No netlist was written" : "Nothing was done", fname);}]
         && [P_has src/xinit.c {!(cli_opt_do_print || start_line_batch));}]}
}
startup_quiz::add start-line-svg-without-a-display-names-its-graphs {
  type tf  kind shipped  topic {Start line}
  q   {'xschem --nogui -q --svg --plotfile top.svg top.sch' on a sheet with three graphs
       writes the file without the graphs and says so, with their count.}
  ok  true
  why {A graph is drawn into a picture of the display, so without a display the SVG holds
       the devices, wires and texts and leaves the graphs out. The start line says one
       sentence on the standard error ('top.svg was written without the sheet's 3 graphs
       ...') and still ends with 0. Print from a start with a display to have them in.}
  proof {[P_has src/xinit.c {was written without the sheet's %d graph%s: a graph is "}]
         && [P_has src/xinit.c {++graphs_left_out;}]}
}
# Issues 2215 and 2216.
startup_quiz::add simulate-terminal-setting-unread {
  type tf  kind myth  topic {Simulate button}
  q   {With 'set terminal {${HOME}/bin/x}' a click on Simulate shows Tk's box 'Application
       Error' with the words 'can't read "HOME": no such variable'.}
  ok  false
  why {A terminal setting that cannot be read (no Tcl variable HOME is in view there) says
       one sentence that names it: 'Simulate started nothing: the terminal setting
       '${HOME}/bin/x' cannot be read (...)', in a box with a title, and starts nothing.
       Name the terminal program with 'set terminal', as a plain name or a whole path.
       Shell [simulation path] and Waves > External viewer say it in their own words.}
  proof {[P_proc ::terminal_setting_unread]
         && [P_body ::simulate {terminal_setting_unread $sim($tool,$def,cmd) Simulate $id}]
         && [P_body ::terminal_setting_unread {cannot be read ($why)}]}
}
startup_quiz::add terminal-of-several-words-at-the-tab-menu {
  type tf  kind shipped  topic {Simulate button}
  q   {With 'set terminal {xterm -geometry 100x35}', the entry 'Open sim. dir. term.' of a
       tab's menu opens the terminal in the netlist folder, as Simulation > Shell
       [simulation path] does.}
  ok  true
  why {A terminal setting of several words is started word by word at the tab menu's two
       terminal entries too. Before, they took the whole setting as one program name and
       showed 'Can not execute'. A setting that is ONE program whose name holds a space is
       still started as one word there.}
  proof {[P_proc ::terminal_several_words]
         && [P_body ::tab_ctx_cmd {if {[terminal_several_words]} {eval execute 0 $terminal} else {execute 0 $terminal}}]}
}
# Issue 2204 (a topic of its own).
startup_quiz::add cleanup-names-a-count-above-the-range {
  type mc  kind howto  topic {sky130 cleanup utility}
  q   {A sheet holds a resistor with ns=5000, above the 1000 the limits table allows. What
       does sky130_geometry_cleanup.py do with that count?}
  a   {{It writes ns=1000}
       {It names the count for you and changes nothing}
       {It leaves it and says nothing}
       {It refuses to read the sheet}}
  ok  1
  why {A count above the range is yours to decide: the utility names it ('not corrected by
       this tool: ns=5000 must be a whole number from 1 to 1000 ...') however it is written
       (5000, 5e3, 1e30), changes nothing of it and ends with 1. Before, it wrote 1000 for
       5e3 and passed over a plain 5000 without a word. A count within the range that is
       not a plain whole number (5e2, 01) is still rewritten as the netlister reads it.}
  only  {[llength [info commands ::sky130_fet_drc]] > 0}
  proof {[P_has sky130A/xschem_libs/sky130_fd_pr/sky130_geometry_cleanup.py {a count above the range is left as it is, }]}
}
# Issue 2191 (a topic of its own).
startup_quiz::add file-dialog-in-a-folder-with-a-tilde-file {
  type tf  kind myth  topic {File dialog}
  q   {A folder that holds a file whose name starts with ~ (the lock file Word leaves beside
       an open document, or a schematic named ~x.sch) keeps the dialogs of File > Open and
       File > Save as from coming up there.}
  ok  false
  why {The dialog reads a name of the folder's list as a plain name: it comes up, and a
       click on such a file and OK takes that file. Before, a ~x.sch took File > Open away
       and any such file took Save as away, with 'user ... doesn't exist'. A name you type
       with ~ in front is still your home folder.}
  proof {[P_body ::is_backup_file {file tail ./$name}] && [P_proc ::file_dialog_typed_home]
         && [P_body ::file_dialog_getresult {[file_dialog_typed_home $typed]}]}
}
# Issue 2062.
startup_quiz::add setprop-count-not-taken {
  type tf  kind myth  topic {Scripts}
  q   {A script that gives a sky130 resistor a segment count that is no number ('xschem
       setprop instance R1 ns abc') always gets the instance's name back, as for any value.}
  ok  false
  why {Where a count rule stands (in the sky130 workarea from the start; else from the first
       netlist of a sheet with such resistors) such a value is not taken: the command raises
       'xschem setprop: the value was not taken ...', nothing is changed, and the script
       stops there unless it catches the error. A number that is not whole is corrected
       instead (2.5 becomes 3), with a warning in the Command window.}
  proof {[P_proc ::devlim::not_taken] && [P_body ::devlim::not_taken {the value was not taken}]
         && [P_has src/scheduler.c {devlim_not_taken(inst, argv[4], argv[5], &why)}]
         && [P_has src/editprop.c {int devlim_not_taken(int i, const char *tok, const char *val, char **why)}]
         && [P_has sky130A/xschem_libs/sky130_fd_pr/sky130_res.tcl {rules [list [list ns 1 1000 {} count]]}]}
}

# Issues 2109 to 2112: the doors into a new tab or window.
startup_quiz::add open-into-new-tab-asks-already-open-once {
  type tf  kind shipped  topic {Already open}
  q   {With the setting open_in_new_window on, File > Open of a sheet that another tab
       already shows asks Already open once: one OK opens the sheet in a new tab.}
  ok  true
  why {The Open command asks, and the command it then runs used to ask the same box a second
       time (issue 2109). Now one OK is enough; Cancel opens nothing and leaves the tab in
       front. With every place for a tab taken there is no box, only the sentence.}
  proof {[P_has src/actions.c {int already_open_answered(const char *f)}]
         && [P_has src/scheduler.c {if(!already_open_answered(f) && !already_open_box(f)) continue;}]
         && [P_default open_in_new_window 0]}
}
startup_quiz::add new-tab-door-refused-while-a-dialog-waits {
  type tf  kind myth  topic {Busy windows}
  q   {While the dialog of another command waits in the schematic window (Text input, say),
       File > Open selected schematic in new window still opens the selected block in a
       new tab.}
  ok  false
  why {It opens nothing and says: Close the dialog of the command under way first, or let it
       end. So do New tab and New window of the Descend form, Alt-e with the stock keys and
       Ctrl-Shift-x with the Cadence-style keys, where Alt-e is Return to top (issue 2110).
       Nothing is asked, written or unselected. Close the dialog, then press again.}
  proof {[P_proc newwin_inside_wait] && [P_body newwin_other_command_waits {newwin_inside_wait}]
         && [P_body newwin_refused_first {newwin_busy_refusal $verb}]
         && [P_body open_sub_schematic {newwin_busy_refusal {Open in new window}}]
         && [P_has src/callback.c {if(kw_had) Tcl_UnsetVar(interp, "key_mark_win"}]}
}
startup_quiz::add new-tab-door-while-form-holds-typed {
  type mc  kind howto  topic {Property form}
  q   {Edit Properties is open on a block (the key q) and holds a new name you typed, not
       applied yet. You press File > Open selected schematic in new window (or Ctrl-Shift-x
       with the Cadence-style keys). What happens?}
  a   {{Nothing opens: the status line says to press OK or Cancel in the form first; the form keeps the name}
       {The block opens in a new tab and the typed name is applied}
       {The block opens in a new tab and the form closes with the typed name dropped}
       {A box asks whether to apply the change first}}
  ok  0
  why {A form that holds something typed and not applied stops the doors into a new tab or
       window: nothing is asked or opened, and the form stays as it is. Press OK (the edit
       is written) or Cancel there, then press the door again. With nothing typed the door
       opens as before. From another tab or one level down the door opens too: the form
       waits, and its OK writes once its own sheet is in front again (issues 2170, 2165).}
  proof {[P_proc newwin_form_typed] && [P_body newwin_form_typed {slickprop::is_dirty}]
         && [P_body newwin_form_typed {slickprop::home_away $::slickprop::nav(home)}]
         && [P_body newwin_busy_refusal {if {![newwin_form_typed]} { return 0 }}]
         && [P_body newwin_form_typed_say {Press OK or Cancel in the Edit Properties form first ($verb)}]}
}
startup_quiz::add way-down-in-a-busy-window {
  type tf  kind myth  topic {Busy windows}
  q   {While the dialog of another command waits in the schematic window (Text input, say),
       a way down into a block (Push schematic in the command palette, say) does nothing
       and says nothing.}
  ok  false
  why {It still does not go down, and it says why. The status line reads: Not going down:
       another command is under way in this window. Close its dialog or let it end, then go
       down again. The Command window has the whole sentence once for that window. The
       session log keeps a comment for it, not a line that a replay would run (issue 2172).
       When the dialog is closed the line goes from the status line at once.}
  proof {[P_proc descend_busy_other_say]
         && [P_body descend_busy_other_say {xschem statusmsg -hold -refusal command $brief}]
         && [P_has src/xinit.c {statusmsg_refusal_down(STATUSMSG_REFUSAL_COMMAND);}]
         && [P_body descend_busy_other_say {Not going down: another command is under way in this window.}]
         && [P_has src/actions.c {catch {descend_busy_other_say $descend_busy_verb}}]
         && [P_has src/scheduler.c {else descend_busy_say_walk("Descend");}]}
}
startup_quiz::add new-tab-door-in-session-log {
  type mc  kind howto  topic {Doors into a new tab}
  q   {You open a block in a new tab with File > Open selected schematic in new window.
       Which line does the session log keep for it, so that Tools > Replay action log
       makes that tab again?}
  a   {{open_sub_schematic and the block's name}
       {xschem descend -inst and the block's name}
       {xschem new_schematic create}
       {No line: a new tab is not written into the log}}
  ok  0
  why {The door writes one line of its own, by the block's name. A replay runs it as a
       script: nothing is asked, the tab is made and the block is opened in it, with the
       bench's unsaved edits above. The way down inside the door no longer writes a line of
       its own (a replay ran it on the bench's tab and stopped). The Descend form's New tab
       and New window write their own line the same way (issue 2171).}
  proof {[P_body open_sub_schematic {set doorline [list open_sub_schematic $inst]}]
         && [P_body newwin_door_descend {xschem log_action -suppress push}]
         && [P_body hi_descend_newwin {set doorline [list hi_descend_newwin $instname $row $dest $iter $mode]}]}
}
startup_quiz::add tab-click-in-session-log {
  type tf  kind myth  topic {Replaying the session log}
  q   {A click on a tab is not written into the session log, so a replay makes every
       later edit in whatever tab it has in front.}
  ok  false
  why {A click on a tab, the keys to the next and the previous tab, and Ctrl-Tab (back to
       the tab that was in front before) write xschem new_schematic switch, the tab's
       window and its sheet when the tab in front really changed. A replay follows the session from tab
       to tab, so an edit made on the bench after a look into a block's tab is on the bench
       again (issue 2171).}
  proof {[P_body tab_by_hand {tab_line_log}] && [P_proc tab_line_log]
         && [P_has src/xinit.c {tab_by_hand new_schematic switch .x}]
         && [P_has src/callback.c {tcleval("tab_by_hand new_schematic switch previous");}]}
}
# Issue 2313, under a topic of its own ({Replaying the session log}, {Windows and tabs} and
# {What the session log holds} are full); issue 2314 under {Scripts}.
startup_quiz::add window-in-front-in-session-log {
  type tf  kind shipped  topic {Separate windows}
  q   {With separate windows (the tabs off), moving the pointer into another schematic
       window and editing there writes that window's own line into the session log before
       the edit.}
  ok  true
  why {The window in front follows the pointer, the keyboard focus, a key or a posted menu,
       and none of them writes a line. Before the next line of work in a window the log does
       not have in front, xschem new_schematic switch with the window and its sheet is
       written, as a click on a tab writes it: a replay edits and saves in the same window
       as the session. A window only crossed gets no line (issue 2313).}
  proof {[P_has src/util.c {if(!log_text_is_comment(s)) log_front_due(s);}]
         && [P_has src/util.c {static const char sw[] = "xschem new_schematic switch ";}]
         && [P_has src/scheduler.c {if(xschem_depth == 1) log_front_command_end();}]}
}
startup_quiz::add switch-with-no-name-refuses {
  type tf  kind myth  topic {Scripts}
  q   {xschem switch with no window name does nothing and answers 1, so a script cannot
       tell a slip from a window that is not there.}
  ok  false
  why {xschem switch with no name, or with an empty one (what a script hands over when its
       variable is empty), raises an error with one sentence and changes nothing, as
       xschem new_schematic switch does. In a script a name that belongs to no tab or window
       still answers 1 and raises nothing, unless the word -strict follows it (issue 2376);
       xschem tab_list shows the names (issue 2314).}
  proof {[P_sub switch]
         && [P_has src/scheduler.c {"xschem switch: the name of a tab or window is "}]}
}
# Issues 2225 and 2193, under a topic of their own ({Replaying the session log}, {CIW and
# action log} and {Selection} are full).
startup_quiz::add replay-move-takes-its-wires {
  type tf  kind shipped  topic {Session log: moves, clicks}
  q   {With nothing selected you press m, click a device and click where it goes: it
       moves with the wires on its pins. Tools > Replay action log... on that session's
       log moves it with its wires too.}
  ok  true
  why {The line of a move that took the wires on its pins ends with the word stretch
       (xschem move_objects dx dy kissing stretch), whether the object was picked up by the
       click after the key, selected by hand first, or dragged. A log written before has no
       such word and is run as it was: there the labels on the far ends of the wires stay
       behind (issue 2225).}
  proof {[P_has src/callback.c {kissing ? " kissing" : "", stretch ? " stretch" : ""}]
         && [P_has src/callback.c {int stretch = !is_copy && xctx->move_took_wires && xctx->stretch_select;}]}
  only  {[llength [info commands ::cadence::q_key]] > 0}
}
startup_quiz::add alt-click-writes-its-line {
  type tf  kind myth  topic {Session log: moves, clicks}
  q   {An Alt click that takes one object off the selection writes nothing into the session
       log, so a replay ends with that object still selected.}
  ok  false
  why {The Alt click and a click of the deselect mode write xschem select with the object's
       kind and number and the word clear. A click of the net highlight mode writes the
       highlight and that the wire is let go again, and a click that takes a pin writes
       xschem select pin, after xschem unselect_all when the click let other things go
       (issues 2225, 2242).}
  proof {[P_has src/callback.c {log_action("xschem select instance %d clear", (int)sel->n);}]
         && [P_has src/callback.c {log_action("xschem select pin %d %d", pn, pc);}]}
}
startup_quiz::add escape-after-typed-paste-in-log {
  type mc  kind howto  topic {Session log: moves, clicks}
  q   {You type xschem paste in the Command window, the copy hangs on the pointer, and you
       press Escape. What does the session log hold for the Escape?}
  a   {{xschem abort_operation 1, which gives the copy up in a replay too}
       {Nothing: a replay ends with the copy on the pointer}
       {xschem undo}
       {xschem unselect_all}}
  ok  0
  why {The typed line is the start of the thing in hand, so Escape writes the line that
       gives it up; the same for xschem place_text, xschem place_symbol and Edit > Paste.
       A copy taken with Ctrl-v has no line for its start, and its Escape writes none
       (issue 2193).}
  proof {[P_has src/callback.c {if(in_log && xctx && !(xctx->ui_state & hand)) log_action("xschem abort_operation 1");}]
         && [P_has src/save.c {int hand_start_in_log(void)}]}
}
startup_quiz::add competing-key-after-typed-paste-in-log {
  type mc  kind howto  topic {Session log: moves, clicks}
  q   {You type xschem paste in the Command window, the copy hangs on the pointer, and you
       press w for a wire instead: the copy is given up. What does the session log hold for
       that?}
  a   {{xschem abort_operation 1, as for Escape: a replay gives the copy up too}
       {Nothing: a replay ends with the copy on the pointer}
       {xschem delete}}
  ok  0
  why {A thing whose start is a line of the log writes the line that gives it up at every
       command that takes its place (a wire, a line, a shape, a text, Delete), not only at
       Escape. u and U write their own line, xschem undo or xschem redo, and a copy taken
       with Ctrl+V has no line for its start and writes none (issue 2193).}
  proof {[P_has src/callback.c {static void hand_given_up_line(int in_log)}]
         && [P_has src/callback.c {hand_given_up_line(in_log); /* issue 2193: see leave_placement_for() */}]}
}
startup_quiz::add replay-form-line-finds-device-by-name {
  type tf  kind shipped  topic {What the session log holds}
  q   {The line of an Edit Properties OK holds the device's number of that session. Replayed
       in an xschem that gave the devices other numbers, it finds its own device by the name
       in its old text, or it stops: it never writes another device.}
  ok  true
  why {The line says which device it means: its cell (-of), its text and its place (-at).
       Tools > Replay action log... applies it to the device under the line's number when
       that has the line's name and stands at its place; where the number fails, the one
       device of that name must also be of that cell and read as the form read it. If none
       is proven, nothing is written and the replay stops, saying why (issue 2228).}
  proof {[P_has src/scheduler.c {if(!why) target = xctx->inst[elsewhere].id; /* found by name: the line's own device */}]
         && [P_has src/scheduler.c {why = apply_line_proof(idx, NULL, NULL, atx, aty);}]
         && [P_has src/scheduler.c {why = apply_line_proof(elsewhere, of, argv[5], atx, aty);}]
         && [P_body ::slickprop::log_apply {lappend more -of $nav(sym) -at [lindex $at 0] [lindex $at 1]}]}
}
startup_quiz::add descend-line-names-view-and-copy {
  type tf  kind myth  topic {What the session log holds}
  q   {You go down into the second copy of the bussed block xb[1:0], on its second schematic
       view, through the form Descend into... The session log names only the block, so a
       replay asks which copy and opens the default schematic.}
  ok  false
  why {The line holds what the session took: xschem descend -inst {xb[1:0]} 1 -copy 2 -view
       and the view's file, then -mode and the form's Edit or Read only. A replay asks no
       box and goes into that copy on that schematic in that mode, so an edit after it
       lands in the file the session edited. The name stands in braces: written bare, a
       replay read [1:0] as a command and stopped (issue 2234).}
  proof {[P_has src/actions.c {av[ac++] = "-copy";}]
         && [P_has src/actions.c {av[ac++] = "-mode";}]
         && [P_has src/scheduler.c {if(view && view[0]) tclsetvar("hi_descend_view_path", view);}]
         && [P_has src/save.c {descend_log_line("descend_symbol", n, instname_log, 0, NULL);}]}
}
# issues 2252, 2253, 2254: where a replay of the session log stops, and the name of a file.
startup_quiz::add replay-stops-way-down-that-stays {
  type tf  kind myth  topic {Where a replay stops}
  q   {A session went down into the block x1 and drew a wire there. You give its log again
       on a bench where x1 is a resistor. The way down answers 0 and the replay draws the
       wire on the bench.}
  ok  false
  why {A way down that does not go down stops the replay: the Command window comes forward
       and says replay STOPPED with the line, that the window did not go one level down
       and why, and that no later line was carried out. Typed by hand or called by a
       script the command answers 0 as before (issue 2253).}
  proof {[P_has src/scheduler.c {tcl_call("replay_stop_down", argv[a + 1], why, moved ? "1" : "0");}]
         && [P_body ::replay_stop_down {the window did not go one level down}]
         && [P_body ::replay_action_log_run replay_stop_front]
         && [P_body ::descend_inst_no_go typed_line_declined]}
}
startup_quiz::add replay-stops-tab-line-that-makes-none {
  type tf  kind shipped  topic {Where a replay stops}
  q   {A session log holds the line of a tab the session made. You give it again in an
       xschem that already shows that file in a tab and answer Cancel at Already open.
       The replay stops at that line.}
  ok  true
  why {No tab came of the line, so this xschem is not as the session was: the replay
       stops there and says so. The lines of the Descend form's New tab and of Open in
       new window stop it the same way. Your own Cancel at Already open is not such a
       line: the session log holds it as a comment, or as the line of the tab that came
       in front, so that log replays without the box (issue 2252).}
  proof {[P_has src/scheduler.c {static int replay_tab_stop(Tcl_Interp *interp, const char *line, const char *f, const char *why, int files)}]
         && [P_body ::tab_made_none tab_line_log]
         && [P_body ::open_sub_schematic tab_door_wraps]
         && [P_body ::hi_descend_newwin tab_door_wraps]
         && [P_body ::libmgr::open_view tab_door_log]}
}
# Issues 2292 to 2298: the session log's door lines, and what a replay holds. The topics
# {The replay door} and {Replaying the session log} are full.
startup_quiz::add tab-bar-plus-is-a-log-line {
  type tf  kind shipped  topic {What the session log holds}
  q   {You make a tab with the + of the tab bar, click back to the first tab and draw a
       wire. That session's log, given again in a fresh xschem, makes the tab and draws
       the wire on the first sheet.}
  ok  true
  why {The + writes its line (xschem new_schematic create) since issue 2292. Before, the
       log held the click on a tab that no line had made, and a replay stopped there.
       Every close of a tab writes that tab's own line before the close's line,
       whichever door closes, and Close tab on the one tab writes xschem exit.}
  proof {[P_body ::tab_add_by_hand {tab_door_log {xschem new_schematic create} $st}]
         && [P_body ::tab_ctx_cmd {tab_close_line $was}]
         && [P_has src/xinit.c {"catch {tab_line_log 1}" : "catch {tab_line_log}");}]}
}
startup_quiz::add ctrl-w-on-the-one-tab-is-a-log-line {
  type tf  kind myth  topic {Closing a tab}
  q   {With one tab open you press Ctrl-w, the sheet is cleared, and you draw on the
       empty sheet. The session's log holds nothing of the clear, so given again it
       draws on the sheet you had closed.}
  ok  false
  why {Since issue 2292 the key writes the line File > Close schematic writes there,
       xschem exit, after the tab's own line and the way up where the tab stood in a
       block. A close that saves at its question writes the tab's line before the
       save's line, so a replay saves the sheet the session saved.}
  proof {[P_body ::close_schematic_window {close_one_tab $door}]
         && [P_body ::close_one_tab {xschem log_action [tab_close_line $was]}]
         && [P_body ::hierarchy_ask {tab_line_way_up save}]}
}
startup_quiz::add save-answered-no-is-a-comment {
  type tf  kind myth  topic {Session log: doors given up}
  q   {You delete everything on a saved sheet, press Save and answer No at Save an empty
       sheet?. Later you give that session's log again on the same file. The replay
       writes the empty sheet over your design.}
  ok  false
  why {A save that was answered No is a comment in the log (# not saved, answered No:
       xschem save), so a replay saves nothing there. Until issue 2293 the line was live
       and the replay did write the empty sheet. File > Open in new window left at its
       form is a comment too.}
  proof {[P_has src/scheduler.c {(!saved && save_schematic_failed() == 2)}]
         && [P_has src/callback.c {(wrote_ != 1 && save_schematic_failed() == 2)}]
         && [P_has src/scheduler.c {log_action("# declined: xschem load_new_window");}]}
}
startup_quiz::add replay-entry-writes-its-file {
  type tf  kind myth  topic {The replay door's own line}
  q   {In one session you replay a log with Tools > Replay action log.... That session's
       own log, given again later, opens the file chooser and waits for you.}
  ok  false
  why {The entry writes the door's command with the file you chose, the count of its
       bytes and their checksum, so the log replays what that file held with no chooser.
       If another file stands under that name by then, the replay stops at the line and
       says so. A chooser you left is a comment (issue 2294).}
  proof {[P_body ::replay_dialog_line {replay_door_line $path $rec}]
         && [P_body ::replay_action_log_dialog {replay_dialog_line $press_}]
         && [P_body ::replay_action_log_run {that file is not the log the session replayed}]}
}
startup_quiz::add typed-replay-command-writes-door-line {
  type tf  kind myth  topic {The replay door's own line}
  q   {You type replay_action_log <file> in the Command window. The session's log holds
       the line as you typed it, with the name of the file alone.}
  ok  false
  why {The log holds the door's command with the file, the count of its bytes and their
       checksum, as the menu's entry writes it. Given again when another file stands
       under that name, the replay stops at the line and carries out nothing of that
       file (issue 2294).}
  proof {[P_body ::replay_action_log {replay_door_typed_line 1 $file $rec_ replay_action_log}]
         && [P_body ::replay_door_typed_line {door_is_whole_line $own [list $cmd]}]}
}
# Issue 2363: a log given again by the door's line of another log, where it stops at a
# line the session's replay did not stop at, ends that log too.
startup_quiz::add replay-inner-stop-ends-outer-log {
  type tf  kind myth  topic {The replay door's own line}
  q   {A session's log holds the line replay_action_log_run <file> ..., as you gave another
       log there and it ran to its end. Given again, that other log stops at a line. The
       replay then carries out the session's later lines all the same.}
  ok  false
  why {A log that stops where it did not stop in the session ends the log that gave it:
       the door's line stops too, with a sentence of its own in the Command window, and
       no later line is carried out. Where the session's own replay had stopped, the
       door's line holds that line's number after the record, and a replay that stops
       at the same line goes on as the session did (issue 2363).}
  proof {[P_proc ::replay_ended_sentence] && [P_proc ::replay_ended_line] && [P_proc ::replay_ended_word]
         && [P_has src/xschem.tcl {if {$inside_ && ($at eq {} || $at ne $::replay_ended_at)} { return -code error [replay_ended_sentence $path $::replay_ended_at $at] }}]
         && [P_has src/xschem.tcl {if {!$inside_ && $rc && !$stopped} { lappend rec_ [replay_ended_word $::replay_ended_at] }}]}
}
startup_quiz::add execute-tcl-replay-asks-over-unsaved-work {
  type tf  kind shipped  topic {Replay over unsaved work}
  q   {You have unsaved edits and evaluate replay_action_log_run <file> in Tools >
       Execute TCL command. The door asks its one question first, as the menu's entry
       does.}
  ok  true
  why {Since issue 2294 the replay door's three commands ask there too: Replay here
       anyway? Yes replays, No carries out nothing. A script, a proc and a timer that
       call the door are not asked.}
  proof {[P_body ::replay_door_by_hand {replay_door_tclcmd $level}]
         && [P_body ::replay_door_tclcmd tclcmd_under_way]}
}
startup_quiz::add typed-load-two-files-logs-both {
  type tf  kind shipped  topic {Typed commands}
  q   {In a new, untouched window you type xschem load a.sch b.sch. a.sch fills the
       window and b.sch gets a tab. The session log holds a line for each of the two
       files.}
  ok  true
  why {Until issue 2295 it held the first file alone, and a replay then drew on the
       wrong sheet. Each further file that made its tab has its own line now (xschem
       load -gui {file}).}
  proof {[P_has src/scheduler.c {if(own_first && tcl_braceable(f)) log_action("%s {%s}", ldl, f);}]}
}
startup_quiz::add typed-line-keeps-commands-after-a-door {
  type tf  kind shipped  topic {Typed commands}
  q   {You type xschem load ; xschem wire 0 0 100 0 in the Command window and leave the
       Load form. The wire is drawn. The session log holds the wire.}
  ok  true
  why {The door you gave up is a comment, and every other command of the line that ran
       is a line of its own, before and after the door. Until issue 2296 the commands
       typed after the door were in no line, and a replay ended short of the session.}
  proof {[P_body ::door_press_declined {door_typed_given_up $line}]
         && [P_has src/actions.c {set ::door_given_up_ [door_typed_given_up}]}
}
startup_quiz::add replayed-second-view-asks {
  type tf  kind myth  topic {Where a replay stops}
  q   {A log opens bench.sch in a new tab. You give it again in an xschem whose window
       already shows bench.sch. The replay makes a second view of the sheet without a
       word.}
  ok  false
  why {A replayed line that would open the sheet in front a second time asks Already
       open first, as a hand is asked. OK makes the second view and goes on; Cancel
       stops the replay at that line (issue 2297).}
  proof {[P_has src/xinit.c {if(!line_of_replay) return 1;}]}
}
startup_quiz::add replay-presses-no-simulate {
  type tf  kind myth  topic {Simulate button}
  q   {A session log holds the menu bar's Netlist and Simulate. You give it again with
       Tools > Replay action log.... The netlist is written again and the simulator is
       started.}
  ok  false
  why {While the replay runs no netlist is written, no simulation is started and none
       is stopped, whether a line of the log asks or a proc or a timer the log set
       going: each says one sentence with the entry to press, and the door counts them
       at its end. Tools > OP Analyzer is not opened either. What a timer of the log
       does after the replay has ended is not held (issue 2298).}
  proof {[P_body ::simulate_from_button {replay_editor_held}]
         && [P_body ::simulate {replay_editor_held sim}]
         && [P_body ::replay_editor_held {![replay_under_way]}]
         && [P_has src/scheduler.c {if(replay_line_held("netlist", own)) return TCL_OK;}]
         && [P_has src/opa_window.tcl {::replay_editor_held opa]}]}
}
startup_quiz::add log-writes-file-name-once {
  type tf  kind myth  topic {Where a replay stops}
  q   {xschem was started with LC_ALL=C, or by another xschem. A file name with an accented
       letter goes into its session log with each byte of the letter encoded once more.}
  ok  false
  why {Such an xschem writes the log in the encoding it reads it in: the name is in the
       file as the disk has it, once. An xschem started in a UTF-8 locale wrote the name
       once before and writes the same bytes now (issue 2254).}
  proof {[P_has src/util.c {static int log_external(void)}]
         && [P_has src/util.c {if(!e || !strcmp(e, "utf-8")) return 0;}]}
}
# Issue 2329: after a replay the keyboard is back where the run was started from.
startup_quiz::add replay-hands-keyboard-back {
  type tf  kind myth  topic {Where a replay stops}
  q   {You give a session log again with Tools > Replay action log, started from a sheet. The
       log opens the Library Manager. When the replay ends you must click the sheet before
       a key such as w reaches it.}
  ok  false
  why {Since issue 2329 the keyboard goes back to the sheet when the replay ends, and again
       a few times in the first second, because a window the log opened is given the
       keyboard late. No window is raised. Nothing is handed back if you moved the pointer
       or typed during a long replay: then one click on the sheet does it.}
  proof {[P_proc ::replay_kb_back] && [P_proc ::replay_kb_give]
         && [P_body ::replay_kb_give {focus $to}]
         && [P_has src/xschem.tcl {set replay_kb_grace 250}]}
}
# Issue 2358: the lines of a Waveforms window that a replay passes where that window is not
# open.
startup_quiz::add replay-passes-waveforms-window-lines {
  type tf  kind shipped  topic {Where a replay stops}
  q   {You set a marker in a Waveforms window with the key m and closed that window. You give
       the session's log again in a fresh xschem, where no Waveforms window is open. The
       replay passes those two lines with a note and goes on.}
  ok  true
  why {The marker's line and the close's line name their Waveforms window (wviewer::marker,
       wviewer::close). A replay starts no simulation, so that window may not be there: such
       a line is passed, the Command window says which, and the end sentence counts them.
       Where the window is open the marker is set and the window closed (issue 2358).}
  proof {[P_proc ::replay_line_passed]
         && [P_body ::wviewer::marker {replay_line_passed}]
         && [P_body ::wviewer::close {replay_line_passed}]
         && [P_body ::wviewer::close_line {wviewer::log_action [list wviewer::close $token]}]
         && [P_has src/draw.c {wviewer::marker_line_head}]
         && [P_body ::replay_runs_say {passed}]}
}
# Issue 2363, under {Separate windows} ({Where a replay stops} is full): the log says which
# name a tab or window got where a Waveforms window had taken a place.
startup_quiz::add replay-follows-window-name-of-log {
  type tf  kind myth  topic {Separate windows}
  q   {A Waveforms window was open when you made a second schematic window with Ctrl-n and
       drew in both. In a fresh xschem that window gets another internal name, so the
       session's log given again there stops at the second window's first line.}
  ok  false
  why {Where a Waveforms window has taken a place, the log holds the name each new tab or
       window got: xschem new_schematic made .x2.drw, right after the line that made it. A
       replay keeps that name beside the name the tab or window gets here and carries the
       later lines there, so it ends as the session did. A line whose window the log cannot
       prove still stops the replay with a sentence (issue 2363).}
  proof {[P_proc ::replay_made_line] && [P_proc ::replay_name_line]
         && [P_has src/util.c {static const char md[] = "xschem new_schematic made ";}]
         && [P_has src/xinit.c {tclvareval("catch {replay_made_note {", path, "} ", num, "}", NULL);}]
         && [P_has src/scheduler.c {av[0] = "replay_made_line";}]}
}
# Issue 2380, under {Separate windows}: a replay's next line acts in the window the log's own
# lines left current, whatever the pointer did meanwhile.
startup_quiz::add replay-line-stays-in-its-window {
  type tf  kind myth  topic {Separate windows}
  q   {A session log is given again beside a second schematic window. While one of its
       lines waits, your pointer comes to rest on the other window's sheet, so the log's
       later wires are drawn on that other sheet.}
  ok  false
  why {While a line of the log waits, a window or tab that your hand makes current (the
       pointer, a click, a key, a tab, a menu bar or a toolbar) is noted, and before the
       log's next line the window its own lines left current is made current again, with
       no line in any log. If you closed that window meanwhile, the line is not carried
       out and the replay stops there with a sentence (issue 2380).}
  proof {[P_proc ::replay_hold_taken] && [P_proc ::replay_hold_line] && [P_proc ::replay_hold_stop]
         && [P_proc ::replay_hold_reach] && [P_body ::replay_hold_taken {[replay_hold_reach $level]}]
         && [P_body ::replay_action_log {lappend ::replay_hold_files [file normalize $src]}]
         && [P_has src/scheduler.c {if(replay_window_hold(interp, argc, argv) != TCL_OK) return TCL_ERROR;}]
         && [P_has src/scheduler.c {replay_window_taken(was, depth > 0 && depth < REPLAY_FRAMES ? replay_frame_level[depth] : 0);}]
         && [P_has src/xinit.c {replay_window_closing(); /* issue 2380: the sheet of a tab that goes}]}
}
# Issue 2400, under {Separate windows}: a notice holds the window it is for until it is
# answered; a key or a press on a sheet meanwhile says so and brings the box up.
startup_quiz::add load-notice-keeps-its-window {
  type tf  kind myth  topic {A notice that waits}
  q   {You ask for a new window for a file that is not there, and the box "Unable to open
       file" comes up. On the way to its OK your pointer crosses another window's sheet,
       so that other sheet is the one that is cleared when you press OK.}
  ok  false
  why {The window the notice is for stays the current one until you answer it: a pointer
       over another sheet only visits, no new tab or window is made meanwhile, and that
       window's close button is refused. A key or a click on a sheet that was open before
       brings the box up, and the status line there reads "Answer the notice first: ...";
       the new window's own sheet takes no key or click until its notice is answered
       (issue 2400).}
  proof {[P_proc ::alert_wait] && [P_proc ::notice_answer_first] && [P_proc ::notice_refuses_new]
         && [P_body ::alert_wait {notice_stand 1 $txt}]
         && [P_body ::notice_answer_first {Answer the notice first: $::notice_text}]
         && [P_has src/save.c {mark = xctx->semaphore ? 0 : window_wait_mark();}]
         && [P_has src/save.c {if(xctx != own && window_ctx_alive(own)) new_schematic("switch", own->current_win_path, "", 1);}]
         && [P_has src/xinit.c {tcleval("notice_refuses_new")[0] == '1') return window_count;}]
         && [P_has src/callback.c {tclvareval("notice_answer_first ", win_path, NULL);}]}
}
# issue 2327: the setting of a ticked or radio entry of a menu bar is a line of the log; a
# pick in a menu of Tk's own file chooser is none.
startup_quiz::add log-menu-tick-holds-value {
  type tf  kind myth  topic {Session log: menu picks}
  q   {You tick Options > Netlist format / Symbol mode > Flat netlist and press Netlist. The
       session log, given again in a fresh xschem, leaves Flat netlist unticked, so Netlist
       then writes the hierarchical netlist.}
  ok  false
  why {A pick of a ticked or radio entry of a window's menu bar writes the setting's own
       line too: here set ::flat_netlist 1, and then the entry's line. Given again, the log
       ends with those entries ticked as in the session, and Netlist writes the session's
       netlist. A log written before this change holds no such line and replays as it did
       (issue 2327).}
  proof {[P_body ::menu_invoke_logged {xschem log_action [list set $var $val]}]
         && [P_proc ::menu_pick_setting]
         && [P_has src/xschem.tcl {add checkbutton -label "Flat netlist" -variable flat_netlist}]}
}
startup_quiz::add log-holds-no-line-of-tks-chooser {
  type tf  kind shipped  topic {Session log: menu picks}
  q   {In the file chooser of Tools > Replay action log... you pick another entry of Files
       of type, or a folder from the Directory menu. That pick writes no line into the
       session log.}
  ok  true
  why {The chooser's two menus are Tk's own, and a pick there only changes what the chooser
       shows; what the door did is in the door's own line. Before, each such pick wrote a
       line of Tk's, and one of them stopped that log when it was given again. A log
       written before still holds such lines (issue 2327).}
  proof {[P_body ::menu_invoke_logged {[::menu_pick_is_tks $w $cmd]}]
         && [P_body ::menu_pick_is_tks {.__tk_}]
         && [P_has src/xschem.tcl {-label "Replay action log..." -command {replay_action_log_dialog}}]}
}
startup_quiz::add log-setting-key-holds-value {
  type tf  kind myth  topic {Session log: menu picks}
  q   {You press : over the sheet, which ticks Flat netlist, and then Netlist. The key
       writes no line into the session log, so that log, given again, leaves Flat netlist
       unticked, and the next Netlist writes the hierarchical netlist.}
  ok  false
  why {A key that ticks an entry of the menu bar or moves a radio group writes what a pick
       of that entry writes: the setting's line with the value the key left (set
       ::flat_netlist 1), then the entry's command. So it is for 5, Ctrl-b, Alt-b, _,
       Ctrl-Shift-V and Shift-A. Given again, the log ticks Flat netlist; a replay writes
       no netlist, and the next Netlist writes the flat one. An older log holds no such
       line (issue 2327).}
  proof {[P_body ::setting_by_hand_logged {xschem log_action [list set $var $val]}]
         && [P_has src/callback.c {setting_by_hand_logged("flat_netlist")}]
         && [P_has src/xschem.tcl {add checkbutton -label "Flat netlist" -variable flat_netlist}]}
}
# issue 2249: a press with Ctrl held is written as what it did.
startup_quiz::add ctrl-press-line-takes-beside {
  type tf  kind myth  topic {What the session log holds}
  q   {With the Cadence keys you click R1, then drag V1 with Ctrl held: both move. The
       session log writes the Ctrl press as a plain click, so a replay moves V1 alone.}
  ok  false
  why {A press with Ctrl or Shift held, with something selected, lets nothing go, and its
       line says so with the word add: xschem select_at x y add. Replayed, both devices move
       and stay selected. With nothing selected the line is the plain one. With the stock
       mouse that drag is a selection rectangle, which writes its own line (issues 2249,
       2251).}
  proof {[P_has src/callback.c {select_at_add = had_sel;}]
         && [P_has src/callback.c {if(xctx->lastsel == 0) log_one_deselected(&one);}]}
}
# issue 2250: the line of a click carries the pick distance of the view.
startup_quiz::add click-line-carries-pick-distance {
  type tf  kind shipped  topic {What the session log holds}
  q   {The session log's line of a click carries -pick and a distance, and a replay finds
       a wire that was clicked beside it at any zoom.}
  ok  true
  why {A wire is picked within a few pixels of the place, so on the sheet that distance
       follows the zoom. The line names the place the click read (the arrow's, or the snap
       point where the crosshair stands for the pointer) and the distance of its view:
       xschem select_at 10 -60 -pick 15.61082104, and the command looks within it at any
       zoom (issue 2250).}
  proof {[P_has src/util.c {my_snprintf(pickword, S(pickword), " -pick %.10g", pick);}]
         && [P_has src/findnet.c {if(pick_given > 0.0) return pick_given * pick_given;}]
         && [P_has src/scheduler.c {set_pick_dist(pick);               /* issue 2250: 0 = the view's own distance */}]}
}
# issue 2251: a selection rectangle writes its line.
startup_quiz::add rectangle-writes-its-line {
  type tf  kind shipped  topic {Session log: selections}
  q   {A selection rectangle dragged over the sheet writes a line into the session log, so
       a replay of the log selects what the rectangle selected.}
  ok  true
  why {The line is xschem select_inside with the rectangle's four figures and what it did:
       replace (in place of the selection; without it the rectangle added, Shift held),
       touch (dragged to the left), stretch or nostretch, or 0 for the Alt rectangle that
       unselects. It is written also when the rectangle takes nothing and lets the
       selection go; dragged out and back, its line is the largest shape (issue 2251).}
  proof {[P_has src/callback.c {wr("xschem select_inside %s replace%s", box, how);}]
         && [P_has src/callback.c {static double rect_way_box[4];}]
         && [P_has src/scheduler.c {if(!strcmp(argv[i], "replace")) replace = 1;}]}
}
# issue 2251: Escape that lets the selection go writes its line.
startup_quiz::add escape-deselect-writes-its-line {
  type tf  kind shipped  topic {Session log: selections}
  q   {With the setting escape_deselects switched on, Escape that lets your selection go
       writes xschem unselect_all into the session log.}
  ok  true
  why {The setting is off unless you switch it on; with it on, Escape with nothing under way
       lets the selection go. That had no line, so a replay kept the selection and the next
       key acted on it. Now the line is written after the Escape, when something was
       selected before and nothing is after (issue 2251).}
  proof {[P_has src/callback.c {&& !xctx->pin_sel_active) log_action("xschem unselect_all");}]
         && [P_default escape_deselects 0]}
}
# issue 2278: the line of a deselect xschem made for another command goes to the file alone.
startup_quiz::add own-deselect-line-file-only {
  type tf  kind myth  topic {Session log: selections}
  q   {When the Descend form's OK takes you down into a block, the line xschem
       unselect_all it wrote for the selection it let go shows in the Command window.}
  ok  false
  why {That line is one xschem made for another command: it is kept in the session log's
       file, so that a replay selects what the session did, and is not shown. Where the
       way down is refused, two shown lines say what stays selected. A line of your own
       click or press, a command you typed, and a key or a menu entry you bound to a proc
       of your own are shown as before (issue 2278).}
  proof {[P_has src/scheduler.c {else if(own) log_action_noecho("xschem unselect_all");}]
         && [P_has src/scheduler.c {if(!strcmp(argv[a], "own")) own = 1;}]
         && [P_body hi_descend_current {xschem unselect_all own}]
         && [P_body hi_descend_current {xschem log_action -selection}]}
}
# issue 2303: the line of a put-down ends with the word `selected`.
startup_quiz::add put-down-line-selects-what-it-made {
  type tf  kind myth  topic {Session log: selections}
  q   {You click V1, press t, type a text, put it down and press Delete: the text is
       deleted and V1 stays. Tools > Replay action log... on that session's log deletes V1
       and keeps the text.}
  ok  false
  why {The line of a put-down ends in the word selected: given again it lets go what was
       selected and selects what it made, as the line of a paste always did, so the replay
       deletes the text as the session did. The same holds for a symbol, a net label and a
       pin that were put down. A log written before the word replays as it did (issue
       2303).}
  proof {[P_has src/xschem.h {#define PUT_DOWN_SELECTS "selected"}]
         && [P_has src/callback.c {av[10] = PUT_DOWN_SELECTS;}]
         && [P_has src/scheduler.c {put_down_selects(argv[10])}]}
}
# issue 2303: a start that lets the selection go and ends in no put-down has one line in the
# log's file.
startup_quiz::add start-given-up-line-file-only {
  type tf  kind myth  topic {Session log: selections}
  q   {You click V1, press t and then Escape: nothing is selected any more. Tools > Replay
       action log... on that session's log, in a fresh xschem, ends with V1 selected.}
  ok  false
  why {The key let V1 go. With no put-down after it the log's file gets one line for that,
       xschem unselect_all 1 start, written before the next line of the log or when xschem
       ends; the Command window does not show it. Given again it lets the selection go, so
       the replay ends with nothing selected, as the session did (issue 2303).}
  proof {[P_has src/xschem.h {#define START_LET_GO "start"}]
         && [P_has src/callback.c {start_let_go_note(); /* issue 2303: with no put-down after it}]
         && [P_has src/util.c {fputs(START_LET_GO_LINE "\n", actionlog_fp);}]}
}
# issue 2303: the replay door gives up a tool that only waits for a click, and does not
# start with a thing on the pointer.
startup_quiz::add replay-door-gives-up-armed-tool {
  type tf  kind shipped  topic {Session log: selections}
  q   {You draw a wire, and the wire tool stays armed for the next one. Then you pick
       Tools > Replay action log... on a log in which a symbol was put down. The replay
       ends with that symbol selected, as the session that wrote the log did.}
  ok  true
  why {Before its first line the door gives up a tool that only waits for a click, as
       the Escape key does: a wire, a line, or any command that waits for its first
       click. What you have selected stays. With a move or a copy under way, a thing on
       the pointer or a shape begun, the door does not start: the Command window says to
       put it down or press Escape, then replay again (issue 2303).}
  proof {[P_sub escape_armed_tool] && [P_proc ::replay_door_tool_given_up]
         && [P_body replay_action_log_run {replay_door_tool_given_up}]
         && [P_sub in_hand_or_begun] && [P_proc ::replay_door_in_hand]
         && [P_body replay_action_log_run {replay_door_in_hand}]}
}
startup_quiz::add drag-of-unselected-keeps-selection-in-log {
  type tf  kind myth  topic {Session log: moves, clicks}
  q   {You select R1, drag V1 (which was not selected) to another place and press Delete:
       R1 is deleted. Tools > Replay action log... on that session's log deletes V1.}
  ok  false
  why {A drag of an object that was not selected ends with the selection you had before
       the press, and the log now says so: the move's own line ends in the word deselect,
       and one xschem select line follows for each object the drag gave back, so the
       replay deletes R1 as the session did. With nothing selected before the drag the
       word is all that is added (issue 2243).}
  proof {[P_has src/callback.c {if(restored) log_selection_given_back();}]
         && [P_has src/callback.c {restored ? " deselect" : ""}]
         && [P_has src/scheduler.c {if(deselect) unselect_all(1);}]}
  only  {[llength [info commands ::cadence::q_key]] > 0}
}
startup_quiz::add right-button-select-in-log {
  type tf  kind shipped  topic {Session log: moves, clicks}
  q   {Shift + right button on a wire adds it and everything connected to the selection.
       The session log holds that as two lines: the click with the word add, then xschem
       connected_nets.}
  ok  true
  why {Ctrl + right button stops at wire junctions and writes xschem connected_nets 1.
       Both are the commands of the two entries of the Tools menu that carry these buttons
       as their shortcut; before, the log held a plain click, and a replay ended with one
       object selected (issue 2241).}
  proof {[P_has src/callback.c {if(sel.type) { select_connected_nets(1); log_action("xschem connected_nets 1"); }}]
         && [P_has src/callback.c {if(sel.type) { select_connected_nets(0); log_action("xschem connected_nets"); }}]
         && [P_sub connected_nets]}
}
startup_quiz::add descend-command-says-why-when-busy {
  type tf  kind shipped  topic {Busy windows}
  q   {The command hi_descend target=new_tab, run while the window is busy with other
       commands, says why nothing opened: Close the dialog of the command under way first,
       or let it end.}
  ok  true
  why {It used to return without a word (issue 2111). The sentence comes for target=new_tab
       and target=new_window. With target=current, and with no argument (the Descend form),
       the command stays silent there, as before.}
  proof {[P_body hi_descend {newwin_busy_say Descend}]
         && [P_body newwin_busy_say {so nothing was opened ($verb)}]}
}
startup_quiz::add typed-load-new-window-of-an-unreadable-file {
  type tf  kind myth  topic {Typed commands}
  q   {Typing xschem load_new_window <file> in the Command window, for a file that is there
       and that you may not read, opens an empty sheet under that name in a new tab.}
  ok  false
  why {It makes no tab and says the sentence of File > Open: the file cannot be read; make
       the file and the folders of its path readable, then open it again (issue 2112). A
       name that is not there still starts a new cell in a new tab. A script that runs the
       command is answered as before.}
  proof {[P_has src/scheduler.c {typed_load_asks() && load_refused_there(f))}]
         && [P_proc load_refused_say]}
}
# Issue 2267.
startup_quiz::add execute-tcl-dialog-second-press-under-a-box {
  type tf  kind myth  topic {Typed commands}
  q   {In Tools > Execute TCL command, a text that brought up a question (save file?) is
       still waiting for its answer. Shift+Return pressed once more evaluates the text a
       second time.}
  ok  false
  why {The dialog evaluates one text at a time: the second press evaluates nothing and says
       so in the dialog's lower pane, and the text stays as typed. While the question is up,
       Close and the window's corner leave the dialog up, and Escape answers the question
       (Cancel at save file?). Before issue 2267 the second press took Tcl's puts away for
       the rest of the session.}
  proof {[P_proc tclcmd_under_way]
         && [P_body ::tclcmd_ok_button {if {[tclcmd_under_way]} { tclcmd_say {Nothing was evaluated.} ; return }}]
         && [P_body ::tclcmd_close {if {[tclcmd_held]} { tclcmd_say {The dialog stays open.} ; return }}]}
}

# Issues 2192 and 2231, under a topic of their own ({Replaying the session log} and {CIW and
# action log} are full).
startup_quiz::add door-given-up-leaves-a-comment-in-the-log {
  type tf  kind myth  topic {Session log: doors given up}
  q   {You press File > Open, look at the Load form and leave it with Cancel. The session
       log then holds the line xschem load, and a replay of that log brings the Load form up
       and waits there.}
  ok  false
  why {The log holds the comment '# declined: xschem load': a door that did nothing leaves
       no live line, so a replay does not wait at a form the session gave up (issue 2192).
       The same for File > Save as given up, for File > Open selected schematic in new
       window when it is refused, and for Properties > Edit, View and Edit with editor
       refused while the form of a text is up.}
  proof {[P_proc door_line_is] && [P_proc newwin_door_refused]
         && [P_has src/actions.c {door_press_declined {xschem load}}]
         && [P_has src/actions.c {door_press_declined {xschem saveas}}]
         && [P_body form_up_say {door_press_declined [list xschem}]}
}
startup_quiz::add close-schematic-ok-writes-the-answered-discard {
  type tf  kind shipped  topic {Session log: doors given up}
  q   {File > Close schematic on the only tab, with unsaved changes on the sheet, asks
       whether to drop them. After OK the session log holds xschem exit force, so a replay
       of that log clears the sheet without asking the question again.}
  ok  true
  why {The line says the discard was answered (issue 2231). Before, the log held the bare
       xschem exit: replayed on a display it asked the box again, and without a display it
       kept the autosave file of the edits the session had dropped. Cancel writes the
       comment '# declined: xschem exit', and a sheet with nothing unsaved writes xschem
       exit, both as before. One level down in a block the line is still the bare one.}
  proof {[P_body close_schematic_entry {set line {xschem exit force}}]
         && [P_body close_schematic_entry {set line {# declined: xschem exit}}]}
}
startup_quiz::add open-yes-then-form-left-logs-the-save {
  type tf  kind shipped  topic {Session log: doors given up}
  q   {The sheet has unsaved edits. You press File > Open, answer Yes at 'save file?' and
       then leave the Load form with Cancel. The session log holds a line for that save.}
  ok  true
  why {The Yes wrote the file, so the log holds xschem save and then the comment
       '# declined: xschem load' (issue 2192): given again, the log saves the sheet and
       opens no form. Where a file is chosen at the form, the log holds xschem save and
       then the load with the file's name.}
  proof {[P_proc door_press_is_own]
         && [P_has src/actions.c {door_press_is_own {xschem load}}]}
}
startup_quiz::add quit-yes-save-names-its-tab {
  type tf  kind shipped  topic {Session log: doors given up}
  q   {Three tabs hold unsaved edits. You press File > Quit Xschem, answer Yes for a tab
       that is not in front and Cancel for another. The session log says which tab was
       saved.}
  ok  true
  why {Before that save's line the log holds the tab's own line with the sheet it showed,
       xschem new_schematic switch <tab> <file> (issue 2232). Given again, a replay saves
       that sheet; where the tab of that name holds another sheet it stops and saves none.}
  proof {[P_proc quit_save_window] && [P_proc tab_line_log]
         && [P_body hierarchy_ask {quit_save_window}]
         && [P_has src/scheduler.c {lines after this one would be carried out on another sheet. "}]}
}
startup_quiz::add replay-missing-tab-goes-on {
  type tf  kind myth  topic {Session log: doors given up}
  q   {A session log is given again through Tools > Replay action log. One of its lines
       names a tab that is not open now. The replay goes on, on the tab in front.}
  ok  false
  why {The replay stops at that line and says so in the Command window (issue 2232): the
       lines after it would land on another sheet. Open the tabs as the session had them,
       then give the log again.}
  proof {[P_has src/scheduler.c {that name is open here, so the lines after this one would land on another sheet}]}
}
startup_quiz::add direct-plot-agrees-on-a-result-noted-noise {
  type mc  kind howto  topic {ASE-L plot refusals}
  q   {In Results > Select you pick a saved result that the list names as noise, and
       its file holds a DC sweep too. With Direct Plot you then pick a net on the
       sheet. What happens?}
  a   {{The net is refused: every door reads the result as noise, and the Waveform Viewer stays as it was}
       {The net is drawn from the sweep in the file, while the plot button and Ctrl-R show noise}
       {The viewer moves to the noise spectra first and then refuses the net}
       {The selection is put back on the last run}}
  ok  0
  why {A result picked as noise is read as noise by every door: the plot button,
       Ctrl-R and a Direct Plot. A noise result holds spectra and no nets, so the
       Command window says how to see the net: select a result of another analysis
       in Results > Select and press ~, then make the Direct Plot again. The refusal
       comes before anything is read, so the curves on the screen stay.}
  proof {[P_proc ::ase::ui::dp_noise_unread]
         && [P_body ::ase::ui::dp_finish {$sim_t ne {noise} && [ase::ui::noted_noise_held $key [ase::last_rawfile $key]]}]
         && [P_order src/ase_window.tcl {set pre2210 [ase::ui::dp_noise_unread $key $pf $rf $sim_t $vcds $queue]} {catch {set kept [wviewer::plot_keep $key $rf $sim_t $vcds [ase::ui::run_after_read $key]]}}]}
}
startup_quiz::add nothing-plotted-goes-at-the-next-run {
  type mc  kind howto  topic {Status rows}
  q   {A run plots nothing, and both the ASE-L window and the Waveforms window say
       'Nothing plotted: ...; see the Command window'. When does that word go?}
  a   {{From both windows when the next run starts, also a campaign or Re-run Point; and at the next plot}
       {From the ASE-L window when the next run starts, from the Waveforms window only at the next plot}
       {From both only when a later run has plotted something}
       {After a few seconds}}
  ok  0
  why {The word speaks of the run before. The next run's start takes it from the line
       over the ASE-L status bar and from the Waveforms window's status row together,
       whether that run then plots, fails or is a campaign that plots nothing. A
       plot that again has nothing to draw puts it back.}
  proof {[P_body ::ase::ui::set_status {if {$what eq {running}} { catch {ase::ui::plot_why $key} }}]
         && [P_body ::ase::ui::camp_run {ase::ui::set_status $key running}]
         && [P_body ::ase::ui::plot_why {wviewer::status_note $key {}}]}
}
startup_quiz::add selected-result-not-read-short-form {
  type mc  kind howto  topic {Status rows}
  q   {A saved result is selected in Results > Select and its folder is moved away. You
       press Ctrl-R in the Waveforms window, which is in front of the Command window.
       Where do you see that the last run was read instead?}
  a   {{A short form, 'Selected result not read ...', on the Waveforms status row and over the ASE-L status bar}
       {Only in the Command window, behind the other windows}
       {In a box that must be answered}
       {In the title of the Waveforms window}}
  ok  0
  why {The whole line (which result, which folder is gone, what was read instead) is
       in the Command window. A short form stands where you look: on the status row
       of the Waveforms window and over the ASE-L status bar, after Ctrl-R, the plot
       button, a Direct Plot, a Plot Difference and Alt-Shift-P alike. It goes when
       the result is read again, when you pick another one, and at the next run
       (not at a Re-run Point).}
  proof {[P_body ::ase::ui::viewaway_short_words {Selected result not read}]
         && [P_body ::ase::ui::viewaway_note {catch {ase::ui::viewaway_short $key 1}}]
         && [P_body ::ase::ui::viewaway_short {after idle [list ase::ui::viewaway_short_row $key]}]
         && [P_body ::ase::ui::set_status {if {$what eq {running}} { catch {if {[ase::ui::viewaway_is $key]} { ase::ui::viewaway_short $key 1 }} }}]
         && [P_body ::ase::ui::campres_rerun {catch {if {[ase::ui::viewaway_is $key]} { ase::ui::viewaway_short $key 1 }}}]}
}
startup_quiz::add direct-plot-refused-short-form {
  type mc  kind howto  topic {Status rows}
  q   {The Waveforms window shows a noise result. With Direct Plot you click a net on
       the sheet and press ESC. A noise result holds no nets, so nothing is plotted.
       Where do you see that?}
  a   {{A short form 'Direct Plot: nothing plotted ...' in the Waveforms, ASE-L and schematic windows}
       {Only in the Command window, which the schematic window covers at that moment}
       {In a box that must be answered}
       {Nowhere: the click is dropped}}
  ok  0
  why {The whole line (which net, why, the cure) is in the Command window. A short
       form stands where you look: on the status row of the Waveforms window, over
       the ASE-L status bar, and in the status line of the schematic window you
       clicked in. The curves stay as they were. The first two go at a Direct Plot
       that draws, at the next plot and run; the third at your next click there.
       The operating point alone says it too.}
  proof {[P_body ::ase::ui::dp_refused_short_words {Direct Plot: nothing plotted}]
         && [P_body ::ase::ui::dp_finish {catch {ase::ui::dp_refused_short $key}}]
         && [P_body ::ase::ui::dp_refused_short {ase::ui::plot_why $key [ase::ui::dp_refused_short_words]}]
         && [P_body ::ase::ui::dp_refused_short {catch {ase::ui::dp_refused_field $key}}]
         && [P_body ::ase::ui::dp_refused_field {xschem statusmsg -hold -polite -win $win}]}
}
startup_quiz::add direct-plot-noise-result-no-spectrum-cause {
  type tf  kind myth  topic {ASE-L plot refusals}
  q   {A saved result that Results > Select lists as noise, and whose file holds the
       noise totals and no spectrum, is selected. A Direct Plot of a net then says
       'unknown token' and nothing more.}
  ok  false
  why {After the line for the net, one sentence says the cause (issue 2276): nothing
       was read from the selected result, because it is noted noise and its file holds
       no noise spectrum, so the net was looked for in what the Waveform Viewer showed.
       Pick a result that holds the net in Results > Select, then make the Direct Plot
       again.}
  proof {[P_body ::ase::ui::dp_nospectrum_words {it is noted noise and its file holds no noise spectrum}]
         && [P_body ::ase::ui::dp_finish {set ns2276 [ase::ui::dp_nospectrum_words $key $rf]}]}
}
startup_quiz::add selected-result-file-gone-doors-read-last-run {
  type mc  kind howto  topic {ASE-L plot refusals}
  q   {A saved result is selected in Results > Select. In a terminal its results file
       is deleted; its folder stays. You press the plot button (~). What happens?}
  a   {{The last run is plotted, and one line names the selected result, the file that is gone and what was read}
       {Nothing is plotted: 'ase: no results; run a simulation first'}
       {The saved result is plotted from memory}
       {The selection is put back on the last run}}
  ok  0
  why {Ctrl-R, the plot button, a Direct Plot, a Plot Difference and Alt-Shift-P read
       the last run and say one sentence (issue 2277), also when the file went before
       you selected the result: the saved folder's own record names it. The title
       stops naming the saved result and the Value column holds the last run's
       figures. With the file back, Ctrl-R reads the saved result again, and the
       column follows.}
  proof {[P_proc ::ase::ui::sel_file_away]
         && [P_body ::ase::ui::plot_outputs {catch {ase::ui::sel_file_lift $key}}]
         && [P_body ::ase::ui::pd_finish {catch {ase::ui::sel_file_lift $key}}]
         && [P_body ::ase::ui::sel_file_away {[lsearch -exact [ase::state_get $m files] [file tail $what]] >= 0}]
         && [P_body ::ase::ui::viewaway_note {catch {ase::ui::valfill_soon $key}}]
         && [P_body ::ase::ui::lbl_reload_sel_away {is a link to a file that is not there}]
         && [P_body ::ase::result_view {if {[info exists viewlift($key)]} { return {} }}]}
}
startup_quiz::add failed-run-title-names-saved-result-in-view {
  type tf  kind shipped  topic {Status rows}
  q   {A saved result is selected and drawn in the Waveforms window. You start a run
       and it fails. The ASE-L title bar and status bar then name the saved result
       again, because its curves are still what the Waveforms window holds.}
  ok  true
  why {A launch takes the view back to the last run, so the name leaves both bars
       while the run goes. A run that ends well draws its own curves. A run that
       fails, or that Simulation > Stop ends, leaves no new result, so the saved
       result's curves stay, and both bars name it again (issue 2277) until other
       curves are read, you select a result, or the next run starts.}
  proof {[P_body ::ase::ui::run_finished {catch {ase::ui::heldview_failed $key}}]
         && [P_body ::ase::ui::result_view_suffix {catch {set v [ase::ui::heldview_is $key]}}]
         && [P_body ::ase::ui::run_started {catch {ase::ui::heldview_before $key 1}}]}
}

# ------------------------------------------------------------- ASE-L simulator options
startup_quiz::add ase-global-options-grey-default {
  type mc  kind howto  topic {ASE-L simulator options}
  q   {In ASE-L, Simulation > Options... opens on the tab 'Global'. A field there shows a
       value in grey italics. What does that say?}
  a   {{Nothing is input: the tool-tip says where the figure comes from; nothing is written into the deck for it}
       {The option is switched off and cannot be set}
       {The value was set in another session}
       {The value is out of range}}
  ok  0
  why {With nothing input a field of the 'Global' tab shows what the form could read: the
       simulator's default, asked from the executable, or what a start-up file or an
       .options line of the schematic's own text sets. The tool-tip says which, and what
       was not read. Type a value to set the option; empty the field to go back. The tab
       'All options' holds every option.}
  proof {[P_proc ::ase::ui::gopt_build] && [P_body ::ase::ui::gopt_style {-slant italic}]
         && [P_body ::ase::ui::gopt_tab_label {return {Global}}]
         && [P_body ::ase::opt_default_for {source asked}]
         && [P_body ::ase::opt_default_for {source startup}]
         && [P_body ::ase::ui::gopt_default {dict set d runs $v}]
         && [P_body ::ase::ui::gopt_sheet {why stale}]
         && [P_body ::ase::ui::gopt_tip_text {An included file was not read}]}
}

startup_quiz::add ase-simulator-asked-not-version {
  type tf  kind myth  topic {ASE-L simulator options}
  q   {ASE-L finds out what a newer ngspice can do by comparing its version number with
       a list of versions.}
  ok  false
  why {No version number is compared anywhere. ASE-L asks the executable itself: an
       ngspice that has the switch --features lists what it has, and after Detect its
       entry in Setup > Simulators... says that it answered. An executable without the
       switch is measured with small probe decks, as before. What the program said is
       kept by the file's path, date and size, so a rebuilt simulator is asked again.}
  proof {[P_proc ::ase::feature_is] && [P_proc ::ase::sim_features_at]
         && [P_proc ::ase::feature_why_not]
         && [P_body ::ase::backend::ngspice::features_argv {[list --features]}]
         && [P_body ::ase::sim_features_kept {ase::cap_stale [dict get $stored stamp] $live}]
         && [P_body ::ase::backend::ngspice::features_parse {why noswitch}]}
}

startup_quiz::add ase-tran-accuracy-word {
  type mc  kind howto  topic {ASE-L simulator options}
  q   {One transient of an ASE-L bench is to run tighter than usual, with what Spectre
       calls errpreset. How is that asked for?}
  a   {{In Analyses > Choose..., tran, the row Accuracy: conservative}
       {By typing a smaller reltol into every analysis of the bench}
       {By renaming the transient's handle to conservative}
       {It cannot be asked for from ASE-L}}
  ok  0
  why {The form of tran has the row Accuracy: conservative, moderate, liberal. moderate
       writes nothing. Another word is written as an option above that transient and
       taken back after it, so the other analyses keep their figures; the Analyses list
       shows it. The row is live when the ngspice chosen says it has the option; else it
       is greyed and says why, and a run that asks for the word is refused.}
  proof {[P_proc ::ase::ui::chana_choice_row] && [P_proc ::ase::preset_refusals]
         && [P_has src/ase.tcl {feature capability.accuracy option accuracy}]
         && [P_body ::ase::backend::ngspice::preset_lines {option $option=$word}]
         && [P_body ::ase::backend::ngspice::preset_lines {option $option=$back}]
         && [P_body ::ase::preset_row_offences {choose $dflt for $cap}]
         && [P_body ::ase::ui::form_is_absent {ase::preset_default $sim $type $field}]
         && [P_body ::ase::ui::arg_summary {ase::ui::preset_summary $sim $row}]}
}

startup_quiz::add ase-global-option-rule-of-the-executable {
  type mc  kind howto  topic {ASE-L simulator options}
  q   {In ASE-L, Simulation > Options..., tab 'Global', the field of itl4 shows
       10 (runs as 100). With an ngspice that answers --features, where does the form
       say why?}
  a   {{In the field's tool-tip: the executable's own sentence, with its file named}
       {In the Command window, after the next run}
       {In the netlist, as a comment line}
       {Nowhere: the form shows defaults only}}
  ok  0
  why {Where the ngspice that will run answers --features, a field's tool-tip quotes the
       rule that executable states for the option ('a value below 100 runs as 100';
       also itl1, maxord, trtol, reltol, method), and the row's label carries the unit it
       states, as in abstol (A). The default in the field is still found by a small deck
       started as a run is. A stock ngspice shows the tab's own unit and sentence.}
  proof {[P_proc ::ase::opt_stated] && [P_body ::ase::opt_stated {option.$name.$k}]
         && [P_body ::ase::ui::gopt_tip_text {states for $name: $_xrule.}]
         && [P_body ::ase::ui::gopt_label {ase::opt_stated [ase::ui::gopt_feat $key] $name}]
         && [P_body ::ase::backend::ngspice::option_default_note {runs as 100}]
         && [P_body ::ase::ui::gopt_tab_label {return {Global}}]}
}

startup_quiz::add ase-tran-temp-schedule {
  type mc  kind howto  topic {ASE-L Choose Analyses}
  q   {The temperature of a circuit is to change in the middle of one transient of an
       ASE-L bench: 27 degrees, then 125 from 1 ms on. How is that asked for?}
  a   {{In Analyses > Choose..., tran: tick Dynamic Parameter and type the pairs 0 27 1m 125}
       {By two transients in the same bench, one for each temperature}
       {By a temperature sweep of the dc analysis}
       {It cannot be asked for from ASE-L}}
  ok  0
  why {The form of tran has the box Dynamic Parameter. Ticked, it takes pairs of a time
       and a temperature, and an update step: left empty, the temperature steps at each
       time; with a step it follows the line between the pairs. A line under them reads
       the schedule back. The box is live when the ngspice chosen says it has the
       feature; else it is greyed and says why, and such a run is refused.}
  proof {[P_proc ::ase::ui::chana_sched_under] && [P_proc ::ase::tsched_refusals]
         && [P_has src/ase.tcl {sched gate feature capability.tran-temp param temp}]
         && [P_body ::ase::backend::ngspice::tran_schedule {append out " param_step=$step"}]
         && [P_body ::ase::tsched_feature_offences {or untick $cap}]
         && [P_body ::ase::ui::arg_summary {ase::ui::tsched_summary $sim $row}]}
}

startup_quiz::add ase-tran-infotimes {
  type mc  kind howto  topic {ASE-L Choose Analyses}
  q   {A transient of an ASE-L bench is to show, on the schematic, the gm and the current
       of every transistor as they are 5 ns into the run. What gives them?}
  a   {{5n in the tran form's 'Operating points at times (infotimes)'; then Annotate > Transient Operating Points}
       {Results > Annotate > Operating Point info, with the viewer's cursor at 5 ns}
       {A second bench whose transient stops at 5 ns}
       {Nothing: a device has such values only at the operating point}}
  ok  0
  why {The form of tran takes a list of times (infotimes in Cadence's form). The
       simulator keeps every device's operating point at each time the run reaches.
       Results > Annotate > Transient Operating Points puts the values of a kept time
       on the sheet, each block headed by its time (several kept: a list asks which).
       The field is live when the ngspice chosen says it has the feature; else it is
       greyed and says why.}
  proof {[P_proc ::ase::ui::annot_top_show] && [P_proc ::ase::itimes_report]
         && [P_has src/ase.tcl {label {Operating points at times (infotimes)}}]
         && [P_body ::ase::ui::lbl_annot_top_menu {Transient Operating Points}]
         && [P_body ::ase::backend::ngspice::tran_infotimes {$word=}]
         && [P_has src/op_annot.tcl {$w time $tcap}]
         && [P_body ::ase::ui::annot_top_picked {ase::ui::annot_top_ask $key $times}]}
}

# ---------------------------------------------------------------------- This quiz
startup_quiz::add quiz-switch {
  type mc  kind howto  topic {This quiz}
  q   {How do you turn this tip of the day off, or back on?}
  a   {{The 'Don't show anymore' box below}
       {Help > Tip of the day at startup}
       {Command palette: Toggle tip of the day at startup}
       {Any of these}}
  ok  3
  last 3
  why {All three are the same switch. In an rc file it is 'set startup_quiz 0'. Help > Tip
       of the day (quiz)... asks a question whenever you like, switch or no switch.}
  proof {[P_palette help.tip_of_the_day_startup] && [P_palette help.tip_of_the_day]
         && [P_has src/xschem.tcl {-label "Tip of the day at startup" -variable startup_quiz}]
         && [P_body ::startup_quiz::window {-text {Don't show anymore} -variable ::startup_quiz}]
         && [P_default startup_quiz 1]}
}
startup_quiz::add quiz-close {
  type tf  kind myth  topic {This quiz}
  q   {Closing this window stops the tip of the day from coming up again.}
  ok  false
  why {Closing only closes. To stop it, tick 'Don't show anymore'; to bring it back, use the
       command palette or the Help menu.}
  proof {[P_body ::startup_quiz::dismiss destroy] && ![P_body ::startup_quiz::dismiss startup_quiz_done]
         && ![P_bodyre ::startup_quiz::dismiss {set\s+::startup_quiz\M}]}
}
# Issue 2310: the file names every text a selection rectangle took, touched or came near.
startup_quiz::add rectangle-names-a-text-on-its-edge {
  type mc  kind howto  topic {Selections given again}
  q   {You drag a selection rectangle whose edge lies right on the edge of a text, and the
       text is taken. What does the file of the session log hold for that rectangle?}
  a   {{The rectangle's line alone}
       {The rectangle's line, then a line that names the text by its number}
       {One line for every object the rectangle took}
       {Nothing: a rectangle has no line}}
  ok  1
  why {A text is held by its box, and the box is measured with the view's font: at another
       zoom or window size its edges lie elsewhere, so the rectangle's line alone could
       replay otherwise. Behind it the file holds xschem select text <n> for each text the
       rectangle took, and the same with clear for one it touched or nearly reached and
       left. The Command window shows the rectangle's line alone (issue 2310).}
  proof {[P_has src/callback.c {log_action_noecho("xschem select text %d%s", i, fin[t0 + i] ? "" : " clear");}]
         && [P_has src/callback.c {#define RECT_EDGE_PART 8.0}]}
}
# Issue 2311: the same-cell key writes what it selected. The key is the Cadence profile's.
startup_quiz::add same-cell-key-replays-its-selection {
  type mc  kind howto  topic {Selections given again}
  q   {You click one resistor and press Ctrl-Alt-h: every instance of its cell is selected.
       What does a replay of the session log end with?}
  a   {{Nothing selected}
       {The one resistor you clicked}
       {Every instance of the cell, as in the session}
       {The replay stops at the key}}
  ok  2
  why {The key's helper writes one xschem select instance <n> into the log's file for each
       device it takes, behind its deselect, so the log given again ends with the same
       devices selected and the next key acts on them. The Command window is told the count
       once, not the lines. The Find form writes what it selects the same way. Before, the
       replay ended with nothing selected (issue 2311).}
  only  {[llength [info commands ::select_same_cell]] > 0}
  proof {[P_has utils/select_same_cell.tcl {xschem log_action -noecho "xschem select instance $i"}]
         && [P_has utils/find_helper.tcl {xschem log_action -noecho "xschem select instance $i clear"}]}
}
# Issue 2312: the cleanup utility names a finger count above the range.
startup_quiz::add cleanup-names-a-finger-count-above-the-range {
  type mc  kind howto  topic {sky130 cleanup utility}
  q   {A sheet holds a transistor with W=1 nf=5000: more fingers than fit that width (two
       do). What does sky130_geometry_cleanup.py --apply-all do with that device?}
  a   {{It writes nf=2404 and W=1009.68}
       {It names the count for you and changes nothing of that device}
       {It writes nf=1}
       {It refuses to read the sheet}}
  ok  1
  why {Whether the count or the width was the slip the utility cannot judge: it says how
       many fit the width as written ('nf=5000 is more fingers than fit: 2 fit W=1 ..., more
       fingers need a wider device') and writes nothing of that device, whatever else is
       wrong with it. A series count above its ceiling is treated the same way. Before, it
       wrote nf=2404 and W=1009.68 (issues 2312, 2204).}
  only  {[llength [info commands ::sky130_fet_drc]] > 0}
  proof {[P_has sky130A/xschem_libs/sky130_fd_pr/sky130_geometry_cleanup.py {not corrected on a device whose count (%s) is left as it is}]
         && [P_has sky130A/xschem_libs/sky130_fd_pr/sky130_geometry_cleanup.py {more fingers need a wider device}]}
}

startup_quiz::add fullscreen-key-acts-on-its-own-window {
  type tf  kind myth  topic {Separate windows}
  q   {With two schematic windows open, the full-screen key (backslash) typed in one window
       steps the full-screen state of whichever window is the current one.}
  ok  false
  why {The key acts on the window it is typed in: that window goes to full screen with its
       bars, then to the drawing area alone, then back, and the other window keeps its bars
       and its size. xschem fullscreen with a window's name acts on that window too, and with
       no name on the current one. Before, the key stepped the current window, which is not
       always the one it is typed in (issue 2345).}
  proof {[P_has src/xinit.c {THE WINDOW NAMED IS THE WINDOW ACTED ON (issue 2345)}]
         && [P_has src/callback.c {own_key || !pointer_in_current_canvas()}]
         && [P_has src/scheduler.c {is not a window of this session}]}
}

# issue 2375: a press on a window's toolbar, or on Netlist or Simulate in its menu bar, acts
# on the sheet of that window.
startup_quiz::add toolbar-press-acts-on-its-own-window {
  type tf  kind shipped  topic {Separate windows}
  q   {With two schematic windows open, Save File on a window's toolbar saves the sheet of
       the window whose toolbar you press, also when the pointer reached the button without
       crossing that window's drawing area.}
  ok  true
  why {A press on a window's toolbar, or on Netlist or Simulate in its menu bar, first makes
       that window the current one, as its menus do. Before, it acted on the
       window whose drawing area the pointer crossed last, so Save could write the other
       sheet's file. Where a command is under way in the other window, or a copy is in hand
       there, the press runs nothing and says so in this window's status line (issue 2375).}
  proof {[P_proc ::bar_press_window] && [P_body ::toolbar_add {bar_press_own $topwin}]
         && [P_body ::menu_invoke_logged {::bar_entry_window $w $real}]
         && [P_body ::bar_press_refused_say {nothing was done. A command is under way in}]}
}

# issue 2377: the commands handed to Simulate for its end run in the window that started it.
startup_quiz::add simulate-callback-runs-in-its-own-window {
  type tf  kind shipped  topic {Separate windows}
  q   {The commands you hand to Simulate to follow it (simulate_from_button with commands
       that read the results and redraw) run in the window that started the simulation,
       also when the pointer is in another window when the simulator ends.}
  ok  true
  why {They run in the window of the press while it still shows that sheet, and the window
       you were in is the current one again afterwards. Before, they ran in whatever window
       was current, so the results went into the other sheet. If the window of the press is
       closed or shows another sheet by then, they are not run and one sentence in the
       Command window says so (issue 2377).}
  proof {[P_proc ::simulate_callback_own]
         && [P_body ::simulate {simulate_callback_step $callback $waitmark}]
         && [P_body ::simulate_callback_not_run {the window that started it is closed}]}
}

# issue 2378: the Create Instance form places in the tab or window it was opened from.
startup_quiz::add create-instance-places-in-its-own-window {
  type tf  kind myth  topic {Create Instance}
  q   {You open the Create Instance form from one window and move the pointer to the form
       across another window's sheet. The symbol you then choose comes into hand in the
       window the pointer crossed last.}
  ok  false
  why {It comes into hand in the window the form was opened from, and after each drop there
       the next one is armed, in a window of its own too. If that window is closed, the
       form's status line says so: open Create Instance again in the sheet you mean. If
       another tab is in front or it cannot be reached then, the line says that, and back
       in that sheet the symbol is in hand again by itself (issue 2378).}
  proof {[P_proc ::ciform::note_place]
         && [P_body ::ciform::arm {set did [formplace::visit $win}]
         && [P_body ::formplace::sentence {the sheet this form was opened from is closed}]
         && [P_proc ::formplace::back] && [P_body ::ciform::not_placed {formplace::owe ciform}]}
}

# issue 2411: no syntax box while a name is being typed into a form.
startup_quiz::add no-syntax-box-while-a-name-is-typed {
  type mc  kind howto  topic {Create Instance}
  q   {You type the vector name RA[3..0] into Instance Name of the Create Instance form. At
       RA[3. the name cannot be read yet. What does the form do at that key?}
  a   {{Its status line says the name has a syntax error; nothing is in hand until the name is whole}
       {A box, Syntax error in identifier expansion, comes up and must be answered}
       {It puts an instance named RA[3. in hand}
       {It clears the field}}
  ok  0
  why {No box is raised while a name is typed. A name the label parser cannot read is not
       put in hand: the status line says 'RA[3.' has a syntax error -- fix it to place, and
       the key that makes the name whole puts the symbol in hand again. The Add Pin and Add
       Wire Label forms do the same. A netlist run still raises its box for such a name on
       the sheet (issue 2411).}
  proof {[P_sub expandlabel_why]
         && [P_body ::formplace::unreadable {xschem expandlabel_why $name}]
         && [P_body ::formplace::unread {has a syntax error -- fix it to place}]
         && [P_body ::ciform::arm {formplace::unreadable $asked}]
         && [P_body ::ciform::arm {formplace::name_of $instname}]
         && [P_body ::addpin::arm {formplace::unreadable $current}]
         && [P_body ::addlabel::arm {formplace::unreadable $current}]}
}

startup_quiz::add label-and-pin-forms-place-in-their-own-window {
  type tf  kind myth  topic {Label and pin forms}
  q   {You press the key of Add Wire Label in one window and move the pointer to the form
       across another window's sheet. The name you then type is in hand in the window the
       pointer crossed last.}
  ok  false
  why {The label comes into hand in the window the form was opened from, and the Add Pin form
       does the same. After each drop there the next name of the list is armed, in a window of
       its own too. If that window is closed, the form's status line says how to go on. If
       another tab is in front or it cannot be reached then, the line says that, and back in
       that sheet the name is in hand again by itself (issue 2399).}
  proof {[P_proc ::addlabel::note_place] && [P_proc ::addpin::note_place]
         && [P_body ::addlabel::arm {set did [formplace::visit $win}]
         && [P_body ::addpin::arm {set did [formplace::visit $win}]
         && [P_body ::formplace::sentence {the sheet this form was opened from is closed}]
         && [P_proc ::formplace::back] && [P_body ::addlabel::not_placed {formplace::owe addlabel}]
         && [P_body ::addpin::not_placed {formplace::owe addpin}]}
}

startup_quiz::add two-placing-forms-one-thing-in-hand {
  type tf  kind shipped  topic {Label and pin forms}
  q   {Create Instance holds a symbol in hand. You press the key of Add Wire Label and type a
       name there. The symbol is given up, nothing of it stays on the sheet, and the label is
       in hand.}
  ok  true
  why {One window has one thing in hand, of the form you asked last. The other form's status
       line says that its placing is paused. Create Instance has its symbol in hand again by
       itself once the last name is put down; the two other forms go on at their key or at a
       name typed (issue 2430).}
  proof {[P_proc ::formplace::taken] && [P_body ::formplace::taken {formplace::wait $ns}]
         && [P_body ::formplace::paused_line {placement paused}] && [P_body ::formplace::resume {ciform::arm}]
         && [P_has src/scheduler.c {leave_placement_for("Add Wire Label")}]
         && [P_has src/callback.c {tell_place_forms(what)}]}
}

# issue 2448: a placing form's thing stays in hand in its own tab while another tab is in front.
startup_quiz::add placing-form-while-another-tab-is-in-front {
  type tf  kind myth  topic {Create Instance}
  q   {True or false? With a symbol of Create Instance in hand, a look at another tab takes it
       out of hand: back in the first tab you have to ask the form again.}
  ok  false
  why {The symbol stays in hand in its own tab. While the other tab is in front the form's
       status line says that another sheet is shown now; back in the first tab it says
       placing again, and the first click puts the symbol down. Add Wire Label and Add Pin
       do the same (issue 2448).}
  proof {[P_proc ::formplace::look_soon] && [P_body ::housekeeping_ctx {formplace::look_soon}]
         && [P_body ::formplace::look {${ns}::status $was}]}
}

# issue 2376: a switch to a window that does not arrive is an error for a message another
# program sent, and for a script that writes the word -strict.
startup_quiz::add switch-strict-word-for-a-script {
  type mc  kind howto  topic {Scripts}
  q   {A script of yours switches to another window and then writes that window's netlist.
       How do you make it stop, and not netlist the sheet it is still on, when the switch
       could not be made?}
  a   {{Write -strict last: xschem new_schematic switch .x1.drw -strict}
       {Nothing: in a script a switch that is not made raises an error by itself}
       {Call xschem switch in the place of xschem new_schematic switch}
       {Set xschem_listen_port in xschemrc}}
  ok  0
  why {In a script the switch answers 1 when it was not made (a command is under way in the
       current window, or no tab or window has that name) and the script goes on. With
       -strict last it raises an error that says why. A message another program sends to the
       command port gets that error without the word, so the rest of the message is not
       carried out on another sheet (issue 2376).}
  proof {[P_proc ::switch_refused] && [P_proc ::client_text_in]
         && [P_has src/scheduler.c {!strcmp(argv[argc - 1], "-strict")}]
         && [P_body ::xschem_getdata {client_text_in $xschem_server_getdata(line,$sock)}]}
}

# issue 2387: a text sent to the command port is carried out once, also when its client
# closes while the text waits.
startup_quiz::add port-text-runs-once-when-its-client-closes {
  type tf  kind myth  topic {Command port}
  q   {A program sends the command port a text that waits (for a run, in a vwait) and
       closes its connection before the text has ended. xschem then starts the same text
       again, so a text that waits has to stand being run twice.}
  ok  false
  why {The port takes one text per connection, carries it out once, answers and closes. It
       stops watching the connection before it carries the text out, so a client that
       closes, or closes only its sending side, while the text waits does not start it
       again. A client that only stopped sending still reads the answer (issue 2387).}
  proof {[P_bodyre ::xschem_getdata {fileevent \$sock readable \{\}.*uplevel #0}]}
}

# issue 2359: an entry run from the Command palette writes its command into the session log
# where nothing else says what it did.
startup_quiz::add log-palette-entry-writes-its-line {
  type tf  kind myth  topic {Command palette}
  q   {You run Select all connected wires/labels/pins from the Command palette and press
       the Delete key. The session log, given again, leaves the wires on the sheet: an
       entry run from the palette writes no line.}
  ok  false
  why {An entry run from the palette writes its command into the session log where nothing
       else there says what it did, as a pick of its menu entry does: here xschem
       connected_nets, then the delete's own line. Given again, the log deletes what the
       session deleted. An entry that only begins something (a form that waits, a thing in
       hand, a window to read) leaves what it left before (issue 2359).}
  proof {[P_proc ::palette_line] && [P_proc ::palette_line_due]
         && [P_body ::palette_run {::palette_line $pnote $row $cmd $rc}]
         && [P_body ::palette_line {xschem log_action $cmd}]
         && [P_palette tools.select_all_connected_wires_labels_pins]}
}

# issue 2364: the value a form set reaches the session log; a form that was left is no live
# line.
startup_quiz::add log-form-value-in-its-own-line {
  type tf  kind myth  topic {Session log: menu picks}
  q   {You pick Symbol > Set symbol width, type 77 and press OK. The session log, given
       again, opens the form and waits for the number: only the form's opening is written.}
  ok  false
  why {The log holds set symbol_width 77, the value's own line: given again it sets the width
       and asks nothing. The same for the other forms of one value, Dim colors, Set netlist
       Dir and the schematic to compare with. A form of one value left by Cancel, Escape or
       its window leaves the comment of a door that did nothing, no live line (issue 2364).}
  proof {[P_proc ::input_line_logs] && [P_body ::input_line {input_line_logs $cmd}]
         && [P_body ::input_line_logs {xschem log_action [concat $cmd [list $value]]}]
         && [P_body ::input_line_logs {door_press_declined input_line}]}
}

# issue 2365: the tab that `Open selected schematic in new window` makes with nothing selected
# gets its own line.
startup_quiz::add log-same-sheet-tab-its-own-line {
  type tf  kind myth  topic {Session log: menu picks}
  q   {Nothing is selected. You pick File > Open selected schematic in new window and answer
       the question Already open with OK. The session log, given again, asks you that
       question again.}
  ok  false
  why {The log holds the line that makes the second tab and asks nothing (xschem
       new_schematic create 1 and the sheet's file), from the menu, the Command palette, the
       door typed alone, and Alt-e with the stock keys (with the Cadence-style keys Alt-e is
       Return to top): given again there are two tabs, with a display and without. Answered
       Cancel, no tab comes and no line that makes one is written (issue 2365).}
  proof {[P_body ::open_sub_schematic {xschem log_action [list xschem new_schematic create 1 $f]}]}
}

# issue 2366: two entries of a tab's menu read the tab the menu was put up for.
startup_quiz::add tab-menu-reads-its-own-tab {
  type tf  kind myth  topic {A tab's menu}
  q   {Two tabs, each with a netlist folder of its own. You right-click the tab that is not
       in front and pick Open sim. dir. term. The terminal comes up in the netlist folder of
       the tab in front.}
  ok  false
  why {The entry reads the tab the menu was put up for: the terminal comes up in that tab's
       netlist folder, and the tab in front stays in front. The same for Open symbol and
       Open schematic with search_schematic at 1: the other view of that tab's cell is
       opened, not the view of the cell in front. A netlist folder that is not there yet
       is said in one sentence and nothing is opened (issue 2366).}
  proof {[P_body ::tab_context_menu {set simterm_ [list simterm $::netlist_dir]}]
         && [P_body ::tab_context_menu {set counterpart [abs_sym_path $cell_ {.sym}]}]
         && [P_body ::tab_ctx_cmd {cd $netlist_dir_}]}
}

# issue 2381: in a busy window Close tab on a tab that is not in front closes nothing.
startup_quiz::add tab-menu-close-in-a-busy-window {
  type tf  kind myth  topic {A tab's menu}
  q   {The property form of a wire is open in the tab in front. You right-click the other
       tab and pick Close tab. The tab in front, the one with the form, is asked about and
       closed.}
  ok  false
  why {Nothing is closed and nothing is asked. A window that waits for a form does not
       change its tab, so the other tab cannot be brought up for its close. One sentence
       says so in the Command window and, short, in the status line: close the form, then
       pick Close tab again. Edit netlist of the same menu does the same there (issue 2381).}
  proof {[P_proc ::tab_busy_say] && [P_proc ::tab_other_window_say]
         && [P_body ::tab_ctx_cmd {tab_busy_say close $filename}]
         && [P_body ::tab_busy_say {nothing was closed}]}
}

# issue 2449: the tab's own form and its Close tab.
startup_quiz::add tab-menu-close-under-its-own-form {
  type tf  kind shipped  topic {A tab's menu}
  q   {You typed a new value in Edit Properties of a resistor and did not press Apply. You
       right-click that sheet's tab and pick Close tab. The tab stays and the status line
       tells you to press OK or Cancel in the form first.}
  ok  true
  why {What you typed would be lost with the sheet, so nothing is closed. Press OK or Cancel
       in the form, then pick Close tab again. With nothing typed the tab closes and its form
       goes with it. A form that waits, such as a wire's, always stops the close. File >
       Close schematic follows the same rule (issue 2449).}
  proof {[P_body ::tab_ctx_cmd {close_under_form tab $filename}]
         && [P_body ::close_schematic_entry {close_under_form file}]
         && [P_body ::close_under_form {slickprop::holds_typed 1}]}
}

# issue 2367: an image that was put down gets lines that make it again.
startup_quiz::add log-image-put-down-its-lines {
  type tf  kind myth  topic {Session log: menu picks}
  q   {You pick Tools > Insert JPG/PNG/SVG image, choose a file and put the image down with a
       click. The session log holds only a comment for the put-down, so the log given again
       has no image.}
  ok  false
  why {The put-down writes lines that make the image again: the selection is let go, a
       rectangle of the image's layer is made with the image's attributes (xschem rect), and
       the image is selected. The picture's data is not written: the log given again reads
       the file. A screen grab, whose picture is in no file, keeps the comment (issue 2367).}
  proof {[P_has src/callback.c {if(log_placed_image()) return;}]
         && [P_has src/callback.c {av[0] = "xschem"; av[1] = "rect";}]
         && [P_has src/callback.c {subst_token(r->prop_ptr, "image_data", NULL)}]}
}

# issue 2369: a form answers with what its own buttons gave; Cancel leaves the data.
startup_quiz::add form-cancel-leaves-the-sheet-property {
  type tf  kind myth  topic {A form's answer}
  q   {You press q with nothing selected, type a line into the sheet's own property form,
       leave its Mode box alone and leave the form by Cancel. The line you typed is in the
       sheet's property now.}
  ok  false
  why {Cancel and the window's close write nothing, also when another form (a block's text
       editor, the stimuli editor) was opened and left meanwhile: the form answers with what
       its own buttons gave. Two things write what was typed: OK, and a change of the form's
       Mode box, which writes it at the change and marks the sheet as edited (one undo takes
       it back; Cancel after it does not) (issue 2369).}
  proof {[P_proc ::form_own_begin] && [P_proc ::form_own_end]
         && [P_body ::text_line_legacy {set own_ [form_own_begin .dialog]}]
         && [P_body ::text_line_legacy {if {[lindex [form_own_end $own_] 1] eq {}} { set tctx::retval_orig $tctx::retval }}]
         && [P_body ::text_line_legacy {sheet_prop_write $glob_attr $tctx::retval}]
         && [P_body ::sheet_prop_write {xschem set $kind $text}]}
}

# issue 2373: a form that was left, and a pick that is back with a thing in hand, leave no
# line that opens the form again.
startup_quiz::add log-pick-in-hand-writes-no-opening {
  type tf  kind myth  topic {Session log: forms}
  q   {You pick Tools > Insert text, type a text and put it down. The session log holds the
       line that opens the text's form, so the log given again waits at that form.}
  ok  false
  why {The pick writes no line of its own when it is back with the text in hand: the log
       holds the text's own line (xschem text ...), which places it again and asks nothing.
       The same for an image, File > Merge and the net labels. A form that was left (Search,
       Reload, the header's text) leaves a comment, # declined: (issue 2373).}
  proof {[P_proc ::menu_pick_places] && [P_proc ::menu_pick_holds]
         && [P_body ::menu_invoke_logged {[::menu_pick_places $cmd]}]
         && [P_body ::form_left_tells {door_press_declined $line}]
         && [P_body ::property_search {form_left_tells property_search}]}
}

# issue 2372: what four forms did reaches the session log.
startup_quiz::add log-four-forms-write-what-they-did {
  type tf  kind myth  topic {Session log: forms}
  q   {You press q with nothing selected, type a line into the sheet's own property form and
       press OK. The session log holds nothing of it: given again, the session ends with the
       old property.}
  ok  false
  why {The form's write leaves three lines: an undo point, the mark of a changed sheet and
       the property (xschem set schprop). Given again they set the property, mark the sheet
       and let one undo take it back. A text evaluated in Tools > Execute TCL command, a
       search made in Tools > Search and a tick in Visible layers leave their lines too
       (issue 2372).}
  proof {[P_proc ::sheet_prop_write] && [P_proc ::tclcmd_log_end]
         && [P_body ::tclcmd_ok_button {tclcmd_log_end $log_ $code_ $text_}]
         && [P_body ::property_search_line {xschem search $how $select $token $value}]
         && [P_body ::select_layers_tick {xschem log_action {xschem enable_layers}}]
         && [P_has src/editprop.c {if(modified) log_sheet_prop_write(form_retval());}]}
}
startup_quiz::add typed-doors-one-press-at-a-time {
  type tf  kind myth  topic {Session log: forms}
  q   {A line typed in the Command window opened Tools > Search and waits at that form.
       Evaluate pressed meanwhile in Tools > Execute TCL command evaluates its text.}
  ok  false
  why {The two typed doors take one press at a time between them. While a line of the
       Command window is under way, Evaluate evaluates nothing and says so in the dialog's
       lower pane; a line entered while a text of the dialog is under way is not carried
       out and says so there. Let the first end, or answer or close the form it waits at,
       then press again (issue 2372).}
  proof {[P_body ::tclcmd_ok_button {if {[info exists ::ciw_exec_under_way] && $::ciw_exec_under_way} }]
         && [P_has src/ciw.tcl {if {[info exists ::tclcmd_eval_under_way] && $::tclcmd_eval_under_way} }]}
}

# issue 2374: the pick of a window to look at writes no line.
startup_quiz::add log-window-to-look-at-writes-no-line {
  type tf  kind myth  topic {Session log: windows}
  q   {You pick Tools > Calculator, look at a result and then draw a wire. The session log,
       given again, brings the Calculator up before it draws the wire.}
  ok  false
  why {The pick of an entry that only brings up a window to look at writes no line: the
       Calculator, the Results Display Window, Properties > View, Visible layers, Execute TCL
       command, the Library Manager, the key lists. The log holds the wire alone: given
       again it draws the wire and opens nothing. Typed in the Command window (calc::open)
       the line is written as typed (issue 2374).}
  proof {[P_proc ::menu_pick_shows_window]
         && [P_body ::menu_pick_begins_gesture {[::menu_pick_shows_window $cmd]}]
         && [P_body ::key_line_due {[::menu_pick_shows_window $cmd]}]}
}

# issue 2391: the head of the session log names the program and the commit it was built from.
startup_quiz::add log-head-names-program-and-commit {
  type tf  kind shipped  topic {Session log: its head}
  q   {You find a session log and want to know which xschem wrote it. The first lines of the
       log name the program's file and the commit that program was built from.}
  ok  true
  why {After the lines for the command and the folder the head holds `# executable:` with
       the real file the program ran from (a link, a bare name and a relative path are
       resolved) and `# version:` with the version and the commit recorded at the build; a +
       after the commit says the sources differed from it. xschem --version, Help > About
       XSCHEM and `xschem get build_commit` say the same (issue 2391).}
  proof {[P_has src/util.c {head_comment(actionlog_fp, "executable"}]
         && [P_has src/util.c {head_comment(actionlog_fp, "version"}]
         && [P_has src/scheduler.c {argv[2], "build_commit"}]
         && [P_has src/actions.c {Built from commit}]
         && [P_body ::about {Built from commit [xschem get build_commit]}]}
}

# issue 2368: the editor asked for again for another text says which text it shows.
startup_quiz::add editor-asked-again-says-which-text {
  type tf  kind myth  topic {A form's answer}
  q   {The editor of a block's own subcircuit text is open (the Sch button of the Cellview
       window). You press the Sch of another block. The editor now shows that block's text.}
  ok  false
  why {There is one editor window. It comes to the front, still on the first block's text,
       and one sentence in the Command window and on the status line names the editor that
       is open and the way on: close it with OK or Cancel, then ask again. Asked for the same
       block again it only comes to the front, and a minimized editor is brought back first
       (issue 2368).}
  proof {[P_proc ::editdata_other_text_say]
         && [P_body ::editdata {editdata_other_text_say [wm title $window]}]
         && [P_body ::editdata {wm deiconify $window}]
         && [P_body ::editdata_other_text_say {close it with OK or Cancel, then ask again.}]}
}

# issue 2382: the stimuli editor's Save writes the file whose name was given.
startup_quiz::add stimuli-save-writes-the-named-file {
  type tf  kind shipped  topic {A form's answer}
  q   {In the stimuli editor (Simulation > Utile Stimuli Editor (GUI)) you press Save, change
       the name in the question to another file and press OK. The text goes into the file
       you named, and the file the window was opened with stays as it was.}
  ok  true
  why {Save and Reload take the name you give, and the window then stands for that file: its
       title names it and Translate writes it. The question's Cancel, Escape and corner
       write nothing. A file that is there and is not the window's own is written over
       only after one more question; a name with no folder goes beside the window's file.
       Before, the first file was written whatever name was given (issue 2382).}
  proof {[P_proc ::inutile_named]
         && [P_body ::inutile_named {if {![info exists ::inutile_line_answer]} { return }}]
         && [P_body ::inutile_named {already exists. Overwrite?}]
         && [P_body ::inutile_named {[file join [file dirname $::inutile_file] $f]}]
         && [P_body ::inutile_named {inutile_write_data .inutile.text $f}]
         && [P_body ::inutile_named {inutile_stands_for [file normalize $f]}]
         && [P_body ::inutile {-command {inutile_named save}}]
         && [P_body ::inutile {inutile_translate $::inutile_file}]}
}

# issue 2383: the editor the Hierarchy window's Sch opens is for reading only.
startup_quiz::add hierarchy-editor-reads-only {
  type tf  kind myth  topic {A form's answer}
  q   {In the Hierarchy window (traversal typed at the prompt) you press Sch on a block that
       carries its own subcircuit text, and an editor shows the text. You change the text
       there, press OK, and the change is saved.}
  ok  false
  why {That editor is for reading only: its text takes no typing, it has no OK, and one
       sentence above the text names where the text is edited: Sym in the block's row and
       then q in the symbol's window with nothing selected, or, for a text the instance
       carries, Close first (the sheet takes no key while the editor stands) and then q on
       the instance. Before, an edit confirmed by OK there was dropped with no word (issue
       2383).}
  proof {[P_proc ::traversal_editor_reads]
         && [P_body ::editdata {$window.text configure -state disabled}]
         && [P_body ::editdata {destroy $window.buttons.ok}]
         && [P_body ::traversal_sch {[traversal_editor_reads symbol]}]
         && [P_body ::traversal_editor_reads {Read only: this window saves no edit.}]
         && [P_body ::traversal_editor_reads {Close this window first; then on the sheet}]}
}

# issue 2398: no road of the Cellview or the Hierarchy window reads a sheet again over its unsaved edits.
startup_quiz::add cellview-sch-on-an-unsaved-sheet-reads-only {
  type tf  kind shipped  topic {A form's answer}
  q   {You draw a wire and do not save. In the Cellview window you press Sch on a block that
       carries its own subcircuit text. The editor that comes has no OK and tells you to
       close it and save the sheet first.}
  ok  true
  why {Saving an edit of that text reads the sheet again from its file, and the wire would be
       gone. So on a sheet with unsaved edits the editor is for reading only and names the
       cure: close this window (the sheet takes no key while it stands), save the sheet,
       then press Sch again. Update of the Cellview window and Upd of the Hierarchy window,
       with a changed line, change nothing there and say so in a box (issue 2398).}
  proof {[P_proc ::sheet_unsaved_edits]
         && [P_body ::sheet_unsaved_edits {xschem get modified}]
         && [P_body ::cellview_edit_item {[cellview_editor_reads $current]}]
         && [P_body ::cellview_editor_reads {has unsaved edits. Close this window, save the sheet, then press Sch again}]
         && [P_body ::cellview_setlabels {[sheet_unsaved_edits]}]
         && [P_body ::traversal_setlabels {[sheet_unsaved_edits]}]}
}

# issue 2426: Upd of one row of the Hierarchy window keeps the lines typed in the others.
startup_quiz::add hierarchy-upd-keeps-the-other-typed-lines {
  type tf  kind myth  topic {The Hierarchy window}
  q   {In the Hierarchy window (traversal typed at the prompt) you type another schematic into
       the lines of x4 and x5 and press Upd in the row of x4. The line you typed for x5 is
       then back to what the sheet says.}
  ok  false
  why {Upd applies the line of its own row and makes the rows again; the lines typed in the
       other rows go back into the rows of the same blocks, not applied yet. Press Upd in each
       of those rows to apply it. If the row is gone because its block is no longer in the
       hierarchy, one sentence names the line (issue 2426).}
  proof {[P_body ::traversal_upd {set typed [traversal_typed}]
         && [P_body ::traversal_upd {traversal_retype $typed}]
         && [P_body ::traversal_retype {$w insert 0 $line}]
         && [P_body ::hier_traversal {-command [list traversal_upd }]}
}

# issue 2442: Upd of the Hierarchy window keeps the sheet on its level.
startup_quiz::add hierarchy-upd-stays-on-its-level {
  type tf  kind shipped  topic {The Hierarchy window}
  q   {You are two levels down in a design, change the line of a block in the Hierarchy window
       (traversal typed at the prompt) and press Upd. The sheet is still two levels down, and
       Ctrl+E goes up as before.}
  ok  true
  why {Upd writes the schematic into the block's sheet and leaves the window on its level; u takes
       the change back in the window when the block is on the sheet you see. A block that was
       opened read-only is refused with one sentence: Edit > Make Editable, then Upd again
       (issue 2442).}
  proof {[P_body ::traversal_setlabels {[cellview_save_back .trav $current]}]
         && [P_body ::cellview_save_back {-noundoreset $current}]
         && [P_body ::traversal_setlabels {xschem push_undo}]
         && [P_body ::traversal_setlabels {make it editable (Edit > Make Editable), then press Upd again}]}
}

# issue 2454: a text on the instance alone is not in the netlist, and the Hierarchy window says so.
startup_quiz::add hierarchy-instance-text-not-used {
  type tf  kind myth  topic {The Hierarchy window}
  q   {You write a subcircuit into the spice_sym_def attribute of ONE placed block, and nothing
       else. The next SPICE netlist holds that subcircuit for the block.}
  ok  false
  why {A text on the instance is used only beside a schematic attribute with a name of its own on the
       same instance (no file of that name is needed). Without it the netlist holds the block's own
       schematic, or its symbol's text. The Hierarchy window (traversal typed at the prompt) says
       which one in the block's row, and that the text is not used; the tip of the row says the cure
       (issue 2454).}
  proof {[P_body ::hier_traversal {xschem instance_definitions $traversal(def)}]
         && [P_body ::traversal_holds {not used: $because}]
         && [P_body ::traversal_holds {has no schematic attribute}]
         && [P_body ::traversal_holds {and press Upd.}]}
}

# issue 2384: the editor's own symbols are asked of the library registry first; one that is
# found nowhere places nothing and says why.
startup_quiz::add own-symbols-through-the-registry {
  type tf  kind myth  topic {Labels and pins}
  q   {Your libraries come from a library.defs file alone, and you start xschem in a folder
       that holds no symbols. Space on a selected instance then finds no label symbol, so it
       pans the sheet.}
  ok  false
  why {The editor's own symbols (the net labels, the pins, the launcher) are asked of the
       library 'devices' of your library.defs first: the stubs are made and saved as
       devices/lab_pin. If the file is found nowhere, nothing is placed and one sentence in
       the Command window and on the status line names the file and the setting to change
       (issue 2384).}
  proof {[P_proc ::own_symbol_path] && [P_body ::own_symbol_path {abs_sym_path devices/$name}]
         && [P_has src/actions.c {own_symbol_path lab_pin.sym {Add pin stubs + labels}}]
         && [P_body ::own_symbol_missing_say {DEFINE devices in library.defs}]}
}

# issue 2389: the overbar on pins and wire labels.
startup_quiz::add overbar-on-labels-and-pins {
  type tf  kind shipped  topic {Overbar}
  q   {A wire label named _RESET can be shown as RESET with a bar above it: tick Overbar in
       the form that makes the label, or in its property form (the key q). The net is still
       called _RESET in the netlist.}
  ok  true
  why {Overbar is a box of the Add Wire Label and Add Pin forms and of the property form of a
       label or pin. Each name that begins with an underscore is drawn without it, under a
       bar: name1,_name2,name3 gets the bar over name2 only, _data[3:0] over data and not over
       the range. Only the picture changes. Make symbol from schematic carries the tick to
       the block's pin names (issue 2389).}
  proof {[P_sub overbar_split]
         && [P_body addlabel::open {-text "Overbar"}]
         && [P_body addpin::open {-text "Overbar"}]
         && [P_body slickprop::inst_schema {tok overbar label {Overbar}}]
         && [P_default overbar_default 0]
         && [P_has src/make_sym.awk {overbar=true}]}
}

# issue 2401, and issue 2409 for the rule: a bundle of nets that does not fit the pin of a
# vector instance.
startup_quiz::add width-mismatch-on-a-vector-pin {
  type tf  kind shipped  topic {Vector instances}
  q   {An instance named R[3..0] is four resistors. Put a label of three nets, a[4..2], on
       one of its pins and the fourth resistor gets the first net, a4, again. File > Check
       and Save shows an error for it, and so do the netlister's messages.}
  ok  true
  why {A pin takes as many nets as its instance has elements, times its own bits. Only that
       width fits, and on a vector the pin's own width, which every element then shares (one
       net on four resistors). Everything else is an error: the line holds 'width mismatch',
       names the instance, the pin and the widths that fit, and a click on its row selects
       the instance. The netlist is what it was (issues 2401, 2409).}
  proof {[P_has src/netlist.c {: width mismatch: pin }]
         && [P_has src/netlist.c {; the nets repeat from the first, so }]
         && [P_has src/netlist.c {if(w == t) continue;}]
         && [P_has src/netlist.c {if(im > 1 && w == pm && !(}]
         && [P_has src/netlist.c {"Error: instance: ", inst[i].instname, ": width mismatch: pin "}]
         && [P_proc ::chksave::erc_instances]
         && [P_body ::chksave::erc_findings {chksave::erc_instances $body $names}]}
}

# issue 2407, ruling R445: a name the parser refuses, in a net label or a pin.
startup_quiz::add refused-name-in-a-net-label {
  type tf  kind shipped  topic {Check and Save}
  q   {You type a net label B[3.. and forget to close the range. File > Check and Save
       shows an error for that label, and a click on its line selects the label.}
  ok  true
  why {The label parser cannot read B[3.. and hands it back as it stands, as one net. The
       netlister says one line for such a name in a net label or in a pin of a symbol, once
       for a name, with the parser's reason where it has one, and Check and Save makes an
       error row of it that selects the label, or the first instance of the symbol. The
       netlist is what it was (issue 2407).}
  proof {[P_has src/netlist.c {": name the parser cannot read: the net label "}]
         && [P_has src/netlist.c {": name the parser cannot read: pin "}]
         && [P_has src/netlist.c {erc_refused_names();}]
         && [P_body ::chksave::erc_instances {: name the parser cannot read: }]}
}

# issue 2407: the bits of a bus that are left alone.
startup_quiz::add floating-bits-of-a-bus {
  type mc  kind howto  topic {Check and Save}
  q   {A converter drives a bus T[7:0] and a load takes T[4:0]. What does File > Check and
       Save say about the three bits that go nowhere?}
  a   {{One warning: Output D[7:5] of the converter drives nothing (net T[7:5])}
       {Nothing: a bus counts as connected when one of its bits is}
       {An error, and the sheet is not saved until the bits are wired}
       {Three warnings, one for each bit}}
  ok  0
  why {Check and Save counts the connections of every bit. A bit with one connection is one
       line for its pin, the bits written as ranges: an output of a bus that drives nothing
       and an input that no pin drives are warnings, a pin of an analog device (its
       direction is inout) a net with one connection. A click on the line selects the
       instance and highlights those bits. The sheet is saved all the same (issue 2407).}
  proof {[P_proc ::chksave::lonely_finding]
         && [P_body ::chksave::lonely_finding { drives nothing}]
         && [P_body ::chksave::lonely_finding { is not driven}]
         && [P_body ::chksave::connectivity_findings {chksave::bits $net}]}
}

# issue 2405: a cell with a symbol and a Verilog-A view and no schematic netlists from the view.
startup_quiz::add veriloga-view-is-the-cells-body {
  type mc  kind howto  topic {Verilog-A views}
  q   {A cell has a symbol and a Verilog-A view (vamp.va) and no schematic. What does a bench
       that uses it need before its SPICE netlist runs in ngspice?}
  a   {{Nothing more: the netlister compiles the view and writes its device, its model and
        the line that loads it}
       {A compile of the view by hand, and a pre_osdi line in the bench's own commands}
       {A schematic of the cell that holds one instance of the compiled module}
       {The symbol's type set to primitive, and its format written as a model line}}
  ok  0
  why {With no schematic, the cell's Verilog-A view is its body. The ports of the module take the
       symbol's pins by name, its parameters the symbol's by name. The view is compiled with the
       compiler the Tcl variable veriloga_compiler names (openvaf-r) into the netlist folder,
       again only after it changed. A view that cannot be used is refused with one Error line
       that names the cell and the cure (issue 2405).}
  proof {[P_proc ::veriloga_block_netlist]
         && [P_has src/spice_netlist.c {veriloga_block_ask(i, filename)}]
         && [P_body ::veriloga_compile_begin {set veriloga_compiler openvaf-r}]
         && [P_body ::veriloga_block_netlist {".model $model $cell"}]
         && [P_body ::veriloga_block_netlist {"pre_osdi $osdi"}]}
}

# issue 2443: a Verilog-A view is compiled and checked from the Library Manager.
startup_quiz::add veriloga-compile-and-check {
  type mc  kind howto  topic {Verilog-A views}
  q   {You saved a change to a Verilog-A view and leave its editor open. How do you see the
       compiler's errors, and whether the ports still agree with the symbol, without a netlist?}
  a   {{Library Manager: right click on the veriloga view, Compile and Check}
       {Library Manager: right click on the symbol view, Check in}
       {File > Check and Save in the bench}
       {Delete the compiled file; the program compiles it again by itself}}
  ok  0
  why {Compile and Check runs the compiler Netlist runs and compares the module with the symbol. One
       window shows each error with its file and line, or "No errors", and a button opens the view
       at the first error. veriloga_check lib/cell does it in the Command window (issue 2443).}
  proof {[P_has src/library_manager.tcl {-label "Compile and Check" -command libmgr::ctx_compile_check}]
         && [P_proc ::veriloga_check]
         && [P_body ::libmgr::compile_check {veriloga_check_begin}]
         && [P_body ::veriloga_check_begin {veriloga_compile_begin}]
         && [P_body ::veriloga_check_end {veriloga_block_netlist}]}
}

# issue 2447: a Verilog-A view is checked each time its editor closes.
startup_quiz::add veriloga-check-at-the-close {
  type mc  kind howto  topic {Verilog-A views}
  q   {You edit a cell's Verilog-A view, save it and close the editor. What does the program do?}
  a   {{It compiles and checks the view, and opens a window only if there is something to say}
       {Nothing, until the next Netlist of a bench that uses the cell}
       {It opens the check window each time, also with no errors}
       {It makes the symbol again from the module's ports}}
  ok  0
  why {With no errors, one line in the Command window says it. With errors or warnings the Compile
       and Check window comes up, and does not take the keyboard. The editor must wait until the
       text is closed (gvim -f). veriloga_check_on_close 0 turns it off (issue 2447).}
  proof {[P_body ::edit_file {veriloga_editor_ended $filename $closing}]
         && [P_body ::veriloga_text_closed {libmgr::compile_check {*}$closing 1}]
         && [P_body ::libmgr::vacheck_show {if {$bad && [llength [info commands ::winfo]]} }]
         && [P_has src/xschem.tcl {set_ne veriloga_check_on_close 1}]
         && [veriloga_editor_waits {gvim -f}] eq {yes}}
}
# issue 2423: a copy of a device that is two devices is two devices.
startup_quiz::add copy-of-two-devices {
  type mc  kind howto  topic {Vector instances}
  q   {A block named x1,x2 is two devices drawn once. You copy it on a sheet that holds
       nothing else. What is the copy's name?}
  a   {{x3,x4: two devices again}
       {x3: one device}
       {x1,x2: the copy keeps the name}
       {x1_copy,x2_copy}}
  ok  0
  why {A new name holds as many devices as the old one, and each of them is free on the sheet.
       So the netlist holds four devices, x1 to x4. A bus name keeps its range: the copy of
       x[3:0] is x1[3:0]. Pasting, placing and Highlight > Rename duplicate instance names go the
       same way (issue 2423).}
  proof {[P_has src/token.c {static int same_width(const char *cand, const char *name, int width)}]
         && [P_has src/token.c {fits = same_width(*new_name, name, width);}]}
}

# issue 2406: a subcircuit symbol with nothing behind it is said.
startup_quiz::add empty-block-is-said {
  type tf  kind shipped  topic {Blocks with nothing inside}
  q   {A subcircuit symbol whose schematic was never drawn is written into the netlist as a
       subcircuit with nothing inside. The netlister says a warning that names the symbol and
       the file it looked for; File > Check and Save shows it as a row.}
  ok  true
  why {The netlist is what it was, and a simulator takes an empty subcircuit without a word.
       The line names what to do: draw the schematic, give the cell a Verilog-A view, or set
       spice_primitive=true on the symbol when the cell is described in a file the netlist
       includes. A click on the row of Check and Save selects every placement of the symbol
       (issue 2406).}
  proof {[P_has src/spice_netlist.c {: its schematic is not there (}]
         && [P_has src/spice_netlist.c {with nothing inside. }]
         && [P_has src/scheduler.c {erc_empty_blocks();}]
         && [P_has src/spice_netlist.c {netlist_empty_block_say(i, filename, CAD_SPICE_NETLIST);}]}
}

# issue 2433: two cells of one name in two libraries.
startup_quiz::add two-cells-of-one-name {
  type mc  kind howto  topic {Blocks with nothing inside}
  q   {Two libraries hold a cell amp, and your design places both. What is in the netlist?}
  a   {{One subcircuit amp, the first one met, and a warning that names both files}
       {Two subcircuits, the second one renamed by xschem}
       {Two subcircuits of the same name}
       {Nothing: the netlister stops with an error}}
  ok  0
  why {A netlist holds one subcircuit of a name, so both placements run on the first cell's
       schematic. The warning says which placement calls a block that is not its own, and where the
       two come from: rename one of the two cells. File > Check and Save says it too, for the sheet
       in the window. A copy that gives the same block gains no line (issue 2433).}
  proof {[P_has src/spice_netlist.c {one in the netlist is not its own: it comes from }]
         && [P_has src/spice_netlist.c {rename one of the two cells.}]
         && [P_has src/scheduler.c {erc_name_share();}]
         && [P_has src/verilog_netlist.c {name_share_say();}]}
}

# issue 2418: os_ahdl, the library of Verilog-A cells every shipped workarea lists.
startup_quiz::add os-ahdl-adc-in-every-workarea {
  type tf  kind shipped  topic {Verilog-A views}
  q   {The sky130A, gf180mcuD and ihp-sg13g2 workareas list a library os_ahdl whose adc_8bit turns
       a DC voltage into an 8-bit code, so a DC sweep can step a trim code.}
  ok  true
  why {adc_8bit is a Verilog-A cell with no clock: put a source on VIN that holds the code in
       volts (vref is 256), set vlogic_high to the supply, and sweep that source in steps of 1.
       The netlister compiles the view by itself; nothing has to be set up (issue 2418).}
  proof {[P_has sky130A/xschem_libs/library.defs {DEFINE os_ahdl ../../xschem_libs_newsym/os_ahdl}]
         && [P_has gf180mcuD/xschem_libs/library.defs {DEFINE os_ahdl ../../xschem_libs_newsym/os_ahdl}]
         && [P_has ihp-sg13g2/xschem_libs/library.defs {DEFINE os_ahdl ../../xschem_libs_newsym/os_ahdl}]
         && [P_has xschem_libs_newsym/os_ahdl/adc_8bit/veriloga/adc_8bit.va {parameter real vref        = 256.0}]}
}

# issue 2419: the printed resistance of the sky130 poly resistors is the combined library's.
startup_quiz::add sky130-poly-resistor-text-is-nominal {
  type tf  kind myth  topic {sky130 resistors}
  q   {The R= a sky130 res_high_po or res_xhigh_po symbol prints on the sheet follows the corner
       and the temperature the run is set to.}
  ok  false
  why {It is the resistance the combined model library gives in corner tt at 27 C, at a small
       voltage, for the sheet's W, L, ns and mult. In a low or a high resistor corner the
       simulated one is 13 to 15 percent away; print it from a run at that corner
       (issue 2419).}
  proof {[P_hasre sky130A/xschem_libs/sky130_fd_pr/res_high_po_0p35/symbol/res_high_po_0p35.sym {963\.31 \+ 994\.942 \* \( 1\.0 \* @L \) \) \* \( 1\.0 \* @ns \) / \( 1\.0 \* @mult \) }]
         && [P_has sky130A/xschem_libs/sky130_fd_pr/README.md {corner `tt` at}]}
}

# issue 2455: the status line's notice of a netlist with warnings.
startup_quiz::add netlist-warnings-in-the-status-line {
  type mc  kind howto  topic {Check and Save}
  q   {After Netlist the status line reads "Netlist written, 2 warnings: ...". What is the shortest
       way to read the warnings?}
  a   {{Click that line in the status line}
       {Open the netlist file: the warnings are at its end}
       {Netlist again with Shift-N}
       {Close the sheet and open it again}}
  ok  0
  why {A click on the line opens the Info window with the netlister's messages, as View > Show /
       Hide > Show ERC Info window does. That window comes up by itself for an error only. A
       long message is folded there, and copies as one line. Open nets alone give no notice: the
       netlister lights them up on the sheet (issue 2455).}
  proof {[P_proc ::netlist_notice_click] && [P_body ::infowindow {-wrap word}]
         && [P_has src/scheduler.c {"Netlist written, %s"}]
         && [P_has src/scheduler.c {": View > Show / Hide > Show ERC Info window"}]
         && [P_has src/xschem.tcl {-label "Show ERC Info window"}]
         && [P_default show_infowindow_after_netlist onerror]}
}
