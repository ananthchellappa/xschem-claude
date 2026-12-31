# 2447 — A Verilog-A view is checked each time its editor closes

**STAMP:** `v1 claim=fixed tree=5c4f01a34 stamped=2026-12-31 fix=taken open=3`

Asked for by the user on 30 December 2026: "compile-and-check each time Verilog-A editor closes". It
builds on issue 2443 (Compile and Check).

## What a designer had

After an edit of a Verilog-A view they had to press Compile and Check in the Library Manager, or meet
the misspelt name at the next Netlist.

## What it does now

They close the editor, and the view is compiled and compared with its symbol, as Virtuoso does it. It
is the same check as Compile and Check, without a press.

- **No errors and no warnings: no window.** One line in the Command window:

  ```text
  vl/amp veriloga: No errors: module amp
  ```
- **Errors or warnings: the Compile and Check window comes up with them**, or is filled again where it is
  up already. It does not take the keyboard: whoever types in another window goes on typing there. The
  Command window has the count.
- **Nothing saved:** where nothing changed since the last good compile of this xschem, Netlist's or a
  check's, none is made. With no warnings the line ends `(nothing changed since it was compiled)`; the
  warnings of that compile are said again, in the window too. After a restart of xschem, or where another
  program made the compile, the view is compiled once more: its warnings are not known.
- **Opened with `Open (read-only)`:** no check.
- **A check runs already:** the next one waits for it. A text that moved while it was compiled is checked
  again, and only the last answer is said. A view closed again with its text as it was has the answer of the
  check that runs. Two views closed at
  once are checked one after the other, in one window: where both have errors, the window shows the second
  and names the first with its count.
- **No compiler installed:** one line in the Command window at a close, no window.
- **No editor installed:** the program's own text window is the editor. Closing it with a text that is not
  saved now asks `Save it before the window is closed?` (Yes, No, Cancel); before, `Dismiss` dropped the
  text with no word. The question comes for Verilog-A texts only, also after `Open (read-only)`, and at
  Quit, before anything is closed: Cancel keeps xschem as it is.

It holds at every door that opens such a text to edit it, because all of them go through `edit_file`: the
Library Manager's Open, the check window's Open at Line (also on a file the view includes: then the view is
checked), the cell-view switch on the sheet, and `edit_file` typed in the Command window. A new view made in
the Library Manager opens no editor; its first Open does. A file that is no cell's view (one of definitions
only, opened by `edit_file`) is not checked. A view is one in a library, or the text Netlist takes for the
symbol beside it.

`set veriloga_check_on_close 0` in the xschemrc turns it off. It is read at each close.

Compile and Check pressed while the check of a close runs: on the same view, the window comes up with that
check; on another view, that one is checked next, in the window.

The session log holds nothing of these checks: a replay closes no editor. A press of Compile and Check that
joins one is in it.

Quit while a check runs removes that check's folder from the netlist folder.

Leaving xschem with an editor open checks nothing and waits for nothing.

## Which editors are seen

The close is the end of the program that xschem started. That holds for an editor that stays until its text
is closed: `gvim -f` (as shipped), `vim` or `nano` in an `xterm`, `emacs`, `gedit -w`, `code --wait`.

- A `gvim` without `-f` goes to the background. Its process still has the file's name; xschem looks for it
  once a second and checks when it is gone.
- An editor known to hand the file to a program that runs already (`code` without `--wait`, `gvim
  --remote-tab`, `emacsclient -n`) gives no close to see. The text is **not** checked, and the Command window
  says so once: `... the editor's command (code) ended after less than 1 s; the view was not checked.
  Compile and Check does it; an editor whose command stays until the text is closed (gvim -f, code --wait)
  has it checked at the close.`
- An editor xschem does not know that comes back within five seconds and left the text as it was is treated
  in the same way. If it changed the text, it is checked.

## Limits

- An editor xschem does not know that takes longer than five seconds to hand the file on is taken for a
  close: the file on the disk is checked while its tab is still open.
- The look for a program that went to the background needs `/proc` (Linux).
- A view that Netlist does not take for its cell (a second view, `va_fast`) is compiled at each close, also
  with nothing saved: its compiled file is not kept (issue 2443).
- An editor that leaves a program behind with its output open (a language server) is seen as closed when
  that program ends.
- A text saved from a window that `Open (read-only)` brought up is not checked.
- An xschem that is ended by a signal or by a script's `exit` while a check runs leaves that check's folder
  (`<name>.osdi.<process>.<number>.check.tmp`) in the netlist folder.
- One view open in two editors: each close checks what is on the disk then.

## After the landing (31 December 2026): the text is read before the editor starts

`edit_file` read the text's time and size after it had started the editor. An editor that saved in that moment
was taken for one that changed nothing, and its text was not checked. Both are read before the start now. The
whole regression of the private tree's patch met it once (row `V2447-B3`); row `V2447-B6` forces the order.

## Open (the user's to decide)

1. The question before an unsaved Verilog-A text goes, in the program's own text window: the same window on
   any other file still drops it with no word.
2. A view with warnings brings the window up at each close after a change. The other choice: only errors do.
3. Whether a person who closes two views with errors at once wants both in the window, not the second with a
   line about the first.

## Rows

`tests/headless/test_veriloga_check_on_close_2447.tcl` (both arms): `C` the close, `Q` one after the other,
`B` editors that come back at once, `X` leaving xschem, `G` the window and the keyboard (display arm), `R`
the real compiler.
