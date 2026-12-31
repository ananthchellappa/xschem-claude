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
- **Nothing saved:** where nothing changed since the last good compile, none is made; the line ends
  `(nothing changed since it was compiled)`.
- **Opened with `Open (read-only)`:** no check.
- **A check runs already:** the next one waits for it. A view closed again while it is checked, or a text
  that moved while it was compiled, is checked again, and only the last answer is said. Two views closed at
  once are checked one after the other, in one window: where both have errors, the window shows the second
  and names the first with its count.
- **No compiler installed:** one line in the Command window at a close, no window.
- **No editor installed:** the program's own text window is the editor. Closing it with a text that is not
  saved now asks `Save it before the window is closed?` (Yes, No, Cancel); before, `Dismiss` dropped the
  text with no word. The question comes for Verilog-A texts only.

It holds at every door that opens such a text to edit it, because all of them go through `edit_file`: the
Library Manager's Open, the check window's Open at Line (also on a file the view includes: then the view is
checked), the cell-view switch on the sheet, and `edit_file` typed in the Command window. A new view made in
the Library Manager opens no editor; its first Open does.

`set veriloga_check_on_close 0` in the xschemrc turns it off. It is read at each close.

Compile and Check pressed while the check of a close runs: on the same view, the window comes up with that
check; on another view, that one is checked next, in the window.

The session log holds nothing of these checks: a replay closes no editor.

Leaving xschem with an editor open checks nothing and waits for nothing.

## Which editors are seen

The close is the end of the program that xschem started. That holds for an editor that stays until its text
is closed: `gvim -f` (as shipped), `vim` or `nano` in an `xterm`, `emacs`, `gedit -w`, `code --wait`.

- A `gvim` without `-f` goes to the background. Its process still has the file's name; xschem looks for it
  once a second and checks when it is gone.
- An editor known to hand the file to a program that runs already (`code` without `--wait`, `gvim
  --remote-tab`, `emacsclient -n`) gives no close to see. The text is **not** checked, and the Command window
  says so once: `... not checked at its close, which is not seen: the editor 'code' came back at once.
  Compile and Check does it; an editor that waits (gvim -f, code --wait) is seen.`
- An editor xschem does not know that comes back within five seconds and left the text as it was is treated
  in the same way. If it changed the text, it is checked.

## Limits

- An editor xschem does not know that takes longer than five seconds to hand the file on is taken for a
  close: the file on the disk is checked while its tab is still open.
- The look for a program that went to the background needs `/proc` (Linux).
- A view that Netlist does not take for its cell (a second view, `va_fast`) is compiled at each close, also
  with nothing saved: its compiled file is not kept (issue 2443).
- The line `nothing changed since it was compiled` does not repeat the warnings of that compile.
- One view open in two editors: each close checks what is on the disk then.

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
