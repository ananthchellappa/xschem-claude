/* File: scheduler.c
 *
 * This file is part of XSCHEM,
 * a schematic capture and Spice/Vhdl/Verilog netlisting tool for circuit
 * simulation.
 * Copyright (C) 1998-2024 Stefan Frederik Schippers
 *
 * This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; either version 2 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program; if not, write to the Free Software
 * Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA
 */

#include "xschem.h"
#include <stdarg.h>
#include <errno.h> /* win_snap_region() */
/* n=1: messages in status bar
 * n=2: append str in ERC window messages
 * n=3: set ERC messages to str */
void statusmsg(char str[],int n)
{
  if(!str) return;
  if(str[0]== '\0') {
    my_free(_ALLOC_ID_, &xctx->infowindow_text);
    return;
  } else {
    if(n == 3) {
      my_strdup(_ALLOC_ID_, &xctx->infowindow_text, str);
    } else if(n == 2) {
      if(xctx->infowindow_text && xctx->infowindow_text[0]) {
        my_strcat(_ALLOC_ID_, &xctx->infowindow_text, "\n");
      }
      my_strcat(_ALLOC_ID_, &xctx->infowindow_text, str);
    }
  }
  /* THE HOLD, issue 0248: an ordinary status line does not overwrite a message the user has been
   * given time to read; it is dropped. The rule lives HERE, at the single writer, rather than at
   * the readers, because the field has more clobberers than the coordinate readout the issue was
   * filed against: place_symbol() SELECTS the preview instance it just placed, and select.c's
   * "n=%4d x = ... w = ... h = ..." info line (select.c:1197 and its five siblings) then lands
   * one call after the gate message on every placement verb -- measured, and invisible in the same
   * way. Writer-side also means a reader added later cannot reintroduce the bug.
   * A hold is ended by statusmsg_hold() itself (newer news wins), by any ButtonPress
   * (statusmsg_hold_clear(), so the live w=/h= move feedback comes straight back) and by its own
   * deadline. Checked BEFORE the !has_x return so headless behaviour matches the GUI exactly --
   * `xschem get statusmsg_hold` is this fix's only headless seam. */
  if(n != 2 && n != 3 && statusmsg_held()) return;
  /* record what a user would now be reading, before the !has_x return: the status bar is a Tk
   * label that does not exist headlessly, so this copy is the only way a test can assert WHICH
   * message won the field (issue 0248) */
  if(xctx && n != 2 && n != 3) my_strncpy(xctx->statusmsg_text, str, S(xctx->statusmsg_text));
  if(!has_x) return;
  if(n == 2 || n == 3) {
    dbg(3, "statusmsg(): n = 2, str = %s\n", str);
  }
  else {
    tclvareval(xctx->top_path, ".statusbar.1 configure -text {", str, "}", NULL);
    dbg(3, "statusmsg(str, %d): -> str = %s\n", n, str);
  }
}

/* Issue 0248. How long a held message owns `.statusbar.1`. A COUNT of motion events (the fix
 * option the issue recommends) does not work: X streams motion at ~100 events/s while the hand is
 * moving, so any count small enough to feel responsive expires in milliseconds -- exactly the
 * failure being fixed. Wall clock is what "long enough to read" means. */
#define STATUSMSG_HOLD_MS 5000.0

/* statusmsg() for a line the user must be able to READ: every modal-gesture gate message and every
 * verb-noun prompt (issue 0248). The status bar's wide field has writers with opposite needs --
 * these messages, and the live `mouse = x y - selected: N w= h=` readout the motion / press /
 * release handlers refresh (three sites in callback.c). The readout wins by sheer frequency: it is
 * guarded by `if(xctx->ui_state)` plus an 8-pixel threshold, and ui_state is non-zero for precisely
 * the reason a gate message exists, so the first flick of the mouse after the keystroke destroyed
 * it. Every "<verb>: in-progress wire abandoned" line shipped since 2026-08-06 was therefore
 * invisible in practice (user report, 2026-08-07).
 * The suppression itself lives in statusmsg() (see the note there), so no reader needs to know
 * about the hold. A held line is still replaced IMMEDIATELY by the next HELD line (a second gate
 * message is newer news) and released by the next ButtonPress.
 * Armed even when !has_x: statusmsg() itself no-ops without a display, but the flag is the only
 * headless seam this fix has (`xschem get statusmsg_hold`, section H of
 * tests/headless/test_placement_wire_gate.tcl). */
void statusmsg_hold(char str[], int n)
{
  statusmsg_hold_clear();   /* a newer gate/prompt line replaces the one being held */
  statusmsg(str, n);
  if(xctx && n != 2 && n != 3) xctx->statusmsg_hold_ms = net_hilight_now_ms() + STATUSMSG_HOLD_MS;
}

/* 1 while a held message must be left alone. Self-expiring: the deadline is checked, never
 * decremented by an event, so a user who stops moving the mouse still loses the line on schedule
 * rather than keeping it forever. */
int statusmsg_held(void)
{
  if(!xctx || xctx->statusmsg_hold_ms == 0.0) return 0;
  if(net_hilight_now_ms() >= xctx->statusmsg_hold_ms) {
    xctx->statusmsg_hold_ms = 0.0;
    return 0;
  }
  return 1;
}

/* Release the hold early. Called on ButtonPress: a click is the user acting on what they just
 * read, so the coordinate readout (the live w=/h= size feedback during a move -- 0248 landmine 1)
 * must come back on the very next motion instead of waiting out the deadline. */
void statusmsg_hold_clear(void)
{
  if(xctx) xctx->statusmsg_hold_ms = 0.0;
}

/* issue 2011: A LINE GIVEN TO A TAB THAT IS NOT IN VIEW. The main window has ONE status label
 * for all its tabs, and it shows the line of the tab in view: that tab's held sentence, its
 * gesture's readout. A line addressed to another tab (`xschem statusmsg -hold -win <tab>`, the
 * end of a simulation for the design's tab) goes into THAT tab's record and hold alone and is
 * owed to it: the label is not touched. statusmsg_owed_show() paints it, held anew, when the
 * tab comes in front (switch_tab(), xinit.c), if the tab's record still reads it. A window of
 * its own has its own label and is always in view. */
static Xschem_ctx *statusmsg_owed_ctx[MAX_NEW_WINDOWS];
static char statusmsg_owed_text[MAX_NEW_WINDOWS][256];

static int statusmsg_in_view(Xschem_ctx *ctx, const char *win_path)
{
  if(ctx->top_path && ctx->top_path[0]) return 1; /* a window of its own */
  return win_path && !strcmp(win_path, main_window_ctx_path()); /* the tab the main window shows */
}

static void statusmsg_owe(int slot, Xschem_ctx *ctx, const char *text)
{
  if(slot < 0 || slot >= MAX_NEW_WINDOWS) return;
  statusmsg_owed_ctx[slot] = ctx;
  my_strncpy(statusmsg_owed_text[slot], text, S(statusmsg_owed_text[slot]));
}

void statusmsg_owed_show(void)
{
  int i;

  if(!xctx) return;
  for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
    if(statusmsg_owed_ctx[i] != xctx) continue;
    statusmsg_owed_ctx[i] = NULL;
    /* only a line the tab's record still reads: what was said there since stands */
    if(statusmsg_owed_text[i][0] &&
       !strncmp(xctx->statusmsg_text, statusmsg_owed_text[i], S(xctx->statusmsg_text) - 1))
      statusmsg_hold(statusmsg_owed_text[i], 1);
    statusmsg_owed_text[i][0] = '\0';
  }
}

/* issue 2079: THE LABEL IS PAINTED FROM THE RECORD OF THE TAB THAT COMES IN FRONT. The main
 * window's one status label kept the line of the tab that was left (its sentence, its pointer
 * readout) until the pointer moved in the sheet, while the tab in front had a record of its
 * own line. Called where a tab comes in front (switch_tab(), create_new_tab() and
 * destroy_tab(), xinit.c), before statusmsg_owed_show(): the label shows what the incoming
 * tab's record reads, empty for a tab that has said nothing yet. The record and its hold are
 * not written. The text goes through a variable, so a line with a brace is painted as it is. */
void statusmsg_front_paint(void)
{
  if(!xctx || !has_x) return;
  tclsetvar("statusmsg_front_text", xctx->statusmsg_text);
  tclvareval("catch {", xctx->top_path, ".statusbar.1 configure -text $::statusmsg_front_text}; "
             "unset -nocomplain ::statusmsg_front_text", NULL);
}

/* issue 2115: is what abort_wire_line_command() is about to take down a LINE (begun, its
 * command waiting for the first click, or its command resting with no wire begun)? The gates
 * said `wire` for either; they name what went. */
static int wire_line_is_line(void)
{
  if(!xctx) return 0;
  if(xctx->ui_state & STARTWIRE) return 0;
  if(xctx->ui_state & STARTLINE) return 1;
  if((xctx->ui_state & MENUSTART) && (xctx->ui_state2 & (MENUSTARTWIRE | MENUSTARTSNAPWIRE | MENUSTARTLINE)))
    return (xctx->ui_state2 & MENUSTARTLINE) ? 1 : 0;
  return xctx->last_command == STARTLINE;
}

/* A modal PLACEMENT and a wire/line draw cannot usefully coexist: end_place_move_copy_zoom()
 * tests STARTWIRE (callback.c:2872) BEFORE the placement arm (:2927), and under
 * `persistent_command` the press handler (callback.c:7843) seizes the click one step earlier
 * still -- so while wire mode is armed in ANY of its three states (live draw / menu-armed /
 * resting, see abort_wire_line_command()) a placement preview can never be dropped: every click
 * draws wire while the preview rides the cursor. Entering a placement therefore ABANDONS the
 * wire/line first. Nothing is committed -- new_wire() stores and pushes undo only at PLACE, so an
 * abandoned draw leaves no copper and no stranded undo baseline.
 * User-ratified for `l` (issue 0240, 2026-08-06), for `p` / component insert (issue 0243 F1,
 * 2026-08-07), and for EVERY remaining draw and placement verb (2026-08-08, phases 1-2 of
 * doc/claude/suggestions/plan_modal_gesture_exclusion.md, issue 0247): the shape draws `r` / `P` /
 * arc / circle, and the placements Ctrl+P / Ctrl+Shift+P / Alt+Shift+L / `t` / add_graph /
 * add_image / ctx-menu Insert symbol / Insert text / the screen grab. A shape draw jams a wire
 * draw exactly as hard as a placement does -- measured in the GUI 2026-08-07 under cadence_style_rc
 * (`w`, click, `r` -> ui=65537 [STARTWIRE|MENUSTARTRECT], the rectangle can never start because the
 * wire keeps claiming every click; ESC is the only exit) -- so the rule is one rule for all verbs.
 * Called from the arm of each verb so the key, the menu, the toolbar, the context menu, a form's
 * per-keystroke re-arm and a scripted `xschem <verb>` all pass through one gate. Gate BOTH
 * interface modes at every key: `infix_interface 1` arms the gesture at the keystroke, `0` arms
 * MENUSTART and the first click starts it -- and cadence users run 0, so a gate on the infix branch
 * alone would do nothing for them.
 * NOT called from the pure-commit / scripted coordinate sub-forms (`add_wire_label -drop`,
 * `add_symbol_pin <x> <y> ...`, `xschem rect x1 y1 x2 y2`, `xschem polygon ...`): those commit an
 * object outright, arm no cursor placement, and are the replay/test seams -- aborting a live
 * gesture there would be a silent mutation. Gate by BRANCH, not by verb name: a truncated form
 * (`xschem rect 10 20`) falls into the ARM branch, not the commit branch. */
void leave_wire_draw_for(const char *what)
{
  char msg[128];
  int line;
  if(xctx && xctx->gate_bypass) return;  /* test-only construction seam, see xschem.h gate_bypass */
  line = wire_line_is_line(); /* issue 2115: the gate names what went, read before the teardown */
  if(!abort_wire_line_command()) return;
  /* not wrapped in `if(has_x)`: statusmsg() no-ops without a display anyway, and arming the hold
   * unconditionally is what makes the gate observable headlessly (issue 0248) */
  my_snprintf(msg, S(msg), "%s: in-progress %s abandoned", what, line ? "line" : "wire");
  statusmsg_hold(msg, 1);
}

static int get_text(const char *s)
{
  int i, found=0;
  if(isonlydigit(s)) {
    i=atoi(s);
    found = 1;
  } else for(i=0;i<xctx->texts; ++i) {
    if(!strcmp(get_tok_value(xctx->text[i].prop_ptr, "name", 0), s)) {
      found=1;
      break;
    }
  }
  if(!found || i < 0 || i >= xctx->texts) return -1;
  return i;
}

static int get_symbol(const char *s)
{
  int i, found=0;
  if(isonlydigit(s)) {
    i=atoi(s);
    found = 1;
  } else for(i=0;i<xctx->symbols; ++i) {
    if(!strcmp(xctx->sym[i].name, s)) {
      found=1;
      break;
    }
  }
  if(!found || i < 0 || i >= xctx->symbols) return -1;
  return i;
}

int get_instance(const char *s)
{
  int i = -1, found=0;
  Int_hashentry *entry;

  if(isonlydigit(s)) {
     i=atoi(s);
     found = 1;
  }
  else if(xctx->floater_inst_table.table) {
    entry = int_hash_lookup(&xctx->floater_inst_table, s, 0, XLOOKUP);
    if(entry) {
      i = entry->value;
      found = 1;
    }
  } else {
    for(i=0;i<xctx->instances; ++i) {
      if(!strcmp(xctx->inst[i].instname, s)) {
        found=1;
        break;
      }
    }
  }
  if(!found || i < 0 || i >= xctx->instances) return -1;
  return i;
}

static int object_type_from_name(const char *s); /* defined below; used by xschem_cmds_h */
static void object_descriptor(char *buf, int bufsz, int type, int i, int c); /* used by `hover` */

static void xschem_cmd_help(int argc, const char **argv)
{
  char prog[PATH_MAX];
  const char *xschem_sharedir=tclgetvar("XSCHEM_SHAREDIR");
  #ifdef __unix__
  int running_in_src_dir = tclgetintvar("running_in_src_dir");
  #endif
  if( get_file_path("x-www-browser")[0] == '/' ) goto done;
  if( get_file_path("firefox")[0] == '/' ) goto done;
  if( get_file_path("chromium")[0] == '/' ) goto done;
  if( get_file_path("chrome")[0] == '/' ) goto done;
  if( get_file_path("xdg-open")[0] == '/' ) goto done;
  #ifndef __unix__
  wchar_t app[MAX_PATH] = {0};
  wchar_t w_url[PATH_MAX];
  char url[PATH_MAX]="", url2[PATH_MAX]="";
  int result = 0;
  if (xschem_sharedir) {
    my_snprintf(url, S(url), "%s/../doc/xschem_man/developer_info.html", xschem_sharedir);
    MultiByteToWideChar(CP_ACP, 0, url, -1, w_url, S(w_url));
    /* The file:// url scheme doesn't have any allowance for HTTP parameters.
     So, use FindExecutable to get the browser app and then ShellExecute */
    result = (int)FindExecutable(w_url, NULL, app);
    if (result > 32) goto done;
  }
  #endif
  if(has_x) tcleval("alert_ { No application to display html documentation} {}");
  else  dbg(0, "No application to display html documentation\n");
  return;
  done:
  my_strncpy(prog, tclresult(), S(prog));
  #ifdef __unix__
  {
    char docurl[PATH_MAX + 100];
    my_snprintf(docurl, S(docurl), "file://%s%s", xschem_sharedir ? xschem_sharedir : "",
        running_in_src_dir ? "/../doc/xschem_man/developer_info.html#cmdref"
                           : "/../doc/xschem/xschem_man/developer_info.html#cmdref");
    tcl_call("launcher", docurl, prog, NULL);
  }
  #else
  my_snprintf(url2, S(url2), "file://%s#cmdref", url);
  MultiByteToWideChar(CP_ACP, 0, url2, -1, w_url, S(w_url));
  ShellExecute(0, NULL, app, w_url, NULL, SW_SHOWNORMAL);
  #endif
  Tcl_ResetResult(interp);
}

/* can be used to reach C functions from the Tk shell. */
static char *not_avail = "Not available in this context. If using --tcl consider using --command";

#ifdef __unix__
/* What an X-server-derived field of `xschem globals` says when has_x is 0 (no DISPLAY,
 * or --nogui). Deliberately not a number: the value is unknown, not zero, and a reader
 * scanning for digits must come away empty rather than with a fabricated figure.
 * Inside the #ifdef because its only two uses are, and the whole "Xserver options" block
 * of `xschem globals` is #ifdef __unix__ too: a file-scope static nothing references
 * warns under -Wall on a non-unix build.
 * See doc/claude/issues/1483-*.md */
static char *no_x_display = "<no X server connection>";
#endif

/* Refuse an `xschem` subcommand whose whole job needs an X display (issue 1492; the
 * contract is issue 0834 §4: "reject the verb when has_x is false with a proper Tcl error
 * ... a clear error is strictly better than a signal 11 plus an emergency-save
 * directory"). Four verbs -- fill_reset, fullscreen, compare_schematics, grabscreen --
 * walked straight from their !xctx check into an Xlib call and KILLED THE PROCESS, and
 * `catch` does not catch SIGSEGV, so the Tcl idiom the product itself uses for "this may
 * fail" (`if {[catch {xschem ...} e]} ...`, as src/op_annot.tcl does) was no defence.
 *
 * WHY REFUSE RATHER THAN SILENTLY NO-OP: each of these verbs IS its X effect -- rebuild
 * the GCs from new fill patterns, reparent the toplevel, paint a comparison overlay, grab
 * a screen rectangle. A guard that returned TCL_OK would report success for work that did
 * not happen. A caller that wants the verb to be optional writes the `catch` it already
 * writes, and now that catch works.
 *
 * has_x, NOT "--nogui": -x / --no_x is a third route to has_x 0 (options.c) and leaves
 * cli_opt_nogui at 0. Call at the verb's top, after its !xctx check. Shape and placement
 * mirror scheduler_readonly_reject() below.
 * See doc/claude/issues/1492-*.md, 0834-*.md */
static int scheduler_needs_x_reject(Tcl_Interp *interp, const char *subcmd)
{
  if(has_x) return 0;
  Tcl_ResetResult(interp);
  Tcl_AppendResult(interp, "xschem ", subcmd, ": no X server connection "
                   "(DISPLAY unset, or --nogui / -x given); this command needs a display", NULL);
  return 1;
}

/* Refuse a mutating `xschem` subcommand on a read-only buffer (issue 0041). The
 * interactive keyboard/menu paths are guarded by readonly_block() (callback.c); this
 * closes the Tcl command surface -- scripts, the persistent/TCP command server and
 * action-log replay -- so a file-protected schematic cannot be mutated by any route.
 * Returns 1 (with the interp error result set + a CIW note) when the edit must be
 * refused, 0 when it may proceed. Call at an edit subcommand's top, AFTER its !xctx
 * check (it dereferences xctx->readonly). Mirrors the existing `xschem save` guard. */
static int scheduler_readonly_reject(Tcl_Interp *interp, const char *subcmd)
{
  if(!xctx || !xctx->readonly) return 0;
  /* CIW echo FIRST: tclvareval() overwrites the interp result, so running it after
   * Tcl_AppendResult silently blanked the "read-only" error message in GUI (has_x)
   * sessions -- scripts matching on the message saw an empty error. */
  if(has_x) tclvareval("if {[info procs ciw_echo] ne {}} {ciw_echo {read-only: ",
                       subcmd, " ignored}}", NULL);
  Tcl_ResetResult(interp);
  Tcl_AppendResult(interp, "xschem ", subcmd, ": schematic is read-only "
                   "(use Edit > Make Editable to enable editing)", NULL);
  return 1;
}

/* issue 1719 -- an INSERT POSITION given on the command line (`xschem rect|line|wire x1 y1 x2 y2
 * pos ...`). The store functions (storeobject(), wire_store(), store.c) shift the array up from
 * 'pos' and write slot 'pos', so the only positions that mean anything are -1 (append) and
 * 0 .. count (count itself is the append slot). Anything else used to be handed on as given: a
 * position past the count left a zero object in the file and lost the real one, one past the
 * capacity or below -1 wrote outside the array. It is refused HERE, before push_undo() and before
 * anything is stored or marked modified, with an error that says what to give instead.
 * The number is read the way atoi() read it (a leading integer, 0 for text that has none),
 * because shipped scripts put the attribute string in this slot (tests/create_save/tests) and
 * have always been stored at position 0; it goes through strtol() into a long so that a number
 * too big for an int is refused instead of wrapping to a small or a negative one.
 * 'what' names the array for the message, 'usage' is the verb's argument list and where the
 * layer comes from. Returns 1 and sets *pos when the position is usable, else 0 with the Tcl
 * error set. Rows: bands T and V of tests/headless/test_obj_pos_bounds_1719.tcl. */
static int scheduler_insert_pos(Tcl_Interp *interp, const char *verb, const char *arg,
                                int count, const char *what, const char *usage, int *pos)
{
  char msg[600];
  long v = strtol(arg, NULL, 10);
  if(v == -1 || (v >= 0 && v <= count)) {
    *pos = (int)v;
    return 1;
  }
  my_snprintf(msg, S(msg),
    "xschem %s: position %ld is not in the array of %s, which holds %d: "
    "give -1 to append, or a position from 0 to %d. Usage: xschem %s",
    verb, v, what, count, count, usage);
  Tcl_SetResult(interp, msg, TCL_VOLATILE);
  return 0;
}

/* issue 1719 -- the LOGIC LEVEL of `xschem logic_set n` and `xschem logic_set_net net n`. It
 * indexes the level table of logic_set() (hilight.c), so a number outside the documented ones
 * read outside that table. Returns 1 when 'arg' is one of them and sets *level to what
 * logic_set() takes (4 is the old spelling of the toggle), else 0 with a Tcl error that lists
 * them. Rows: band F of tests/headless/test_obj_pos_bounds_1719.tcl. */
static int scheduler_logic_level(Tcl_Interp *interp, const char *verb, const char *arg, int *level)
{
  long v = strtol(arg, NULL, 10);
  if(v >= -1 && v <= 4) {
    *level = (v == 4) ? -1 : (int)v;
    return 1;
  }
  Tcl_ResetResult(interp);
  Tcl_AppendResult(interp, "xschem ", verb, ": logic level ", arg, " is not one of 0, 1, "
                   "2 (X), 3 (Z) or -1 (toggle)", NULL);
  return 0;
}

/* --- issue 0266: `move_objects` argument-shape validation ---------------------------------
 * The move_objects verb dispatches on argv[2] with four bare strcmp()s against the LOWERCASE
 * literals "start"/"step"/"end"/"abort"; everything else falls through into the one-shot
 * coordinate form, whose only commit-vs-arm discriminator is an argument COUNT
 * (argc > 3 + nparam). Nothing ever asked whether argv[2] was a NUMBER, so atof() turned every
 * typo into 0.0 and four distinct SILENT wrong answers followed (all measured at d99f3791):
 *   `move_objects END`       argc 3, count test false -> ui_state |= MENUSTART / ui_state2 =
 *                            MENUSTARTMOVE, rc 0, NOTHING COMMITTED. On a pending merge
 *                            ui_state went 296 -> 65832 and the next ESC deleted the paste the
 *                            caller believed it had just committed.
 *   `move_objects END 40 40` argc 5, count test TRUE -> it really commits, at
 *                            dx = atof("END") = 0.0: the wire landed at `N 0 40 100 40` where
 *                            `move_objects 40 40` gives `N 40 40 140 40`. Worse than the no-op,
 *                            because it writes the document at the wrong coordinate, rc 0.
 *   `40 END` / `40 {}` / `kissing 40 40` / `stretch 40 40`
 *                            the same species in the other slots -- each committed at a
 *                            corrupted delta ((40,0), (40,0), (0,40), (0,40)) with rc 0.
 *   `move_objects 40`        a TRUNCATED line armed a menu move (ui 8 -> 65544). That is the
 *                            action-log replay hazard this fix exists for: a replay log is
 *                            `source`d as Tcl, and because the branch answered TCL_OK for every
 *                            spelling, a truncated / hand-edited / mis-cased move line replayed
 *                            as a ui_state mutation with NO diagnostic.
 * The rejecter inspects ONLY the TYPE and COUNT of the verb's own arguments; it adds NO state
 * precondition to the pure-commit coordinate form `move_objects <dx> <dy> ...`, which is the
 * replay/test seam (WIRING.md landmine 2). The four sub-verb branches sit ahead of it and never
 * reach it, so the incremental start/step/end/abort seam is untouched, and the sub-verbs stay
 * case-SENSITIVE on purpose: a verb whose log-replay surface wants exactly one spelling gets
 * exactly one (the rejected alternative -- accept them case-insensitively via my_strcasecmp --
 * would only widen the grammar and would still let `foo` and a truncated `40` arm silently).
 * scheduler_readonly_reject stays FIRST in the branch, so a read-only buffer still answers
 * "read-only" for every spelling including a bad one (test_readonly_guard.tcl pins that).
 * The sibling copy_objects has no sub-verb layer at all and is deliberately NOT touched here --
 * `xschem copy_objects end` arms a menu copy the same way; filed as issue 0404 (which also covers
 * rect/polygon/line/arc/circle, measured to arm MENUSTART on an unknown slot exactly the same way).
 * SCOPE, measured 2026-08-12 and deliberately NOT widened here: this guards argv[2] and argv[3] of
 * the ONE-SHOT form and nothing else. The sub-verb coordinates (`move_objects end END 40` still
 * commits at dx = 0, `end 40` at (0,0), `start END END` anchors at (0,0)) are issue 0405, and the
 * trailing transform slots (`0 0 1 0 -anchor 50` silently drops the anchor and rotates about the
 * wrong pivot; `0 0 X 0 ...` reads atoi("X") = 0) are issue 0406 -- so a truncated *emitted* log
 * line can still replay as a different transform. Do not read the messages below as covering them.
 * Covered by tests/headless/test_paste_modify_flag_0244.tcl section F. */

/* The two flag words that legitimately occupy the dispatch slot: `xschem move_objects stretch`
 * (Control+M, actions.csv) and `xschem move_objects kissing` (Shift+M) arm a deferred move with
 * no deltas at all, so a plain "non-numeric argv[2] is an error" rule must whitelist them. */
static int move_objects_slot_is_flag(const char *s)
{
  return s && (!strcmp(s, "kissing") || !strcmp(s, "stretch"));
}

/* Full strtod parse -- the idiom this file already uses (see the `pan` verb, and the
 * strtod-not-atof comment in the `simulate` arm) rather than atof, which answers 0.0 for
 * garbage. NOT an isdigit test: negative (`-90 -40`, wireedit_54), fractional (`40.5 -0.5`)
 * and exponent (`1e2 40`) deltas are all live shipped forms. */
static int move_objects_slot_is_number(const char *s)
{
  char *endp;
  if(!s || !*s) return 0;
  strtod(s, &endp);
  return endp != s && *endp == '\0';
}

/* Returns 1 (with the interp error result set) when the move_objects argument shape must be
 * refused, 0 when it may proceed. `nparam` is the caller's own count of kissing/stretch flag
 * words, so the accept test uses the SAME commit-vs-arm discriminator the branch uses. */
static int move_objects_args_reject(Tcl_Interp *interp, int argc, const char *argv[], int nparam)
{
  int commit_shape;
  if(argc <= 2) return 0;                  /* bare arm: toolbar, Edit > Move objects, M key */
  commit_shape = (argc > 3 + nparam);      /* the branch's own commit-vs-arm discriminator */
  if(move_objects_slot_is_flag(argv[2])) {
    if(!commit_shape) return 0;            /* `stretch` / `kissing` / `stretch kissing` arms */
    Tcl_ResetResult(interp);
    Tcl_AppendResult(interp, "xschem move_objects: \"", argv[2],
                     "\" must follow <dx> <dy>, not precede them", NULL);
    return 1;
  }
  if(!move_objects_slot_is_number(argv[2])) {
    Tcl_ResetResult(interp);
    Tcl_AppendResult(interp, "xschem move_objects: unrecognized argument \"", argv[2],
                     "\": expected sub-verb start|step|end|abort (lowercase), "
                     "flag kissing|stretch, or a numeric <dx> <dy>", NULL);
    return 1;
  }
  if(commit_shape && argc > 3 && move_objects_slot_is_number(argv[3])) return 0;
  Tcl_ResetResult(interp);
  Tcl_AppendResult(interp, "xschem move_objects: <dx> <dy> must both be numbers (got \"",
                   argv[2], "\" \"", (argc > 3 ? argv[3] : ""), "\")", NULL);
  return 1;
}

/* Forward decl: pin_scope_resolve() is defined below (after the xschem_cmds_a group) but
 * run_core's apply_pin_prop arm (Refactor B atom 18) calls it above its definition. */
static int pin_scope_resolve(const char *scope, int *primary_out, int **targets_out);
/* is_untitled_basename() (defined below; the getter file_gone asks it) is declared in xschem.h
 * since issue 2032 made it the one test that actions.c asks too: no static declaration here. */

/* run_core -- the EFFECT half of the perform_action boundary. Dispatches a
 * migrated verb to its raw core with no readonly check and no log_action of its
 * own (perform_action owns both). Returns TCL_OK on success. Migrated verbs so
 * far: trim_wires (Refactor B atom 1), align (atom 2), rotate_in_place (atom 3),
 * flip_in_place (atom 4), flipv_in_place (atom 5) -- each a bare no-arg verb -- and
 * the ARG-CARRYING pivot verbs rotate (atom 6, the FIRST), flip (atom 7) and flipv (atom 8,
 * the LAST): each reads the shared pivot x0,y0 from argv[2]/argv[3] (falling back to the mouse
 * coords). flipv is a net vertical mirror = 180 rotate + horizontal flip, so its arm is THREE
 * move_objects calls (ROTATE, ROTATE, FLIP) about the shared pivot (NO ROTATELOCAL), not one.
 * rotate/flip/flipv/rotate_in_place/flip_in_place/flipv_in_place are the mid-gesture-split verbs: ONLY
 * their standalone (non-gesture) form crosses this boundary -- the during-move/during-
 * copy arms stay raw in the scheduler branch + callback.c key and are logged at the
 * move/copy END (issue 0069), never here (see the branch comment below).
 * check_unique_names (atom 26) is the ASYMMETRIC split: only its mode-1 RENAME
 * form crosses (the arm calls check_unique_names(1)); the mode-0 highlight is a
 * read-only-legal LOGGED QUERY that stays raw in the branch front + '#' key.
 * clear_drawing (atom 27) is a bare no-arg verb in the delete (atom 24) mold:
 * silent -> logged + a NEW readonly gate; its core is a SHARED teardown
 * primitive (load/undo-restore/window-teardown/clear_schematic/debug) whose
 * seven raw C callers stay below the boundary, and the core stays SILENT.
 * redo (atom 28) is the ZERO-DELTA consistency migration: the old branch was
 * already boundary-shaped (inline reject + fixed bare log + reset-on-success),
 * so gate and log consolidate with NO observable change; NO arity gate
 * (tolerant argc preserved -- the old branch executed + logged bare at ANY
 * argc) and NO push_undo (a redo is undo-stack NAVIGATION).
 * undo (atom 29) is redo's argv-parsed F-shared twin (the same consistency
 * class): its arm parses redo/set_modify from argv[2]/argv[3] with atoi
 * defaults exactly as the old branch did (tolerant argc, NO arity gate, NO
 * push_undo -- stack navigation) and its log is core_log_action's NORMALIZING
 * undo arm (bare at argc==2, `xschem undo %d %d` else).
 * More verbs add an arm here as they move onto the boundary. argc/argv are unused
 * for a bare no-arg verb but carry the pivot for an arg-carrying verb (rotate/flip/flipv); the
 * general boundary shape (audit §4) is the same either way.
 * NB: only the VERB dispatch routes here -- the shared C functions BELOW a verb are
 * ALSO internal sub-steps of other operations (trim_wires() is called raw by
 * align()/move-END autotrim; maintain_wire_segments() is called raw by many edits),
 * and those callers keep calling them raw (they are not user verbs and must not
 * self-log). round_schematic_to_grid() is exclusive to the align verb. */
/* ISSUES 1976, 1977 (second pass) -- WHAT IS IN HAND OR UNDER WAY IS GIVEN UP BEFORE THE UNDO LIST
 * MOVES, WHICHEVER KEY ASKS: `u` AND `U` AS ESCAPE.
 * The first pass made Escape and a plain click leave nothing behind. `u` and `U` were doors of
 * their own, and the cards' sentences were not true at them:
 *   - a move, a copy or a drag under way, then `u`: the pop found itself at the head of the list
 *     and first saved the mid-move sheet (the short wires of connect_by_kissing() included) as
 *     the step to redo, the very thing kiss_take_back() (move.c) exists to avoid. `U` then drew
 *     the wire, or "made again" a drag that was never made; what could be redone before was lost;
 *     in mid-copy `u` took back the edit made before the copy.
 *   - a paste in hand, then `u`: the pop took the paste's own step, so the copy went, but `U`
 *     put it on the sheet and what could be redone before Ctrl-v was lost. A paste in hand, then
 *     `U` with nothing to redo: the pop's last unselect dropped the paste's bits and the copy
 *     stayed on the sheet, exactly on the original.
 * Now each is given up the way Escape gives it up, before anything is popped:
 *   - a symbol, a text, a pin or a label of a form, a graph, an image or a screen grab in hand:
 *     leave_placement_for(), whose teardown takes the placement's step back
 *     (abort_placement_preview(), callback.c).
 *   - a paste in hand: leave_merge_for() (abort_pending_merge(), callback.c), while the note of
 *     the paste's step holds. If it does not hold (undo off, something else moved the list) the
 *     paste is left to the pop, as before these issues: its own step is then what covers it.
 *   - a move, a copy or a drag under way: abort_operation(), Escape's own teardown for it
 *     (move_objects(ABORT) / copy_objects(ABORT), which take a kissed start back).
 * Returns 1 when something was given up AND the list is as it was before the gesture started.
 * That is then the whole effect of the key, for `u` and for `U` alike, as it is for Escape: the
 * caller pops nothing. (Before these issues a thing in hand had cut off what could be redone
 * when it started, so `U` with a thing in hand never made anything again; now that the redo
 * list survives, a `U` that went on would change the sheet under a key that only ever dropped
 * the thing. The next `U` makes the step again.)
 * A placement whose note does not hold is torn down as before these issues and answers 0 here:
 * the pop that follows is then what it always was. */
static int undo_gives_up_gesture(const char *what)
{
  int gave = 0;
  if(!xctx) return 0;
  /* undo_gesture_drop() (save.c) says so when a teardown put the list back */
  xctx->gest_undo_gave = 0;
  leave_placement_for(what);
  if(xctx->gest_undo_gave) gave = 1;
  if((xctx->ui_state & STARTMERGE) && undo_gesture_holds(GEST_UNDO_PASTE)) {
    xctx->gest_undo_gave = 0;
    leave_merge_for(what);
    if(xctx->gest_undo_gave) gave = 1;
  }
  if((xctx->ui_state & (STARTMOVE | STARTCOPY)) && !(xctx->ui_state & STARTMERGE)) {
    abort_operation(tclgetboolvar("escape_deselects")); /* what Escape does for it */
    gave = 1;
  }
  return gave;
}

/* ISSUE 2007 -- `u` WITH A WIRE BEGUN, OR WITH A MOVE OR A COPY WAITING FOR ITS CLICK, GIVES IT UP
 * AND TAKES BACK NOTHING ELSE. Issues 1976 and 1977 gave that rule to a move under way and to a
 * thing in hand; these two were left: `u` took back the edit made before and the wire (or the
 * waiting move) stayed. Called after wire_run_step() (actions.c), which steps a run that HAS put
 * pieces down back one point; what comes here is a wire with no piece of its run to step back, a
 * wire command that waits for its first click, and `m` or `c` pressed with nothing selected.
 * Given up as Escape gives it up (escape_gesture(), callback.c), without stopping a simulation.
 * Issue 2045: a line (STARTLINE; Shift-L in the user's form) follows the same rule, with its
 * run of pieces stepped by the same wire_run_step().
 * Returns 1 when something was given up: that is then the whole key. */
/* ISSUE 2045, THE SESSION LOG -- A `u` THAT ONLY GAVE UP WHAT WAS BEGUN IS NOT WRITTEN AS AN UNDO.
 * The start of a wire, a line, a shape or a zoom box begun by its key and a click, of a command
 * that waits for its first click, and of a move or a copy taken by its key or by a drag is not
 * in the log. So `xschem undo`, given again from the log, found nothing in hand and took back
 * the edit the session had kept. The `undo` arm of run_core() notes here that its press only
 * gave such a thing up, and the one log site (the `undo` arm of core_log_action()) writes a
 * comment line in its place. A line written through log_action() counts as the press's own, so
 * neither the key's wrapper (dispatch_input_action(), callback.c) nor the Command window
 * (ciw_log_outcome, ciw.tcl) writes `xschem undo` after it. A give-up whose start IS in the log
 * (a paste, a symbol, a text or a pin placed by its command) keeps its `xschem undo`: the replay
 * has the thing in hand and the line gives it up there too. Issue 2117: whether that start is in
 * the log is asked of the log's own writers (hand_start_in_log(), save.c), not taken from the
 * kind of thing: a copy after Ctrl-v has no line for its start, and its give-up is the comment. */
static int undo_only_gave_up;

static int undo_gives_up_wire_or_waiting(void)
{
  int wire, waiting, line;
  char word[] = "Undo: in-progress line abandoned";
  if(!xctx) return 0;
  /* issue 2045: a line begun, and the line command that waits for its first click, as a wire */
  wire = (xctx->ui_state & (STARTWIRE | STARTLINE)) ||
         ((xctx->ui_state & MENUSTART) &&
          (xctx->ui_state2 & (MENUSTARTWIRE | MENUSTARTSNAPWIRE | MENUSTARTLINE)));
  waiting = (xctx->ui_state & MENUSTART) && (xctx->ui_state2 & (MENUSTARTMOVE | MENUSTARTCOPY));
  if(!wire && !waiting) return 0;
  line = (xctx->ui_state & STARTLINE) ||
         ((xctx->ui_state & MENUSTART) && (xctx->ui_state2 & MENUSTARTLINE));
  escape_gesture_keeping_selection(); /* `u` never dropped a selection; Escape may (escape_deselects) */
  /* issue 2045: a line says its word as a shape does (leave_shape_draw_for(), callback.c), so
   * that the designer is told this press took no edit back; a wire is as issue 2007 has it */
  if(line) statusmsg_hold(word, 1);
  undo_only_gave_up = 1; /* the session log: this press was no undo */
  return 1;
}

static int run_core(const char *verb, int argc, const char *argv[])
{
  (void)argc; (void)argv;
  if(!strcmp(verb, "trim_wires")) {
    xctx->push_undo();
    trim_wires();
    draw();
    return TCL_OK;
  }
  else if(!strcmp(verb, "align")) {
    xctx->push_undo();
    round_schematic_to_grid(tclgetcadsnap());
    /* W3: align-to-grid can snap a pin onto/off a wire -> re-split/rejoin (maintain).
     * Gated on autotrim_wires; undo pushed above. See wire_segment_splitting.md (W3). */
    if(tclgetboolvar("autotrim_wires")) maintain_wire_segments();
    set_modify(1);
    xctx->prep_hash_inst=0;
    xctx->prep_hash_wires=0;
    xctx->prep_net_structs=0;
    xctx->prep_hi_structs=0;
    draw();
    return TCL_OK;
  }
  else if(!strcmp(verb, "rotate_in_place")) {
    /* Refactor B atom 3: the STANDALONE (non-gesture) in-place rotate. Byte-identical to
     * the scheduler branch's standalone `else` body (rebuild + START + ROTATE|ROTATELOCAL
     * + END). move_objects(START/END) owns the undo push, so there is NO push_undo()/
     * draw() here -- the standalone body never had one, and adding one would double-push.
     * ROTATELOCAL rotates each object about its OWN 0,0 (move.c pvx/pvy), so no pivot/
     * mousex_snap seeding is needed. The during-move/during-copy arms are NOT here: they
     * are mid-gesture sub-steps logged at move/copy END (issue 0069) and stay raw. */
    rebuild_selected_array();
    move_objects(START,0,0,0);
    move_objects(ROTATE|ROTATELOCAL,0,0,0);
    move_objects(END,0,0,0);
    return TCL_OK;
  }
  else if(!strcmp(verb, "flip_in_place")) {
    /* Refactor B atom 4: the STANDALONE (non-gesture) in-place horizontal flip. Exact mirror
     * of the rotate_in_place arm -- byte-identical to the scheduler branch's standalone `else`
     * body (rebuild + START + FLIP|ROTATELOCAL + END). move_objects(START/END) owns the undo
     * push, so there is NO push_undo()/draw() here (adding one would double-push). ROTATELOCAL
     * flips each object about its OWN origin (move.c pvx/pvy; ROTATION() mirrors x about x0), so
     * no pivot/mousex_snap seeding is needed. The during-move/during-copy arms are NOT here:
     * they are mid-gesture sub-steps logged at move/copy END (issue 0069) and stay raw. */
    rebuild_selected_array();
    move_objects(START,0,0,0);
    move_objects(FLIP|ROTATELOCAL,0,0,0);
    move_objects(END,0,0,0);
    return TCL_OK;
  }
  else if(!strcmp(verb, "flipv_in_place")) {
    /* Refactor B atom 5: the STANDALONE (non-gesture) in-place VERTICAL flip. Byte-identical
     * to the scheduler branch's standalone `else` body. A net vertical mirror = a 180 rotate
     * + a horizontal flip, so it is THREE move_objects calls (ROTATE|ROTATELOCAL x2 then
     * FLIP|ROTATELOCAL), NOT one -- the order matters (transpose is a real bug). move_objects
     * (START/END) owns the undo push, so there is NO push_undo()/draw() here (adding one would
     * double-push). ROTATELOCAL pivots each object about its OWN origin, so no pivot/mousex_snap
     * seeding is needed. The during-move/during-copy arms are NOT here: they are mid-gesture
     * sub-steps logged at move/copy END (issue 0069) and stay raw. */
    rebuild_selected_array();
    move_objects(START,0,0,0);
    move_objects(ROTATE|ROTATELOCAL,0,0,0);
    move_objects(ROTATE|ROTATELOCAL,0,0,0);
    move_objects(FLIP|ROTATELOCAL,0,0,0);
    move_objects(END,0,0,0);
    return TCL_OK;
  }
  else if(!strcmp(verb, "rotate")) {
    /* Refactor B atom 6: the STANDALONE (non-gesture) PIVOT rotate -- the FIRST arg-carrying verb
     * on the boundary. Byte-identical to the scheduler branch's standalone `else` body:
     * rebuild + seed the SHARED pivot into mx_double_save/mousex_snap + START + ROTATE + END.
     * NO ROTATELOCAL (unlike rotate_in_place): the pivot is the single shared point x0,y0, not
     * each object's own origin -- so the whole selection spins rigidly about x0,y0. The pivot is
     * resolved from argv[2]/argv[3] (the scripted/Edit-menu-with-coords form) or the mouse coords
     * (bare `xschem rotate`), EXACTLY as the branch used to before delegating here. move_objects
     * (START/END) owns the undo push, so there is NO push_undo()/draw() here (adding one would
     * double-push). Seeding mousex_snap = x0 also lets core_log_action (which runs AFTER this,
     * perform_action = effect THEN log) read back the same pivot on the mouse-fallback path, so the
     * logged line can never diverge from the applied transform. The during-move/during-copy arms
     * are NOT here: they are mid-gesture sub-steps logged at move/copy END (0069) and stay raw. */
    double x0 = xctx->mousex_snap, y0 = xctx->mousey_snap;
    if(argc > 3) { x0 = atof(argv[2]); y0 = atof(argv[3]); }
    rebuild_selected_array();
    xctx->mx_double_save = xctx->mousex_snap = x0;
    xctx->my_double_save = xctx->mousey_snap = y0;
    move_objects(START,0,0,0);
    move_objects(ROTATE,0,0,0);
    move_objects(END,0,0,0);
    return TCL_OK;
  }
  else if(!strcmp(verb, "flip")) {
    /* Refactor B atom 7: the STANDALONE (non-gesture) PIVOT flip -- the SECOND arg-carrying verb on
     * the boundary, a near-clone of the rotate arm above (atom 6). Byte-identical to the scheduler
     * branch's standalone `else` body: rebuild + seed the SHARED pivot into mx_double_save/mousex_snap
     * + START + FLIP + END. NO ROTATELOCAL (unlike flip_in_place): the pivot is the single shared point
     * x0,y0, so the whole selection mirrors rigidly about the vertical line x=x0, not each object about
     * its own origin. The pivot is resolved from argv[2]/argv[3] (the scripted/Edit-menu-with-coords
     * form) or the mouse coords (bare `xschem flip`), EXACTLY as the branch used to before delegating
     * here. move_objects(START/END) owns the undo push, so there is NO push_undo()/draw() here (adding
     * one would double-push). Seeding mousex_snap = x0 also lets core_log_action (which runs AFTER this,
     * perform_action = effect THEN log) read back the same pivot on the mouse-fallback path, so the
     * logged line can never diverge from the applied transform. The during-move/during-copy arms are
     * NOT here: they are mid-gesture sub-steps logged at move/copy END (0069) and stay raw. */
    double x0 = xctx->mousex_snap, y0 = xctx->mousey_snap;
    if(argc > 3) { x0 = atof(argv[2]); y0 = atof(argv[3]); }
    rebuild_selected_array();
    xctx->mx_double_save = xctx->mousex_snap = x0;
    xctx->my_double_save = xctx->mousey_snap = y0;
    move_objects(START,0,0,0);
    move_objects(FLIP,0,0,0);
    move_objects(END,0,0,0);
    return TCL_OK;
  }
  else if(!strcmp(verb, "flipv")) {
    /* Refactor B atom 8: the STANDALONE (non-gesture) PIVOT vertical-flip -- the THIRD and LAST
     * arg-carrying pivot verb on the boundary, the MIRROR of the flip arm above (atom 7) exactly as
     * flipv_in_place (atom 5) mirrored flip_in_place (atom 4). Byte-identical to the scheduler branch's
     * standalone `else` body. A net vertical mirror = a 180 rotate + a horizontal flip, so it is THREE
     * move_objects calls (ROTATE, ROTATE, FLIP), NOT one -- the order matters (a transpose or a dropped
     * call is a real bug). NO ROTATELOCAL (unlike flipv_in_place): the pivot is the single shared point
     * x0,y0, so the whole selection mirrors rigidly about the horizontal line y=y0, not each object about
     * its own origin. The pivot is resolved from argv[2]/argv[3] (the scripted/Edit-menu-with-coords
     * form) or the mouse coords (bare `xschem flipv`), EXACTLY as the branch used to before delegating
     * here. move_objects(START/END) owns the undo push, so there is NO push_undo()/draw() here (adding
     * one would double-push). Seeding mousex_snap = x0 also lets core_log_action (which runs AFTER this,
     * perform_action = effect THEN log) read back the same pivot on the mouse-fallback path, so the
     * logged line can never diverge from the applied transform. The during-move/during-copy arms are NOT
     * here: they are mid-gesture sub-steps logged at move/copy END (0069) and stay raw. */
    double x0 = xctx->mousex_snap, y0 = xctx->mousey_snap;
    if(argc > 3) { x0 = atof(argv[2]); y0 = atof(argv[3]); }
    rebuild_selected_array();
    xctx->mx_double_save = xctx->mousex_snap = x0;
    xctx->my_double_save = xctx->mousey_snap = y0;
    move_objects(START,0,0,0);
    move_objects(ROTATE,0,0,0);
    move_objects(ROTATE,0,0,0);
    move_objects(FLIP,0,0,0);
    move_objects(END,0,0,0);
    return TCL_OK;
  }
  else if(!strcmp(verb, "break_wires")) {
    /* Refactor B atom 9: the FIRST NON-transform verb on the boundary, and the
     * wire-surgery SIBLING of trim_wires (atom 1). break_wires breaks wires at the
     * pins of the SELECTED instances (and at selected-wire endpoints); its arg is a
     * FLAG (0/1 = split / split-and-remove), NOT a coordinate pivot -- so it is
     * SIMPLER than the arg-carrying pivot verbs rotate/flip/flipv (atoms 6/7/8):
     * one flag to thread, and there is NO mid-gesture split (break_wires is not a
     * transform -- no STARTMOVE/STARTCOPY arms). `remove` is read from argv[2]
     * IDENTICALLY to core_log_action, so the logged form can never diverge from the
     * applied effect. The core break_wires_at_pins() OWNS its own undo (push_undo on
     * first mutation) + draw() + set_modify, so there is NO push_undo()/draw() here --
     * adding one would double-push (the atom-1 no-double-push rule). break_wires_at_pins()
     * is called ONLY by this verb's own entry points (the scheduler branch + the two
     * keys), so it IS the verb (1:1). NB the DISTINCT break_wires_at_point() (the
     * Alt-Right wire_cut mouse gesture) and break_wires_at_attach_points() (the
     * load/save auto-split) are SEPARATE functions and stay OFF this boundary. */
    int remove = 0;
    if(argc > 2) remove = atoi(argv[2]);
    break_wires_at_pins(remove);
    return TCL_OK;
  }
  else if(!strcmp(verb, "floaters_from_selected_inst")) {
    /* Refactor B atom 10: the SECOND NON-transform verb, and the FIRST after the
     * wire-surgery PAIR (trim_wires atom 1 + break_wires atom 9) completed the
     * boundary. It is deliberately the CLEANEST next atom: a BARE no-arg verb (no
     * coordinate pivot, no 0/1 flag, no mid-gesture split) -- even SIMPLER than
     * break_wires -- so run_core takes no argc/argv, and the log falls to
     * core_log_action's DEFAULT `xschem %s` form (NO per-verb branch, like the bare
     * trim_wires/align/in-place verbs). The effect flattens each SELECTED instance's
     * visible symbol texts into standalone floater texts (setting hide_texts + attach
     * on the instance). The core floaters_from_selected_inst() (select.c) OWNS its own
     * undo (push_undo on first mutation), set_modify and draw() -- so there is NO
     * push_undo()/draw() here; adding one would DOUBLE-push (the atom-1 no-double-push
     * rule, as with break_wires_at_pins atom 9). It is called ONLY by this verb's own
     * scheduler branch (NO key, NO other C caller), so it is strictly 1:1 with the
     * verb and the boundary/core_log_action is the single log site. */
    floaters_from_selected_inst();
    return TCL_OK;
  }
  else if(!strcmp(verb, "attach_labels")) {
    /* Refactor B atom 11: the THIRD non-transform verb (after break_wires atom 9 +
     * floaters atom 10). Its arg is a FLAG like break_wires -- `interactive` read
     * from argv[2] (default 0) -- but the value carries THREE DISTINCT meanings
     * (0 = silent place lab_pin, 1 = interactive dialog, 2 = the netlisting
     * lab_show mode), so unlike break_wires (which canonicalizes any nonzero to 1)
     * the value is PRESERVED, not collapsed. `interactive` is read from argv[2]
     * IDENTICALLY to core_log_action, so the logged form can never diverge from the
     * applied effect (the atom-9 FLAG-fidelity rule). The core attach_labels_to_inst()
     * (actions.c) OWNS its own undo (place_symbol pushes it once via to_push_undo on
     * the first placed label), set_modify(1) and draw() -- so there is NO push_undo()/
     * draw() here; adding one would DOUBLE-push (the atom-1 no-double-push rule).
     * attach_labels_to_inst() is NOT strictly 1:1: it is ALSO called RAW as a
     * netlisting sub-step by show_unconnected_pins() (netlist.c, attach_labels_to_inst(2))
     * and by the Shift+H interactive-DIALOG key (act_attach_labels, attach_labels_to_inst(1),
     * a registered csv-nolog non-equivalent path). Both stay BELOW the boundary (raw core,
     * no perform_action, no self-log) -- the boundary wraps the VERB DISPATCH, not the C fn
     * (the trim_wires atom-1 sub-step rule). Only this scheduler branch (Symbol menu +
     * scripted `xschem attach_labels [interactive]`) crosses. */
    int interactive = 0;
    if(argc > 2) interactive = atoi(argv[2]);
    attach_labels_to_inst(interactive);
    return TCL_OK;
  }
  else if(!strcmp(verb, "toggle_ignore")) {
    /* Refactor B atom 12: the FIRST FRICTION-FREE-SCOUTED verb. The exhaustive
     * classification in doc/claude/code_analysis/perform_action_boundary_migration_
     * friction_analysis.md scored ALL 243 mutating scheduler verbs against 6 criteria
     * and found exactly THREE friction-free ones; toggle_ignore is the cleanest. A
     * BARE no-arg verb like floaters (atom 10): run_core takes no argc/argv and the
     * log falls to core_log_action's DEFAULT `xschem %s` form (NO per-verb branch).
     * The effect cycles the *_ignore attribute (none -> "true" -> "short" -> none) on
     * the SELECTED instances AND wires, per the current netlist mode
     * ({spice,verilog,vhdl,tedax,spectre}_ignore). toggle_ignore() (actions.c) OWNS its
     * own undo (push_undo on the FIRST selected element), set_modify(1) and draw() --
     * so there is NO push_undo()/draw() here; adding one would DOUBLE-push (the atom-1
     * no-double-push rule). In a netlist mode where the attribute is undefined
     * (attr==NULL, e.g. `set netlist_type symbol`) toggle_ignore() is a harmless NO-OP
     * (no mutation, no push_undo, no draw) -- but the boundary STILL logs one line
     * unconditionally (the floaters no-op-still-logs property, §30). It is called by
     * ONLY two entry points -- this branch and the equivalent Shift+T key
     * (act_toggle_ignore, callback.c), BOTH routed through the boundary -- so it is 1:1
     * with the verb (NO shared-sub-step lock, unlike attach_labels atom 11). */
    toggle_ignore();
    return TCL_OK;
  }
  else if(!strcmp(verb, "reset_inst_prop")) {
    /* Refactor B atom 13: the FIRST BENEFICIARY of the log-on-success boundary change
     * (the shared-machinery half of this atom). reset_inst_prop resets an instance's
     * property string from its symbol template (set_inst_prop, editprop.c). It is the
     * FIRST VALIDATING verb on the boundary: it rejects a bad request with an early
     * TCL_ERROR + Tcl_SetResult *before* any mutation -- exactly the shape the old
     * unconditional-log boundary could not host (it would phantom-log the rejected
     * call). The two validation gates MOVE here from the scheduler branch and stay
     * BEFORE push_undo, so a bad arg mutates nothing and (via log-on-success) logs
     * nothing. On success argv[2] is the instance referent (a name or a numeric index,
     * resolved by get_instance) read IDENTICALLY to core_log_action's arm, so the
     * logged line can never diverge from the reset one. The undo is a SINGLE push_undo
     * (below), owned here -- there is no core fn that pushes, so unlike the
     * self-undo verbs (toggle_ignore/floaters) this arm DOES push once (and only once).
     * The old branch set the interp result to the instname on success; the boundary's
     * success-path Tcl_ResetResult clears it (no caller consumes it -- verified), so
     * this arm sets NO success result. */
    char *translated_sym = NULL;
    int sym_number = -1;
    int inst;
    if(argc < 3) {
      Tcl_SetResult(interp, "xschem reset_inst_prop needs 1 more argument", TCL_STATIC);
      return TCL_ERROR;
    }
    if((inst = get_instance(argv[2])) < 0 ) {
      Tcl_SetResult(interp, "xschem reset_inst_prop: instance not found", TCL_STATIC);
      return TCL_ERROR;
    }
    symbol_bbox(inst, &xctx->inst[inst].x1, &xctx->inst[inst].y1, &xctx->inst[inst].x2, &xctx->inst[inst].y2);
    xctx->push_undo();
    xctx->prep_hash_inst=0;
    xctx->prep_net_structs=0;
    xctx->prep_hi_structs=0;
    hash_names(-1, XINSERT);
    hash_names(inst, XDELETE);
    set_inst_prop(inst);
    my_strdup2(_ALLOC_ID_, &translated_sym, translate(inst, xctx->inst[inst].name));
    sym_number=match_symbol(translated_sym);
    if(sym_number > 0) {
      delete_inst_node(inst);
      xctx->inst[inst].ptr=sym_number;
    }
    set_inst_flags(&xctx->inst[inst]);
    hash_names(inst, XINSERT);
    /* new symbol bbox after prop changes (may change due to text length) */
    symbol_bbox(inst, &xctx->inst[inst].x1, &xctx->inst[inst].y1, &xctx->inst[inst].x2, &xctx->inst[inst].y2);
    set_modify(-2); /* reset floaters caches */
    draw();
    my_free(_ALLOC_ID_, &translated_sym);
    return TCL_OK;
  }
  else if(!strcmp(verb, "reset_symbol")) {
    /* Refactor B atom 22: the TWENTY-SECOND per-verb migration, the direct INLINE twin of
     * reset_inst_prop (§33, atom 13) sitting a few arms above -- a VALIDATING verb whose two
     * gates reject a bad call with an early TCL_ERROR BEFORE any mutation, so (via log-on-
     * success) a rejected call mutates nothing and logs nothing. This is an ADDITIVE-LOG+GATE
     * atom: the old branch had NEITHER a self-log NOR a readonly gate, so the migration ADDS
     * BOTH -- a replay line AND the C-level read-only gate (a CORRECTNESS FIX: the old branch
     * mutated a read-only cell). reset_symbol is a documented LOW-LEVEL batch sub-step: it
     * merely swaps xctx->inst[...].name; the CALLER (fix_symbols, xschem.tcl) deletes symbols
     * first and reload_symbols afterward.
     * *** CRITICAL DIVERGENCE from the reset_inst_prop template: this arm must NOT push_undo
     * and must NOT set_modify. *** fix_symbols brackets its whole remap loop in a SINGLE
     * `xschem push_undo` before the foreach, so N per-instance reset_symbol calls that each
     * pushed a slot would SHATTER that one-Ctrl-Z batch (one undo would revert only the last
     * remap); and fix_symbols owns the set_modify(1) after the loop. The precedent for a
     * no-undo/no-set_modify run_core arm is replace_symbol's fast-form (which skips both). The old
     * branch already ended in Tcl_ResetResult on success (a BLANK result -- unlike reset_inst_prop,
     * reset_symbol NEVER set the instname), and the boundary's success-path Tcl_ResetResult PRESERVES
     * that blank result. C89: decls at block top. */
    int inst;
    if(argc != 4) {
      Tcl_SetResult(interp, "xschem reset_symbol needs 2 additional arguments", TCL_STATIC);
      return TCL_ERROR;
    }
    if((inst = get_instance(argv[2])) < 0 ) {
      Tcl_SetResult(interp, "xschem reset_symbol: instance not found", TCL_STATIC);
      return TCL_ERROR;
    }
    my_strdup(_ALLOC_ID_, &xctx->inst[inst].name, argv[3]);
    return TCL_OK;
  }
  else if(!strcmp(verb, "replace_symbol")) {
    /* Refactor B atom 14: the SECOND VALIDATING verb, and the FIRST per-verb migration
     * to carry a FAST-FLAG log gate. It rides the atom-13 log-on-success boundary
     * UNCHANGED -- this atom touches NO shared machinery. replace_symbol swaps an
     * instance's symbol for another (delete_inst_node + inst.name = rel_sym_path(sym) +
     * match_symbol + new_prop_string). The fast-flag parse + the two validation gates
     * MOVE here from the scheduler branch and stay BEFORE push_undo: argc!=4 -> TCL_ERROR
     * "needs 2 additional arguments", then get_instance(argv[2])<0 -> TCL_ERROR "instance
     * not found" -- so a bad arg mutates nothing and (via log-on-success) logs nothing.
     * The `fast` flag (argc>4 && argv[4]=="fast") is a MULTI-substitution machinery
     * sub-mode: it SKIPS the single push_undo (exactly as the old branch did --
     * `if(!fast) push_undo()`), and core_log_action SKIPS the log for it too (the atom-4
     * save-fast axis: a replay sub-mode must not be logged). The `fast`/argv reads here
     * MUST be identical to core_log_action's. set_modify(1) is kept; draw() stays
     * COMMENTED-OUT -- replace_symbol relies on the CALLER to redraw (the old branch never
     * drew; adding a draw() would change behaviour). There is no core fn that pushes undo,
     * so (like reset_inst_prop, unlike the self-undo verbs) THIS arm owns the single
     * push_undo, gated on !fast. The old branch set the interp result to the new instname
     * on success; the boundary's success-path Tcl_ResetResult clears it (no caller
     * consumes it -- verified), so this arm sets NO success result. */
    int inst, fast = 0;
    char symbol[PATH_MAX];
    int sym_number, prefix;
    char *name=NULL;
    char *ptr=NULL;
    char *sym = NULL;
    if(argc > 4) {
      argc = 4;
      if(!strcmp(argv[4], "fast")) {
        fast = 1;
      }
    }
    if(argc != 4) {
      Tcl_SetResult(interp, "xschem replace_symbol needs 2 additional arguments", TCL_STATIC);
      return TCL_ERROR;
    }
    if((inst = get_instance(argv[2])) < 0 ) {
      Tcl_SetResult(interp, "xschem replace_symbol: instance not found", TCL_STATIC);
      return TCL_ERROR;
    }
    my_strncpy(symbol, argv[3], S(symbol));
    if(!fast) {
      xctx->push_undo();
      xctx->prep_hash_inst=0;
      xctx->prep_net_structs=0;
      xctx->prep_hi_structs=0;
    }
    my_strdup(_ALLOC_ID_, &sym, tcl_hook2(symbol));
    sym_number=match_symbol(sym);
    my_free(_ALLOC_ID_, &sym);
    if(sym_number>=0)
    {
      prefix=(get_tok_value(xctx->sym[sym_number].templ , "name",0))[0]; /* get new symbol prefix  */
    }
    else prefix = 'x';
    delete_inst_node(inst); /* 20180208 fix crashing bug: delete node info if changing symbol */
                         /* if number of pins is different we must delete these data *before* */
                         /* changing ysmbol, otherwise i might end up deleting non allocated data. */
    my_strdup2(_ALLOC_ID_, &xctx->inst[inst].name, rel_sym_path(symbol));
    xctx->inst[inst].ptr=sym_number;
    my_strdup(_ALLOC_ID_, &name, xctx->inst[inst].instname);
    if(name && name[0] )
    {
      /* 20110325 only modify prefix if prefix not NUL */
      if(prefix) name[0]=(char)prefix; /* change prefix if changing symbol type; */
      my_strdup(_ALLOC_ID_, &ptr,subst_token(xctx->inst[inst].prop_ptr, "name", name) );
      if(!fast) hash_names(-1, XINSERT);
      hash_names(inst, XDELETE);
      new_prop_string(inst, ptr,           /* sets also inst[].instname */
         tclgetboolvar("disable_unique_names")); /* set new prop_ptr */
      hash_names(inst, XINSERT);
      set_inst_flags(&xctx->inst[inst]);
      my_free(_ALLOC_ID_, &ptr);
    }
    my_free(_ALLOC_ID_, &name);
    set_modify(1);
    /* draw(); -- replace_symbol relies on the caller to redraw (old branch behaviour) */
    return TCL_OK;
  }
  else if(!strcmp(verb, "show_unconnected_pins")) {
    /* Refactor B atom 15: a BARE no-arg verb like floaters (atom 10) / toggle_ignore
     * (atom 12) -- run_core takes no argc/argv and the log falls to core_log_action's
     * DEFAULT `xschem %s` form (NO per-verb branch). It is the friction-free verb from
     * the fresh atom-15 fan-out scout (the atom-14 validating shortlist was EXHAUSTED):
     * always-mutating, 1:1, unconditional-log, no key. The effect selects every
     * instance and places a lab_show.sym label on each UNCONNECTED pin. It is the
     * SECOND verb to share the attach_labels_to_inst() core after atom 11: its core
     * show_unconnected_pins() (netlist.c) calls attach_labels_to_inst(2) RAW, which
     * OWNS the undo (place_symbol pushes it once via to_push_undo on the first placed
     * label), set_modify(1) and draw() -- so there is NO push_undo()/draw() here;
     * adding one would DOUBLE-push (the atom-1 no-double-push rule). That raw
     * attach_labels_to_inst(2) call stays SILENT below the boundary (its log lives in
     * core_log_action under the `attach_labels` verb, NOT inside the C fn -- the
     * atom-11 shared-sub-step lock), so routing show_unconnected_pins double-logs
     * NOTHING with the attach_labels verb. A no-unconnected-pins sheet is a harmless
     * no-op (attach_labels_to_inst places nothing, no push_undo, no set_modify) but the
     * boundary STILL logs one line unconditionally (the floaters no-op-still-logs
     * property, §30). */
    show_unconnected_pins();
    return TCL_OK;
  }
  else if(!strcmp(verb, "embed_rawfile")) {
    /* Refactor B atom 16: a HYBRID of reset_inst_prop (§33, the single-STRING referent +
     * an argc gate) and floaters/show_unconnected_pins (§30/§35, the core OWNS its own
     * undo). embed_rawfile base64-encodes a raw file into the single selected element's
     * `spice_data` attribute. The `~/` expansion (via the home_dir global, reachable here)
     * MOVES IN from the scheduler branch unchanged. The argc<3 gate is a VALIDATING-LITE
     * early TCL_ERROR (BEFORE any mutation) -- the old branch SILENTLY no-op'd on a missing
     * arg; the gate makes it error AND, via log-on-success, avoids phantom-logging a
     * no-path call. There is NO push_undo/set_modify/draw here: the core embed_rawfile()
     * (draw.c) OWNS the SINGLE push_undo + set_modify when it embeds (lastsel==1 &&
     * ELEMENT); adding one would DOUBLE-push (the atom-1 rule). NB embed_rawfile() draws
     * NOTHING (the old branch never drew), and a missing/non-regular file is a MUTATION
     * (base64_from_file returns NULL -> subst_token BLANKS spice_data), not a failure, so
     * the arm cannot pre-validate file existence -- the log records the PATH, replay
     * re-reads it (wrinkle 3, the external-file replay caveat). C89: f declared at block
     * top. */
    char f[PATH_MAX + 100];
    if(argc < 3) {
      Tcl_SetResult(interp, "xschem embed_rawfile needs a file argument", TCL_STATIC);
      return TCL_ERROR;
    }
    /* issue 0812: `~/` is expanded in C. This used to be
     * `regsub {^~/} {<path>} {<home>/}` handed to tcleval(), which SPLICES
     * the path into a Tcl script inside a brace group -- a filename containing
     * `}` closed the group and the rest of the name EXECUTED (measured).
     * expand_tilde() (util.c) is the same transformation with nothing to
     * escape from, and it is tilde-ONLY, exactly as the regsub was: a
     * brace-quoted word never did variable substitution either. */
    expand_tilde(argv[2], f, (int)S(f));
    embed_rawfile(f);
    return TCL_OK;
  }
  else if(!strcmp(verb, "wire_cut")) {
    /* Refactor B atom 17: the SILENT-MUTATOR twin of break_wires (atom 9, §29) -- the
     * mouse-position wire cut (break_wires_at_point, check.c) that break_wires' §29 note
     * already flagged as the SEPARATE gesture core kept OFF break_wires' boundary. It logged
     * NOTHING before this atom. Only the SCRIPTED coord form crosses: the scheduler branch's
     * argc>3 guard sends it here; the no-coord GESTURE-START form stays RAW in the branch
     * (arms ui_state, no mutation), exactly the rotate/flip STARTMOVE-stays-raw split. The arg
     * is numeric coords + a bareword `noalign` flag (NO Tcl_Merge -- no metacharacter referent).
     * break_wires_at_point() OWNS a CONDITIONAL SINGLE push_undo (only when a wire is actually
     * split) + its own draw, so there is NO push_undo/draw here -- adding one would double-push
     * (the atom-1 rule); a point off any wire is a NO-OP (no push, no draw) that still returns
     * success. Reached only via the branch's argc>3 guard, so argv[2]/argv[3] are always
     * present; `align` is read from the args IDENTICALLY to core_log_action, so the logged form
     * can never diverge from the applied cut. break_wires_at_point() returns void -> always
     * TCL_OK (a no-op point-off-wire is a SUCCESS -> no-op-still-logs, §30). The interactive
     * Alt-Right gesture (callback.c break_wires_at_point at gesture completion) stays RAW+silent
     * under the chosen option (A) -- a pre-existing 0069-class gesture-drop gap this atom does
     * NOT widen but does NOT close, deferred to a follow-up gesture-logging atom (audit §37).
     * C89: decls at block top. */
    int i, align = 1;
    for(i = 2; i < argc; i++) if(!strcmp(argv[i], "noalign")) align = 0;
    break_wires_at_point(atof(argv[2]), atof(argv[3]), align);
    return TCL_OK;
  }
  else if(!strcmp(verb, "apply_pin_prop")) {
    /* Refactor B atom 18: a HIGHER-FRICTION coverage gain (the friction-free pool is EMPTY) --
     * a symbol-editor mutation that logged NOTHING and had NO C-level read-only gate before this
     * atom, carrying an INLINE mutation body (not a shared core, so strictly 1:1 with the verb --
     * C3) and TWO string referents. Follows the replace_symbol §34 template (a VALIDATING verb
     * whose validation MOVES IN before its single push_undo, and whose TWO referents log via
     * log_action_argv/Tcl_Merge) crossed with the reset_inst_prop §33 argc-gate. apply_pin_prop
     * applies <prop> to the symbol PINLAYER rects named by <scope>, mirroring the pin branch of
     * edit_rect_property without a dialog round-trip (cadence_pin_name_text.md; symbol_editor_
     * apply_scope.md). The whole inline body MOVES here verbatim from the scheduler branch:
     *   - the argc<3 VALIDATION is an early TCL_ERROR *before* any mutation, so (via log-on-
     *     success, §33) a bad arg mutates nothing and logs nothing;
     *   - pin_scope_resolve() is the SHARED READ-ONLY resolver (also used by pin_scope_prop_
     *     uniform / the SP3 preview) -- it stays RAW below the boundary, does NOT mutate;
     *   - the GUARD-PASS no-op (nothing would change) returns "0"+TCL_OK BEFORE push_undo -- NO
     *     undo slot; under log-on-success it STILL logs one line (a no-op is a SUCCESS, §30/§32);
     *   - else the SINGLE push_undo (owned here -- there is no self-undo core) + the apply loop
     *     (set_different_token / pin_reorient / pin_view_apply) + set_modify(1) + draw().
     * RESULT-DROPPED (verified): the old branch returned a MEANINGFUL "0"/"1" interp result; the
     * boundary's success-path Tcl_ResetResult BLANKS it. The production consumer gfxform::do_apply
     * DISCARDS the result; the two standalone tests that asserted it (symbol_pin_scope.tcl /
     * pin_name_text.tcl) were updated to assert the EFFECT (a stronger oracle) -- so no caller
     * regresses. The Tcl_SetResult("0"/"1") is kept here for a byte-faithful body; the boundary
     * clears it on success (like reset_inst_prop's dropped instname, §33). C89: decls at block top. */
    int i, n, change = 0, primary = -1, ntargets;
    int *targets;
    const char *scope, *newprop;
    char *base = NULL;          /* primary pin's prop: the changed-fields baseline */
    if(argc < 3) {
      Tcl_SetResult(interp, "xschem apply_pin_prop needs: [scope] new_prop", TCL_STATIC);
      return TCL_ERROR;
    }
    if(argc >= 4) { scope = argv[2]; newprop = argv[3]; }   /* apply_pin_prop <scope> <prop> */
    else          { scope = "selected"; newprop = argv[2]; } /* apply_pin_prop <prop> (back-compat) */
    ntargets = pin_scope_resolve(scope, &primary, &targets);
    if(primary >= 0) my_strdup(_ALLOC_ID_, &base, xctx->rect[PINLAYER][primary].prop_ptr);
    /* No pin primary (sel_array[0] is not a pin) but a scope like "all" still resolves
     * targets: use the FIRST target as the changed-fields baseline so a fan can NEVER
     * degenerate into a whole-prop overwrite that mass-renames every pin to the same
     * string (the base==NULL else branch below). */
    if(!base && ntargets > 0) my_strdup(_ALLOC_ID_, &base, xctx->rect[PINLAYER][targets[0]].prop_ptr);
    /* guard pass: would applying change any target pin? avoid an empty undo slot */
    for(i = 0; i < ntargets && !change; i++) {
      char *cand = NULL;
      n = targets[i];
      my_strdup(_ALLOC_ID_, &cand, xctx->rect[PINLAYER][n].prop_ptr);
      if(base) {
        if(set_different_token(&cand, newprop, base)) change = 1;
      } else {
        my_strdup(_ALLOC_ID_, &cand, newprop);
        if(!cand || !xctx->rect[PINLAYER][n].prop_ptr || strcmp(cand, xctx->rect[PINLAYER][n].prop_ptr)) change = 1;
      }
      my_free(_ALLOC_ID_, &cand);
    }
    if(!ntargets || !change) {
      if(base) my_free(_ALLOC_ID_, &base);
      my_free(_ALLOC_ID_, &targets);
      Tcl_SetResult(interp, "0", TCL_STATIC);
      return TCL_OK;
    }
    xctx->push_undo();
    for(i = 0; i < ntargets; i++) {
      char olddir[40];
      n = targets[i];
      my_snprintf(olddir, S(olddir), "%s", get_tok_value(xctx->rect[PINLAYER][n].prop_ptr, "dir", 0));
      if(base) {
        set_different_token(&xctx->rect[PINLAYER][n].prop_ptr, newprop, base);
      } else {
        my_strdup(_ALLOC_ID_, &xctx->rect[PINLAYER][n].prop_ptr, newprop);
      }
      set_rect_flags(&xctx->rect[PINLAYER][n]);
      if(strcmp(olddir, get_tok_value(xctx->rect[PINLAYER][n].prop_ptr, "dir", 0))) pin_reorient(n);
      pin_view_apply(n);   /* create/delete the name view per show_pinname, then sync it */
    }
    if(base) my_free(_ALLOC_ID_, &base);
    my_free(_ALLOC_ID_, &targets);
    set_modify(1);
    draw();               /* a pin's name view is a separate object -> full redraw */
    Tcl_SetResult(interp, "1", TCL_STATIC);
    return TCL_OK;
  }
  else if(!strcmp(verb, "move_instance")) {
    /* Refactor B atom 19: a HIGHER-FRICTION coverage gain (the friction-free pool is EMPTY) --
     * a PURE SCRIPTED instance-reposition verb (`xschem move_instance inst x y rot flip [nodraw]
     * [noundo]`, a `-` in any of x/y/rot/flip keeps the existing value) with an INLINE mutation
     * body (not a shared core, so strictly 1:1 with the verb -- C3, like apply_pin_prop §38), a
     * CONDITIONAL push_undo/draw (the noundo/nodraw C5 sub-mode) and an instance-name referent.
     * The whole inline body MOVES here verbatim from the scheduler branch (which merely dropped
     * the !xctx guard + its per-verb scheduler_readonly_reject, both now the boundary's):
     *   - the argc<7 VALIDATION is an early TCL_ERROR *before* any mutation (the reset_inst_prop
     *     §33 / embed_rawfile §36 shape). The old branch SILENTLY no-op'd on a short call
     *     (`if(argc>6)` false -> nothing, TCL_OK); under log-on-success (§33) that would phantom-log
     *     a useless line AND -- worse -- let a short call reach core_log_action, which reads
     *     argv[3..6] and would read OUT OF BOUNDS (the embed_rawfile §36 argv[2]-NULL crash class).
     *     The gate returns before both. Verified no caller relies on the silent no-op (pure scripted,
     *     grep-clean);
     *   - the nodraw/noundo flag parse (argc>7 -> scan argv[7..]);
     *   - get_instance(argv[2])<0 -> TCL_ERROR "instance not found" (BEFORE the conditional push);
     *   - `if(undo) push_undo()` -- ONE CONDITIONAL push, owned here (there is no self-undo core,
     *     like reset_inst_prop/replace_symbol; a normal move pushes once, a `noundo` move pushes
     *     NOTHING). Mirrors replace_symbol's !fast-gated push (§34) but the flag GATES ONLY the undo,
     *     NOT the log (see core_log_action below);
     *   - the dashed x/y/rot/flip sets (each gated on strcmp(argv[N],"-") != 0);
     *   - symbol_bbox recompute + the prep_hash/net/hi flag resets;
     *   - `if(dr) draw()`.
     * NB there is NO set_modify(1) -- the old branch had none, and (verified: a move on a SAVED
     * sheet leaves `modified`==0) adding one would change behaviour. NO success Tcl_SetResult
     * either -- the branch set none (an incidental "0" leaks in from an internal tcleval on the
     * mutation path; the boundary's success-path Tcl_ResetResult blanks it uniformly, and NO caller
     * consumes it -- pure scripted). The original body declared `int i` twice in nested blocks (the
     * flag loop counter + the instance index); flattened here to `i` (loop) + `inst` (index) at the
     * block top (C89). */
    int i, inst, undo = 1, dr = 1;
    if(argc < 7) {
      Tcl_SetResult(interp, "xschem move_instance needs: inst x y rot flip [nodraw] [noundo]", TCL_STATIC);
      return TCL_ERROR;
    }
    for(i = 7; i < argc; i++) {
      if(!strcmp(argv[i], "nodraw")) dr = 0;
      if(!strcmp(argv[i], "noundo")) undo = 0;
    }
    if((inst = get_instance(argv[2])) < 0 ) {
      Tcl_SetResult(interp, "xschem move_instance: instance not found", TCL_STATIC);
      return TCL_ERROR;
    }
    if(undo) xctx->push_undo();
    if(strcmp(argv[3], "-")) xctx->inst[inst].x0 = atof(argv[3]);
    if(strcmp(argv[4], "-")) xctx->inst[inst].y0 = atof(argv[4]);
    if(strcmp(argv[5], "-")) xctx->inst[inst].rot = (unsigned short)atoi(argv[5]);
    if(strcmp(argv[6], "-")) xctx->inst[inst].flip = (unsigned short)atoi(argv[6]);
    symbol_bbox(inst, &xctx->inst[inst].x1, &xctx->inst[inst].y1, &xctx->inst[inst].x2, &xctx->inst[inst].y2);
    xctx->prep_hash_inst=0;
    xctx->prep_net_structs=0;
    xctx->prep_hi_structs=0;
    if(dr) {
      draw();
    }
    return TCL_OK;
  }
#if HAS_CAIRO==1
  else if(!strcmp(verb, "image")) {
    /* Refactor B atom 20 (audit §40): the MUTATING tail of `xschem image [invert|white_transp|
     * black_transp|transp_white|transp_black|blend_white|blend_black|write_back]`, moved verbatim
     * from the scheduler branch (which kept only the read-only-safe help/argc<3 replies IN FRONT of
     * the boundary). HAS_CAIRO-gated because edit_image is `#if HAS_CAIRO==1`; on a no-cairo build
     * the branch itself does not exist, so perform_action("image") is never reached. The branch's
     * bare mutation (it had NO readonly gate) now sits under the boundary's ONE gate -- the
     * correctness fix (pre-migration `image invert` mutated a read-only cell). Order preserved from
     * the branch: the `No images selected` precondition (a MUTATION precondition, NOT a read-only-
     * safe query -- it stays BELOW the boundary so a read-only cell REFUSES first; accepted message
     * change on the readonly+nothing-selected corner), the flag parse, then the `if(what)` block:
     * rebuild_selected_array, set_modify(1) ONLY when write_back (256) is set (a plain invert leaves
     * modified==0 -- pinned on the pre-migration binary), the SINGLE push_undo, the edit_image loop
     * over the selected GRIDLAYER image rects (flags&1024), draw(). Returns TCL_OK on BOTH the
     * mutate AND the what==0 no-op (an unrecognized flag word) so the no-op still logs (§30), while
     * `No images selected` returns TCL_ERROR so a failed precondition logs nothing (log-on-success).
     * C89: the branch's `int n, i, c` + `int what` + `xRect *r` decls move here at block top. */
    int n, i, c, what = 0;
    xRect *r;
    if(xctx->lastsel == 0) {
      Tcl_SetResult(interp, "No images selected", TCL_STATIC);
      return TCL_ERROR;
    }
    for(i = 2; i < argc; i++) {
      if(!strcmp(argv[i], "invert"))       what |=   1;
      if(!strcmp(argv[i], "white_transp")) what |=   2;
      if(!strcmp(argv[i], "black_transp")) what |=   4;
      if(!strcmp(argv[i], "transp_white")) what |=   8;
      if(!strcmp(argv[i], "transp_black")) what |=  16;
      if(!strcmp(argv[i], "blend_white"))  what |=  32;
      if(!strcmp(argv[i], "blend_black"))  what |=  64;
      if(!strcmp(argv[i], "write_back"))   what |= 256;
    }
    if(what) {
      rebuild_selected_array();
      if(what & 256) set_modify(1);
      xctx->push_undo();
      for(n = 0; n < xctx->lastsel; ++n) {
        if(xctx->sel_array[n].type == xRECT) {
          i = xctx->sel_array[n].n;
          c = xctx->sel_array[n].col;
          r = &xctx->rect[c][i];
          if(c == GRIDLAYER && r->flags & 1024) {
            edit_image(what, &xctx->rect[c][i]);
          }
        }
      }
      draw();
    }
    return TCL_OK;
  }
#endif
  else if(!strcmp(verb, "change_elem_order")) {
    /* Refactor B atom 21 (audit §41): reorders the z-order (array position) of the SELECTED
     * object -- `xschem change_elem_order <n>` sets it to position n (n>=0), or n==-1 opens the
     * interactive "Object Sequence number" input_line dialog (the Shift+S / Prop-menu form). Its
     * arg is a value-carrying integer like attach_labels (atom 11), so core_log_action PRESERVES
     * it with %d (not collapsed like break_wires atom 9). The core change_elem_order() (editprop.c)
     * OWNS its own push_undo (on the first mutation, gated on `modified`) + set_modify(1) -- so
     * there is NO push_undo/set_modify/draw here; adding one would DOUBLE-push (the atom-1
     * no-double-push rule, as with break_wires/floaters/toggle_ignore). It rebuilds the selection
     * itself and guards on lastsel==1, so a nothing-selected (or multi-selected) call is a harmless
     * NO-OP. UNLIKE the §30 no-op-still-logs verbs (floaters/toggle_ignore), this verb PRESERVES the
     * pre-migration had_sel LOG GATE (in core_log_action, `if(xctx->lastsel)`) -- §30 was REJECTED
     * here because the verb is SELECTION-DEPENDENT and keeps its target selected, so a phantom
     * empty-selection line would reorder a still-selected object on replay (adversarial-review MAJOR;
     * the spec's form-split fallback, audit §41). TWO
     * validation gates MOVE here from the branch and stay BEFORE the effect: the argc<3 gate (an
     * early TCL_ERROR -- the old branch SILENTLY no-op'd on a missing arg; the gate ALSO prevents
     * core_log_action from reading argv[2] OOB on a short call, the move_instance §39 crash class)
     * and the `n >= 0 || n == -1` range gate (a bad n -- the old branch silently ignored it; now an
     * early TCL_ERROR so, via log-on-success, a bad n mutates nothing AND logs nothing). `n` is read
     * from argv[2] with the SAME atoi as core_log_action, so the logged form can never diverge from
     * the applied reorder. NB change_elem_order() is NOT strictly 1:1: it is ALSO called RAW as a
     * sub-step by the `instance_number inst <n>` scripted verb (scheduler.c) -- that caller stays
     * BELOW the boundary (raw core, no perform_action, no self-log; it logged nothing before and
     * still does), exactly the attach_labels atom-11 shared-sub-step rule. C89: n at block top. */
    int n;
    if(argc < 3) {
      Tcl_SetResult(interp, "xschem change_elem_order needs an integer argument", TCL_STATIC);
      return TCL_ERROR;
    }
    n = atoi(argv[2]);
    if(!(n >= 0 || n == -1)) {
      Tcl_SetResult(interp, "xschem change_elem_order: invalid order (need n >= 0 or -1)", TCL_STATIC);
      return TCL_ERROR;
    }
    change_elem_order(n);
    return TCL_OK;
  }
  else if(!strcmp(verb, "instance_number")) {
    /* Refactor B atom 23 (audit §43): the MUTATE half of `xschem instance_number <inst> <n>`
     * -- reorders the SELECTED instance's z-order (array position) to n. The QUERY form
     * (argc==3, a read-only-safe position read-back) does NOT reach here: the scheduler branch
     * keeps it RAW IN FRONT of the boundary (the image §40 query/mutate split), so run_core is
     * entered ONLY via the branch's `if(argc>3)` delegation -- argc is therefore always >3 and
     * argv[3] is always present. The two gates re-assert defensively BEFORE any mutation (an
     * early TCL_ERROR -- and the argc<3 gate keeps the query branch's message in parity): argc<3
     * -> "1 additional argument", get_instance(argv[2])<0 -> "instance not found". The effect is
     * SELF-CONTAINED -- it unselect_all + select_element(argv[2]) itself, so its replay does NOT
     * depend on the ambient selection (no had_sel/0005 dependence, unlike change_elem_order).
     * *** NO push_undo and NO set_modify here: the shared change_elem_order() core (editprop.c)
     * OWNS both -- it calls push_undo() on the mutate path (before setting its local `modified`)
     * and set_modify(1) at the end (that set_modify gated on `modified`) -- so adding either here
     * would DOUBLE-push (the atom-1 no-double-push rule, the atom-21 precedent). *** The raw
     * change_elem_order(atoi(argv[3])) sub-step stays SILENT below the boundary (the atom-11
     * shared-sub-step lock -- it is ALSO the `change_elem_order` verb's core, but a raw sub-step
     * call must not self-log; instance_number logs its OWN `instance_number` line, NOT a
     * `change_elem_order` line). The branch drew, so draw() is preserved.
     *
     * THE n >= 0 GATE (a replay-safety divergence from change_elem_order's `n >= 0 || n == -1`
     * gate). change_elem_order(n<0) opens the interactive "Object Sequence number" input_line
     * DIALOG (editprop.c) -- change_elem_order's VERB allows this (n==-1 is its Shift-S interactive
     * form, whose logged `-1` line is the accepted interactive-replay class). instance_number is a
     * PURE SCRIPTED verb (no key/menu/interactive entry), so it must NEVER reach that dialog: a
     * scripted verb that opened a modal would WEDGE a headless action-log replay, and -- now that
     * the mutate is LOGGED -- a `xschem instance_number <inst> <neg>` line would replay straight
     * into that wedge. So n<0 is REJECTED here (early TCL_ERROR before any mutation -> via
     * log-on-success it mutates nothing and logs nothing), keeping EVERY logged instance_number
     * line a deterministic, dialog-free, faithfully-replayable reorder (n is read with the SAME
     * atoi as core_log_action, so the logged form can never diverge from the applied reorder;
     * an out-of-range n>=0 is clamped in-core and replays to the same clamp -- the atom-21 value-
     * preserving property). C89: i at block top. */
    int i;
    if(argc < 3) {
      Tcl_SetResult(interp, "xschem instance_number 1 additional argument", TCL_STATIC);
      return TCL_ERROR;
    }
    if((i = get_instance(argv[2])) < 0 ) {
      Tcl_SetResult(interp, "xschem instance_number: instance not found", TCL_STATIC);
      return TCL_ERROR;
    }
    if(atoi(argv[3]) < 0) {
      Tcl_SetResult(interp, "xschem instance_number: invalid order (need n >= 0)", TCL_STATIC);
      return TCL_ERROR;
    }
    unselect_all(0);
    select_element(i, SELECTED, 1, 1);
    rebuild_selected_array();
    change_elem_order(atoi(argv[3]));
    draw();
    return TCL_OK;
  }
  else if(!strcmp(verb, "delete")) {
    /* Refactor B atom 24 (audit §44): a BARE no-arg mutating verb, the near-twin of toggle_ignore
     * (atom 12) / floaters (atom 10) -- it deletes the current selection. The core delete()
     * (select.c) OWNS its undo (push_undo on the first mutation, select.c:707), set_modify (788)
     * and draw() (790), and returns VOID => the branch is always TCL_OK. So run_core adds NO
     * push_undo()/draw() here -- adding one would DOUBLE-push (the atom-1 no-double-push rule).
     *
     * THE ONE FRICTION is the ARITY GATE (F-validate, the reset_inst_prop §33 argc-gate). The old
     * scheduler branch acted only inside `if(argc==2)`, so a malformed `xschem delete <extra>` was
     * a SILENT no-op returning TCL_OK. Under log-on-success (atom 13) that silent no-op would be
     * PHANTOM-logged, so we validate argc==2 and return TCL_ERROR otherwise (mutating nothing,
     * logging nothing -- the one deliberate behaviour tighten: malformed -> rejected, not silent).
     * The bare `xschem delete` form logs via core_log_action's DEFAULT `xschem %s` arm (NO per-verb
     * branch, like floaters/toggle_ignore). delete() reads NO x/y coords -> NOT a coordinate-replay
     * form; it deletes the ambient selection, so its logged line replays against whatever is selected
     * (the standard selection-dependent replay class).
     *
     * delete() is a benign SHARED primitive -- the cut verb (scheduler.c cut branch: save_selection
     * + delete(1)), three preview re-arm teardowns (delete(0)), save.c, and the callback.c interactive
     * gestures all call it RAW -- but it ROUTES NO VERBS through the boundary and stays raw below it;
     * only the `delete` VERB crosses (the trim_wires atom-1 shared-sub-step rule, the attach_labels
     * atom-11 shared-core rule). The two inline legacy-switch KEYS -- Ctrl-X (logs `xschem cut`) and
     * XK_Delete (logs `xschem delete`), both in callback.c -- call delete() DIRECTLY and self-log;
     * they NEVER reach this scheduler branch, so they stay untouched and cannot double-log (the
     * shipped cut arrangement). The boundary's scheduler_readonly_reject also CONSOLIDATES the
     * read-only gate that delete()'s own begin_edit() backstop (select.c:695) already provided --
     * belt-and-suspenders, no behaviour change. */
    if(argc != 2) {
      Tcl_SetResult(interp, "xschem delete: too many arguments", TCL_STATIC);
      return TCL_ERROR;
    }
    delete(1/*to_push_undo*/);
    return TCL_OK;
  }
  else if(!strcmp(verb, "add_pin_stubs")) {
    /* Refactor B atom 25 (audit §45; decision doc perform_action_atom25_add_pin_stubs_returnvalue_
     * condlog_decision.md). Draws a wire stub + outward lab_pin net-label out of each selected/
     * unconnected pin. The flags -prefix/-suffix/-inst-prefix are parsed here IDENTICALLY to
     * core_log_action's arm (so the logged form can never diverge from the applied effect). The core
     * add_pin_stubs() (actions.c) OWNS its single push_undo (on the first store) + set_modify + draw,
     * so this arm adds NONE (the atom-1 no-double-push rule).
     *
     * OPTION (c) -- NO-OP-STILL-LOGS. The core returns `added` (stub count); the old branch gated its
     * log on `if(added>0)`. That gate is INTENTIONALLY DROPPED here: `added==0` is a no-op SUCCESS
     * (nothing unconnected to stub), NOT a failure -- exactly like floaters-nothing-selected (§30),
     * toggle_ignore-attr==NULL (§32) and delete-nothing-selected (§44), all of which log their no-op
     * under log-on-success. So this arm DISCARDS `added`, always returns TCL_OK, and the boundary logs
     * one idempotent, replayable line unconditionally. The old success-path count interp-result is
     * dropped (the boundary clears the interp on success; grep-verified NO Tcl caller consumes it --
     * the Symbol-menu -command discards it, the SPACE key reads the C-fn int return, not the Tcl
     * result; the apply_pin_prop §38 precedent). The boundary ADDS the C-level readonly gate the
     * scripted verb NEVER HAD -- a correctness fix; the core keeps its OWN silent `if(readonly) return
     * 0` for the SPACE key's pan-on-decline dual-use (callback.c act_add_pin_stubs stays RAW below the
     * boundary, so it never double-logs -- the delete/cut F-2ndentry pattern). C89: decls at top. */
    const char *prefix = "", *suffix = "";
    int inst_prefix = 0, i;
    for(i = 2; i < argc; ++i) {
      if(!strcmp(argv[i], "-prefix") && i + 1 < argc) prefix = argv[++i];
      else if(!strcmp(argv[i], "-suffix") && i + 1 < argc) suffix = argv[++i];
      else if(!strcmp(argv[i], "-inst-prefix") || !strcmp(argv[i], "-inst_prefix")) inst_prefix = 1;
    }
    add_pin_stubs(prefix, suffix, inst_prefix);
    return TCL_OK;
  }
  else if(!strcmp(verb, "check_unique_names")) {
    /* Refactor B atom 26 (audit §46; decision doc perform_action_atom26_check_unique_names_
     * asymmetric_split_decision.md): ONLY mode 1 (rename) crosses the boundary -- the branch
     * delegates solely on argv[2]=="1". check_unique_names(1) (token.c) OWNS its undo (push_undo
     * on the FIRST duplicate found, token.c:851) + set_modify(1) (875), so this arm adds NO
     * push_undo/draw (the atom-1 no-double-push rule). Returns void => always TCL_OK; a
     * no-duplicates run is a no-op SUCCESS that still logs one idempotent line (§30
     * no-op-still-logs). Extra args beyond the "1" are ignored, exactly as the old branch did.
     * Mode 0 (duplicate highlight) is the read-only-legal LOGGED QUERY: it stays RAW in the
     * branch front + the '#' key with its own log_action (the asymmetric split -- see the
     * branch comment). */
    check_unique_names(1);
    return TCL_OK;
  }
  else if(!strcmp(verb, "clear_drawing")) {
    /* Refactor B atom 27 (audit §47; decision doc perform_action_atom27_clear_drawing_decision.md):
     * a BARE no-arg mutating verb in the delete (atom 24) mold -- empties the current drawing but
     * does NOT purge symbols. clear_drawing() (actions.c) is a SHARED teardown primitive (load_
     * schematic, disk/memory undo restore, delete_schematic_data, clear_schematic = the separate
     * `xschem clear` verb, debug) -- ALL callers stay RAW below the boundary and the core stays
     * SILENT (a core log would spam every load/undo/close; audit §4 log-at-the-verb rule). Only
     * this VERB crosses. NO push_undo/set_modify/draw exist anywhere on this path and NONE are
     * added: destructive-with-no-undo is ACCEPTED shipped behaviour (the logged line replays
     * faithfully but is irreversible -- decision doc §2); a push_undo here would be a behaviour
     * change, not a migration (and the test's undo-depth detector would catch it).
     * THE ONE FRICTION is the ARITY GATE (F-validate, the reset_inst_prop §33 argc-gate): the old
     * branch acted only inside `if(argc==2)`, so `xschem clear_drawing <extra>` was a silent
     * TCL_OK no-op that log-on-success would PHANTOM-log; validate argc==2 and reject otherwise
     * (the one deliberate behaviour tighten). unselect_all(1) is the branch's original pre-step
     * (selection torn down BEFORE the storage resets free the selected objects) -- kept, same
     * order. Bare-verb log via core_log_action's DEFAULT `xschem %s` arm (NO per-verb branch).
     * The boundary's scheduler_readonly_reject is NEW here -- a correctness fix (pre-migration a
     * READ-ONLY view was silently emptied; the 0041/0051 class, like reset_symbol §42). */
    if(argc != 2) {
      Tcl_SetResult(interp, "xschem clear_drawing: too many arguments", TCL_STATIC);
      return TCL_ERROR;
    }
    unselect_all(1);
    clear_drawing();
    return TCL_OK;
  }
  else if(!strcmp(verb, "redo")) {
    /* Refactor B atom 28 (audit §48; decision doc perform_action_atom28_redo_decision.md): the
     * ZERO-DELTA consistency migration -- the old branch was already boundary-shaped (inline
     * readonly reject + fixed bare log + reset-on-success), so this arm changes NOTHING
     * observable. pop_undo_keep_selection(1,1) (select.c, the issue-0095 selection-keeping
     * wrapper over xctx->pop_undo) is undo-stack NAVIGATION: NO push_undo exists on this path
     * and NONE is added (a push here would fire at cur<head and TRUNCATE the redo tail --
     * save.c push_undo snaps head=++cur -- turning every redo into a no-op); set_modify is
     * passed INTO the core. NO ARITY GATE -- deliberately unlike delete (§44)/clear_drawing
     * (§47), whose OLD branches were if(argc==2) silent no-ops (phantom-log hazard): redo's old
     * branch EXECUTES and logs bare at ANY argc, so tolerant argc is the preserved behaviour
     * (the toggle_ignore §32 precedent) and the DEFAULT `xschem %s` log arm keeps the line
     * byte-identical bare at every argc. An empty redo stack early-returns in-core = a no-op
     * SUCCESS that still logs one idempotent line (§30) -- byte-identical to the old
     * unconditional log. F-shared: run_core's undo arm below (atom 29) calls
     * pop_undo_keep_selection(redo, set_modify) with argv-parsed ints (`xschem undo 1 1` = a
     * redo with its OWN `xschem undo %d %d` log) -- the argv-parsed site, distinct
     * verb, distinct line, no double-log path; the S7 exact-count rows lock both call sites. */
    /* issue 0242 -- see leave_placement_for(). Sited HERE, at the VERB, and deliberately NOT
     * inside pop_undo_keep_selection(): the teardown is a delete() and must run against a
     * consistent object model, BEFORE the undo stack pointer moves. redo is a door even with an
     * EMPTY redo stack, because pop_undo_keep_selection() ends with an unconditional
     * unselect_all(0) (select.c) that zeroes ui_state whether or not the core popped anything. */
    /* ISSUE 0269 -- phase 3, and the shape draw lands on leave_placement_for()'s side of the
     * undo question, NOT leave_merge_for()'s. The merge gate is deliberately absent from undo/redo
     * because a pending merge is undo-covered (merge_file() pushes its baseline before loading) and
     * a delete()+push_undo in front of the pop would make undo RESTORE the paste. None of that
     * applies here: a shape teardown runs no delete() and pushes no undo, so there is nothing for
     * the pop to invert. Positively, it is needed -- pop_undo_keep_selection() ends in an
     * unconditional unselect_all(0) whose `ui_state = 0` drops the shape bits with the band still
     * stroked and no owner to erase it, and when NOTHING is selected the bits survive the pop
     * intact (measured: `rect gui` + `undo` -> ui_state still 2), so the anchor nl_x1/nl_y1
     * outlives a reloaded document and the next click commits geometry measured against a drawing
     * that no longer exists. */
    leave_shape_draw_for("Redo");
    /* issues 1976, 1977 (second pass): a thing in hand or a move under way is given up, as
     * Escape gives it up, and that is all this press does; what could be redone before it is
     * still there for the next `U` (undo_gives_up_gesture(), above) */
    if(wire_run_step(1)) return TCL_OK; /* issue 2007: a piece of the run in hand is made again */
    if(undo_gives_up_gesture("Redo")) return TCL_OK;
    if(undo_park_other_level("Redo")) return TCL_OK; /* issue 2047: as the undo arm below */
    pop_undo_keep_selection(1, 1); /* issue 0007: keep selection across redo */
    return TCL_OK;
  }
  else if(!strcmp(verb, "undo")) {
    /* Refactor B atom 29 (audit §49; decision doc perform_action_atom29_undo_decision.md): the
     * undo-family twin of redo (§48) -- the old branch was already boundary-shaped (inline
     * readonly reject + normalized two-form log + reset-on-success), so gate and log consolidate
     * with NO observable change. pop_undo_keep_selection(redo, set_modify) (select.c, the
     * issue-0095 selection-keeping wrapper over xctx->pop_undo) is undo-stack NAVIGATION: NO
     * push_undo is added here (the at-head push that arms the redo slot lives INSIDE the core,
     * save.c pop_undo; a spurious push here would pop back the just-pushed state = a no-op undo).
     * NO ARITY GATE -- tolerant argc is the preserved behaviour (§48 rule: an arity gate is a
     * consequence of an OLD if(argc==N) silent no-op, which undo never had); extra args are
     * consumed by the atoi defaults exactly as the old branch did. The redo flag passes through
     * verbatim (0/4 undo, 1 redo, 2 peek -- save.c), so `xschem undo 1 1` IS a redo wearing the
     * undo verb, logged as its OWN `xschem undo 1 1` line by core_log_action's NORMALIZING arm
     * (which reads argv IDENTICALLY to this parse -- the rotate/break_wires/attach_labels
     * invariant). An empty undo stack no-ops in-core (cur==tail early return) = a no-op SUCCESS
     * that still logs one idempotent line (§30). F-shared: the redo arm above calls the SAME core
     * fixed-arg (1, 1) -- distinct verb, distinct line, no double-log path; the S7 exact-count
     * rows pin both call sites (this arm is now the ONE argv-parsed site). */
    int redo = 0, set_modify = 1;
    if(argc > 2) redo = atoi(argv[2]);
    if(argc > 3) set_modify = atoi(argv[3]);
    undo_only_gave_up = 0; /* issue 2045: raised below where the press only gives something up */
    /* issue 0242 -- same siting argument as the redo arm above (at the verb, before the stack
     * pointer moves). Needed on the undo side too even though a DISK undo happens to clean up on
     * its own: it does so only via clear_drawing()'s sympin_preview reset (actions.c) on the
     * reload, which does not run for the MEMORY backend, for `xschem undo 1 1` (a redo wearing
     * the undo verb) or for an empty stack -- while the unconditional unselect_all(0) at the end
     * of pop_undo_keep_selection() drops START_SYMPIN on every one of those paths. */
    /* issue 0269 -- phase 3; see the redo verb above for why undo/redo gate the shape draw but
     * not the merge.
     * ISSUE 2045 -- `u` WITH A SHAPE BEGUN GIVES THE SHAPE UP AND TAKES BACK NOTHING ELSE: a
     * rectangle, a polygon, an arc, a circle or a zoom box begun, or its command waiting for
     * the first click (abort_shape_draw(), callback.c). The gate gave it up and the pop then
     * took back the edit made before, in one press; the wire's rule (issue 2007) is that the
     * key first lets go of what is under way. `U` and the two forms only scripts use are as
     * they were: the shape goes and the list moves. */
    undo_only_gave_up = 1; /* the session log, for the return of the next line */
    if(leave_shape_draw_for(redo ? "Redo" : "Undo") && redo == 0) return TCL_OK;
    undo_only_gave_up = 0;
    /* ISSUES 1976, 1977 -- `u` WITH A THING IN HAND OR A MOVE UNDER WAY GIVES IT UP, AND THAT IS
     * THE UNDO: nothing else is taken back, no step to redo is made, and what could be redone
     * before the gesture still can (undo_gives_up_gesture(), above). One rule for every thing in
     * hand, a move, a copy and a drag. `xschem undo 1 1` is a redo wearing this verb and does as
     * `U` does. The two forms that only scripts use (4: no step to redo; 2: read the top without
     * moving the list) keep the gate they had. */
    if(redo == 0 || redo == 1) {
      /* issue 2007: inside a run of wire pieces the key steps the run one point; with no piece
       * of the run down, `u` gives the wire (or a move that waits for its click) up */
      if(wire_run_step(redo)) return TCL_OK;
      if(!redo && undo_gives_up_wire_or_waiting()) return TCL_OK;
      /* the session log: a move or a copy on the pointer, taken by its key or by a drag, has no
       * line in the log either. Issue 2117: nor has a paste or a thing being placed that was
       * taken by its key, or by a command that wrote no line (hand_start_in_log(), save.c); the
       * one whose start IS a line of the log keeps `xschem undo`, which gives it up in a replay */
      if(xctx->ui_state & (STARTMERGE | START_SYMPIN | PLACE_SYMBOL | PLACE_TEXT))
        undo_only_gave_up = !redo && !hand_start_in_log();
      else
        undo_only_gave_up = !redo && (xctx->ui_state & (STARTMOVE | STARTCOPY));
      if(undo_gives_up_gesture(redo ? "Redo" : "Undo")) return TCL_OK;
      undo_only_gave_up = 0;
    } else {
      leave_placement_for("Undo");
    }
    /* issue 2047: the list in the window is of a sheet above (a quiet way down left it): nothing is popped */
    if((redo == 0 || redo == 1) && undo_park_other_level(redo ? "Redo" : "Undo")) return TCL_OK;
    if(redo == 0) undo_park_say(); /* issue 2048: `u` on a list that a way down and up gave up says why */
    pop_undo_keep_selection(redo, set_modify); /* issue 0007: keep selection across undo */
    return TCL_OK;
  }
  return TCL_ERROR; /* unreachable: perform_action is only wired for the verbs above */
}

/* core_log_action -- the per-verb LOG-FORM half of the perform_action boundary (audit §4,
 * Refactor A step-2 "log at the core" registry SEED, introduced by atom 6). Formats the ONE
 * self-log line for a migrated verb. The bare no-arg verbs (trim_wires/align/rotate_in_place/
 * flip_in_place/flipv_in_place/floaters_from_selected_inst/toggle_ignore/show_unconnected_pins/delete/
 * clear_drawing/redo -- redo is atom 28, tolerant argc: the default arm ignores argv, so
 * `xschem redo extra` still logs the byte-identical bare line) emit `xschem <verb>`
 * byte-identically to the pre-atom-6 `log_action("xschem %s", verb)`; check_unique_names (atom 26)
 * emits the FIXED literal `xschem check_unique_names 1` (only mode 1 crosses the boundary -- the
 * mode-0 logged-query line lives raw-front in the branch + the '#' key, audit §46); undo (atom 29)
 * has the NORMALIZING integer-pair arm (bare `xschem undo` at argc==2, atoi-canonical
 * default-filled tail-dropped `xschem undo %d %d` else -- argv read IDENTICALLY to run_core's
 * undo arm, byte-identical to the old branch's two forms); the arg-carrying pivot verbs rotate (atom 6), flip (atom 7) and
 * flipv (atom 8) emit their pivot form `xschem rotate|flip|flipv <x0> <y0>`. The pivot is resolved
 * from argv[2]/argv[3] (or the mouse coords as a fallback) IDENTICALLY to run_core's rotate/flip/flipv
 * arm -- and run_core,
 * which perform_action runs FIRST, has already seeded xctx->mousex_snap = x0, so even the
 * mouse-fallback path logs exactly the pivot the effect used (both read the same argv, or the same
 * seeded coord). This dispatcher is the minimal first form of the global registry; after atom 8 all
 * three pivot forms (rotate/flip/flipv) plus the bare verbs are here. Do NOT reorder perform_action to log
 * before running the effect: the fallback path
 * depends on run_core seeding mousex_snap first. */
static void core_log_action(const char *verb, int argc, const char *argv[])
{
  if(!strcmp(verb, "rotate")) {
    /* The logged pivot is the EFFECTIVE coordinate (doc/claude/specs/select_at.md):
     * the mouse-fallback path is mousex_snap, already grid-snapped by the callback
     * (my_round(mousex/cadsnap)*cadsnap) -- routing it through snap_to_grid() is
     * idempotent but normalizes -0 and, with %.10g, strips the residual float noise
     * %.16g re-leaked (242.99999999999997 -> 243). The explicit-arg path stays
     * verbatim (atof of argv, NOT snapped): a scripted `rotate 100 40` must replay
     * byte-identically. %.10g is exact for real inputs (<=10 sig figs). */
    double x0 = snap_to_grid(xctx->mousex_snap), y0 = snap_to_grid(xctx->mousey_snap);
    if(argc > 3) { x0 = atof(argv[2]); y0 = atof(argv[3]); }
    log_action("xschem rotate %.10g %.10g", x0, y0);
  } else if(!strcmp(verb, "flip")) {
    /* atom 7: the SECOND arg-carrying verb, mirror of rotate. Same pivot resolution
     * (argv[2]/argv[3] else the mouse coord run_core just seeded) AND same effective-
     * coordinate rule (snap_to_grid + %.10g on the mouse path, verbatim atof on the
     * explicit-arg path -- see rotate above), so the logged `xschem flip x0 y0`
     * always matches the applied mirror. NB the literal `flip %` (flip+space+%) does
     * NOT match `flipv %` or `flip_in_place` -- flipv keeps its bare-verb `xschem %s`
     * form until its own atom. */
    double x0 = snap_to_grid(xctx->mousex_snap), y0 = snap_to_grid(xctx->mousey_snap);
    if(argc > 3) { x0 = atof(argv[2]); y0 = atof(argv[3]); }
    log_action("xschem flip %.10g %.10g", x0, y0);
  } else if(!strcmp(verb, "flipv")) {
    /* atom 8: the THIRD and LAST arg-carrying pivot verb, mirror of flip. Same pivot
     * resolution (argv[2]/argv[3] else the mouse coord run_core just seeded) AND same
     * effective-coordinate rule (snap_to_grid + %.10g on the mouse path, verbatim atof
     * on the explicit-arg path -- see rotate above), so the logged `xschem flipv x0 y0`
     * always matches the applied vertical mirror. NB the literal `flipv %`
     * (flipv+space+%) does NOT match `flip %` (a `v` intervenes before the space) nor
     * `flipv_in_place` -- the three are counted independently. */
    double x0 = snap_to_grid(xctx->mousex_snap), y0 = snap_to_grid(xctx->mousey_snap);
    if(argc > 3) { x0 = atof(argv[2]); y0 = atof(argv[3]); }
    log_action("xschem flipv %.10g %.10g", x0, y0);
  } else if(!strcmp(verb, "break_wires")) {
    /* atom 9: the FIRST NON-transform verb, and the FIRST whose arg is a FLAG (0/1)
     * rather than a coordinate pivot. `remove` is read from argv[2] IDENTICALLY to
     * run_core's break_wires arm, and canonicalized to the two forms the UI emits:
     * `xschem break_wires 1` (split-and-remove) vs bare `xschem break_wires` (split).
     * break_wires_at_pins() reads remove as a BOOLEAN, so any non-zero argv[2] logs
     * the canonical `1` form -> a deterministic, faithful replay. NB the literals
     * `break_wires 1"` and `break_wires")` are counted independently by the grep guard
     * (S7) so a re-scattered branch log of EITHER form fails closed; neither matches
     * break_wires_at_pins / break_wires_at_point / break_wires_at_attach_points. */
    int remove = 0;
    if(argc > 2) remove = atoi(argv[2]);
    if(remove) log_action("xschem break_wires 1");
    else       log_action("xschem break_wires");
  } else if(!strcmp(verb, "attach_labels")) {
    /* atom 11: the arg is a FLAG `interactive` (default 0) read from argv[2]
     * IDENTICALLY to run_core's attach_labels arm -- so the logged form always
     * matches the applied effect. UNLIKE break_wires (which canonicalizes any
     * nonzero to `1`), attach_labels's 0/1/2 carry DISTINCT meanings (0 = place
     * lab_pin, 1 = interactive dialog, 2 = netlisting lab_show mode), so the actual
     * value is PRESERVED with `%d`, not collapsed. For the canonical decimal-integer
     * arg every live path emits (`xschem attach_labels` argc==2 / `xschem attach_labels
     * <n>` argc>2) this is byte-identical to the old `log_action_argv(argc, argv)`; for a
     * non-canonical or multi-token argv (`007`, `+2`, `2 foo`) the `%d` form logs exactly
     * the value the effect's atoi consumed -- strictly MORE faithful than the raw-token
     * log_action_argv, never a divergence from the applied effect (the atom-9 rule). The
     * literal `attach_labels %` (space+%) and `attach_labels")` (quote+paren) are
     * counted independently by the grep guard (S7). */
    if(argc > 2) log_action("xschem attach_labels %d", atoi(argv[2]));
    else         log_action("xschem attach_labels");
  } else if(!strcmp(verb, "reset_inst_prop")) {
    /* atom 13: the arg is the instance REFERENT argv[2] (a name or a numeric index),
     * read IDENTICALLY to run_core's reset_inst_prop arm -- so the logged
     * `xschem reset_inst_prop <ref>` self-contained line always names exactly the
     * instance the effect reset (SELECTION-INDEPENDENT: the referent is in the line,
     * not the current selection; replay re-resolves it via get_instance). This arm is
     * reached ONLY on TCL_OK (perform_action gates core_log_action on success, atom 13),
     * and run_core returns TCL_OK only after `argc<3` passed -- so argv[2] is always
     * present here; a failed validation logs NOTHING.
     * The referent is emitted via log_action_argv (Tcl_Merge), NOT a raw `%s` -- an
     * arrayed/bussed instance name carries Tcl metacharacters (a real shipped case is
     * `x2[3:0]`), and a raw `xschem reset_inst_prop x2[3:0]` line would replay `[3:0]` as
     * a command substitution ("invalid command name 3:0"). Tcl_Merge brace-quotes it to
     * `xschem reset_inst_prop {x2[3:0]}`, which replays back to the same argv[2]. Tcl_Merge
     * quotes MINIMALLY, so a plain refdes (R1) logs byte-identically to `xschem
     * reset_inst_prop R1`. This is the issue-0048 replay-safe name pattern (adversarial
     * review of this atom flagged the raw-%s replay gap; the sibling `descend -inst %s`
     * shares the latent gap and is left for its own change). */
    const char *av[3];
    av[0] = "xschem"; av[1] = verb; av[2] = argv[2];
    log_action_argv(3, av);
  } else if(!strcmp(verb, "reset_symbol")) {
    /* atom 22: TWO referents -- the instance referent argv[2] (a name or numeric index) AND
     * the symbol reference argv[3] -- read IDENTICALLY to run_core's reset_symbol arm, so the
     * logged `xschem reset_symbol <inst> <symref>` self-contained line always names exactly the
     * instance the effect remapped and the symbol it pointed at (SELECTION-INDEPENDENT: replay
     * re-resolves argv[2] via get_instance). BOTH referents can carry Tcl metacharacters -- an
     * arrayed/bussed instance name (`x2[3:0]`), a symref path with a space or bracket -- so BOTH
     * are emitted via log_action_argv (Tcl_Merge), NOT a raw `%s`: a raw `x2[3:0]` would replay
     * `[3:0]` as a command substitution (the atom-13 issue-0048 replay-safe lesson). Tcl_Merge
     * quotes MINIMALLY, so a plain refdes+path logs byte-identically to `xschem reset_symbol R1
     * devices/res.sym`. The array is named `rs` (NOT av/ev/pp/mi/im -- the §36 collision lesson)
     * so its build/emit lines stay TEXTUALLY DISTINCT from every sibling's; a shared name would
     * make each verb's count == 2, failing the exclusivity rows. Reached ONLY on TCL_OK
     * (log-on-success), and run_core returns TCL_OK only after the argc!=4 + "instance not found"
     * gates passed, so argv[2]/argv[3] are always present here; a failed validation logs nothing. */
    const char *rs[4];
    rs[0] = "xschem"; rs[1] = verb; rs[2] = argv[2]; rs[3] = argv[3];
    log_action_argv(4, rs);
  } else if(!strcmp(verb, "replace_symbol")) {
    /* atom 14: the SECOND validating verb, and the FIRST per-verb log form to carry a
     * FAST-FLAG GATE. The log is the SELF-CONTAINED `xschem replace_symbol <inst> <sym>`:
     * BOTH the instance referent argv[2] (a name or numeric index) AND the symbol path
     * argv[3] can carry Tcl metacharacters (an arrayed name `x2[3:0]`, a path with a
     * space/bracket), so BOTH are emitted via log_action_argv (Tcl_Merge), NOT a raw `%s`
     * -- the atom-13 arrayed-name replay lesson (a raw `x2[3:0]` would replay `[3:0]` as a
     * command substitution). Tcl_Merge quotes MINIMALLY, so a plain refdes + path logs
     * byte-identically to `xschem replace_symbol R1 devices/capa.sym`. Reached ONLY on
     * TCL_OK (log-on-success), so a failed validation logs nothing. GATED on !fast: the
     * fast form (argc>4 && argv[4]=="fast") is a multi-substitution machinery sub-mode
     * that skips undo and MUST NOT be logged (the atom-4 save-fast axis); the argv reads
     * here are IDENTICAL to run_core's, so the logged line can never diverge from the
     * applied swap. NB run_core clamps its OWN local argc to 4, but core_log_action gets
     * the ORIGINAL argc from perform_action, so the fast test reads the untouched argv. */
    if(argc <= 4 || strcmp(argv[4], "fast")) {
      const char *av[4];
      av[0] = "xschem"; av[1] = verb; av[2] = argv[2]; av[3] = argv[3];
      log_action_argv(4, av);
    }
  } else if(!strcmp(verb, "embed_rawfile")) {
    /* atom 16: the arg is the RAW file-path referent argv[2] (a `~/...`, absolute or
     * relative path), read here NOT the expanded form run_core derives -- so the logged
     * `xschem embed_rawfile <path>` re-expands the `~/` IDENTICALLY on replay (arg-fidelity:
     * run_core derives f from argv[2], replay re-derives it). Emitted via log_action_argv
     * (Tcl_Merge), NOT a raw %s -- a path with a space/bracket/brace carries Tcl
     * metacharacters (`sim [1].raw`) and a raw line would misparse on replay; Tcl_Merge
     * brace-quotes it minimally (a plain path logs unbraced) -- the atom-13 replay-safe
     * referent lesson. Reached ONLY on TCL_OK (log-on-success), and run_core returns TCL_OK
     * only after the argc<3 gate passed, so argv[2] is always present here. The array is
     * named `ev` (not `av`) so this build line stays TEXTUALLY DISTINCT from
     * reset_inst_prop's byte-identical `av[...]` build -- the grep guard line-anchors both,
     * and a shared name would make each verb's count == 2, failing the exclusivity rows. */
    const char *ev[3];
    ev[0] = "xschem"; ev[1] = verb; ev[2] = argv[2];
    log_action_argv(3, ev);
  } else if(!strcmp(verb, "wire_cut")) {
    /* atom 17: a numeric COORD + bareword-FLAG log -- NOT log_action_argv (the coords are
     * numeric, there is no Tcl metacharacter referent to brace-quote). TWO forms like
     * break_wires (atom 9): the aligned `xschem wire_cut x y` and the `xschem wire_cut x y
     * noalign`. Unlike the pivot verbs (rotate/flip snap the mouse coord + %.10g), wire_cut
     * KEEPS %.16g and logs the RAW click coords argv[2]/argv[3] (NOT the snapped point
     * break_wires_at_point computes): `align` is applied
     * INSIDE the core (closest_point_calculation), so raw-coords + the flag replay IDENTICALLY
     * (replay re-snaps to the same point). `align` is read here with the SAME loop as run_core's
     * wire_cut arm, so the logged form can never diverge from the applied cut. Reached ONLY on
     * TCL_OK (log-on-success) and only via the branch's argc>3 guard, so argv[2]/argv[3] are
     * always present. NB the literal `wire_cut %` matches BOTH forms (the S7 total == 2), while
     * `wire_cut %.16g %.16g noalign` (space+noalign before the quote) is DISTINCT from the
     * aligned `wire_cut %.16g %.16g"` (quote-terminated) -- counted independently by the grep
     * guard; and neither matches break_wires_at_point / _at_pins / _at_attach_points (an `_`
     * follows). C89: decls at block top. */
    int i, align = 1;
    for(i = 2; i < argc; i++) if(!strcmp(argv[i], "noalign")) align = 0;
    if(align) log_action("xschem wire_cut %.16g %.16g", atof(argv[2]), atof(argv[3]));
    else      log_action("xschem wire_cut %.16g %.16g noalign", atof(argv[2]), atof(argv[3]));
  } else if(!strcmp(verb, "apply_pin_prop")) {
    /* atom 18: TWO referents like replace_symbol (§34), read IDENTICALLY to run_core's arm so the
     * logged line can never diverge from the applied change. TWO forms mirror the branch's arg
     * resolution: argc>=4 -> `xschem apply_pin_prop <scope> <prop>`, argc==3 -> the back-compat
     * `xschem apply_pin_prop <prop>` (default "selected" scope). BOTH are emitted via log_action_argv
     * (Tcl_Merge), NOT a raw %s: <prop> is a full pin-attribute string carrying spaces + brackets +
     * possibly braces (name=X dir=in name_dx=20 ... foo=a[1]) -- a raw line would misparse on replay;
     * <scope> is a bareword (current|selected|all) that Tcl_Merge logs unbraced (minimal quoting), so
     * a plain form logs byte-identically. The array is named `pp` (NOT av/ev -- the §36 collision
     * lesson) so its build/emit lines stay TEXTUALLY DISTINCT from reset_inst_prop's `av`, embed's
     * `ev`, and replace_symbol's `av[3]`. Reached ONLY on TCL_OK (log-on-success), so the argc<3
     * validation failure logs nothing. NB the argc==3 back-compat form replays against the CURRENT
     * selection ("selected" scope) -- the accepted selection-dependent replay class (0005), same as
     * floaters/attach_labels; the resolved pin set is deliberately NOT baked into the line. */
    if(argc >= 4) {
      const char *pp[4];
      pp[0] = "xschem"; pp[1] = verb; pp[2] = argv[2]; pp[3] = argv[3];
      log_action_argv(4, pp);
    } else {
      const char *pp[3];
      pp[0] = "xschem"; pp[1] = verb; pp[2] = argv[2];
      log_action_argv(3, pp);
    }
  } else if(!strcmp(verb, "move_instance")) {
    /* atom 19: the FAITHFUL FULL-CALL log `xschem move_instance <inst> <x> <y> <rot> <flip>
     * [nodraw] [noundo]`. Emitted via log_action_argv (Tcl_Merge), NOT a raw %s: the instance
     * referent argv[2] can carry Tcl metacharacters (an arrayed/bussed name `x2[3:0]`), and a raw
     * line would replay `[3:0]` as a command substitution -- the §33 replay-safe lesson. Tcl_Merge
     * quotes MINIMALLY, so a plain refdes + numeric coords log byte-identically to
     * `xschem move_instance R1 100 40 90 0`, while the dashes (`-`, keep-existing) and any braced
     * name round-trip exactly.
     *
     * THE noundo/nodraw LOG DECISION (the load-bearing design call, resolved from the callers). Both
     * flags are LOGGED FAITHFULLY -- the wire_cut `noalign` approach (§37), NOT the replace_symbol
     * `fast` gate (§34). `fast` is a MULTI-substitution machinery sub-mode: replace_symbol is called
     * as an internal sub-step of a larger logged op, so logging each `fast` call would DOUBLE-log ->
     * it must be gated OUT of the log. move_instance has NO such internal caller -- it is a PURE
     * SCRIPTED verb (grep-verified: no key/menu/palette/callback/C/Tcl caller anywhere), so nodraw/
     * noundo are just faithful user args: a user who scripts `move_instance ... noundo` wants the
     * replay to reproduce it (no undo slot on replay), exactly as they typed it. So they are logged,
     * not gated. The flags are read here with the SAME loop as run_core's arm, so the logged form can
     * never diverge from the applied effect, and are re-emitted in a CANONICAL order (nodraw before
     * noundo) regardless of the input order -- the effect is order-independent (both are booleans),
     * so the canonical line replays to the identical effect (the atom-9/-11 "log the value the effect
     * consumed" rule).
     *
     * The array is named `mi` (NOT av/ev/pp/av[3] -- the §36 collision lesson) so its build/emit lines
     * stay TEXTUALLY DISTINCT, and it is a FRESH build (NOT the bare `log_action_argv(argc, argv)`
     * form, which recurs at three other scheduler.c sites -- add_pin_stubs/paste/... -- and could not
     * be grep-pinned uniquely). `mi[9]` is sized for the max canonical call (xschem, move_instance,
     * inst, x, y, rot, flip, nodraw, noundo = 9), and k never exceeds it. Reached ONLY on TCL_OK
     * (log-on-success) and only after the argc<7 gate passed, so argv[2..6] are always present here;
     * a failed validation logs NOTHING. C89: decls at block top. */
    const char *mi[9];
    int i, k = 0, undo = 1, dr = 1;
    for(i = 7; i < argc; i++) {
      if(!strcmp(argv[i], "nodraw")) dr = 0;
      if(!strcmp(argv[i], "noundo")) undo = 0;
    }
    mi[k++] = "xschem"; mi[k++] = verb;
    mi[k++] = argv[2]; mi[k++] = argv[3]; mi[k++] = argv[4]; mi[k++] = argv[5]; mi[k++] = argv[6];
    if(!dr)   mi[k++] = "nodraw";
    if(!undo) mi[k++] = "noundo";
    log_action_argv(k, mi);
#if HAS_CAIRO==1
  } else if(!strcmp(verb, "image")) {
    /* atom 20: the FAITHFUL RAW full-call log `xschem image <flag> [<flag>...]`. Unlike the
     * fixed-arity mi[9]/pp[4]/av[3]/ev[3] arms, the flag COUNT is variable (1..8), so the array is
     * sized to argc: the `xschem`/verb prefix is hardcoded (im[0]/im[1], the sibling idiom) and the
     * flag tail argv[2..] is copied VERBATIM. RAW, NOT canonical-from-`what`: an unrecognized flag
     * word yields what==0, and a canonical rebuild would collapse that no-op to a bare `xschem image`
     * that REPLAYS as "Missing arguments" -- the raw echo round-trips the same no-op instead. Any
     * recognized-flag call replays to the identical `what` regardless of order/dupes. The flags are
     * barewords (no Tcl metacharacter), so log_action_argv/Tcl_Merge logs them unbraced ==
     * byte-identical to the typed call. A fresh heap array named `im` (NOT the bare
     * `log_action_argv(argc, argv)` form that recurs at three other scheduler.c sites, NOR av/ev/pp/mi
     * -- the §36 collision lesson) keeps the build+emit grep-pinnable. Reached only on TCL_OK
     * (log-on-success) and only past the branch's argc>=3 + non-help guard, so argv[2] is always
     * present (argc>=3 -> im[0]/im[1] always valid). C89: decls at block top. */
    const char **im = my_malloc(_ALLOC_ID_, (size_t)argc * sizeof(char *));
    int j;
    im[0] = "xschem"; im[1] = verb;
    for(j = 2; j < argc; j++) im[j] = argv[j];
    log_action_argv(argc, im);
    my_free(_ALLOC_ID_, &im);
#endif
  } else if(!strcmp(verb, "change_elem_order")) {
    /* atom 21: the arg is a value-carrying integer `n` read from argv[2] IDENTICALLY to run_core's
     * change_elem_order arm -- so the logged `xschem change_elem_order %d` always matches the applied
     * reorder. VALUE-PRESERVING with %d like attach_labels (atom 11), NOT collapsed like break_wires
     * (atom 9): n is a position index whose exact value matters, and the branch logged the RAW n
     * (before change_elem_order's internal clamp to instances-1), so replay re-clamps identically --
     * log the value the user gave. It is a bare integer (no Tcl metacharacter), so
     * log_action("...%d", atoi(argv[2])) is the right form (the attach_labels/break_wires template),
     * NOT log_action_argv -- there is no referent to brace-quote, hence no av/ev/pp/mi/im array and no
     * §36 collision. SINGLE form (no bare variant): the arg is REQUIRED (run_core's argc<3 gate is an
     * early TCL_ERROR), so unlike attach_labels/break_wires there is no argc==2 bare line. Reached
     * ONLY on TCL_OK (log-on-success) and only past run_core's argc<3 gate, so argv[2] is always
     * present. The literal `change_elem_order %d` is UNIQUE (no other verb shares the prefix).
     *
     * THE had_sel LOG GATE (`if(xctx->lastsel)`): this verb PRESERVES the pre-migration had_sel gate
     * rather than taking the §30 no-op-still-logs alignment -- a DELIBERATE per-verb exception (like
     * replace_symbol's `fast` gate). §30 was REJECTED here because change_elem_order is SELECTION-
     * DEPENDENT (0005 class) AND its core keeps the reordered object SELECTED (the array swap in
     * editprop.c moves the .sel bit): a phantom empty-selection line would, on a whole-log replay
     * where an intervening interactive deselect was NOT logged, find that object STILL selected and
     * REORDER it -- a silent z-order divergence (adversarial-review MAJOR). The old branch/key gated
     * the log on `had_sel = xctx->lastsel` taken BEFORE change_elem_order; change_elem_order() rebuilds
     * the selection itself (run just now in run_core) and its swap does not change the COUNT, so
     * xctx->lastsel here == that had_sel EXACTLY (0 = nothing selected -> skip the log; 1 or >1 ->
     * log, matching the branch which logged even the multi-select no-op). Reading xctx state in
     * core_log_action is the rotate/flip mousex_snap precedent -- run_core (which perform_action runs
     * FIRST) has already established it. This locks test_selflog_output.tcl:190
     * `change_elem_order (no sel) is nolog`. INVARIANT this equality relies on (adversarial-review
     * note): NOTHING mutates xctx->lastsel between the effect and this log -- perform_action runs
     * run_core then core_log_action back-to-back with only the rc/suppress checks between, and neither
     * change_elem_order's push_undo/set_modify nor its post-entry work touches the selection COUNT (it
     * rebuilds ONCE at entry and its swap moves the .sel bit with the struct). A future selection-
     * mutating step added inside change_elem_order after that entry rebuild, or between the effect and
     * this log, would break had_sel == lastsel and must re-capture the count explicitly. */
    if(xctx->lastsel) log_action("xschem change_elem_order %d", atoi(argv[2]));
  } else if(!strcmp(verb, "instance_number")) {
    /* atom 23: TWO referents -- the instance referent argv[2] (a name or numeric index) AND the
     * target position n argv[3] (a bareword integer) -- read IDENTICALLY to run_core's
     * instance_number arm, so the logged `xschem instance_number <inst> <n>` self-contained line
     * always names exactly the instance the effect reordered and the position it moved to. BOTH
     * are emitted via log_action_argv (Tcl_Merge), NOT a raw `%s`: the instance name can carry Tcl
     * metacharacters (an arrayed/bussed name `x2[3:0]`), and a raw line would replay `[3:0]` as a
     * command substitution (the atom-13 issue-0048 replay-safe lesson); n is a bareword integer
     * that Tcl_Merge logs unbraced. Tcl_Merge quotes MINIMALLY, so a plain refdes logs
     * byte-identically to `xschem instance_number R1 3`. The array is named `ino` (av/ev/pp/mi/im/
     * rs + replace_symbol's av[3] all taken -- the §36 collision lesson) so its build/emit stay
     * TEXTUALLY DISTINCT from every sibling.
     *
     * NO had_sel GATE (a replay ADVANTAGE over change_elem_order, atom 21): instance_number's
     * mutate is SELF-CONTAINED -- run_core did unselect_all + select_element(argv[2]) itself, so
     * the log is UNCONDITIONAL on success (the selection is always the one it just made, never
     * ambient; no phantom-line/0005 class). Reached ONLY on TCL_OK (log-on-success), and only via
     * the branch's argc>3 delegation past run_core's gates, so argv[2]/argv[3] are always present. */
    const char *ino[4];
    ino[0] = "xschem"; ino[1] = verb; ino[2] = argv[2]; ino[3] = argv[3];
    log_action_argv(4, ino);
  } else if(!strcmp(verb, "add_pin_stubs")) {
    /* atom 25: the FAITHFUL RAW full-call log `xschem add_pin_stubs [-prefix <s>] [-suffix <s>]
     * [-inst-prefix]`. The flag COUNT is variable (0..5 tail words), so the array is sized to argc and
     * the flag tail argv[2..] is copied VERBATIM -- the image im[] template (atom 20), NOT the fixed-
     * arity av/pp/mi arms. The `xschem`/verb prefix is hardcoded (aps[0]/aps[1], the sibling idiom).
     * A fresh heap array named `aps` (av/ev/pp/mi/im/rs/ino all taken -- the §36 collision lesson;
     * and NOT the bare `log_action_argv(argc, argv)` form the old branch used, which recurs at paste/...
     * and could not be grep-pinned uniquely). The flag words + their -prefix/-suffix VALUES may carry
     * Tcl metacharacters, so log_action_argv/Tcl_Merge brace-quotes minimally (a plain word logs
     * unbraced == byte-identical to the typed call). LOGGED UNCONDITIONALLY on TCL_OK -- option (c):
     * add_pin_stubs always returns TCL_OK (added==0 is a no-op success), so a no-op logs one idempotent
     * replayable line (the §30 floaters property); the old `if(added>0)` suppression is dropped. At
     * argc==2 (bare verb) the loop copies nothing and this logs `xschem add_pin_stubs`. C89: decls at
     * block top. */
    const char **aps = my_malloc(_ALLOC_ID_, (size_t)argc * sizeof(char *));
    int j;
    aps[0] = "xschem"; aps[1] = verb;
    for(j = 2; j < argc; j++) aps[j] = argv[j];
    log_action_argv(argc, aps);
    my_free(_ALLOC_ID_, &aps);
  } else if(!strcmp(verb, "check_unique_names")) {
    /* atom 26: FIXED literal -- only "1" ever crosses the boundary (the branch delegates solely
     * argv[2]=="1"; the Ctrl+# key passes a literal "1"), and the OLD branch log canonicalized
     * every call to "1"/"0" via its ?: -- so this literal is byte-identical to the pre-migration
     * log for every argc/argv shape that reaches it. No flag array, no F-flagarg machinery.
     * The mode-0 line is NOT here: it lives raw-front in the branch + the '#' key (the
     * asymmetric logged-query split, §46). */
    log_action("xschem check_unique_names 1");
  } else if(!strcmp(verb, "undo")) {
    /* atom 29: NORMALIZING arm -- byte-identical to the OLD branch's two log forms at every
     * argc/argv. argv is read IDENTICALLY to run_core's undo arm (same defaults, same atoi), so
     * the logged line can never diverge from the applied pop: `xschem undo 00 01` logs
     * `xschem undo 0 1` (atoi canonicalization), `xschem undo 1` logs `xschem undo 1 1`
     * (default fill -- replay preserves DIRECTION), `xschem undo 0 1 extra` logs
     * `xschem undo 0 1` (tail drop). A raw-argv passthrough would diverge on all three; the
     * default `%s` arm would flip `xschem undo 1 1` to a bare undo on replay -- a WRONG-direction
     * replay. Reached ONLY on TCL_OK (log-on-success); bareword ints, no Tcl metachars, so
     * log_action %d is replay-safe (no Tcl_Merge needed). */
    int redo = 0, set_modify = 1;
    if(argc > 2) redo = atoi(argv[2]);
    if(argc > 3) set_modify = atoi(argv[3]);
    if(undo_only_gave_up) { /* issue 2045: the press only gave up what was begun (see undo_only_gave_up) */
      undo_only_gave_up = 0;
      log_action("# undo: what was begun is given up, no edit is taken back");
    }
    else if(argc == 2) log_action("xschem undo");
    else          log_action("xschem undo %d %d", redo, set_modify);
  } else {
    log_action("xschem %s", verb);
  }
}

/* perform_action -- the single mutation/command boundary (Refactor B, audit §4).
 * Every entry point that reaches a migrated verb -- the scheduler branch, the
 * inline legacy-switch key, the menu/toolbar (which reach the branch via
 * `xschem <verb>`) -- calls THIS instead of duplicating a readonly check + the
 * effect + a log_action. That collapses the four-edge coverage problem (§3.1) to
 * one edge and makes "did we readonly-check it?" and "did we log it?" structural
 * invariants rather than per-path checklist items (it also unifies the scattered
 * 0041/0051 read-only gates). ONE readonly gate + ONE effect + ONE log site.
 * The log site is gated on !actionlog_suppress -- the re-entrant depth counter
 * from the Refactor B foundation -- so a replayed / composite re-execution re-runs
 * the effect but does not re-log (log_action also honors the gate internally;
 * the explicit check documents the boundary contract). The log line's SHAPE comes
 * from core_log_action(verb, argc, argv) (atom 6): bare verbs -> `xschem <verb>`,
 * the arg-carrying rotate -> `xschem rotate <x0> <y0>`. Effect THEN log, always:
 * core_log_action's mouse-fallback pivot reads the coord run_core just seeded.
 * Uses the global interp.
 *
 * LOG-ON-SUCCESS (Refactor B atom 13 -- the FIRST shared-machinery change): the log
 * site AND the interp reset fire ONLY on rc == TCL_OK. This lets a VALIDATING verb --
 * one whose run_core rejects a bad argument/precondition with Tcl_SetResult(...) +
 * return TCL_ERROR *before* mutating (reset_inst_prop's `argc<3` / "instance not
 * found", and the whole replace_symbol/load_backup/reset_symbol class it unblocks) --
 * live on the boundary without being PHANTOM-logged: a rejected call records no
 * replayable line. The guard MUST NOT be split from the Tcl_ResetResult: on the
 * TCL_ERROR path run_core's error message must survive to the caller, so the reset is
 * skipped on failure (resetting unconditionally here would blank the message -- the
 * known C-side empty-error bug). The readonly early return above already keeps its own
 * message for the same reason. INVARIANT: every verb already on the boundary returns
 * TCL_OK on BOTH its success AND its no-op path (floaters nothing-selected,
 * toggle_ignore attr==NULL) -- so log-on-success drops no existing log and PRESERVES
 * the no-op-still-logs property (§30/§32); a no-op is a SUCCESS, not a failure. */
int perform_action(const char *verb, int argc, const char *argv[])
{
  int rc;
  if(!xctx) { Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR; }
  if(scheduler_readonly_reject(interp, verb)) return TCL_ERROR;   /* ONE readonly gate */
  rc = run_core(verb, argc, argv);                                /* the effect */
  if(rc == TCL_OK) {   /* LOG-ON-SUCCESS + success-only reset (Refactor B atom 13) */
    if(!actionlog_suppress) core_log_action(verb, argc, argv);    /* ONE log site (per-verb form) */
    Tcl_ResetResult(interp);   /* clear on success ONLY -- preserve run_core's error message on TCL_ERROR */
  }
  return rc;
}

/* Shared setup for the symbol-editor pin-scope commands (apply_pin_prop /
 * pin_scope_prop_uniform): rebuild the selection, find the primary pin (sel_array[0] iff it
 * is a PINLAYER rect, else -1), and resolve <scope> into a freshly my_malloc'd targets[]
 * (caller frees). Returns the target count; *primary_out and *targets_out are always written.
 * Keeps the two commands' resolver in lockstep so the greyed set == the applied set. */
static int pin_scope_resolve(const char *scope, int *primary_out, int **targets_out)
{
  int primary = -1, *targets;
  rebuild_selected_array();
  if(xctx->lastsel > 0 && xctx->sel_array[0].type == xRECT &&
     xctx->sel_array[0].col == PINLAYER) primary = xctx->sel_array[0].n;
  targets = my_malloc(_ALLOC_ID_, (xctx->rects[PINLAYER] + 1) * sizeof(int));
  *primary_out = primary;
  *targets_out = targets;
  return pin_scope_targets(primary, scope, targets);
}

/* A WALK OF THE HIERARCHY HOLDS THE WINDOW IT WAS STARTED IN (issue 1924).
 *
 * What a user did: two xschem windows, Netlist on the menu bar of one, on a sheet with a
 * symbol whose schematic is missing. The alert about the missing file comes up, the pointer
 * passes over the other window, OK is pressed: every xschem window is gone (`free(): invalid
 * pointer`). The netlisters, the hierarchical print, the hierarchy list and hier_instances()
 * raise xctx->currsch, load the sheets below and come back, and they trust `xctx` all the way.
 * The alert runs an event loop; an Enter of another window's canvas (a FocusIn with
 * mouse_follows_focus off) makes that window current while xctx->semaphore is 0
 * (handle_window_switching(), callback.c), and the walk returns into a window that is at its
 * top sheet: it frees what lies in front of that window's hier_attr[] and takes its level
 * below 0. The same walk started with a key was always safe: callback() holds the semaphore
 * of its window for as long as the key's work lasts, and no window becomes current under it.
 *
 * window_hold() does for a verb of the dispatcher what callback() does for a key: it raises
 * the semaphore of the window the verb starts in and answers that context. window_release()
 * lowers it on THAT context, never on whatever xctx is by then (a count lowered on another
 * window leaves this one busy for good and that one below zero), and makes it current again
 * if something else is (a window opened from inside the walk; nothing makes one current by
 * a switch while the count is up). A context that was closed meanwhile is not touched. A
 * nested call (a verb asked from inside a key's work, the count already up) leaves the count
 * as it found it.
 * Rows: tests/headless/test_netlist_holds_window_1924.tcl. */
static int window_ctx_exists(Xschem_ctx *ctx)
{
  int i;
  Xschem_ctx **all = get_save_xctx();

  if(ctx == xctx) return 1;
  for(i = 0; i < MAX_NEW_WINDOWS; ++i) if(all[i] == ctx) return 1;
  return 0;
}

static Xschem_ctx *window_hold(void)
{
  xctx->semaphore++;
  window_walk_begin(); /* this window is inside a walk: it is not closed (xinit.c) */
  return xctx;
}

static void window_release(Xschem_ctx *held)
{
  window_walk_end(); /* lowered on the context it was raised on, if that is still there */
  if(!held || !window_ctx_exists(held)) return;
  if(held->semaphore > 0) held->semaphore--;
  if(xctx != held) {
    dbg(1, "window_release(): the walk ended in %s, going back to %s\n",
        xctx->current_win_path, held->current_win_path);
    new_schematic("switch", held->current_win_path, "", 1);
    if(xctx != held)
      dbg(0, "xschem: the command was started in window %s and ended in %s, which stays current\n",
          held->current_win_path, xctx->current_win_path);
  }
  /* the windows whose Expose was refused while this one was held are repainted now */
  windows_redraw_owed();
}

/* `xschem a...` commands, moved verbatim from the xschem() dispatcher
 * (dispatcher decomposition batch 1). Sets *cmd_found = 0 when argv[1]
 * matches no command in this group; early returns propagate unchanged. */
static int xschem_cmds_a(Tcl_Interp *interp, int argc, const char *argv[], int *cmd_found)
{
    /* abort_operation
     *   Resets UI state, unselect all and abort any pending operation.
     *   `xschem abort_operation [keepsel]`: with keepsel!=0 the current selection is
     *   kept (redraw only); default (or 0) is legacy deselect-all. */
    if(!strcmp(argv[1], "abort_operation"))
    {
      int deselect = 1;
      if(argc > 2) deselect = !atoi(argv[2]);
      abort_operation(deselect);
    }

    /* ask_unsaved
     *   Ask "<cells>: UNSAVED data: want to exit?" for the current window if its hierarchy
     *   holds unsaved edits (ask_drop_unsaved(), save.c). Returns 1 when nothing is unsaved,
     *   when there is no display, or when the answer is OK (the "~" files holding the edits are
     *   then removed, as at every close); 0 when the answer is Cancel. Nothing is closed.
     *   It was made for Quit (issue 1783). Since issue 1978 Quit does not come here: it asks
     *   about every sheet itself, with `Ask Save`, before it closes anything (quit_ask_all,
     *   xschem.tcl). No caller is left in the product; kept for scripts. */
    else if(!strcmp(argv[1], "ask_unsaved"))
    {
      int ok = 1;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(has_x && hierarchy_modified()) {
        Xschem_ctx *asked = xctx;
        asked->semaphore++; /* no context switch while the dialog is shown, as destroy_all_windows() */
        ok = ask_drop_unsaved();
        if(xctx == asked) asked->semaphore--;
      }
      Tcl_SetResult(interp, ok ? "1" : "0", TCL_STATIC);
    }

    /* activate_window <xid>
     *   Ask the WM to raise to the front + focus the top-level X window 'xid' (a hex id
     *   from Tcl `winfo id`) via EWMH _NET_ACTIVE_WINDOW. Raises WITHOUT re-mapping or
     *   moving the window, so there is no position drift (issue 0054). A no-op without X
     *   or on a WM that does not honor the hint. */
    else if(!strcmp(argv[1], "activate_window"))
    {
      if(has_x && argc > 2) {
        net_active_window((Window) strtoul(argv[2], NULL, 0));
      }
    }

    /* allocate_window_number
     *   Hand out the next Cadence-style window number and advance the shared counter
     *   (doc/claude/specs/window_numbering.md) -- the same monotonic, never-reused
     *   sequence the editor birth sites consume via assign_window_number(). Lets
     *   non-editor toplevels built in Tcl (the ASE-L session window,
     *   doc/claude/specs/ase_l.md) claim a collision-free number. A verb, not a
     *   `get`: it MUTATES the counter. */
    else if(!strcmp(argv[1], "allocate_window_number"))
    {
      Tcl_SetResult(interp, my_itoa(allocate_window_number()), TCL_VOLATILE);
    }

    /* apply_properties scope displayed_id new_prop old_prop [keep_name]
     *   Mid-session apply for the slick property form (P2 Apply / OK). Fans the
     *   change set (new_prop vs old_prop, changed-fields-only) to the instances
     *   named by 'scope' (current|selected|all) relative to the displayed
     *   instance, given by its session-stable id (see `xschem instance_id`).
     *   keep_name (optional, default 0): preserve the instance name across a source
     *   change instead of re-prefixing it (issue 0058) -- passed in the logged command
     *   so replay is faithful. Pushes one undo; returns 1 if anything changed, 0 for a
     *   legit no-op, -1 if the displayed instance no longer exists (issue 0042). */
    else if(!strcmp(argv[1], "apply_properties"))
    {
      int modified, keep_name = 0;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(scheduler_readonly_reject(interp, "apply_properties")) return TCL_ERROR;
      if(argc < 6) {
        Tcl_SetResult(interp,
          "xschem apply_properties needs: scope displayed_id new_prop old_prop [keep_name]", TCL_STATIC);
        return TCL_ERROR;
      }
      if(argc > 6) keep_name = atoi(argv[6]);
      modified = apply_instance_properties(argv[2],
                   (unsigned int)strtoul(argv[3], NULL, 10), argv[4], argv[5], keep_name);
      /* -1 = target vanished (issue 0042); the Tcl form surfaces it instead of closing. */
      Tcl_SetResult(interp, modified < 0 ? "-1" : (modified ? "1" : "0"), TCL_STATIC);
    }

    /* apply_pin_prop [<scope>] <prop>
     *   Apply <prop> to the symbol pins (PINLAYER rects) named by <scope>, mirroring the pin
     *   branch of edit_rect_property but WITHOUT a dialog round-trip, so the pin/pinname
     *   property forms can offer a live "Apply" (cadence_pin_name_text.md; scope =
     *   symbol_editor_apply_scope.md). <scope> = current | selected | all (default "selected").
     * Routes through the single mutation boundary (Refactor B atom 18 -- a HIGHER-FRICTION
     * coverage gain now the friction-free pool is EMPTY; the replace_symbol §34 two-referent
     * VALIDATING template crossed with the reset_inst_prop §33 argc-gate): the readonly gate,
     * the argc<3 "needs: [scope] new_prop" validation, the guard-pass no-op, the SINGLE
     * push_undo + the inline apply loop (set_different_token/pin_reorient/pin_view_apply), and
     * the ONE `xschem apply_pin_prop [<scope>] <prop>` log site (via core_log_action, both
     * referents Tcl_Merge-quoted, LOGGED ONLY ON SUCCESS) all live in perform_action/run_core.
     * The mutation body is INLINE (not a shared C fn) so it is strictly 1:1 with the verb (C3);
     * pin_scope_resolve() is a SHARED read-only resolver that stays RAW below the boundary. The
     * boundary ADDS the C-level read-only gate the scripted verb NEVER HAD (a correctness fix --
     * the old scripted form mutated a read-only symbol view); the old success-path "0"/"1" interp
     * result is dropped (the boundary clears the interp on success -- gfxform::do_apply discards
     * it, and the two standalone tests were switched to assert the effect). No scattered
     * readonly/log/push_undo here. */
    else if(!strcmp(argv[1], "apply_pin_prop"))
      return perform_action("apply_pin_prop", argc, argv);

    /* add_symbol_pin [x y name dir [draw [noline]]]
     *   place a symbol pin.
     *   x,y : pin coordinates
     *   name = pin name
     *   dir = in|out|inout
     *   draw: 1 | 0 (draw or not the added pin immediately, default = 1)
     *   noline: 0 | 1 (default 0). 1 -> do NOT store/draw the 20-unit stub leg line.
     *     The interactive `-place` drop stores only the rect + owned name view (no
     *     leg); this arg lets the action-log replay form (`end_move_copy_logged`,
     *     issue 0069 sympin atom 11) reproduce that exact geometry.
     *   if no parameters given start a GUI placement of a symbol pin */
    else if(!strcmp(argv[1], "add_symbol_pin"))
    {
      int save, draw = 1, noline = 0, linecol = SYMLAYER;
      double x = xctx->mousex_snap;
      double y = xctx->mousey_snap;
      const char *name = NULL;
      const char *dir = NULL;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(scheduler_readonly_reject(interp, "add_symbol_pin")) return TCL_ERROR;
      /* ISSUE 2046 -- THE COMMAND THAT MAKES A SYMBOL PIN, TYPED BY A PERSON ON A SHEET THAT IS NO
       * SYMBOL, REFUSES. The name text of such a pin is kept only on a symbol sheet
       * (symbol_sheet(), actions.c): elsewhere the pin came back from `u`, `U` without its name.
       * The Add Pin form never gives this command there (addpin::place_verb picks add_sch_pin),
       * so only a line typed at a door reaches this (typed_load_asks(), actions.c: the Command
       * window, the Execute TCL dialog). The bare command opens the form and is let through;
       * a script, a suite and a session with no display place the pin as before. */
      if((argc > 5 || (argc == 3 && !strcmp(argv[2], "-place"))) && !symbol_sheet() && typed_load_asks()) {
        Tcl_SetResult(interp, "add_symbol_pin: not done. This sheet is a schematic, not a symbol: "
          "the name of a symbol pin would not stay on it. For a schematic pin use Symbol > Place "
          "symbol pin.", TCL_STATIC);
        return TCL_ERROR;
      }
      if(argc > 6) draw = atoi(argv[6]);
      if(argc > 7) noline = atoi(argv[7]);
      if(argc > 5) {
        int flip = 0, ri;
        xctx->push_undo();
        x = atof(argv[2]);
        y = atof(argv[3]);
        name = argv[4];
        dir = argv[5];
        if(!strcmp(dir, "inout") || !strcmp(dir, "out") ) flip = 1;
        if(!strcmp(dir, "inout")) linecol = 7;
        /* pin rect + owned name view (Option B); replaces the old rect + standalone T */
        ri = create_pin(x, y, name, dir, 0);
        if(noline) {
          /* replay of a `-place` sympin drop (issue 0069 atom 11): the interactive
           * drop MOVES the pin, and in a symbol view the move syncs the name view's
           * geometry back into the pin's name_* tokens (pin_view_writeback ->
           * name_rot/name_flip), while this raw form would store a 20-unit stub leg
           * line the drop never did. Reproduce the drop exactly: skip the leg line
           * and, under the SAME symbol-view condition the move-time sync uses
           * (actions.c pin-view writeback loop), write the tokens back -> the replay
           * saves byte-identically to the drop. */
          if(symbol_sheet()) { /* issue 2046: the test the move-time sync asks */
            int vi = (ri >= 0) ? pin_name_view_of(xctx->rect[PINLAYER][ri].id) : -1;
            if(vi >= 0) pin_view_writeback(vi);
          }
        } else {
          if(flip) {
            storeobject(-1, x - 20, y, x, y, LINE, linecol, 0, NULL);
          } else {
            storeobject(-1, x, y, x + 20, y, LINE, linecol, 0, NULL);
          }
        }

        if(draw) {
          save = xctx->draw_window; xctx->draw_window = 1;
          drawrect(PINLAYER, NOW, x - 2.5, y - 2.5, x + 2.5, y + 2.5, 0.0, 0, -1, -1);
          filledrect(PINLAYER,NOW, x - 2.5, y - 2.5, x + 2.5, y + 2.5, 1, -1, -1);
          if(!noline) {
            if(flip) {
              drawline(linecol, NOW, x -20, y, x, y, 0.0, 0, NULL);
            } else {
              drawline(linecol, NOW, x, y, x + 20, y, 0.0, 0, NULL);
            }
          }
          xctx->draw_window = save;
        }
        /* issue 2046: the pin is an edit as any other. The sheet was left unmarked: no `*`, no
         * autosave file, and a close asked nothing and the pin was gone. */
        set_modify(1);
      } else if(argc == 3 && !strcmp(argv[2], "-place")) {
        /* Interactive, MODELESS placement driven by the Add-Pin dialog (addpin:: in
         * xschem.tcl): the dialog re-issues this command on every Name/Direction change so
         * the cursor preview tracks what the user typed. To keep undo clean across those
         * per-keystroke re-arms (cadence_pin_name_text.md item #3): push ONE baseline at the
         * first arm of a gesture (xctx->sympin_preview marks it active); each subsequent
         * re-arm drops the previous, undropped preview pin with NO undo, so the single
         * baseline is exactly what a later undo rolls back to. The drop (move_objects END,
         * START_SYMPIN -> no push) keeps that baseline; abort_operation removes an undropped
         * preview undo-free. The pin rect + its owned name view are both selected so they
         * translate together with the cursor. */
        const char *nm = tclgetvar("pin_new_name");
        const char *dr = tclgetvar("pin_new_dir");
        if(!nm || !nm[0]) nm = "XXX";
        if(!dr || !dr[0]) dr = "inout";
        /* issue 0243 F1 -- see leave_wire_draw_for(). In a symbol view the modal draw this
         * collides with is the graphic LINE (`l`/`L`), which the same helper covers. */
        leave_wire_draw_for("Add Pin");
        leave_shape_draw_for("Add Pin");   /* issue 0269 -- phase 3, the SHAPE twin: see leave_shape_draw_for() (callback.c) */
        /* issue 0265 -- a pending PASTE is the third modal gesture this arm can land on, and this
         * is one of the three arms that carry NO leave_placement_for(): they handle a previous
         * PLACEMENT themselves, with the undo-clean per-keystroke re-arm dance below, because the
         * form is modeless and re-issues `-place` on every character typed. That dance is scoped
         * to sympin_preview and knows nothing about STARTMERGE, so the unselect_all(1) further
         * down dropped the merge bit with no delete() and left the paste committed. The gate is
         * the right tool here and the re-arm dance is not: a merge is a DIFFERENT gesture (it has
         * its own undo baseline, taken by merge_file()), not a re-issue of this one, so it must be
         * torn down with its own delete(1)+push_undo rather than folded into this arm's single
         * baseline. Placed before the re-arm block so the paste dies before this gesture's undo
         * bookkeeping starts, exactly as it is placed before push_undo() in merge_file(). */
        leave_merge_for("Add Pin");
        /* this arms a symbol PIN preview, never a net-label: clear wirelabel_preview so a
         * still-live Add-Wire-Label preview (both modeless forms open) cannot leak its
         * drop-on-copper gate onto this pin's drop (add_wire_label.md invariant). */
        xctx->wirelabel_preview = 0;
        /* A live preview ALWAYS has START_SYMPIN set; require it so a STALE sympin_preview
         * (the modeless form stayed open while a file load / clear / unselect reset ui_state
         * out from under it) is not mistaken for an armed preview -> we must still push a
         * fresh baseline, else the placed pin would have no undo entry. */
        if(xctx->sympin_preview && (xctx->ui_state & START_SYMPIN)) {
          /* re-arm: discard the previous preview pin WITHOUT pushing undo */
          if(xctx->ui_state & STARTMOVE) {
            int save = xctx->modified;
            move_objects(ABORT,0,0,0);
            /* ISSUE 0241, same narrowing as abort_placement_preview(): delete() is
             * SELECTION-scoped, so drop the PREVIOUS PREVIEW by its stamped identity and not
             * whatever is selected right now. This is the 0241 door with no cancel key in it
             * at all -- the form is MODELESS and re-issues `-place` on every keystroke, so
             * before the narrowing a Ctrl+A followed by typing one more character in the Name
             * field wiped the drawing (measured: 2 wires + 1 instance -> 0 wires, with only
             * the freshly armed preview left standing). */
            if(select_placement_preview() > 0) {
              /* issue 1977: while the form's own step is the only thing that happened to the undo
               * list, the sheet under the preview is what it was before the form, so taking the
               * old preview away declares nothing (no autosave file beside a clean sheet) */
              int held = undo_gesture_holds(GEST_UNDO_PLACE);
              if(held) xctx->modify_hold++;
              delete(0 /* to_push_undo: no, keep the single baseline */);
              if(held) xctx->modify_hold--; else set_modify(save);
            }
          }
          xctx->ui_state &= ~START_SYMPIN;
          /* ISSUE 0242: sympin_preview and START_SYMPIN are ONE fact ("a placement preview is
           * live"), so they must move together. This clear is the re-arm half; the set moved to
           * the success path below, next to `ui_state |= START_SYMPIN`. Before that, the flag was
           * raised BEFORE the preview existed and stayed raised across the whole arm, so
           * `sympin_preview && !START_SYMPIN` -- the exact desync signature this issue is about --
           * was ALSO the normal state in the middle of every arm and every keystroke re-arm. That
           * made the invariant unassertable: place_symbol() runs tclevals (abs_sym_path /
           * is_xschem_file / tcl_hook2) that re-enter xschem(), so a tripwire on it fired on
           * healthy arms. Narrowing the window to zero is what lets
           * check_placement_preview_invariant() (callback.c) be believed.
           * The undo contract is untouched: which branch we are in still decides whether a
           * baseline is pushed, and that decision is read BEFORE either flag is written. */
          xctx->sympin_preview = 0;
        } else {
          undo_gesture_note(GEST_UNDO_PLACE); /* issue 1977: a pin given up takes this step back */
          xctx->push_undo();        /* one undo baseline (no preview pin) per gesture */
        }
        unselect_all(1);
        create_pin(x, y, nm, dr, SELECTED);
        xctx->need_reb_sel_arr=1;
        rebuild_selected_array();
        move_objects(START,0,0,0);
        /* issue 0241. Two objects here, not one: create_pin stores the PINLAYER rect AND its
         * owned name-view text, both SELECTED. Stamping the selection takes both. */
        stamp_placement_preview();
        xctx->ui_state |= START_SYMPIN;
        xctx->sympin_preview = 1;   /* issue 0242: raised WITH the bit, once the preview exists */
      } else {
        /* no args: open the Add-pin dialog (Name + Direction); its Place button
         * re-invokes this command as `add_symbol_pin -place`. */
        tcleval("addpin::open");
      }
      Tcl_ResetResult(interp);
    }

    /* add_sch_pin -place
     *   Schematic-editor Add-Pin: place an ipin/opin/iopin INSTANCE (the schematic twin of
     *   add_symbol_pin, which places a symbol PINLAYER rect). Driven by the SAME modeless
     *   addpin:: dialog (view-aware: it picks this verb when editing a schematic). Reads
     *   ::pin_new_name / ::pin_new_dir and arms a cursor preview, reusing the sympin_preview +
     *   START_SYMPIN undo-clean re-arm dance so per-keystroke re-issues stay under ONE undo
     *   baseline. Refused in a symbol view (a schematic pin is an instance).
     *   See doc/claude/specs/schematic_add_pin.md. */
    else if(!strcmp(argv[1], "add_sch_pin"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(scheduler_readonly_reject(interp, "add_sch_pin")) return TCL_ERROR;
      if(editing_symbol_view()) { Tcl_ResetResult(interp); return TCL_OK; }
      if(argc == 3 && !strcmp(argv[2], "-place")) {
        const char *nm = tclgetvar("pin_new_name");
        const char *dr = tclgetvar("pin_new_dir");
        leave_wire_draw_for("Add Pin");   /* issue 0243 F1 -- see leave_wire_draw_for() */
        leave_shape_draw_for("Add Pin");   /* issue 0269 -- phase 3, the SHAPE twin: see leave_shape_draw_for() (callback.c) */
        leave_merge_for("Add Pin");       /* issue 0265 -- see the add_symbol_pin twin above for
                                           * why the gate, and not the re-arm dance below, is what
                                           * a pending merge needs */
        if(!nm || !nm[0]) nm = "XXX";
        if(!dr || !dr[0]) dr = "inout";
        /* arming a schematic PIN preview, never a net-label: clear wirelabel_preview so a
         * still-live Add-Wire-Label preview cannot leak its drop-on-copper gate onto this
         * pin's drop (add_wire_label.md invariant). */
        xctx->wirelabel_preview = 0;
        if(xctx->sympin_preview && (xctx->ui_state & START_SYMPIN)) {
          /* re-arm: discard the previous preview instance WITHOUT pushing undo */
          if(xctx->ui_state & STARTMOVE) {
            int save = xctx->modified;
            move_objects(ABORT,0,0,0);
            /* ISSUE 0241, same narrowing as abort_placement_preview(): delete() is
             * SELECTION-scoped, so drop the PREVIOUS PREVIEW by its stamped identity and not
             * whatever is selected right now. This is the 0241 door with no cancel key in it
             * at all -- the form is MODELESS and re-issues `-place` on every keystroke, so
             * before the narrowing a Ctrl+A followed by typing one more character in the Name
             * field wiped the drawing (measured: 2 wires + 1 instance -> 0 wires, with only
             * the freshly armed preview left standing). */
            if(select_placement_preview() > 0) {
              /* issue 1977: while the form's own step is the only thing that happened to the undo
               * list, the sheet under the preview is what it was before the form, so taking the
               * old preview away declares nothing (no autosave file beside a clean sheet) */
              int held = undo_gesture_holds(GEST_UNDO_PLACE);
              if(held) xctx->modify_hold++;
              delete(0 /* to_push_undo: no, keep the single baseline */);
              if(held) xctx->modify_hold--; else set_modify(save);
            }
          }
          xctx->ui_state &= ~START_SYMPIN;
          xctx->sympin_preview = 0;   /* issue 0242 -- see the add_symbol_pin arm above */
        } else {
          undo_gesture_note(GEST_UNDO_PLACE); /* issue 1977: given up, this step is taken back */
          xctx->push_undo();        /* one undo baseline per gesture */
        }
        unselect_all(1);
        if(place_sch_pin(nm, dr)) { /* selects the new instance (place_symbol draw&4) */
          xctx->need_reb_sel_arr = 1;
          rebuild_selected_array();
          move_objects(START,0,0,0);
          stamp_placement_preview();  /* issue 0241 -- see stamp_placement_preview() in select.c */
          xctx->ui_state |= START_SYMPIN;
          xctx->sympin_preview = 1;   /* issue 0242: raised WITH the bit, once the preview exists */
        } else {
          /* Pin symbol unresolvable (e.g. a misconfigured library path with no ipin.sym):
           * place_symbol placed and selected NOTHING, so do NOT arm a phantom preview.
           * Clear sympin_preview so this leaked flag cannot later make an UNRELATED
           * add_graph/add_image abort drop its own undo baseline (callback.c:237). Unlike the
           * mirrored add_symbol_pin, whose create_pin always stores a rect, place_symbol can
           * fail -- so this guard is required here. START_SYMPIN was already cleared (re-arm)
           * or never set (fresh arm); a fresh arm's one push_undo is left as a no-op undo. */
          xctx->sympin_preview = 0;
          clear_placement_preview();  /* issue 0241: nothing was placed, so nothing to name */
        }
      }
      Tcl_ResetResult(interp);
    }

    /* add_wire_label [-place | -drop [x y]]
     *   Cadence-style Add Wire Label (doc/claude/specs/add_wire_label.md). Places lab_pin
     *   net-label INSTANCES (lab=<name>) under the SAME modeless addlabel:: dialog / sympin
     *   preview machinery as add_sch_pin, PLUS a "must land on copper" drop constraint.
     *     (bare)      -> open the form (addlabel::open).
     *     -place      -> read ::label_new_name and arm a cursor preview (reusing the sympin
     *                    undo-clean re-arm dance; sets wirelabel_preview so the gate applies).
     *     -drop [x y] -> reposition the preview to (x,y) (snapped; current snap if omitted) then
     *                    run the shared drop gate wire_label_try_commit(); result 1/0 = committed
     *                    /refused. GUI drops go through the button path, which runs the same gate;
     *                    -drop is the headless seam (tests) and a scriptable commit. */
    else if(!strcmp(argv[1], "add_wire_label"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(scheduler_readonly_reject(interp, "add_wire_label")) return TCL_ERROR;
      /* Net labels are schematic instances; a .sym view forbids instances (place_symbol fails).
       * Short-circuit like add_sch_pin (scheduler.c ~425) BEFORE the -place body so a form left
       * open over a symbol view does not push a no-op undo baseline + wipe the selection on every
       * keystroke (add_wire_label.md). Also declines the bare form-open there. */
      if(editing_symbol_view()) { Tcl_ResetResult(interp); return TCL_OK; }
      /* issue 0240: `l` pressed WITHOUT first leaving wire-draw mode armed two modal placement
       * gestures at once -- and with STARTWIRE live every click feeds the wire, so the label
       * could never be dropped (callback.c:2872 is tested before :2927) and one ESC then left
       * the preview orphaned. Entering Add-Wire-Label abandons the in-progress wire/line first
       * (user-ratified; nothing is committed, no undo baseline is burnt). Placed here so the
       * keyboard, the menu accelerator and a scripted `xschem add_wire_label` all pass through
       * it -- `l` is Tcl-backed, so dispatch_input_action() cannot gate it (callback.c:5249).
       * NOT applied to -drop: that is the pure commit seam, and by then the wire is long gone. */
      if(!(argc >= 3 && !strcmp(argv[2], "-drop"))) leave_wire_draw_for("Add Wire Label");
      if(!(argc >= 3 && !strcmp(argv[2], "-drop"))) leave_shape_draw_for("Add Wire Label");   /* issue 0269 -- phase 3, the SHAPE twin: see leave_shape_draw_for() (callback.c) */
      if(argc >= 3 && !strcmp(argv[2], "-place")) {
        const char *nm = tclgetvar("label_new_name");
        /* issue 1623: the Add-Wire-Label form's "Vertically justified" box, reaching C the way
         * the Add-Pin form's direction does (`add_sch_pin -place` reads ::pin_new_dir). Absent
         * variable -> NULL -> flag off, which is the right default for a bare scripted call. */
        const char *vj = tclgetvar("label_new_vjust");
        if(!nm) nm = "";
        /* issue 0265 -- see the add_symbol_pin arm above. Inside the `-place` branch, not beside
         * the wire gate on the line above: that one deliberately also covers the bare form-open
         * (`xschem add_wire_label` with no args), and opening a dialog arms nothing, so it has no
         * claim on a pending paste under the "whatever you just pressed is what you meant" rule.
         * -drop is a pure commit seam and is excluded by the same branch test. */
        leave_merge_for("Add Wire Label");
        if(xctx->sympin_preview && (xctx->ui_state & START_SYMPIN)) {
          /* re-arm: discard the previous preview instance WITHOUT pushing undo */
          if(xctx->ui_state & STARTMOVE) {
            int save = xctx->modified;
            move_objects(ABORT,0,0,0);
            /* ISSUE 0241, same narrowing as abort_placement_preview(): delete() is
             * SELECTION-scoped, so drop the PREVIOUS PREVIEW by its stamped identity and not
             * whatever is selected right now. This is the 0241 door with no cancel key in it
             * at all -- the form is MODELESS and re-issues `-place` on every keystroke, so
             * before the narrowing a Ctrl+A followed by typing one more character in the Name
             * field wiped the drawing (measured: 2 wires + 1 instance -> 0 wires, with only
             * the freshly armed preview left standing). */
            if(select_placement_preview() > 0) {
              /* issue 1977: while the form's own step is the only thing that happened to the undo
               * list, the sheet under the preview is what it was before the form, so taking the
               * old preview away declares nothing (no autosave file beside a clean sheet) */
              int held = undo_gesture_holds(GEST_UNDO_PLACE);
              if(held) xctx->modify_hold++;
              delete(0 /* to_push_undo: no, keep the single baseline */);
              if(held) xctx->modify_hold--; else set_modify(save);
            }
          }
          xctx->ui_state &= ~START_SYMPIN;
          xctx->sympin_preview = 0;   /* issue 0242 -- see the add_symbol_pin arm above */
        } else {
          undo_gesture_note(GEST_UNDO_PLACE); /* issue 1977: given up, this step is taken back */
          xctx->push_undo();        /* one undo baseline per gesture */
        }
        xctx->wirelabel_preview = 1;  /* mark this preview as a constrained net-label */
        unselect_all(1);
        if(place_wire_label(nm, vj && !strboolcmp(vj, "true"))) {
          xctx->need_reb_sel_arr = 1;
          rebuild_selected_array();
          move_objects(START,0,0,0);
          /* seed x2/y2 = anchor so the first `-drop`/RUBBER reposition (a different snap) passes
           * move_objects(RUBBER)'s no-motion guard (mirror of the move_objects headless seam). */
          xctx->x2 = xctx->x1; xctx->y2 = xctx->y1;
          stamp_placement_preview();  /* issue 0241 -- see stamp_placement_preview() in select.c */
          xctx->ui_state |= START_SYMPIN;
          xctx->sympin_preview = 1;   /* issue 0242: raised WITH the bit, once the preview exists */
        } else {
          /* lab_pin.sym unresolvable, or a .sym view forbids instances: nothing was placed, so do
           * NOT arm a phantom preview (mirror of the add_sch_pin guard, callback.c:237). */
          xctx->sympin_preview = 0;
          xctx->wirelabel_preview = 0;
          clear_placement_preview();  /* issue 0241: nothing was placed, so nothing to name */
        }
        Tcl_ResetResult(interp);
      }
      else if(argc >= 3 && !strcmp(argv[2], "-drop")) {
        if(argc > 4) {              /* reposition the preview to the requested snap point */
          xctx->mousex_snap = atof(argv[3]);
          xctx->mousey_snap = atof(argv[4]);
          if(xctx->ui_state & STARTMOVE) move_objects(RUBBER,0,0,0);
        }
        Tcl_SetResult(interp, wire_label_try_commit() ? "1" : "0", TCL_STATIC);
      }
      else {
        tcleval("addlabel::open");
        Tcl_ResetResult(interp);
      }
    }

    /* add_graph
     *   Start a GUI placement of a graph object */
    else if(!strcmp(argv[1], "add_graph"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(scheduler_readonly_reject(interp, "add_graph")) return TCL_ERROR;
      /* phase 2 -- see leave_wire_draw_for(). Graphs > Add graph is one of the arms with NO way
       * back: there is no form to re-trigger, so before the gate ESC was the only exit from the
       * jam and it threw the graph away (issue 0247). */
      leave_wire_draw_for("Add graph");
      leave_shape_draw_for("Add graph");   /* issue 0269 -- phase 3, the SHAPE twin: see leave_shape_draw_for() (callback.c) */
      /* issue 0242 -- see leave_placement_for(). The OTHER modal gesture this arm can land on
       * top of. Load-bearing beyond the orphan: this branch re-sets START_SYMPIN below, so a
       * leaked sympin_preview would still be 1 when the graph is later ESC-ed, and
       * abort_placement_preview()'s `(sympin_preview && START_SYMPIN) ? delete(0) : delete(1)`
       * discriminator would then read TRUE for the GRAPH and remove it with no undo baseline of
       * its own. Tearing the preview down here makes the premise that discriminator documents
       * ("a live preview always has START_SYMPIN set") true for this path instead of merely
       * assumed -- so an aborted graph regains its undo snapshot. */
      leave_placement_for("Add graph");
      /* issue 0265 -- and a pending PASTE. The unselect_all(1) on the next line is precisely the
       * wholesale `ui_state = 0` that dropped STARTMERGE with no delete(), so the merged objects
       * stayed committed in the drawing (measured: merge, add_graph -> ui 296 -> 16424, merged
       * wire kept). Always after the placement gate: shared xctx->preview_sel. */
      leave_merge_for("Add graph");
      unselect_all(1);
      /* ISSUE 1977 (second pass) -- A GRAPH IN HAND TAKES ITS UNDO STEP WHEN IT STARTS, AS A SYMBOL
       * DOES. It took none: the move END that puts it down takes none for a placement ("already
       * done before", move.c), so a graph put down had no step at all (`u` did not take it away),
       * and one given up got its only step from the teardown's delete, a step that held the graph
       * (`u` after Escape put it on the sheet). Now: the step is taken here, before the graph is
       * made, and noted; put down, it is the graph's step; given up, the teardown takes it back
       * (abort_placement_preview(), callback.c). placement_creates() says what the placement
       * made, as for a symbol (issue 1956). */
      undo_gesture_note(GEST_UNDO_PLACE);
      xctx->push_undo();
      placement_creates();
      xctx->graph_lastsel = xctx->rects[GRIDLAYER];
      storeobject(-1, xctx->mousex_snap-400, xctx->mousey_snap-200, xctx->mousex_snap+400, xctx->mousey_snap+200,
                  xRECT, GRIDLAYER, SELECTED,
          "flags=graph\n"
          "y1=0\n"
          "y2=2\n"
          "ypos1=0\n"
          "ypos2=2\n"
          "divy=5\n"
          "subdivy=1\n"
          "unity=1\n"
          "x1=0\n"
          "x2=10e-6\n"
          "divx=5\n"
          "subdivx=1\n"
          "xlabmag=1.0\n"
          "ylabmag=1.0\n"
          "legendmag=1.0\n"
          "node=\"\"\n"
          "color=\"\"\n"
          "dataset=-1\n"
          "unitx=1\n"
          "logx=0\n"
          "logy=0\n"
        );
      xctx->need_reb_sel_arr=1;
      rebuild_selected_array();
      move_objects(START,0,0,0);
      stamp_placement_preview();  /* issue 0241 -- see stamp_placement_preview() in select.c */
      xctx->ui_state |= START_SYMPIN;
      Tcl_ResetResult(interp);
    }

    /* add_image
     *   Ask user to choose a png/jpg file and start a GUI placement of the image */
    else if(!strcmp(argv[1], "add_image"))
    {
      char *f = NULL;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(scheduler_readonly_reject(interp, "add_image")) return TCL_ERROR;
      /* phase 2 -- see leave_wire_draw_for(). Gated HERE, before the file chooser, and not inside
       * the `if(tclresult()[0])` arm below: `unselect_all(1)` on the next line already ends the
       * user's previous state, and place_symbol (0243 F1) sets the precedent that the gate fires
       * on the keystroke/menu pick, not on whether the follow-up dialog is confirmed. Cancelling
       * the chooser therefore does NOT bring the wire back -- stated in issue 0247. */
      leave_wire_draw_for("Add image");
      leave_shape_draw_for("Add image");   /* issue 0269 -- phase 3, the SHAPE twin: see leave_shape_draw_for() (callback.c) */
      /* issue 0242 -- see leave_placement_for(). Same siting argument as the wire gate right
       * above: on the pick, before the chooser, because the unselect_all(1) on the next line has
       * already ended the previous state either way. A CANCELLED chooser therefore leaves neither
       * gesture live -- which is the terminal case this issue measured (ui=0 with
       * sympin_preview stuck at 1), so gating before the dialog is what actually fixes it. */
      leave_placement_for("Add image");
      leave_merge_for("Add image");   /* issue 0265 -- same door, same siting argument as the wire
                                       * and placement gates above: on the pick, before the chooser,
                                       * because the unselect_all(1) on the next line has already
                                       * ended the previous state either way */
      unselect_all(1);
      tcleval("tk_getOpenFile -filetypes {{{Images} {.jpg .jpeg .png .svg}} {{All files} *} }");

      if(tclresult()[0]) {
        char *str = NULL;
        my_strdup2(_ALLOC_ID_, &f, tclresult());
        my_mstrcat(_ALLOC_ID_, &str, "flags=image,unscaled\nalpha=0.8\nimage=\"", f, "\"\n", NULL);

        if(strstr(f, ".svg") == f + strlen(f) - 4 ) {
          if(tcleval("info exists svg_to_png")[0] == '1') {
             my_mstrcat(_ALLOC_ID_, &str, "filter=\"", tclgetvar("svg_to_png"), "\"\n", NULL);
          }
        }
        /* issue 1977 (second pass): as the graph above -- the image's step is taken here, noted */
        undo_gesture_note(GEST_UNDO_PLACE);
        xctx->push_undo();
        placement_creates();
        storeobject(-1, xctx->mousex_snap-100, xctx->mousey_snap-100, xctx->mousex_snap+100, xctx->mousey_snap+100,
                    xRECT, GRIDLAYER, SELECTED, str);

        my_free(_ALLOC_ID_, &str);
        xctx->need_reb_sel_arr=1;
        rebuild_selected_array();
        move_objects(START,0,0,0);
        stamp_placement_preview();  /* issue 0241 -- see stamp_placement_preview() in select.c */
        xctx->ui_state |= START_SYMPIN;
      }
      if(f) my_free(_ALLOC_ID_, &f);
      Tcl_ResetResult(interp);
    }

    /* add_pin_stubs [-prefix <s>] [-suffix <s>] [-inst-prefix]
     *   For the current selection (individual pins, else whole instances' unconnected pins),
     *   draw a wire stub out of each pin + a lab_pin net-label at the far end. The net name is
     *   [instname_ if -inst-prefix][-prefix]<pinname>[-suffix]. One undo. B5,
     *   doc/claude/specs/wire_stub_netlabel.md §4.
     * Routes through the single mutation boundary (Refactor B atom 25, run_core above): the readonly
     * gate, the -prefix/-suffix/-inst-prefix flag parse, the add_pin_stubs() effect (core owns its
     * undo+draw) and the ONE `xschem add_pin_stubs [flags]` log site (via core_log_action, LOGGED
     * UNCONDITIONALLY on success -- option (c) no-op-still-logs) all live in perform_action/run_core.
     * The old inline flag-parse + `if(added>0) log_action_argv` gate + the count Tcl_SetResult are GONE
     * (the boundary owns the log; NO caller consumed the count). The SPACE key (act_add_pin_stubs,
     * callback.c) stays RAW below the boundary -- it needs the C-fn int return for its pan-on-decline
     * dual-use and never reaches this branch, so no double-log. */
    else if(!strcmp(argv[1], "add_pin_stubs"))
      return perform_action("add_pin_stubs", argc, argv);

    /* align
     *   Align currently selected objects to current snap setting */
    else if(!strcmp(argv[1], "align"))
    {
      /* Route through the single mutation boundary (Refactor B atom 2, run_core above):
       * ONE readonly gate + the push_undo/round_schematic_to_grid/maintain/draw effect +
       * the ONE `xschem align` log site all live in perform_action. Tools menu / toolbar /
       * command palette / scripted `xschem align` all reach here; the Alt-U key funnels
       * through the same boundary (callback.c). No scattered readonly/undo/log here. */
      return perform_action("align", argc, argv);
    }

    /* annotate_at <time>
     *   ISSUE 0868 -- annotate node voltages at a REQUESTED time point of the
     *   loaded transient, with no cursor involved. Answers 1 when it annotated
     *   and 0 when there was nothing to annotate against.
     *
     *   ⚠ THIS IS THE C HALF ONLY, AND IT TAKES A NUMBER. Which cursor supplies
     *   that number is the user's rule -- "if there is only one cursor in the
     *   waveform viewer's active tab, use that. If A and B are there, then use
     *   cursor-A" -- and it lives in cadence::_annot_tran_cursor
     *   (utils/annot_mode.tcl), because it has to ask the waveform viewer's
     *   ACTIVE TAB, which is Tk state. Both of the user's entry points (the
     *   ASE-L `Results > Annotate > Transient Node Voltages (at cursor)` item
     *   and the `Alt-Shift-6` chord) go through cadence::annot_tran, which
     *   resolves the cursor, calls this, arms ANNOT_SHOW_TRAN and mints the one
     *   sentence (RULING D5-4).
     *
     *   ⚠ IT DOES NOT MOVE EITHER CURSOR. Reading a value at a time must not
     *   drag the user's cursor B under their pointer; row V6 of
     *   tests/headless/test_op_annot.tcl is the only guard on that.
     *
     *   ⚠ THE set_modify(-2) IS NOT OPTIONAL (guard G10). `@spice_get_voltage`
     *   on every lab_pin / ipin / opin / vdd / probe text is a FLOATER, and
     *   floaters render out of a cache that only this call refreshes -- both
     *   `xschem set cursor2_x` arms carry it for the same reason. Without it the
     *   published number is correct and the SHEET keeps painting the previous
     *   one until something else dirties the cache, which is the invariant-I3
     *   breach that got S9 attempt 1 reverted. Row V10 measures the FIRST frame
     *   after this verb, with no redraw in between. */
    else if(!strcmp(argv[1], "annotate_at"))
    {
      int floaters, rc;
      double t;
      char *endp;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 3) {
        Tcl_SetResult(interp, "xschem annotate_at <time>: missing time point", TCL_STATIC);
        return TCL_ERROR;
      }
      /* ISSUE 0870 -- AN UNPARSEABLE TIME USED TO PUBLISH A FABRICATED NUMBER AND REPORT
       * SUCCESS. atof_spice() answers 0.0 for anything it cannot read, and this arm called it
       * with nothing between the argument-PRESENCE check above and the publish below. So a typo
       * became a well-formed request for t = 0, which every transient satisfies: the t = 0
       * sample went onto the schematic and the verb answered 1. Driven before the fix, with a
       * four-point transient attached: `annotate_at abc` gave rc 1 and `xschem raw annot` went
       * from `2 3e-09 0` to `0 0 0`, i.e. a measurement the simulator never produced, on the one
       * surface whose whole purpose is to be read off a schematic. The spec files it under
       * ruling D5-1 for that reason, not as a cosmetic defect.
       *
       * ⚠ THE PREDICATE IS "A NUMBER BEGINS THE TOKEN", NEVER "THE WHOLE TOKEN IS A NUMBER",
       * and that is the difference between a fix and a regression. atof_spice() exists to read
       * SPICE suffixes: `annotate_at 1ns` resolves to 1e-09 and must go on doing so. The house
       * helper move_objects_slot_is_number() in this same file demands `*endp == '\0'` and would
       * refuse `1ns` -- do NOT copy it here. So strtod() is used only to ask whether it consumed
       * anything at all, and its VALUE is discarded; the value that gets validated and published
       * is atof_spice()'s, because that is the one the schematic will show.
       *
       * ⚠ NaN AND Inf NEED THE SECOND CLAUSE, and they are a different failure from `abc`: they
       * PARSE, so strtod consumes them and they used to reach annot_x verbatim and publish the
       * clamped endpoint sample. A guard that only asked "did strtod consume anything" lets both
       * through. IS_FINITE_DBL is xschem.h's one spelling of the predicate, moved there from
       * draw.c's graph-marker parser rather than written a second time here.
       *
       * NOT FIXED, and carried on the issue rather than silently narrowed: `3xyz` still means
       * 3e6 and `3zzz` still means 3.0, because atof_spice's suffix scanner tolerates trailing
       * letters. That is pre-existing SPICE-ish leniency and tightening it would be a
       * user-visible choice, not a defect fix.
       *
       * The two shipped GUI doors need no new wording: cadence::annot_tran (utils/annot_mode.tcl)
       * wraps this verb in a catch and turns a raise into its existing `nodata` refusal, whose
       * sentence is already ratified and already in the V-section goldens.
       * Fenced by row V76 of tests/headless/test_op_annot.tcl.
       * See doc/claude/issues/0870-*.md */
      endp = NULL;
      (void)strtod(argv[2], &endp);
      t = atof_spice(argv[2]);
      if(endp == argv[2] || !IS_FINITE_DBL(t)) {
        Tcl_ResetResult(interp);
        Tcl_AppendResult(interp, "xschem annotate_at <time>: not a time point: ", argv[2], NULL);
        return TCL_ERROR;
      }
      floaters = there_are_floaters();
      rc = backannotate_at_time(t);
      if(rc && floaters) set_modify(-2); /* refresh floater caches: see guard G10 above */
      Tcl_SetResult(interp, rc ? "1" : "0", TCL_STATIC);
    }

    /* annotate_op [raw_file] [level] [sim_type]
     *   Annotate operating point data into current schematic.
     *   use <schematic name>.raw or use supplied argument as raw file to open
     *   look for operating point data and annotate voltages/currents into schematic.
     *   The optional 'level' integer specifies the hierarchy level the raw file refers to.
     *   This is necessary if annotate_op is called from a sub schematic at a hierarchy
     *   level > 0 but simulation was done at top level (hierarchy 0, for example)
     *   The sim_type optional parameter (specify also file name and level in this case) sets the 
     *   simulation to look for (instead of default op, dc, tran fallbacks)
     */
    else if(!strcmp(argv[1], "annotate_op"))
    {
      int level = -1;
      int res = 0;
      char sim_type[256] = "";
      char f[PATH_MAX + 100];
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}

      if(argc > 4) {
        my_snprintf(sim_type, S(sim_type),"%s", argv[4]);
      }

      if(argc > 3) {
        level = atoi(argv[3]);
        if(level < 0 || level > xctx->currsch) {
          level = -1;
        }
      }
      /* the file name is resolved BEFORE the D5 refusal below, because the
       * refusal asks the FILE what it is, not just the caller (RULING D5-6).
       *
       * ⚠ WHAT THIS LINE GUARANTEES, AND WHAT IT DOES NOT (issue 0812).
       * An earlier version of this comment said the splice hazard was closed
       * because the `~/` expansion had been moved out of
       *   my_snprintf(f, S(f), "regsub {^~/} {%s} {%s/}", argv[2], home_dir);
       *   tcleval(f);
       * into C. That was TRUE OF THIS LINE and FALSE OF THE PATH: the `f` it
       * produces was handed, a few lines below, to extra_rawfile() (save.c),
       * which resolved it by building the Tcl script `subst { <f> }` and
       * evaluating it -- so a filename containing `}` still closed a brace
       * group and still EXECUTED. Closed one frame up, open one frame down;
       * that comment is why the defect survived review. It is not the only
       * frame that had to change, and this note should not be read as a claim
       * about any frame but its own.
       *
       * GUARANTEED NOW, and pinned by named checks rather than by prose:
       *   - the leading `~/` is expanded HERE, in C, by expand_tilde()
       *     (util.c) -- the same transformation the regsub performed, with
       *     nothing to escape from;
       *   - extra_rawfile() resolves what it receives with
       *     resolve_rawfile_path() (util.c): a C byte scanner that expands
       *     `$name` / `${name}` / `$ns::name` via Tcl_GetVar2Ex and copies
       *     every other byte verbatim. No evaluator, and in particular NOT
       *     `subst` under any flag combination -- the first attempt at this
       *     fix used `subst -nobackslashes -nocommands` and was refuted by
       *     `$a([exec touch X])`, whose command substitution runs inside the
       *     variable's ARRAY INDEX;
       *   - so `xschem annotate_op <file>` and `xschem annotate_op` with NO
       *     ARGUMENT (the shipped menu entry, where the path is built from
       *     netlist_dir and the cell name and nobody typed anything) do not
       *     execute filename content. Checks AINJ1-AINJ4 in
       *     tests/headless/test_op_annot.tcl, INJ1-INJ17 in
       *     tests/headless/test_raw_read_dispatch.tcl.
       *   - the three raw read verbs below expand the tilde too, so a `~/`
       *     path handed on from here is expanded TWICE. Harmless by
       *     construction: expand_tilde()'s output already starts with `/`, so
       *     the second pass is the identity.
       * NOT GUARANTEED by anything here: the other Tcl-splicing seams in the
       * tree. The nine `regsub {^~/}` + tcleval() path splices outside the
       * raw-file family (issue 0816) are now CLOSED -- all nine call
       * expand_tilde() -- as are the three sym-path wrappers in src/actions.c
       * (issue 0825) that two of those nine fed, and the Graph dialog's three
       * `.sch` attribute reads in src/xschem.tcl (issues 0821 / 0822). The
       * tclvareval() brace-group splices of file-derived strings (issue 0817)
       * are STILL OPEN -- actions.c launcher, hilight.c's gaw copyvar,
       * token.c sanitize, parselabel.c's modal -- and none of them is
       * addressed by this line. */
      if(argc > 2) {
        expand_tilde(argv[2], f, (int)S(f));
      } else {
        my_snprintf(f, S(f), "%s/%s.raw",  tclgetvar("netlist_dir"), get_cell(xctx->sch[xctx->currsch], 0));
      }

      /* RULING D5-3, enforcement point 2 of 3 -- THE REQUEST ITSELF.
       * `xschem annotate_op <file> <level> vcd` is a request to backannotate a
       * digital database, and it is refused HERE, before anything is loaded or
       * cleared: update_op() below would refuse to publish it anyway
       * (enforcement point 1), but only after the file had been read into the
       * registry, made CURRENT, and drawn -- so the user would get a silently
       * empty annotation plus a registry they did not ask to change. A refusal
       * that arrives after the side effects is not a refusal.
       *
       * TWO questions, not one (RULING D5-6): the optional `sim_type` token
       * when the caller spelled one, and the FILE ITSELF when they did not --
       * and both shipped GUI call sites (src/xschem.tcl `xschem annotate_op
       * $tctx::retval`) pass a filename ALONE, so keying only on the token
       * would mean the menu path is never refused at all. Without the file
       * sniff, Op Annotate pointed at a .vcd wipes ngspice::ngspice_data and
       * deletes the previously loaded OP from the registry on its way to
       * saying nothing.
       *
       * The sentence is minted once in save.c and rendered here (RULING D5-4);
       * it is also the Tcl result, so a script that asked gets an answer rather
       * than the previous command's leftovers. */
      if(raw_type_is_digital(sim_type) || raw_file_is_digital(f)) {
        Tcl_SetResult(interp, (char *)backannot_refuse_digital(f), TCL_VOLATILE);
        return TCL_OK;
      }

      /* ISSUE 0864 -- NO FORCE-SET HERE, AND A READER WHO EXPECTS ONE SHOULD
       * NOT PUT IT BACK. This arm used to open with
       *   tclsetboolvar("live_cursor2_backannotate", 1);
       * i.e. annotating silently re-ticked the shipped "Live annotate probes
       * with 'b' cursor" checkbutton. The user's own words on that:
       * "MUST ONLY HAPPEN WHEN USER REQUESTS IT!!" -- untick the box, press
       * `6`, and the box came back ticked. It existed for one reason (upstream
       * 89d847fb, "not showing data if Live annotation option was not set
       * beforehand"): the switch was ALSO the first term of every render gate,
       * so without it a fresh annotation drew nothing. 0864 removed the switch
       * from those gates in both languages, so the reason is gone with it. An
       * operation the user asked for must never re-enable a behaviour the user
       * turned off. Rows A64-1/A64-3 watch the box across this arm; A64-2
       * slices this arm and requires the variable's name to appear on no code
       * line of it -- the slice strips C comments, which is why this paragraph
       * may name it. */
      /* delete previously loaded OP */
      if(xctx->raw && xctx->raw->rawfile && xctx->raw->allpoints == 1 &&
         (!strcmp(xctx->raw->sim_type, "op") || !strcmp(xctx->raw->sim_type, "dc"))) {
        res = extra_rawfile(3, xctx->raw->rawfile, xctx->raw->sim_type, -1.0, -1.0);
      }
      tcleval("array unset ngspice::ngspice_data");


      /* ISSUE 1657 -- RAW_READ_NAMED_TYPE ON THE TWO CALLS THAT ASK FOR "op".
       * The delete above removes only a CURRENT one-point table. The file's
       * "op" table may be loaded and not current, and when a read that named
       * no type took it from the noise totals (Raw.totals_as_op) the registry
       * would switch to it and the totals would be published where the node
       * voltages belong. This request's own question is the operating point,
       * so it says so, and the registry reads such a table again in place.
       * Nothing else moves: a table that is not so marked is switched to as
       * before (issue 0685's stale answer for a file with no totals is that
       * issue's, and is left as it is). */
      if(sim_type[0]) {
        res = extra_rawfile(1 | RAW_READ_NAMED_TYPE, f, sim_type, -1.0, -1.0);
      } else {
        res = extra_rawfile(1 | RAW_READ_NAMED_TYPE, f, "op", -1.0, -1.0);
        if(res != 1) {
          /* Xyce uses a 1-point DC transfer characteristic for operating point (OP) data */
          res = extra_rawfile(1, f, "dc", -1.0, -1.0);
        }
        /* ISSUE 0856 -- THE TRANSIENT FALLBACK STAYS, AND THE REFUSAL MOVED
         * ONE LEVEL DOWN. See update_op() in save.c.
         *
         * The user ruled 2026-08-26 that a transient must not be annotated,
         * on the stated premise that nothing had been built for it. That
         * premise is incomplete and the measurement is in issue 0856: cursor-
         * driven transient annotation IS built (RULING D4, step S11) and is
         * pinned by 23 rows, T0-T22, of tests/headless/test_op_annot.tcl -- a
         * cursor at 3 ns on a 0..4 V ramp annotates 3 V, correctly. This line
         * is that feature's ATTACH door; deleting it took the whole section
         * down (20 rows red, measured) while the feature itself was untouched.
         *
         * So the transient still ATTACHES here, and update_op() below refuses
         * to publish its point 0 as an operating point. Resting state on a
         * freshly attached transient is now annot_p == -1 -- nothing shown --
         * instead of t=0 wearing the label "operating point", which is the
         * thing the user actually reported. Move a cursor and the real values
         * at that time appear, exactly as before. */
        if(res != 1) {
          res = extra_rawfile(1, f, "tran", -1.0, -1.0);
        }
      }
      if(res == 1) {
        if(level >= 0) {
          xctx->raw->level = level;
          my_strdup2(_ALLOC_ID_, &xctx->raw->schname, xctx->sch[level]);
        }
        update_op();
        draw();
      }
    }

    /* arc [x y r a b layer prop]
     *   if arguments are given (center x and y, radius r, start angle a, end angle b, layer number)
     *   place specified arc, otherwise start a GUI placement of an arc.
     *   For GUI placement user should click 3 unaligned points to define the arc */
    /* arc_id layer index
     *   session-stable id of the arc at (layer, index), or -1 if out of range.
     *   Shared graphical id space; resolve back with `xschem arc_index id` */
    else if(!strcmp(argv[1], "arc_id"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 3) {
        int c = atoi(argv[2]), n = atoi(argv[3]);
        if(c >= 0 && c < cadlayers && n >= 0 && n < xctx->arcs[c]) {
          char s[30];
          my_snprintf(s, S(s), "%u", xctx->arc[c][n].id);
          Tcl_SetResult(interp, s, TCL_VOLATILE);
        } else {
          Tcl_SetResult(interp, "-1", TCL_STATIC);
        }
      }
    }
    /* arc_index id
     *   current "{layer index}" of the arc with that id, or -1 if none */
    else if(!strcmp(argv[1], "arc_index"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        unsigned int id = (unsigned int)strtoul(argv[2], NULL, 10);
        int layer, idx = gfx_index_from_id(ARC, id, &layer);
        if(idx < 0) {
          Tcl_SetResult(interp, "-1", TCL_STATIC);
        } else {
          char s[40];
          my_snprintf(s, S(s), "%d %d", layer, idx);
          Tcl_SetResult(interp, s, TCL_VOLATILE);
        }
      }
    }
    else if(!strcmp(argv[1], "arc"))
    {
      const char *prop = NULL;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(scheduler_readonly_reject(interp, "arc")) return TCL_ERROR;
      if(argc > 8) {
        prop = argv[8];
      }
      if(argc > 7) {
        double x = atof(argv[2]);
        double y = atof(argv[3]);
        double r = atof(argv[4]);
        double a = atof(argv[5]);
        double b = atof(argv[6]);
        int layer = atoi(argv[7]);

        if(layer >= 0 && layer < cadlayers) {
          xctx->push_undo(); /* issue 0127: checkpoint like interactive new_arc; only when actually storing */
          store_arc(-1, x, y, r, a, b, layer, 0, prop);
          set_modify(1);
          Tcl_SetResult(interp, "1", TCL_STATIC);
        } else {
          Tcl_SetResult(interp, "0", TCL_STATIC);
        }
      } else {
        /* ARM branch only -- the coordinate form above commits an arc outright and is a replay
         * seam. phase 1, see leave_wire_draw_for(). */
        leave_wire_draw_for("Arc");
        leave_shape_draw_for("Arc");   /* issue 0269 -- phase 3, all four gates at every shape arm: see the ctx-menu Rectangle pick (callback.c) */
        leave_placement_for("Arc");
        leave_merge_for("Arc");
        xctx->ui_state |= MENUSTART;
        xctx->ui_state2 = MENUSTARTARC;
        Tcl_SetResult(interp, "1", TCL_STATIC);
      }
    }

    /* attach_labels [interactive]
     *   Attach net labels to selected component(s) instance(s)
     *   Optional integer 'interactive' (default: 0) is passed to attach_labels_to_inst().
     *   setting interactive=2 will place lab_show.sym labels on unconnected instance pins */
    else if(!strcmp(argv[1], "attach_labels"))
    {
      /* Route through the single mutation boundary (Refactor B atom 11, run_core above):
       * the readonly gate (scheduler_readonly_reject) + the effect (attach_labels_to_inst,
       * reading `interactive` from argv[2]) + the ONE `xschem attach_labels [interactive]`
       * log site (core_log_action PRESERVES the 0/1/2 value -- byte-identical to the old
       * log_action_argv for the canonical integer arg the UI emits, and strictly MORE
       * faithful for a non-canonical token) all live in perform_action, dropping this branch's
       * own `!xctx` guard (the boundary owns it) and its inline effect + self-log. The
       * Symbol menu (hand-written `-command "xschem attach_labels"`, interactive=0) and the
       * command palette reach here. The boundary ADDS a readonly gate this branch never had
       * (a scattered 0041/0051 close): attach_labels always mutates -- every form (0/1/2)
       * places label instances, none is a read-only-safe query -- so the all-or-nothing gate
       * cannot over-reject (contrast check_unique_names, §30). The Shift+H key runs the
       * interactive-DIALOG variant attach_labels_to_inst(1) via its registered action
       * (csv-nolog, NON-equivalent) and stays OFF the boundary; the netlisting sub-step
       * show_unconnected_pins() calls attach_labels_to_inst(2) raw and stays BELOW it. */
      return perform_action("attach_labels", argc, argv);
    }
    else { *cmd_found = 0;}
  return TCL_OK;
}

/* `xschem b...` commands, moved verbatim from the xschem() dispatcher
 * (dispatcher decomposition batch 1). Sets *cmd_found = 0 when argv[1]
 * matches no command in this group; early returns propagate unchanged. */
static int xschem_cmds_b(Tcl_Interp *interp, int argc, const char *argv[], int *cmd_found)
{
    /* bbox begin|end
     *   Start/end bounding box calculation: parameter is either 'begin' or 'end' */
    if(!strcmp(argv[1], "bbox"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        if(!strcmp(argv[2], "end")) {
          bbox(END , 0.0 , 0.0 , 0.0 , 0.0);
        } else if(!strcmp(argv[2], "start")) {
          bbox(START,0.0, 0.0, 0.0, 0.0);
        } else if(!strcmp(argv[2], "set")) {
          bbox(SET,0.0, 0.0, 0.0, 0.0);
        } else if(argc > 6 && !strcmp(argv[2], "add")) {
          bbox(ADD, atof(argv[3]),  atof(argv[4]), atof(argv[5]), atof(argv[6]));
        }
      }
      Tcl_ResetResult(interp);
    }

    /* break_wires [remove]
     *   Break wires at selected instance pins
     *   if '1' is given as 'remove' parameter broken wires that are
     *   all inside selected instances will be deleted */
    else if(!strcmp(argv[1], "break_wires"))
    {
      /* Route through the single mutation boundary (Refactor B atom 9, run_core above):
       * the readonly gate (scheduler_readonly_reject) + the remove-FLAG effect
       * (break_wires_at_pins, which owns its OWN push_undo/draw/set_modify) + the ONE
       * `xschem break_wires [1]` log site (core_log_action canonicalizes the flag) all
       * live in perform_action. The Tools/Edit menu, the toolbar, the command palette
       * and scripted `xschem break_wires [1]` all reach here; the '!'/Ctrl-'!' keys
       * reach the same boundary from callback.c. No inline readonly/effect/log here.
       * This is the FIRST non-transform verb migrated (audit §29): the arg is a FLAG,
       * not a pivot, and there is no mid-gesture split. */
      return perform_action("break_wires", argc, argv);
    }

    /* build_colors
     *   Rebuild color palette using values of tcl vars dim_value and dim_bg */
    else if(!strcmp(argv[1], "build_colors"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      build_colors(tclgetdoublevar("dim_value"), tclgetdoublevar("dim_bg"));
      Tcl_ResetResult(interp);
    }

    /* bind <wheel|button|key> <code> <mods> <ctx> <action_id>
     *   Map an input signature to an action id (Phase 3 remappable input).
     * bindings dump
     *   List current input bindings as {device code mods ctx action_id} rows.
     * (the matching `unbind` lives under case 'u')
     * See doc/claude/suggestions/refactor_plan_action_registry_phase3.md */
    /* backup write|remove|name
     * Autosave "~" backup file for the current cell:
     *   write  -> write cellName~.sch from the current (unsaved) buffer; answers 1 when the
     *             file now holds the buffer, 0 when nothing was written or the write failed
     *             (the autosave off, a file that cannot be written, a full disk): issue 1938
     *   remove -> delete cellName~.sch
     *   drop   -> delete cellName~.sch if this window wrote it and no other open window or
     *             tab still relies on it (what No at a close or quit question does)
     *   name   -> return the backup filename (or "" if not applicable)
     * (Hooked automatically to edits in set_modify(); also usable directly.) */
    else if(!strcmp(argv[1], "backup"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 3) { Tcl_SetResult(interp, "xschem backup: missing subcommand", TCL_STATIC); return TCL_ERROR; }
      if(!strcmp(argv[2], "write")) Tcl_SetResult(interp, write_backup_leaving() ? "1" : "0", TCL_STATIC);
      else if(!strcmp(argv[2], "remove")) remove_backup();
      else if(!strcmp(argv[2], "drop")) remove_backup_if_owned();
      /* issue 1978: droppable -> the path `drop` would remove from disk now, or nothing. Reads
       * only. A close that carries out its answers saves first and removes afterwards
       * (hierarchy_carry_saves, xschem.tcl): it asks here when it leaves a sheet answered No. */
      else if(!strcmp(argv[2], "droppable")) {
        extern int backup_drop_would_unlink(char *bak, int size); /* save.c */
        char bak[PATH_MAX];
        backup_drop_would_unlink(bak, S(bak));
        Tcl_SetResult(interp, bak, TCL_VOLATILE);
      }
      /* issues 1978 and 1980: stamp <file> -> what that file is now (device, inode, size,
       * time), or nothing when there is none. Reads only. The close notes it beside the path
       * `droppable` names and removes later only a file that still is that
       * (hierarchy_drop_later, xschem.tcl). */
      else if(!strcmp(argv[2], "stamp")) {
        extern void backup_file_stamp(const char *bak, char *stamp, int size); /* save.c */
        char stamp[200];
        backup_file_stamp(argc > 3 ? argv[3] : "", stamp, S(stamp));
        Tcl_SetResult(interp, stamp, TCL_VOLATILE);
      }
      /* issue 1980: a door that asks in Tcl and whose load is another command (File > Reload,
       * the toolbar's Reload: reload_discard_backup, xschem.tcl). discard_note after the
       * user's Yes, before `xschem reload`; discard_done after it: the file goes only if that
       * reload gave the sheet and the file is still this window's (actions.c). */
      /* issue 1999: foreign [verb] -> the way down's sentence when the autosave file beside
       * the current cell is there and is not this window's, while the sheet holds unsaved
       * edits; nothing otherwise. Reads only. Asked by the product's walks before they write
       * that file (quiet_walk_refusal, xschem.tcl). */
      else if(!strcmp(argv[2], "foreign")) {
        extern int walk_carry_check(const char *verb); /* save.c */
        extern int door_carry_check(const char *verb); /* save.c, issue 2040: `foreign <verb> door` */
        if(argc > 4 && !strcmp(argv[4], "door") ? door_carry_check(argv[3]) :
           walk_carry_check(argc > 3 ? argv[3] : "This command")) Tcl_ResetResult(interp);
        else Tcl_SetResult(interp, (char *)tclgetvar("walk_refused_msg"), TCL_VOLATILE);
      }
      /* issue 1999: held <file> -> the bytes this window still holds of the sheet on screen
       * (kept at the way down, not shown at the way up: level_backup_return(), save.c) are
       * written into that file, which must not be there yet; 1 when the file holds them, a
       * sentence otherwise (the name is there, the bytes are another sheet's, nothing is held,
       * the write failed) */
      else if(!strcmp(argv[2], "held")) {
        const char *f = argc > 3 ? argv[3] : "";
        int r = level_backup_held_write(f);
        Tcl_ResetResult(interp);
        if(r == 1) Tcl_SetResult(interp, "1", TCL_STATIC);
        else if(r == -3) Tcl_AppendResult(interp, "xschem backup held: '", f, "' is there already and was "
          "not touched. Give the name of a file that is not there yet.", NULL);
        else if(r == -2) Tcl_AppendResult(interp, "xschem backup held: the bytes this window holds are of '",
          get_cell_w_ext(xctx->sch_backup_held_for[xctx->currsch], 0), "', not of the sheet on screen: nothing "
          "was written. Open that sheet in this tab again and type it there.", NULL);
        else if(r == -1) Tcl_AppendResult(interp, "xschem backup held: this window holds no bytes for the "
          "sheet on screen.", NULL);
        else Tcl_AppendResult(interp, "xschem backup held: '", f, "' could not be written.", NULL);
      }
      /* issue 1999: removed <file> -> this xschem has just removed that autosave file from
       * Tcl (the No of the offer of an earlier session's file, xschem_recover_backup; the
       * removal a close makes after its saves, hierarchy_drop_later): the note and the bytes
       * every tab keeps of it for a level above are void, as after a removal save.c makes
       * itself (level_backup_removed_in_tcl(), save.c), so that no close asks about an edit that was
       * thrown away. Removes nothing. */
      else if(!strcmp(argv[2], "removed")) {
        extern void level_backup_removed_in_tcl(const char *bak); /* save.c */
        if(argc > 3) level_backup_removed_in_tcl(argv[3]);
        Tcl_ResetResult(interp);
      }
      /* issue 2075: unwritable [verb] -> 1 when a door into a new tab or window may go on; 0
       * when the tab it would make is sure to be refused because this sheet's autosave file
       * is there and cannot be written: the refusal has then been said as the way down says
       * it, and nothing was written (door_unwritable_check(), save.c). Asked before the box
       * `Already open` (newwin_refused_first, xschem.tcl). */
      else if(!strcmp(argv[2], "unwritable")) {
        Tcl_SetResult(interp, door_unwritable_check(argc > 3 ? argv[3] : "Descend") ? "1" : "0", TCL_STATIC);
      }
      /* issue 2077: carried_release -> 1 when the tab shows a sheet with no unsaved edit and
       * every sheet above it that holds unsaved edits was taken from another tab or window,
       * never edited here, and is still held there with its edits: this tab then gives up its
       * record of those sheets (no file is touched) and Ctrl-w closes it with no question
       * (carried_levels_release(), save.c; close_schematic_window, xschem.tcl). 0 otherwise,
       * and nothing changed. */
      else if(!strcmp(argv[2], "carried_release")) {
        /* issues 2077, 2050: `carried_release above` -> a close that asked lets
         * go of every sheet above that it left out of its questions (carried_levels_let_go(),
         * save.c); answers their count */
        if(argc > 3 && !strcmp(argv[3], "above")) Tcl_SetResult(interp, my_itoa(carried_levels_let_go()), TCL_VOLATILE);
        else Tcl_SetResult(interp, carried_levels_release() ? "1" : "0", TCL_STATIC);
      }
      /* issues 2077, 2050: carried_level <l> -> 1 when the sheet on level l above
       * the one on screen is nothing of this window's own and another tab or window still
       * holds it with its edits (carried_level(), save.c). Reads only. */
      else if(!strcmp(argv[2], "carried_level")) {
        Tcl_SetResult(interp, carried_level(argc > 3 ? atoi(argv[3]) : -1) ? "1" : "0", TCL_STATIC);
      }
      else if(!strcmp(argv[2], "discard_note")) discard_backup_note();
      else if(!strcmp(argv[2], "discard_done")) discard_backup_done();
      /* issue 1959: mine -> 1 when a window or tab of this session holds the current cell with
       * the edits the file beside it holds: on screen and marked, or on a window's way up (the
       * offer of an earlier session's file is not made for it: xschem_recover_backup,
       * xschem.tcl). disown -> a file no window holds stops being named by the window that
       * wrote it once (backup_disown_unheld(), save.c). */
      else if(!strcmp(argv[2], "mine")) Tcl_SetResult(interp, backup_is_this_sessions() ? "1" : "0", TCL_STATIC);
      else if(!strcmp(argv[2], "disown")) backup_disown_unheld();
      else if(!strcmp(argv[2], "name")) {
        char bak[PATH_MAX];
        if(xctx->sch[xctx->currsch] && backup_file_name(bak, S(bak), xctx->sch[xctx->currsch]))
          Tcl_SetResult(interp, bak, TCL_VOLATILE);
        else Tcl_SetResult(interp, "", TCL_STATIC);
      }
      else { Tcl_SetResult(interp, "xschem backup: unknown subcommand", TCL_STATIC); return TCL_ERROR; }
    }
    else if(!strcmp(argv[1], "bind"))
    {
      return action_cmd_bind(argc, argv);
    }
    else if(!strcmp(argv[1], "bindings"))
    {
      return action_cmd_bindings(argc, argv);
    }
    else { *cmd_found = 0;}
  return TCL_OK;
}

/* `xschem c...` commands, moved verbatim from the xschem() dispatcher
 * (dispatcher decomposition batch 1). Sets *cmd_found = 0 when argv[1]
 * matches no command in this group; early returns propagate unchanged. */
static int xschem_cmds_c(Tcl_Interp *interp, int argc, const char *argv[], int *cmd_found)
{
  int i;
    /* callback win_path event mx my key button aux state
     *   Invoke the callback event dispatcher with a software event */
    if(!strcmp(argv[1], "callback") )
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /* issue 0076: guard argc BEFORE reading argv[2..9]. Without this `xschem callback`
       * (argc<10) passes argv[2]==NULL as win_path into callback() -> NULL deref -> SIGSEGV
       * -> emergency-save -> editor dies (same class as select_inside / issue 0075). */
      if(argc < 10) {
        Tcl_SetResult(interp,
          "xschem callback: usage: callback win_path event mx my key button aux state", TCL_STATIC);
        return TCL_ERROR;
      }
      /* issue 1954: a key or a mouse button on a schematic window is a door a hand uses, real or
       * generated; what the event leads to is marked for its length (hand_mark_push, xschem.tcl).
       * Motion, expose and the other events are not marked. */
      {
        int ev = atoi(argv[3]);
        int hand = (ev == KeyPress || ev == ButtonPress || ev == ButtonRelease || ev == -3);
        if(hand) tcleval("hand_mark_push");
        callback( argv[2], ev, atoi(argv[4]), atoi(argv[5]), (KeySym)atol(argv[6]),
                 atoi(argv[7]), atoi(argv[8]), atoi(argv[9]) );
        if(hand) tcleval("hand_mark_pop");
      }
      dbg(2, "callback %s %s %s %s %s %s %s %s\n",
          argv[2], argv[3], argv[4], argv[5], argv[6], argv[7], argv[8], argv[9]);
      Tcl_ResetResult(interp);
    }

    /* callback_key_window win_path
     *   Make the context that canvas win_path shows the current one, as a key typed in that
     *   canvas does (issue 1720). For the binding tag every schematic canvas carries ahead of
     *   its own key bindings (key_window_attach, xschem.tcl). Returns 1 if the current context
     *   changed, else 0. */
    else if(!strcmp(argv[1], "callback_key_window"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 3) {
        Tcl_SetResult(interp, "xschem callback_key_window: usage: callback_key_window win_path", TCL_STATIC);
        return TCL_ERROR;
      }
      Tcl_SetResult(interp, key_window_switch(argv[2]) ? "1" : "0", TCL_STATIC);
    }

    /* cellview_path <lib/cell> <view>
     *   Absolute path of the datafile for cell <cell> view <view> in library
     *   <lib> under the lib/cell/view layout (<libpath>/<cell>/<view>/<cell>.ext),
     *   or "" if the library/cell/view does not exist. <view> is "schematic" or
     *   "symbol". Read-only resolver (library-manager Phase 2); implemented in
     *   Tcl (src/library_defs.tcl). See doc/claude/code_analysis/library_manager_design.md. */
    else if(!strcmp(argv[1], "cellview_path"))
    {
      if(argc > 3) tcl_call("cellview_path", argv[2], argv[3], NULL);
      else Tcl_ResetResult(interp);
    }

    /* cell_views <library> <cell>
     *   Sorted list of views present for a cell (subdirs holding a <cell>.<ext>
     *   datafile). Backs the Library Manager tree (library-manager Phase 7a). */
    else if(!strcmp(argv[1], "cell_views"))
    {
      /* issue 0831 -- the two words are argv DATA: passed as $:: globals, never
       * concatenated. Same shape as cellview_path above (issue 0827). */
      if(argc > 3) tcl_call("cell_views", argv[2], argv[3], NULL);
      else Tcl_ResetResult(interp);
    }

    /* create_instance [lcv]
     *   Open the Create Instance form (Cadence-style Add Instance): a properties-
     *   style dialog with Library/Cell/View/Instance-name fields + a Browse button
     *   (which opens the Library Browser). Valid fields arm a live placement
     *   preview; click the canvas to drop. The optional argument is a
     *   {lib cell view [instname]} list that pre-fills the form (e.g.
     *   `xschem create_instance [libmgr::selection]`). Logs itself so the launch
     *   is replayable (CIW + Xschem.log) and bindable.
     *   See doc/claude/specs/cadence_create_instance.md. */
    else if(!strcmp(argv[1], "create_instance"))
    {
      if(has_x) {
        log_action("xschem create_instance");
        if(argc > 2) {
          /* issue 0831 -- the lcv list is argv DATA (see tcl_call(), util.c). */
          tcl_call("ciform::open", argv[2], NULL, NULL);
        } else {
          tcleval("ciform::open");
        }
      }
    }

    /* case_insensitive 1|0
     *   Set case insensitive symbol lookup. Use only on case insensitive filesystems */
    else if(!strcmp(argv[1], "case_insensitive"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        int n = atoi(argv[2]);
        if(n) {
          xctx->case_insensitive = 1;
          xctx->x_strcmp = my_strcasecmp;
        } else {
          xctx->case_insensitive = 0;
          xctx->x_strcmp = strcmp;
        }
      }
    }

    /* change_elem_order n
     *   set selected object (instance, wire, line, rect, ...) to
     *   position 'n' in its respective array
     *   Refactor B atom 21 (audit §41): routes through the perform_action boundary.
     *   run_core owns the argc<3 + `n >= 0 || n == -1` validation gates and the
     *   change_elem_order(n) effect (the core OWNS its own push_undo + set_modify);
     *   core_log_action owns the ONE value-preserving `xschem change_elem_order %d`
     *   log site (which PRESERVES the pre-migration had_sel gate via `if(xctx->lastsel)` --
     *   §30 no-op-still-logs was REJECTED for this SELECTION-DEPENDENT verb, see audit §41).
     *   The equivalent Shift+S key (callback.c case 'S', hardcoded -1) routes through the
     *   SAME boundary. No scattered readonly/log/push_undo remains here. */
    else if(!strcmp(argv[1], "change_elem_order"))
    {
      return perform_action("change_elem_order", argc, argv);
    }

    /* change_sch_path n <draw>
     *   if descended into a vector instance change inst number we are into to 'n',
     *   (same rules as 'descend' command) without going up and descending again
     *   if 'draw' string is given redraw screen */
    else if(!strcmp(argv[1], "change_sch_path"))
    {
      int dr = 0;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 3 && !strcmp(argv[3], "draw")) dr = 1;
      if(argc > 2) {
        int n = atoi(argv[2]);
        change_sch_path(n, dr);
      }
    }

    /* check_loaded [-above] <filename>
     *   check if schematic / symbol file is already opened and return window path
     *   the loaded schematic is in.
     *   for <filename> use absolute path or use [abs_sym_path filename]
     *     window_path[0] == ".drw"
     *     window_path[1] == ".x1.drw"
     *     ...
     *   else return empty string
     *   '-above': also see a sheet a window went down from (it is above the sheet that
     *     window shows). Returns the list {window_path level shown same}: 'shown' is 1 when
     *     that window shows the sheet, 'same' is 1 when it is the current window; another
     *     window is preferred to the current one. Empty string if no window holds it. */
    else if(!strcmp(argv[1], "check_loaded"))
    {
      char win_path[WINDOW_PATH_SIZE] = "";
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 3 && !strcmp(argv[2], "-above")) { /* issue 1954 */
        int level, shown, same;
        const char *showing;
        if(sheet_open_where(argv[3], win_path, &level, &shown, &same, &showing)) {
          char ans[WINDOW_PATH_SIZE + 60];
          my_snprintf(ans, S(ans), "%s %d %d %d", win_path, level, shown, same);
          Tcl_SetResult(interp, ans, TCL_VOLATILE);
        } else Tcl_ResetResult(interp);
        return TCL_OK;
      }
      if(argc > 2) {
        check_loaded(argv[2], win_path);
      }
      Tcl_SetResult(interp, win_path, TCL_VOLATILE);
    }

    /* check_schematic
     *   Run the netlister's ERC on the current level WITHOUT writing a netlist, and return
     *   the ERC messages (one per line, the same text the ERC info window shows): shorted
     *   nets, instances with no name or type, reserved or malformed net names, perfectly
     *   overlapped instances, and every placed subcircuit's symbol-vs-schematic pin check.
     *   The ERC window's previous text is replaced. Offending instances and nets are
     *   highlighted exactly as a netlist run highlights them. The Check and Save command
     *   (check_and_save in xschem.tcl) is the caller. */
    else if(!strcmp(argv[1], "check_schematic"))
    {
      int saved_count;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      saved_count = xctx->netlist_count;
      statusmsg("", 2);                 /* clear the ERC window text, as a netlist run does */
      xctx->netlist_count = 0;          /* first ERC-bearing pass: print_erc in netlist.c */
      xctx->prep_net_structs = 0;       /* force a fresh for-netlist extraction */
      prepare_netlist_structs(1);
      warning_overlapped_symbols(0);
      sym_vs_sch_pins(-1);
      xctx->netlist_count = saved_count;
      Tcl_SetResult(interp, xctx->infowindow_text ? xctx->infowindow_text : "", TCL_VOLATILE);
    }

    /* check_symbols
     *   List all used symbols in current schematic and warn if some symbol is newer */
    else if(!strcmp(argv[1], "check_symbols"))
    {
      char sympath[PATH_MAX];
      const char *name;
      struct stat buf;
      char *res=NULL;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      for(i=0;i<xctx->symbols; ++i) {
        name = xctx->sym[i].name;
        if(!strcmp(xctx->file_version, "1.0")) {
          my_strncpy(sympath, abs_sym_path(name, ".sym"), S(sympath));
        } else {
          my_strncpy(sympath, abs_sym_path(name, ""), S(sympath));
        }
        if(!stat(sympath, &buf)) { /* file exists */
          if(xctx->time_last_modify < buf.st_mtime) {
            my_mstrcat(_ALLOC_ID_, &res, "Warning: symbol ", sympath, " is newer than schematic\n", NULL);
          }
        } else { /* not found */
            my_mstrcat(_ALLOC_ID_, &res, "Warning: symbol ", sympath, " not found\n", NULL);
        }
        my_mstrcat(_ALLOC_ID_, &res, "symbol ", my_itoa(i), " : ", sympath, "\n", NULL);
      }
      Tcl_SetResult(interp, res, TCL_VOLATILE);
      my_free(_ALLOC_ID_, &res);
    }

    /* check_unique_names [1|0]
     *   Check if all instances have a unique refdes (name attribute in xschem),
     *   highlight such instances. If second parameter is '1' rename duplicates */
    else if(!strcmp(argv[1], "check_unique_names"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2 && !strcmp(argv[2], "1"))
        return perform_action("check_unique_names", argc, argv);  /* MUTATE: gate + effect + log(=1) */
      /* mode 0: read-only-safe duplicate-refdes HIGHLIGHT stays RAW in front of the boundary
       * (the all-or-nothing readonly gate would over-reject it on a read-only cell -- the image
       * §40 / instance_number §43 split). UNLIKE those unlogged query fronts, mode 0 is a
       * CURRENTLY-LOGGED replayable action, so it KEEPS its own log_action here (the asymmetric
       * logged-query sub-shape, atom 26 / audit §46). Any argv[2] other than exact "1" -- and the
       * bare argc==2 form -- lands here and logs the canonical "0", byte-identical to the old
       * `%s`-with-?: site. */
      check_unique_names(0);
      log_action("xschem check_unique_names 0");
      Tcl_ResetResult(interp);
    }

    /* check_pin_names
     *   P7 ERC for Cadence pin-owned name text (doc/claude/specs/cadence_pin_name_text.md
     *   §4.9). Scans the PINLAYER pins of the current drawing (symbol-edit) for duplicate
     *   pin names, owned-but-nameless pins, and un-adopted legacy name labels. Non-blocking,
     *   display/report only (never edits objects or netlists). Human warnings go to the ERC
     *   info window; the RETURN value is a machine-readable Tcl list of "{type idx {name}}"
     *   issue elements (type = dup|nameless|legacy), empty when the pins are clean. */
    else if(!strcmp(argv[1], "check_pin_names"))
    {
      char *res = NULL;
      int nissues;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      statusmsg("", 2);                 /* clear the ERC info window for a fresh check */
      statusmsg("Pin name check:", 3);
      nissues = check_pin_names(&res);
      if(nissues == 0) statusmsg("  no issues found", 2);
      /* surface in the GUI info window on issues (headless: logs the text) */
      tcleval(nissues ? "if {[info procs show_infotext] ne {}} {show_infotext 1}"
                      : "if {[info procs show_infotext] ne {}} {show_infotext 0}");
      Tcl_SetResult(interp, res ? res : "", TCL_VOLATILE);
      my_free(_ALLOC_ID_, &res);
    }
    /* closest_object
     *   returns index of closest object to mouse coordinates
     *   index = type layer n
     *   type = wire | text | line | poly | rect | arc | inst
     *   layer is the layer number the object is drawn with
     *   (valid for line, poly, rect, arc)
     *   n is the index of the object in the xschem array
     *   example:
     *      $  after 3000 {set obj [xschem closest_object]}
     *   (after 3s)
     *      $ puts $obj
     *      line 4 19 */
    else if(!strcmp(argv[1], "closest_object"))
    {
      char res[100];
      const char *type=NULL;
      Selected sel;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}

      {
        double ax, ay;  /* the object the hover outline is on: action_pos() (issue 2162) */
        action_pos(&ax, &ay);
        sel = find_closest_obj(ax, ay, 0);
      }
      switch(sel.type)
      {
       case WIRE:    type="wire"; break;
       case xTEXT:   type="text"; break;
       case LINE:    type="line"; break;
       case POLYGON: type="poly"; break;
       case xRECT:   type="rect"; break;
       case ARC:     type="arc" ; break;
       case ELEMENT: type="inst"; break;
       default: break;
      } /*end switch */

      if(sel.type) my_snprintf(res, S(res), "%s %d %d", type, sel.col, sel.n);
      else my_snprintf(res, S(res), "nosel");
      Tcl_SetResult(interp, res, TCL_VOLATILE);
    }

    /* circle
     *   Start a GUI placement of a circle.
     *   User should click 3 unaligned points to define the circle */
    else if(!strcmp(argv[1], "circle"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /* ISSUE 0272 -- and the read-only reject its sibling `xschem arc` has always had. Without it
       * a read-only window armed a circle and the third click stored an arc in it (store_arc runs
       * unconditionally; only set_modify is readonly-suppressed). Same unfinished verb, same fix. */
      if(scheduler_readonly_reject(interp, "circle")) return TCL_ERROR;
      /* ISSUE 0272 -- this verb carried NO gate of any kind until phase 3, while its key
       * (callback.c `C`) and context-menu (pick 20) twins have been gated since phase 1:
       * `xschem wire gui` + `xschem circle` left ui_state 65537 (STARTWIRE|MENUSTART) with
       * last_command still armed (measured). Phase 1 gated the shape KEYS and missed the two
       * shape VERBS that arm MENUSTART directly. */
      leave_shape_draw_for("Circle");
      leave_wire_draw_for("Circle");
      leave_placement_for("Circle");
      leave_merge_for("Circle");
      xctx->ui_state |= MENUSTART;
      xctx->ui_state2 = MENUSTARTCIRCLE;
    }

    /* clear [force] [symbol|schematic]
     *   Clear current schematic window. Resets hierarchy level. Remove symbols
     *   the 'force' parameter will not ask to save existing modified schematic.
     *   the 'schematic' or 'symbol' parameter specifies to default to a schematic
     *   or symbol window (default: schematic) */
    else if(!strcmp(argv[1], "clear"))
    {
      int i, cancel = 1, symbol = 0;

      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      for(i = 2; i < argc; i++) {
        if(!strcmp(argv[i], "force") ) cancel = 0;
        if(!strcmp(argv[i], "symbol")) symbol = 1;
      }
      text_unworked_forget(-2); /* issue 1972: the window's record goes with its sheet */
      clear_schematic(cancel, symbol);
      Tcl_ResetResult(interp);
    }

    /* clear_drawing
     *   Clears drawing but does not purge symbols.
     * Routes through the single mutation boundary (Refactor B atom 27, run_core above): the NEW
     * readonly gate (was NONE -- a read-only view was silently emptied), the argc==2 arity
     * validation (was a silent no-op), the unselect_all+clear_drawing effect and the ONE bare
     * `xschem clear_drawing` log site (was SILENT) all live in perform_action/run_core. No undo
     * exists on this path (accepted -- decision doc §2). The seven raw C teardown callers of
     * clear_drawing() (load/undo-restore/window-teardown/clear_schematic/debug) stay raw + silent
     * below the boundary and never reach this branch. */
    else if(!strcmp(argv[1], "clear_drawing"))
      return perform_action("clear_drawing", argc, argv);

    /* color_dim value
     *   Dim colors or brite colors depending on value parameter: -5 <= value <= 5 */
    else if(!strcmp(argv[1], "color_dim"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        tclsetvar("dim_value", argv[2]);
        if(tclgetboolvar("enable_dim_bg") ) {
          tclsetvar("dim_bg", argv[2]);
        }
      }
      build_colors(tclgetdoublevar("dim_value"), tclgetdoublevar("dim_bg"));
      draw();
      Tcl_ResetResult(interp);
    }

    /* compare_schematics [sch_file]
     *   Compare currently loaded schematic with another 'sch_file' schematic.
     *   if no file is given prompt user to choose one */
    else if(!strcmp(argv[1], "compare_schematics"))
    {
      char f[PATH_MAX + 100];
      int ret = 0;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /* ISSUE 1492. compare_schematics() (xinit.c) builds a whole scratch editor context
       * whose fourth step is create_gc() -> XCreateBitmapFromData(display, xctx->window,
       * ...); it then borrows the caller's save_pixmap and cairo contexts and PAINTS the
       * comparison. With has_x 0 it exited 139 -- before xschem's own SIGSEGV handler
       * could print anything. (1492 records this crash inside copy_hilights(); the item-A
       * map re-took the backtrace and the two rows were swapped: it is create_gc(), from
       * compare_schematics() itself.) See doc/claude/issues/1492-*.md */
      if(scheduler_needs_x_reject(interp, "compare_schematics")) return TCL_ERROR;
      if(argc > 2) {
        /* issue 0816: `~/` is expanded in C. This used to be
         * `regsub {^~/} {<path>} {<home>/}` handed to tcleval(), which SPLICES
         * the path into a Tcl script inside a brace group -- a path containing
         * `}` closed the group and the rest of it EXECUTED (measured on this
         * verb). expand_tilde() (util.c) is the same transformation with nothing
         * to escape from, and it is tilde-ONLY, exactly as the regsub was: a
         * brace-quoted word never did variable substitution either. */
        expand_tilde(argv[2], f, (int)S(f));
        ret = compare_schematics(f);
      }
      else {
        ret = compare_schematics(NULL);
      }
      Tcl_SetResult(interp, my_itoa(ret), TCL_VOLATILE);
    }

    /* connected_nets [0|1|2|3]
     *   Select nets/labels  connected to currently selected instance
     *   if '1' argument is given, stop at wire junctions
     *   if '2' argument is given select only wires directly
     *   attached to selected instance/net
     *   if '3' argument is given combine '1' and '2' */
    else if(!strcmp(argv[1], "connected_nets"))
    {
      int stop_at_junction = 0;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2 ) stop_at_junction = atoi(argv[2]);
      select_connected_nets(stop_at_junction);
      Tcl_ResetResult(interp);
    }

    /* copy
     *   Copy selection to clipboard */
    else if(!strcmp(argv[1], "copy"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      rebuild_selected_array();
      save_selection(2);
      /* self-log at core (0062), mirrors the cut branch: covers Edit menu, toolbar,
       * CIW/script (dedup via actionlog_cmd_logged). Ctrl-C and ctx-menu pick 15 call
       * save_selection() directly and record at their own sites. Empty-selection no-op
       * still logs (slice-1 norm); clipboard-only, so a replayed line is always safe. */
      log_action("xschem copy");
      Tcl_ResetResult(interp);
    }

    /* copy_hilights
     *   Copy hilights hash table from previous schematic to new created tab/window */
    else if(!strcmp(argv[1], "copy_hilights"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /* ISSUE 1492, WITH A CORRECTION. 1492 files this verb as a no-display crash; it is
       * NOT one. The item-A map re-took the backtrace: it faults in copy_hilights()
       * (hilight.c) at `entry = &old_xctx->hilight_table[i]` because get_old_xctx()
       * returned NULL, it touches zero display sites, and it crashes IDENTICALLY with a
       * full GUI and has_x 1. So `has_x` is the wrong condition here and would leave the
       * crash live on the arm everybody runs; the right one is the SOURCE context the
       * verb copies FROM. `old_xctx` (xinit.c) is set only by a window/tab switch, so it
       * is NULL in any session that has not made a second window -- which is every
       * script that calls this verb first. The two product callers (xschem.tcl, both in
       * the descend-into-new-window path) always run after
       * `xschem schematic_in_new_window`, so neither is affected.
       * See doc/claude/issues/1492-*.md and
       * doc/claude/headless_crashes_batch/receipts/A-map.md §3 */
      if(!get_old_xctx()) {
        Tcl_ResetResult(interp);
        Tcl_AppendResult(interp, "xschem copy_hilights: no previous window or tab to copy "
                         "highlights from (open one with 'xschem schematic_in_new_window' first)",
                         NULL);
        return TCL_ERROR;
      }
      copy_hilights();
      Tcl_ResetResult(interp);
    }

    /* copy_hierarchy to from
     *   Copy hierarchy info from tab/window "from" to tab/window "to"
     *   Example: xschem copy_hierarchy .drw .x1.drw */
    else if(!strcmp(argv[1], "copy_hierarchy"))
    {
      int ret = 0;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 3) {
        ret = copy_hierarchy_data(argv[2], argv[3]);
      }
      Tcl_SetResult(interp, my_itoa(ret), TCL_VOLATILE);
    }

    /* copy_objects [dx dy] [kissing] [stretch]
     *   if kissing is given add nets to pins that touch other instances or nets
     *   if stretch is given stretch connected nets to follow instace pins
     *   if dx and dy are given copy selection
     *   to specified offset, otherwise start a GUI copy operation */
    else if(!strcmp(argv[1], "copy_objects"))
    {
      int nparam = 0;
      int kissing= 0;
      int stretch = 0;
      int rot = 0, flip = 0, rotl = 0, has_anchor = 0, k;
      double ax = 0.0, ay = 0.0;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(scheduler_readonly_reject(interp, "copy_objects")) return TCL_ERROR;
      if(argc > 2) {
        int i;
        for(i = 2; i < argc; i++) {
          if(!strcmp(argv[i], "kissing")) {kissing = 1; nparam++;}
          if(!strcmp(argv[i], "stretch")) {stretch = 1; nparam++;}
        }
      }
      if(kissing) xctx->connect_by_kissing = 2;
      if(stretch) select_attached_nets();
      if(argc > 3 + nparam) {
        /* mid-copy rotate/flip replay (issue 0069 atom 13): optional `rot flip [local]
         * [-anchor ax ay]` after the delta, mirroring the move_objects and paste arms
         * (see move_objects for the pivot rationale). */
        k = 4;
        if(argc > 5 && argv[4][0] != '-' && argv[5][0] != '-' &&
           strcmp(argv[4], "kissing") && strcmp(argv[4], "stretch") &&
           strcmp(argv[5], "kissing") && strcmp(argv[5], "stretch")) {
          rot = atoi(argv[4]) & 0x3;
          flip = atoi(argv[5]) & 0x1;
          k = 6;
          if(argc > k && !strcmp(argv[k], "local")) { rotl = 1; k++; }
        }
        for(; k < argc; k++) {
          if(!strcmp(argv[k], "-anchor") && k + 2 < argc) {
            ax = atof(argv[k + 1]); ay = atof(argv[k + 2]); has_anchor = 1; k += 2;
          }
        }
        copy_objects(START);
        xctx->deltax = atof(argv[2]);
        xctx->deltay = atof(argv[3]);
        xctx->move_rot = (short)rot;
        xctx->move_flip = (short)flip;
        xctx->rotatelocal = (short)rotl;
        if(has_anchor) { xctx->x1 = ax; xctx->y1 = ay; }
        copy_objects(END);
      } else {
        /* The MENU "Duplicate objects" arms a DEFERRED copy: the mouse is over the menu, not
         * the canvas, so the next canvas click starts it (check_menu_start_commands). The C
         * KEY is made immediate (Cadence noun-verb) separately in callback.c case 'c'. */
        xctx->ui_state |= MENUSTART;
        xctx->ui_state2 = MENUSTARTCOPY;
      }
      Tcl_ResetResult(interp);
    }
    /* count_items string separator quoting_chars
         Debug command */
    else if(!strcmp(argv[1], "count_items"))
    {
      if(argc > 4) {
        Tcl_SetResult(interp, my_itoa(count_items(argv[2], argv[3], argv[4])), TCL_VOLATILE);
      }
    }

    /* create_plot_cmd
     *   Create an xplot file in netlist/simulation directory with
     *   the list of highlighted nodes in a format the selected waveform
     *   viewer understands (bespice, gaw, ngspice) */
    else if(!strcmp(argv[1], "create_plot_cmd") )
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      create_plot_cmd();
      Tcl_ResetResult(interp);
    }

    /* cursor n e
     *   enable or disable cursors.
     *   cursor will be set at 0.0 position. use 'xschem set cursor[12]_x' to set position
     *   n: cursor number (1 or 2, for a or b)
     *   e: enable flag: 1: show, 0: hide */
    else if(!strcmp(argv[1], "cursor"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 3) {
        if(atoi(argv[2]) == 2) { /* cursor 2 */
          if(atoi(argv[3]) == 1)
            xctx->graph_flags |= 4;
          else
            xctx->graph_flags &= ~4;

          if(xctx->graph_flags & 4) {
            xctx->graph_cursor2_x = 0.0;
          }
        } else { /* cursor 1 */
          if(atoi(argv[3]) == 1)
            xctx->graph_flags |= 2;
          else
            xctx->graph_flags &= ~2;
          if(xctx->graph_flags & 2) {
            xctx->graph_cursor1_x = 0.0;
          }
        }
      }
      Tcl_ResetResult(interp);
    }

    /* cut
     *   Cut selection to clipboard */
    else if(!strcmp(argv[1], "cut"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(scheduler_readonly_reject(interp, "cut")) return TCL_ERROR;
      /* issue 2005: with a paste in hand the verb gives the paste up, as Escape does */
      if(paste_in_hand_given_up()) { Tcl_ResetResult(interp); return TCL_OK; }
      rebuild_selected_array();
      /* issue 1975: a cut whose clipboard file could not be written deletes nothing */
      if(save_selection(2)) {
        delete(1/*to_push_undo*/);
        clipboard_cut_note(); /* issue 2005: the clipboard holds a cut of this sheet */
        log_action("xschem cut"); /* self-log at core: covers menu/toolbar/key/ctx-menu */
      }
      Tcl_ResetResult(interp);
    }
    else { *cmd_found = 0;}
  return TCL_OK;
}


/* `xschem d...` commands, moved verbatim from the xschem() dispatcher
 * (dispatcher decomposition batch 2). Sets *cmd_found = 0 when argv[1]
 * matches no command in this group; early returns propagate unchanged. */
static int xschem_cmds_d(Tcl_Interp *interp, int argc, const char *argv[], int *cmd_found)
{
    /* debug n
     *   Set xschem in debug mode.'n' is the debug level
     *   (0=no debug). Higher levels yield more debug info.*/
    if(!strcmp(argv[1], "debug"))
    {
      if(argc > 2) {
         debug_var=atoi(argv[2]);
         tclsetvar("debug_var",argv[2]);
      }
      Tcl_ResetResult(interp);
    }

    /* decr_hilight_color
     *   Step the net-highlight style cursor back one (wrapping modulo the number of
     *   styles) and return the resulting style index. Increment happens automatically
     *   per highlight; this decrement (ALT-minus) lets a user re-apply a recently used
     *   style to the next highlight. See doc/claude/specs/hilight_style_decrement.md */
    else if(!strcmp(argv[1], "decr_hilight_color"))
    {
      char res[30];
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(!xctx->net_hilight_style || xctx->n_net_hilight_styles <= 0) build_net_hilight_styles();
      decr_hilight_color();
      my_snprintf(res, S(res), "%d", xctx->hilight_color);
      Tcl_SetResult(interp, res, TCL_VOLATILE);
    }

    /* delete
     *   Delete selection.
     * Routes through the single mutation boundary (Refactor B atom 24, run_core above): the
     * readonly gate, the argc==2 arity validation, the delete() effect (core owns undo/draw) and
     * the ONE `xschem delete` log site all live in perform_action/run_core. The old inline
     * scheduler_readonly_reject + if(argc==2) log_action are GONE (the boundary owns both). Only
     * this branch (menu Edit>Delete + scripted `xschem delete`) crosses; the Ctrl-X / XK_Delete
     * inline keys (callback.c) stay raw + self-logging and never reach here (no double-log). */
    else if(!strcmp(argv[1], "delete")) {
      /* issue 2005: with a paste in hand the verb gives the paste up, as Escape does; that is
       * no delete, so it does not go through the boundary that would log one */
      if(xctx && argc == 2 && paste_in_hand_given_up()) { Tcl_ResetResult(interp); return TCL_OK; }
      return perform_action("delete", argc, argv);
    }

    /* delete_files
     *   Bring up a file selector the user can use to delete files */
    else if(!strcmp(argv[1], "delete_files"))
    {
      delete_files();
    }

    /* deselect_mode
     *   Enter the persistent deselect-one-at-a-time mode: each subsequent click on a
     *   selected object removes it from the selection (clicks on unselected objects or
     *   empty space do nothing); ESC ends the mode, keeping whatever is still selected.
     *   No-op if nothing is selected. This is the engine behind the rebindable `d`
     *   action edit.deselect_mode. See doc/claude/specs/deselect_one_mode.md */
    else if(!strcmp(argv[1], "deselect_mode"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      enter_deselect_mode();
      Tcl_ResetResult(interp);
    }

    /* descend [-fallback] [n] [notitle]
     *   Descend into selected component instance. Optional number 'n' specifies the
     *   instance number to descend into for vector instances (default: 0).
     *   0 or 1: leftmost instance, 2: second leftmost instance, ...
     *  -1: rightmost instance,-2: second rightmost instance, ...
     *  if integer 'notitle' is given pass it to descend_schematic()
     * descend [-fallback] -inst <name> [notitle]
     *   name-addressed form: descend into the instance called <name> regardless of
     *   the current selection (selects it first). This is the replay-stable form
     *   the action log records. doc/claude/specs/action_log_absorb.md
     *
     * ISSUES 0979 / 1228 -- THE OPTIONAL LEADING FLAG, AND WHY IT IS OPT-IN.
     * A copy on a sheet can carry its own `schematic=<file>` setting. When that file
     * is not there, the right-click canvas item has always been able to offer the
     * cell's own schematic instead -- it calls descend_schematic(0, 1, 1, 1). This
     * verb could not: all three of its forms hardcoded 0, 0, so the toolbar button,
     * the command palette row and the Cadence chords put a person ONE LEVEL DOWN on
     * a blank page (xctx->currsch is incremented before the load) with no offer and
     * no way back but Pop schematic.
     * `-fallback` is the missing capability, and it is DELIBERATELY OPT-IN: without
     * it every argument shape and every return value is byte-identical to what
     * scripts have always seen -- tests/headless/test_op_annot.tcl W30a, the two
     * hierarchical .save deck builders and the waveform cross-probe all read the 0
     * and the load-failed token as a measured invariant. Row A7 of
     * tests/headless/test_descend_doors_1228.tcl pins the bare form so a later crew
     * meets an assertion rather than a surprise.
     * fallback and alert move together on purpose: with the flag, this verb behaves
     * exactly like the right-click canvas item, which is the one door that was
     * always right. Any answer but Yes to the offer opens nothing (issue 1230).
     * ISSUE 2039 -- `-stay`, IN THE FLAG'S PLACE: THE FORM OF A WALK THAT A HAND STARTS (a row of the
     * wave browser, ASE-L's find of a variable, select_inst and probe_net). It is refused all
     * that the flag above refuses (the block's schematic is not there, cannot be read or is not
     * a schematic: the window stays on its sheet and the refusal says its sentence), and it
     * never takes the cell's own schematic in place of a file that a `schematic` attribute
     * names and that is not there: no question is asked in a walk, with or without a display
     * (refused as view-missing). A script's own walk and the netlister keep the bare form. */
    else if(!strcmp(argv[1], "descend"))
    {
      int ret=0;
      int set_title = 1;
      int fallback = 0;
      int a = 2; /* first argument after the subcommand, past the optional flag */
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > a && !strcmp(argv[a], "-fallback")) {
        fallback = 1;
        a++;
      } else if(argc > a && !strcmp(argv[a], "-stay")) {
        fallback = 2; /* issue 2039: a walk's form (get_sch_from_sym(), actions.c) */
        a++;
      } else if(argc > a && !strcmp(argv[a], "-own")) {
        /* issue 2119: the form the session log holds for a way down that took the cell's own
         * schematic after `Yes` at the own-schematic question: as -fallback, nothing asked */
        fallback = 3;
        a++;
      }
      if(xctx->semaphore == 0) {
        if(argc > a && !strcmp(argv[a], "-inst")) {
          /* descend [-fallback] -inst <name> [notitle]
           *   name-addressed, self-contained descend: resolve the instance by
           *   its instname, select it, then descend. This IS the coordinate-free
           *   replay form the action log emits (doc/claude/specs/action_log_absorb.md).
           *   Note: descend_schematic() logs its own outcome line, so no log here. */
          int inst;
          if(argc < a + 2) {
            Tcl_SetResult(interp, "xschem descend -inst: instance name required", TCL_STATIC);
            return TCL_ERROR;
          }
          if(argc > a + 2) set_title = atoi(argv[a + 2]);
          inst = get_instance(argv[a + 1]);
          if(inst < 0) {
            Tcl_SetResult(interp, "xschem descend -inst: instance not found", TCL_STATIC);
            return TCL_ERROR;
          }
          unselect_all(1);
          select_element(inst, SELECTED, 1, 1);
          ret = descend_schematic(0, fallback, fallback, set_title);
        } else {
          if(argc > a + 1) {
            set_title = atoi(argv[a + 1]);
          }
          if(argc > a) {
            int n = atoi(argv[a]);
            ret = descend_schematic(n, fallback, fallback, set_title);
          } else {
            ret = descend_schematic(0, fallback, fallback, set_title);
          }
        }
        /* issue 2039: a walk that was refused leaves its block selected: that selection is a
         * line of the session log (descend_stay_log_selection(), actions.c) */
        if(fallback == 2 && !ret) descend_stay_log_selection();
      } else {
        /* issue 0251: a call the dispatcher's semaphore gate swallowed returns the
         * same "0" as a refusal, but nothing was even attempted. Give it its own
         * token so a caller can tell "I was ignored" from "I was declined". */
        descend_set_error("busy", NULL, NULL, 0);
        descend_busy_say("Descend"); /* issue 2103: while a point of a campaign runs, the true reason */
      }
      Tcl_SetResult(interp, dtoa(ret), TCL_VOLATILE);
    }

    /* descend_symbol [-inst <name>]
     *   Descend into the symbol view of selected component instance.
     *   With -inst <name>: name-addressed, self-contained form -- resolve the
     *   instance by its instname, select it, then descend. This IS the
     *   replay-stable form the action log emits (mirrors `descend -inst`).
     *   Note: descend_symbol() logs its own outcome line, so no log here.
     *   Evaluates to "1" (descended) or "0" (refused / not attempted), mirroring
     *   the `descend` branch above. It used to Tcl_ResetResult() the C function's
     *   perfectly good int away, so a refused descend and a successful one were
     *   BOTH the empty string and no script could tell them apart -- issue 0251.
     *   `xschem get descend_error` carries WHY on the "0". */
    else if(!strcmp(argv[1], "descend_symbol"))
    {
      int ret = 0;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(xctx->semaphore == 0) {
        if(argc > 2 && !strcmp(argv[2], "-inst")) {
          int inst;
          if(argc < 4) {
            Tcl_SetResult(interp, "xschem descend_symbol -inst: instance name required", TCL_STATIC);
            return TCL_ERROR;
          }
          inst = get_instance(argv[3]);
          if(inst < 0) {
            Tcl_SetResult(interp, "xschem descend_symbol -inst: instance not found", TCL_STATIC);
            return TCL_ERROR;
          }
          unselect_all(1);
          select_element(inst, SELECTED, 1, 1);
        }
        ret = descend_symbol();
      } else {
        descend_set_error("busy", NULL, NULL, 0); /* never entered the function */
        descend_busy_say("Descend symbol"); /* issue 2103 */
      }
      Tcl_SetResult(interp, dtoa(ret), TCL_VOLATILE);
    }

    /* descend_pick
     *   Arm the verb-noun descend pick: the next canvas click names the instance to
     *   descend into, WITHOUT selecting it, and the C arm then calls the Tcl
     *   continuation `hi_descend_pick_done <instname>` (or `hi_descend_pick_cancel`
     *   on a click that hits no instance). ESC drops the arm like any other MENUSTART.
     *   This is the headless-drivable half of the feature: arm here, then deliver the
     *   click with `xschem callback`.
     *   doc/claude/issues/0200-descend-has-no-verb-noun-pick.md */
    else if(!strcmp(argv[1], "descend_pick"))
    {
      /* ISSUE 0257 -- THE GATE, at the verb. This arm is the single door into the pick, so it is
       * where the ratified rule applies: "whatever you just pressed is what you meant" (0240 /
       * 0242 / 0243 / 0247 / 0265 / 0269), and gates live at the VERBS, never at the shared
       * per-click primitive (0243 F2). Three Button-1 owners were measured swallowing the armed
       * pick outright, and one of them MUTATES while doing it:
       *   - a resting wire/line command under `persistent_command` (last_command != 0). The press
       *     handler tests last_command alone and calls start_wire(), so the click meant as
       *     "descend into this instance" BEGINS A WIRE DRAW on it instead (measured: arming gave
       *     ui_state 65536, the pick press came back 65537 = MENUSTART|STARTWIRE). Killed by
       *     abort_wire_line_command(), whose third arm is exactly that resting state.
       *   - interactive net-highlight / net-unhighlight, and deselect-one-at-a-time. Killed by
       *     abort_click_mode() (callback.c).
       * ORDER IS LOAD-BEARING: abort_wire_line_command()'s menu-armed branch does
       * `ui_state2 = 0`, so both teardowns must run BEFORE MENUSTARTDESCEND is assigned.
       * Exactly two gates, not the four-gate battery the shape verbs carry: these are the doors
       * that were MEASURED to eat the press. A placement preview cannot be live here (it is
       * SELECTED, and hi_descend only arms a pick on an EMPTY selection), and a pending merge was
       * not measured -- see doc/claude/issues/0257-* for the next door if one ever is.
       * gate_bypass is the test-only construction seam (xschem.h), honoured the same way
       * leave_wire_draw_for() honours it; abort_click_mode() checks it itself. */
      int wire_gone, was_line;
      const char *mode_ended;
      char msg[192];
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      was_line = wire_line_is_line(); /* issue 2115: the sentence names what went */
      wire_gone = xctx->gate_bypass ? 0 : abort_wire_line_command();
      mode_ended = abort_click_mode();
      xctx->ui_state |= MENUSTART;
      xctx->ui_state2 = MENUSTARTDESCEND; /* assign, like every other arming site */
      /* ONE held sentence carrying the prompt AND whatever was torn down for it (issue 0241): a
       * separate gate line would be replaced by this prompt one statement later, since a held
       * message is displaced by the next held message (statusmsg_hold() above). With nothing torn
       * down the sentence is byte-identical to the one this verb has always spoken. */
      if(!wire_gone && !mode_ended) {
        statusmsg_hold("Descend: click the instance to descend into (ESC to cancel)", 1);
      } else if(wire_gone && !mode_ended) {
        my_snprintf(msg, S(msg), "Descend: in-progress %s abandoned -- "
                    "click the instance to descend into (ESC to cancel)", was_line ? "line" : "wire");
        statusmsg_hold(msg, 1);
      } else if(!wire_gone) {
        my_snprintf(msg, S(msg), "Descend: %s mode ended -- "
                    "click the instance to descend into (ESC to cancel)", mode_ended);
        statusmsg_hold(msg, 1);
      } else {
        my_snprintf(msg, S(msg), "Descend: in-progress %s abandoned and %s mode ended -- "
                    "click the instance to descend into (ESC to cancel)", was_line ? "line" : "wire", mode_ended);
        statusmsg_hold(msg, 1);
      }
      Tcl_ResetResult(interp);
    }

    /* descend_file_state <file>
     *   What the way down of a hand (`xschem descend -fallback`: the key, the form `Descend
     *   into ...`, Edit > Push schematic, the toolbar) makes of the schematic file <file>:
     *   `ok` it is opened (also a generator and a sheet of the web), `missing` it is not there,
     *   `unreadable` it is there and cannot be read, `not-a-schematic` it holds something and
     *   no record of a schematic, `folder` it is a folder. The test the refusal itself asks
     *   (descend_sch_file_state(), actions.c), for the mark on the form's `View:` line
     *   (issue 2037). Reads only; nothing is selected, opened or logged. */
    else if(!strcmp(argv[1], "descend_file_state"))
    {
      static const char *state_word[] = {"ok", "missing", "unreadable", "not-a-schematic", "folder"};
      int st;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 3) {
        Tcl_SetResult(interp, "xschem descend_file_state: file name required", TCL_STATIC);
        return TCL_ERROR;
      }
      st = descend_sch_file_state(argv[2]);
      if(st < 0 || st > 4) st = 0;
      Tcl_SetResult(interp, (char *)state_word[st], TCL_STATIC);
    }

    /* destroy_all [force]
     *   Close all additional windows/tabs. If 'force' is given do not ask for
     *   confirmation for changed schematics
     *   Returns the remaining # of windows/tabs in addition to main window/tab */
    else if(!strcmp(argv[1], "destroy_all"))
    {
      int force = 0;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2 && !strcmp(argv[2], "force")) force = 1;
      if(force)
        new_schematic("destroy_all", "force", NULL, 1);
      else
        new_schematic("destroy_all", NULL, NULL, 1);
      Tcl_SetResult(interp, my_itoa(get_window_count()), TCL_VOLATILE);
    }

    /* display_hilights [nets|instances]
     *   Print a list of highlighted objects (nets, net labels/pins, instances)
     *   if 'instances' is specified list only instance highlights
     *   if 'nets' is specified list only net highlights */
    else if(!strcmp(argv[1], "display_hilights"))
    {
      char *str = NULL;
      int what = 3; /* nets and instances */
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        if(!strcmp(argv[2], "instances")) what = 2; /* instances only */
        else if(!strcmp(argv[2], "nets")) what = 1; /* nets only */
      }
      display_hilights(what, &str);
      Tcl_SetResult(interp, str, TCL_VOLATILE);
      my_free(_ALLOC_ID_, &str);
    }

    /* draw_graph [n] [flags]
     *   Redraw graph rectangle number 'n'.
     *   If the optional 'flags' integer is given it will be used as the
     *   flags bitmask to use while drawing (can be used to restrict what to redraw) */
    else if(!strcmp(argv[1], "draw_graph"))
    {
      int flags;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /* has_x: --nogui has no window, no pixmap and no GCs, and draw_graph goes
       * straight to Xlib -> SIGSEGV (pre-existing, found while testing waveform
       * markers). Range: both setup_graph_data() and draw_graph() dereference
       * rect[GRIDLAYER][i] unchecked. Both are now no-ops rather than crashes. */
      if(argc > 2 && has_x && atoi(argv[2]) >= 0 && atoi(argv[2]) < xctx->rects[GRIDLAYER]) {
        int i = atoi(argv[2]);
        setup_graph_data(i, 0,  &xctx->graph_struct);
        if(argc > 3) {
          flags = atoi(argv[3]);
        } else {
          /* 2: draw cursor 1
           * 4: draw cursor 2
           * 128: draw hcursor 1
           * 256: draw hcursor 2 */
          flags = 1 + 8 + 16 + (xctx->graph_flags & (2 + 4 + 128 + 256));
        }
        draw_graph(i, flags, &xctx->graph_struct, NULL);
      }
      Tcl_ResetResult(interp);
    }

    /* draw_hilight_net [1|0]
     *   Redraw only hilight colors on nets and instances
     *   the parameter specifies if drawing on window or only on back buffer */
    else if(!strcmp(argv[1], "draw_hilight_net")) {
      int on_window = 1;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        on_window = atoi(argv[2]);
      }
      draw_hilight_net(on_window);
      Tcl_ResetResult(interp);
    }

    /* drc_check [i]
     *   Perform DRC rulecheck of instances.
     *   if i is specified do check of specified instance
     *   otherwise check all instances in current schematic.
     *   Returns 1 when a check reported something, else 0. */
    else if(!strcmp(argv[1], "drc_check"))
    {
      int i = -1;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2 && (i = get_instance(argv[2])) < 0 ) {
        Tcl_SetResult(interp, "xschem drc_check: instance not found", TCL_STATIC);
        return TCL_ERROR;
      }
      Tcl_SetResult(interp, drc_check(i) ? "1" : "0", TCL_STATIC);
    }
    else { *cmd_found = 0;}
  return TCL_OK;
}

/* `xschem e...` commands, moved verbatim from the xschem() dispatcher
 * (dispatcher decomposition batch 2). Sets *cmd_found = 0 when argv[1]
 * matches no command in this group; early returns propagate unchanged. */
static int xschem_cmds_e(Tcl_Interp *interp, int argc, const char *argv[], int *cmd_found)
{
 int i;
 char name[1024]; /* overflow safe 20161122 */
    /* edit_file
     *   Edit xschem file of current schematic if nothing is selected.
     *   Edit .sym file if a component is selected. */
    if(!strcmp(argv[1], "edit_file") )
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      rebuild_selected_array();
      if(xctx->lastsel==0 ) {
        /* issue 2096: a save answered No (the question about another tab's save, `Save
         * anyway?`) stops this door as it stops the others: the editor was opened on the file
         * the user had just declined to write, which is not the sheet on screen */
        save_schematic_declined(1);
        save_schematic(xctx->sch[xctx->currsch], 0); /* sync data with disk file before editing file */
        if(!save_schematic_declined(1)) {
          my_snprintf(name, S(name), "edit_file {%s}",
              abs_sym_path(xctx->sch[xctx->currsch], ""));
          tcleval(name);
        }
      }
      else if(xctx->sel_array[0].type==ELEMENT) {
        my_snprintf(name, S(name), "edit_file {%s}",
            abs_sym_path(tcl_hook2(xctx->inst[xctx->sel_array[0].n].name), ""));
        tcleval(name);
      }
    }
    /* edit_prop [scope]
     *   Edit global schematic/symbol attributes or attributes
     *   of currently selected instances.
     *   Optional 'scope' (current|selected|all) pins the slick form's "Apply to"
     *   setting before opening, so a keybinding can launch straight into a given
     *   scope (e.g. bind one key to `edit_prop current`, another to
     *   `edit_prop selected`). It updates the sticky ::slickprop_apply_scope. */
    else if(!strcmp(argv[1], "edit_prop"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        if(strcmp(argv[2], "current") && strcmp(argv[2], "selected") && strcmp(argv[2], "all")) {
          Tcl_SetResult(interp, "xschem edit_prop: scope must be current|selected|all", TCL_STATIC);
          return TCL_ERROR;
        }
        tclsetvar("slickprop_apply_scope", argv[2]);
      }
      edit_property(0);
      Tcl_ResetResult(interp);
    }

    /* edit_vi_prop
     *   Edit global schematic/symbol attributes or
     *   attributes of currently selected instances
     *   using a text editor (defined in tcl 'editor' variable) */
    else if(!strcmp(argv[1], "edit_vi_prop"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(scheduler_readonly_reject(interp, "edit_vi_prop")) return TCL_ERROR;
      edit_property(1);
      Tcl_ResetResult(interp);
    }

    /* embed_rawfile raw_file
     *   Embed base 64 encoded 'raw_file' into currently
     *   selected element as a 'spice_data' attribute.
     *   Refactor B atom 16 (audit §36): routes through the perform_action boundary.
     *   run_core owns the `~/` expansion + the argc<3 validation gate; the boundary owns
     *   the ONE readonly gate (a CORRECTNESS FIX -- the old branch embedded on a read-only
     *   cell) + the log-on-success self-log (log_action_argv on the RAW argv[2] path so a
     *   metachar path replays and the `~/` form re-expands). The old !xctx guard + the
     *   Tcl_ResetResult are the boundary's now; the old silent argc<=2 no-op becomes a
     *   TCL_ERROR that (via log-on-success) records no phantom line. */
    else if(!strcmp(argv[1], "embed_rawfile"))
      return perform_action("embed_rawfile", argc, argv);

    /* enable_layers
     *   Enable/disable layers depending on tcl array variable enable_layer() */
    else if(!strcmp(argv[1], "enable_layers"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      enable_layers();
      Tcl_ResetResult(interp);
    }

    /* end_live_drag
     *   If a fluid stretch drag is live (STARTMOVE, armed and with committed live steps), end it as
     *   its release would, a committed edit, and return 1; otherwise do nothing and return 0.
     *   For a verb about to leave or discard the document (hierarchy_close: quit and close), so its
     *   "save changes?" sees the drag (issue 1716, D2-verify G1; end_live_fluid_drag(), callback.c). */
    else if(!strcmp(argv[1], "end_live_drag"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      Tcl_SetResult(interp, end_live_fluid_drag() ? "1" : "0", TCL_STATIC);
    }

    /* escape
     *   Run the C Escape terminal: exactly what pressing Escape on the canvas does
     *   (callback.c, escape_terminal()). Takes NO argument: the idle-case deselect is
     *   read from `escape_deselects` (default 0) by the terminal itself, deliberately
     *   NOT exposed here -- a no-arg `xschem abort_operation` is deselect=1, the opposite
     *   default, and an optional argument would let a caller quietly change what Escape
     *   means to the selection. Issue 0245: the three modeless placement forms seize
     *   `.drw <Key-Escape>` and Tk then never fires the generic <KeyPress> -> C
     *   dispatcher, so their canvas-Escape handlers forward here. */
    else if(!strcmp(argv[1], "escape"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      escape_terminal();
      Tcl_ResetResult(interp);
    }

    /* escape_chars source [charset]
     *   escape tcl special characters with backslash
     *   if charset is given escape characters in charset */
    else if(!strcmp(argv[1], "escape_chars"))
    {
      if(argc > 3) {
        Tcl_SetResult(interp, escape_chars(argv[2], argv[3]), TCL_VOLATILE);
      } else if(argc > 2) {
        Tcl_SetResult(interp, escape_chars(argv[2], ""), TCL_VOLATILE);
      }
    }


    /* eval_expr str
     *   debug function: evaluate arithmetic expression in str */
    else if(!strcmp(argv[1], "eval_expr"))
    {
      if(argc > 2) {
        Tcl_SetResult(interp, eval_expr(argv[2]), TCL_VOLATILE);
      }
    }

    /* exit [exit_code] [closewindow] [force]
     *   Exit the program, ask for confirm if current file modified.
     *   if exit_code is given exit with its value, otherwise use 0 exit code
     *   if 'closewindow' is given close the window, otherwise leave with a blank schematic
     *   when closing the last remaining window
     *   if 'force' is given do not ask before closing modified schematic windows/tabs
     *   This command returns the list of remaining open windows in addition to main window */
    else if(!strcmp(argv[1], "exit"))
    {
      int closewindow = 0;
      int force = 0;
      const char *exit_status = "0";

      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      for(i = 2; i < argc; ++i) {
        if(!strcmp(argv[i], "closewindow")) closewindow = 1;
        if(!strcmp(argv[i], "force")) force = 1;
        if(strpbrk(argv[i], "0123456789-")) exit_status = argv[i];
      }
      /* issue 1924: a window inside a walk of the hierarchy is not closed, and it is not
       * swapped into another window and closed there either: refused before anything moves
       * (window_close_refused(), xinit.c). One road passes: `force` on the road that ENDS
       * THE PROCESS (the main window, nothing to swap in, closewindow). A script that asks
       * for the end gets it, and the walk never comes back to anything. */
      if(xctx->walk_hold &&
         !(force && closewindow && !strcmp(xctx->current_win_path, ".drw") &&
           !(get_window_count() > 0 && first_swappable_ctx() >= 0)) &&
         window_close_refused(xctx)) {
        Tcl_SetResult(interp, my_itoa(get_window_count()), TCL_VOLATILE);
        return TCL_OK;
      }
      /* issue 1716 G1: File > Close and, with the tabbed interface on, the main window's close
       * button (`xschem exit closewindow`) end a live fluid drag first, so the UNSAVED prompt below sees
       * it -- see end_live_fluid_drag() (callback.c). A forced exit has answered already.
       * issue 2113: the hand's two entries (the tab menu's `Close tab`, File > `Close
       * schematic`) have given a move or a copy up before they come here (`xschem
       * give_up_under_way door`), so this finds nothing; a typed `xschem exit` keeps this rule. */
      if(!force) end_live_fluid_drag();
      /* issue 2077: File > `Close schematic` and the tab menu's `Close` (this command with no
       * `closewindow` and no `force`) in a tab that shows a block asked `<bench>: UNSAVED data:
       * want to exit?` about the bench another tab is still editing, where Ctrl-w closes
       * without a word. The same condition is asked here (carried_levels_release(), save.c):
       * when it holds the tab lets its record of those sheets go, no file is touched, and
       * nothing below finds an edit to ask about. Otherwise nothing changes. */
      if(!force && !closewindow && has_x && !windows_in_walk()) {
        /* issue 2107: the same rule in the two states that were left: a tab that went up to
         * the bench and came down with nothing edited closes with no box
         * (carried_levels_release_wide()); with the block edited the box below names the
         * block alone (close_names_own_sheets(), taken off at the end of this arm) */
        if(!carried_levels_release() && !carried_levels_release_wide()) close_names_own_sheets(1);
      }
      if(!strcmp(xctx->current_win_path, ".drw")) {
        /* non tabbed interface */
        if(!tclgetboolvar("tabbed_interface")) {
          int wc = get_window_count();
          dbg(1, "wc=%d\n", wc);
          /* issue 0847: "another window exists" is not enough -- if every other window is
           * a WAVEFORM VIEWER there is nothing to swap in, and swapping one in teleports
           * the viewer's buffer into this window and destroys the viewer's own toplevel.
           * Fall through to the clear/quit arm instead and leave the viewer alone. */
          if(wc > 0 && first_swappable_ctx() >= 0) {
            if(!force && hierarchy_modified()) {
              ask_drop_unsaved();
            }
            if(force || !hierarchy_modified() || !strcmp(tclresult(), "ok")) {
              if(has_x) tcleval("store_geom [xschem get topwindow] [xschem get current_name]");
              swap_windows(0);
              set_modify(0); /* set modified status to 0 to avoid another confirm in following line */
              new_schematic("destroy", xctx->current_win_path, NULL, 0);
              draw();
            }
          } else {
            if(!force && hierarchy_modified()) {
              ask_drop_unsaved();
            }
            if(force || !hierarchy_modified() || !strcmp(tclresult(), "ok")) {
               if(closewindow) {
                 char s[40];
                 /* action-log (file-menu plan): the session ends here -- the
                  * one place every quit path (menu Close/Quit, WM close
                  * button, typed `xschem exit`) funnels through before the
                  * process dies. Logged with closewindow+force so a sourced
                  * full-session replay terminates deterministically, with no
                  * confirm dialog. */
                 log_action("xschem exit closewindow force");
                 my_snprintf(s, S(s), "exit %s", exit_status); /* xwin_exit() saves window geometry */
                 tcleval(s);
               }
               else {
                 if(has_x) tcleval("store_geom [xschem get topwindow] [xschem get current_name]");
                 clear_schematic(0, 0);
                 last_sheet_given_up(); /* issue 2002 */
               }
            }
          }
        }
        /* tabbed interface */
        else {
          int wc = get_window_count();
          dbg(1, "wc=%d\n", wc);
          /* issue 0847, tabbed twin of the guard above. This is the arm the Cadence
           * workarea actually takes (tabbed_interface defaults to 1). */
          if(wc > 0 && first_swappable_ctx() >= 0) {
            if(has_x && !force && hierarchy_modified()) {
              ask_drop_unsaved();
            }
            if(!has_x || force || !hierarchy_modified() || !strcmp(tclresult(), "ok")) {
              if(has_x) tcleval("store_geom [xschem get topwindow] [xschem get current_name]");
              swap_tabs();
              set_modify(0);
              new_schematic("destroy", xctx->current_win_path, NULL, 1);
            }
          } else {
            if(has_x && !force && hierarchy_modified()) {
              ask_drop_unsaved();
            }
            if(!has_x || force || !hierarchy_modified() || !strcmp(tclresult(), "ok")) {
               if(closewindow) {
                 char s[40];
                 /* action-log (file-menu plan): the session ends here -- the
                  * one place every quit path (menu Close/Quit, WM close
                  * button, typed `xschem exit`) funnels through before the
                  * process dies. Logged with closewindow+force so a sourced
                  * full-session replay terminates deterministically, with no
                  * confirm dialog. */
                 log_action("xschem exit closewindow force");
                 my_snprintf(s, S(s), "exit %s", exit_status); /* xwin_exit() saves window geometry */
                 tcleval(s);
               }
               else {
                 if(has_x) tcleval("store_geom [xschem get topwindow] [xschem get current_name]");
                 clear_schematic(0, 0);
                 last_sheet_given_up(); /* issue 2002 */
               }
            }
          }
        }
      } else {
        if(force) set_modify(0); /* avoid ask to save downstream */
        if(has_x) tcleval("store_geom [xschem get topwindow] [xschem get current_name]");
        new_schematic("destroy", xctx->current_win_path, NULL, 1);
      }
      close_names_own_sheets(0); /* issue 2107 */
      Tcl_SetResult(interp, my_itoa(get_window_count()), TCL_VOLATILE);
    }

    /* expandlabel lab
     *   Expand vectored labels/instance names:
     *   xschem expandlabel {2*A[3:0]} --> A[3],A[2],A[1],A[0],A[3],A[2],A[1],A[0] 8
     *   last field is the number of bits
     *   since [ and ] are TCL special characters argument must be quoted with { and } */
    else if(!strcmp(argv[1], "expandlabel"))
    {
      int tmp;
      size_t llen;
      char *result=NULL;
      const char *l;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        l = expandlabel(argv[2], &tmp);
        llen = strlen(l);
        dbg(1, "l=%s\n", l ? l : "<NULL>");
        result = my_malloc(_ALLOC_ID_, llen + 30);
        my_snprintf(result, llen + 30, "%s %d", l, tmp);
        Tcl_SetResult(interp, result, TCL_VOLATILE);
        my_free(_ALLOC_ID_, &result);
      }
    }
    else { *cmd_found = 0;}
  return TCL_OK;
}

/* `xschem f...` commands, moved verbatim from the xschem() dispatcher
 * (dispatcher decomposition batch 2). Sets *cmd_found = 0 when argv[1]
 * matches no command in this group; early returns propagate unchanged. */
static int xschem_cmds_f(Tcl_Interp *interp, int argc, const char *argv[], int *cmd_found)
{
    /* fill_reset [nodraw]
     *   After setting tcl array pixdata(n) reset fill patterns on all layers
     *   If 'nodraw' is given do not redraw window.
     */
    if(!strcmp(argv[1], "fill_reset"))
    {
      int dr = 1;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /* ISSUE 1492. free_gc() -> XFreeGC(display, xctx->gc[i]) was the measured fault
       * (xinit.c), and create_gc() right after it is the same hazard from the other side.
       * A fill pattern IS a stipple bitmap attached to a GC: with has_x 0 create_gc()
       * never ran, every xctx->gc[] and xctx->gcstipple[] is 0, and there is nothing to
       * reset. Refusing rather than no-opping because this verb has no other effect --
       * init_pixdata() alone would leave the Tcl-side pixdata array copied into a C array
       * that only create_gc() ever reads, and report success for a reset that did not
       * happen. See doc/claude/issues/1492-*.md */
      if(scheduler_needs_x_reject(interp, "fill_reset")) return TCL_ERROR;
      init_pixdata();
      free_gc();
      create_gc();
      enable_layers();
      build_colors(0.0, 0.0);
      resetwin(1, 0, 1, 0, 0);  /* recreate pixmap. resetwin(create_pixmap, clear_pixmap, force, w, h) */
      if(argc > 2 && !strcmp(argv[2], "nodraw")) dr = 0;
      if(dr) draw();
    }
    /* fill_type n fill_type [nodraw]
     *   Set fill type for layer 'n', fill_type may be 'solid' or 'stipple' or 'empty'
     *   If 'nodraw' is given do not redraw window.
     */
    else if(!strcmp(argv[1], "fill_type"))
    {
      int dr = 1;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 3) {
        int n = atoi(argv[2]);
        if(n >=0 && n < cadlayers) {
          if(!strcmp(argv[3], "solid")) xctx->fill_type[n]=1;
          else if(!strcmp(argv[3], "stipple")) xctx->fill_type[n]=2;
          else if(!strcmp(argv[3], "empty")) xctx->fill_type[n]=0;
          /* NO DISPLAY, NO GCs TO REBUILD -- but the fill type itself still means
           * something (fix round; issue 1492's family, the sibling of `fill_reset` twenty
           * lines above). free_gc() -> XFreeGC(display, xctx->gc[i]) and create_gc() ->
           * XCreateBitmapFromData() are unguarded, and with has_x 0 every gc[] is 0, so
           * `xschem fill_type 4 solid` KILLED THE PROCESS -- measured on both has_x == 0
           * arms, the same frame 1492 files for fill_reset. The implement round's sweep
           * could not see it because it drove every verb BARE and this body is inside
           * `if(argc > 3)`.
           * ⚠ IT GUARDS RATHER THAN REFUSES, and that is deliberate: unlike the four
           * verbs that ARE their X effect, xctx->fill_type[] is read by the HEADLESS
           * exporters too -- psprint.c (`xctx->fill_pattern && xctx->fill_type[layer]`,
           * four sites) and svgdraw.c (three) -- so `xschem fill_type <n> solid` followed
           * by `xschem print ps` is real, display-free work a user asked for, and
           * refusing it would be acceptance criterion 3's other failure. Only the GC
           * rebuild is skipped. build_colors() and resetwin() are already has_x-guarded
           * inside, enable_layers() touches no X, and draw()'s Xlib block is likewise
           * inside `if(has_x)`, so they stay outside the guard and keep working.
           * See doc/claude/issues/1492-*.md and receipts/A-verify.md */
          if(has_x) {
            free_gc();
            create_gc();
          }
          enable_layers();
          build_colors(0.0, 0.0);
          resetwin(1, 0, 1, 0, 0);  /* recreate pixmap. resetwin(create_pixmap, clear_pixmap, force, w, h) */
          if(argc > 4 && !strcmp(argv[4], "nodraw")) dr = 0;
          if(dr) draw();
        }
      }
    }

    /* find_nth string sep quote keep_quote n
     *   Find n-th field string separated by characters in sep. 1st field is in position 1
     *   do not split quoted fields (if quote characters are given) and return unquoted.
     *   xschem find_nth {aaa,bbb,ccc,ddd} {,} 2  --> bbb
     *   xschem find_nth {aaa, "bbb, ccc" , ddd} { ,} {"} 2  --> bbb, ccc
     */
    else if(!strcmp(argv[1], "find_nth"))
    {
      if(argc > 6) {
        Tcl_SetResult(interp, find_nth(argv[2], argv[3], argv[4], atoi(argv[5]), atoi(argv[6])), TCL_VOLATILE);
      }
    }

    /* flip [x0 y0]
     *   Flip selection horizontally around point x0 y0.
     *   if x0, y0 not given use mouse coordinates */
    else if(!strcmp(argv[1], "flip"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /* flip-during-move/copy: mirror the whole in-flight selection about the shared gesture pivot.
       * These two mid-gesture arms stay RAW -- they are sub-steps of a move/copy logged at that
       * gesture's END (issue 0069), NOT the standalone verb, so they must NOT cross the
       * perform_action boundary (routing them would spuriously emit `xschem flip x y` mid-drag and
       * double-count the move-END line). They need no readonly gate: being in STARTMOVE/STARTCOPY
       * means an edit is already in progress, impossible on a read-only schematic, and the only
       * commit path `xschem move_objects end` is itself readonly-refused at the move_objects command
       * gate (covering start/step/end/abort). */
      if(xctx->ui_state & STARTMOVE) move_objects(FLIP,0,0,0);
      else if(xctx->ui_state & STARTCOPY) copy_objects(FLIP);
      /* standalone verb: the single mutation boundary (Refactor B atom 7, run_core above) owns the
       * readonly gate + the ONE `xschem flip x0 y0` log site (core_log_action formats the pivot) +
       * the rebuild+seed-pivot+START+FLIP+END effect. run_core resolves the pivot from argv[2]/
       * argv[3] (else the mouse coords) exactly as this branch used to, so passing the branch's own
       * argc/argv straight through is byte-identical. The Edit menu (bare `xschem flip`), the context
       * menu and the command palette reach here; the Shift-F key, the Alt-F group transform and the
       * verb-noun apply reach the same boundary from callback.c, each carrying its own pivot. flip is
       * the SECOND arg-carrying verb on the boundary, a near-clone of rotate (atom 6) -- issue 0068's
       * "Shift-F logs nothing" note is now stale (Shift-F logs here too). */
      else return perform_action("flip", argc, argv);
      Tcl_ResetResult(interp);   /* only the mid-gesture arms fall through to here */
    }

    /* flip_in_place
     *   Flip selection horizontally, each object around its center */
    else if(!strcmp(argv[1], "flip_in_place"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /* flip-during-move/copy: flip each object about its own center. These two mid-gesture
       * arms stay RAW -- they are sub-steps of a move/copy logged at that gesture's END
       * (issue 0069), NOT the standalone verb, so they must NOT cross the perform_action
       * boundary (routing them would spuriously emit `xschem flip_in_place` mid-drag and
       * double-count the move-END line). They need no readonly gate: being in STARTMOVE/
       * STARTCOPY means an edit is already in progress, which a read-only schematic never
       * permits, and the transform is preview-only -- push_undo/set_modify fire only in
       * move_objects(END), which is itself readonly-refused at the move_objects command gate. */
      if(xctx->ui_state & STARTMOVE) move_objects(FLIP|ROTATELOCAL,0,0,0);
      else if(xctx->ui_state & STARTCOPY) copy_objects(FLIP|ROTATELOCAL);
      /* standalone verb: the single mutation boundary (Refactor B atom 4, run_core above) owns
       * the readonly gate + the ONE `xschem flip_in_place` log site + the rebuild+START+
       * FLIP|ROTATELOCAL+END effect. The Edit menu / context menu / command palette reach here
       * via `xschem flip_in_place`; the Alt-F key + verb-noun apply reach the same boundary from
       * callback.c. Exact mirror of the rotate_in_place branch above. */
      else return perform_action("flip_in_place", argc, argv);
      Tcl_ResetResult(interp);   /* only the mid-gesture arms fall through to here */
    }

    /* flipv [x0 y0]
     *   Flip selection vertically around point x0 y0.
     *   if x0, y0 not given use mouse coordinates */
    else if(!strcmp(argv[1], "flipv"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /* flipv-during-move/copy: a net vertical mirror = 180 rotate + horizontal flip of the whole
       * in-flight selection about the shared gesture pivot. These two mid-gesture arms stay RAW --
       * they are sub-steps of a move/copy logged at that gesture's END (issue 0069), NOT the
       * standalone verb, so they must NOT cross the perform_action boundary (routing them would
       * spuriously emit `xschem flipv x y` mid-drag and double-count the move-END line). They need no
       * readonly gate: being in STARTMOVE/STARTCOPY means an edit is already in progress, impossible
       * on a read-only schematic, and the only commit path `xschem move_objects end` is itself
       * readonly-refused at the move_objects command gate (covering start/step/end/abort). */
      if(xctx->ui_state & STARTMOVE) {
        move_objects(ROTATE,0,0,0);
        move_objects(ROTATE,0,0,0);
        move_objects(FLIP,0,0,0);
      }
      else if(xctx->ui_state & STARTCOPY) {
        copy_objects(ROTATE);
        copy_objects(ROTATE);
        copy_objects(FLIP);
      }
      /* standalone verb: the single mutation boundary (Refactor B atom 8, run_core above) owns the
       * readonly gate + the ONE `xschem flipv x0 y0` log site (core_log_action formats the pivot) +
       * the rebuild+seed-pivot+START+ROTATE+ROTATE+FLIP+END effect (net vertical mirror). run_core
       * resolves the pivot from argv[2]/argv[3] (else the mouse coords) exactly as this branch used
       * to, so passing the branch's own argc/argv straight through is byte-identical. The Edit menu
       * (bare `xschem flipv`), the context menu and the command palette reach here; the Shift-V key
       * and the verb-noun apply reach the same boundary from callback.c, each carrying its own pivot.
       * flipv is the THIRD and LAST arg-carrying pivot verb -- the mirror of flip (atom 7); after atom
       * 8 the whole transform sextet (rotate/flip/flipv x pivot + in-place) is on the boundary. flipv
       * has NO group form (unlike rotate/flip), so callback.c has only two entry sites, not three. */
      else return perform_action("flipv", argc, argv);
      Tcl_ResetResult(interp);   /* only the mid-gesture arms fall through to here */
    }

    /* flipv_in_place
     *   Flip selection vertically, each object around its center */
    else if(!strcmp(argv[1], "flipv_in_place"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /* flipv-during-move/copy: a net vertical mirror = a 180 rotate + a horizontal flip, each
       * object about its own centre. These two mid-gesture arms stay RAW -- they are sub-steps
       * of a move/copy logged at that gesture's END (issue 0069), NOT the standalone verb, so
       * they must NOT cross the perform_action boundary (routing them would spuriously emit
       * `xschem flipv_in_place` mid-drag and double-count the move-END line). They need no
       * readonly gate: being in STARTMOVE/STARTCOPY means an edit is already in progress, which
       * a read-only schematic never permits, and the transform is preview-only -- push_undo/
       * set_modify fire only in move_objects(END), which is itself readonly-refused at the
       * move_objects command gate. */
      if(xctx->ui_state & STARTMOVE) {
        move_objects(ROTATE|ROTATELOCAL,0,0,0);
        move_objects(ROTATE|ROTATELOCAL,0,0,0);
        move_objects(FLIP|ROTATELOCAL,0,0,0);
      }
      else if(xctx->ui_state & STARTCOPY) {
        copy_objects(ROTATE|ROTATELOCAL);
        copy_objects(ROTATE|ROTATELOCAL);
        copy_objects(FLIP|ROTATELOCAL);
      }
      /* standalone verb: the single mutation boundary (Refactor B atom 5, run_core above) owns
       * the readonly gate + the ONE `xschem flipv_in_place` log site + the rebuild+START+
       * ROTATE|ROTATELOCAL x2 + FLIP|ROTATELOCAL + END effect. The Edit menu / context menu /
       * command palette reach here via `xschem flipv_in_place`; the Alt-V key + verb-noun apply
       * reach the same boundary from callback.c. Mirror of the flip_in_place branch above, but
       * three move_objects calls (net vertical mirror) instead of one. */
      else return perform_action("flipv_in_place", argc, argv);
      Tcl_ResetResult(interp);   /* only the mid-gesture arms fall through to here */
    }

    /* floaters_from_selected_inst
     *   flatten to current level selected instance texts */
    else if(!strcmp(argv[1], "floaters_from_selected_inst"))
    {
      /* Route through the single mutation boundary (Refactor B atom 10, run_core above):
       * the readonly gate + the flatten-texts effect (floaters_from_selected_inst, which
       * owns its OWN push_undo/set_modify/draw) + the ONE bare `xschem floaters_from_selected_inst`
       * log site (core_log_action's DEFAULT %s form) all live in perform_action. The Symbol
       * menu (hand-written -command) and the command palette (raw) reach here via
       * `xschem floaters_from_selected_inst`; there is NO key entry point. NB this branch
       * NEVER HAD a scheduler_readonly_reject -- floaters mutates, so the boundary's generic
       * gate CLOSES a scattered 0041/0051-class read-only gap (it now correctly refuses on a
       * read-only cell), the one deliberate behaviour delta of this atom. */
      return perform_action("floaters_from_selected_inst", argc, argv);
    }

    /* fluid_snapshot arm
     *   Track-D (D6) single-pass harness: arm the fluid gesture START snapshot on the CURRENT
     *   geometry (no drag), so a subsequent `xschem fluid_pass <name>` can run one END-cleanup
     *   pass in isolation. Returns 1 if a valid snapshot was armed (needs fluid_editing on and
     *   >=1 instance pin), else 0. Arm on the PRISTINE scene BEFORE creating the novel copper a
     *   novelty-scoped pass (straighten, ...) is meant to reshape. */
    else if(!strcmp(argv[1], "fluid_snapshot"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2 && !strcmp(argv[2], "arm")) {
        int armed = fluid_harness_snapshot_arm();
        Tcl_SetResult(interp, armed ? "1" : "0", TCL_STATIC);
      } else {
        Tcl_SetResult(interp, "usage: xschem fluid_snapshot arm", TCL_STATIC);
        return TCL_ERROR;
      }
    }

    /* fluid_pass <name>
     *   Track-D (D6) single-pass harness: run one END-cleanup pass (by table name: ripup_
     *   foreign_pin_short, prune_shorting_anchor_tails, remove_redundant_loops, prune_anchor_
     *   tails, straighten_reversals, collapse_axis_overshoot_stub, prune_novel_orphan_stub)
     *   against the current schematic. Returns the pass's changed-count, 0 when it fail-safe-
     *   declines (no armed snapshot -- gate enforcement), or errors for an unknown / MANUAL_SITE
     *   name. */
    else if(!strcmp(argv[1], "fluid_pass"))
    {
      int changed;
      char buf[32];
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc <= 2) {
        Tcl_SetResult(interp, "usage: xschem fluid_pass <name>", TCL_STATIC);
        return TCL_ERROR;
      }
      changed = fluid_harness_run_pass(argv[2]);
      if(changed < 0) {
        Tcl_SetResult(interp, "xschem fluid_pass: unknown or non-driver (MANUAL_SITE) pass name",
                      TCL_STATIC);
        return TCL_ERROR;
      }
      my_snprintf(buf, S(buf), "%d", changed);
      Tcl_SetResult(interp, buf, TCL_VOLATILE);
    }

    /* fluid_trace start <path> | stop | status
     *   Runtime FLUID_TRACE control for the Help>Debug menu (issue 0123). `start <path>` opens a
     *   fresh (truncated) trace file and enables tracing; `stop` flush+closes and disables; `status`
     *   reports on/off. start returns the open path (or "" on failure), stop the last path -- so the
     *   caller can echo the filename in the CIW. No xctx needed: the trace file is process-global.
     *   load | write | select | box: what the replay of a test case needs (issue 1817,
     *   fluid_case.tcl): read and write a sheet with its wires as they are, put one object into
     *   the selection with its bits, give an instance the box it had. */
    else if(!strcmp(argv[1], "fluid_trace"))
    {
      if(argc > 2 && !strcmp(argv[2], "start")) {
        const char *p = fltrace_runtime_start(argc > 3 ? argv[3] : NULL);
        Tcl_SetResult(interp, (char *)(p ? p : ""), TCL_VOLATILE);
      } else if(argc > 2 && !strcmp(argv[2], "stop")) {
        const char *p = fltrace_runtime_stop();
        Tcl_SetResult(interp, (char *)(p ? p : ""), TCL_VOLATILE);
      } else if(argc > 2 && !strcmp(argv[2], "status")) {
        Tcl_SetResult(interp, fluid_trace_on() ? "on" : "off", TCL_STATIC);
      } else if(argc > 3 && xctx && !strcmp(argv[2], "load")) {
        int ret;
        if(argc > 5 && atof(argv[5]) > 0.0) { xctx->zoom = atof(argv[5]); xctx->mooz = 1 / xctx->zoom; }
        ret = load_sheet_as_is(argv[3]);
        if(argc > 4) xctx->manhattan_lines = atoi(argv[4]);
        Tcl_SetResult(interp, ret ? "1" : "0", TCL_STATIC);
      } else if(argc > 3 && xctx && !strcmp(argv[2], "write")) {
        Tcl_SetResult(interp, write_sheet_copy(argv[3]) ? "1" : "0", TCL_STATIC);
      } else if(argc > 6 && xctx && !strcmp(argv[2], "select")) {
        Tcl_SetResult(interp, fluid_case_select(argc, argv) ? "1" : "0", TCL_STATIC);
      } else if(argc > 7 && xctx && !strcmp(argv[2], "box")) {
        Tcl_SetResult(interp, fluid_case_box(atoi(argv[3]), atof(argv[4]), atof(argv[5]), atof(argv[6]),
                                             atof(argv[7])) ? "1" : "0", TCL_STATIC);
      } else {
        Tcl_SetResult(interp, "usage: xschem fluid_trace start <path> | stop | status | load <file> [<manhattan_lines> <zoom>] | "
          "write <file> | select <type> <layer> <index> <bits> [<point flags>] | "
          "box <index> <x1> <y1> <x2> <y2>", TCL_STATIC);
        return TCL_ERROR;
      }
    }

    /* flylines net <name> | at <x> <y>
     *   Read-only net-connectivity query backing the hover fly-line overlay
     *   (doc/claude/specs/hover_flylines.md, suggestions/flyline_implementation_plan.md).
     *   Returns a Tcl dict: net {N} members {{type n pin x y}...} clusters {...} segments {...}.
     *   INVARIANT (C1): pure read-only -- must NEVER write hilight_table, inst.color, .sel,
     *   the modify flag, or saved bytes. A0: skeleton (empty dict). */
    else if(!strcmp(argv[1], "flylines"))
    {
      const char *netname = NULL;   /* points into xctx data; do not free */
      Selected pick; int have_pick = 0;   /* the hovered object (at-form), used to pick the hub */
      double mx = 0.0, my = 0.0;    /* at-form pointer coords (the cursor hub); unused by net-form */
      FlyResult res;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 3) {
        Tcl_SetResult(interp,
                      "usage: xschem flylines net <name> | at <x> <y> | shown | origin | seg0",
                      TCL_STATIC);
        return TCL_ERROR;
      }
      /* `flylines shown`: introspect the on-screen overlay (Track B) -- the net whose fly-line
       * star is currently drawn, or "" if none. Read-only; no netlist needed. */
      if(!strcmp(argv[2], "shown")) {
        Tcl_SetResult(interp, xctx->fly_shown_net ? xctx->fly_shown_net : "", TCL_VOLATILE);
        return TCL_OK;
      }
      /* `flylines origin`: the world-coord ORIGIN (hub point) of the star currently drawn on
       * screen -- fly_seg[0],fly_seg[1] -- or "" when nothing is drawn. Lets a render test observe
       * that the drawn origin tracks the cursor (the `shown` net name alone cannot). Read-only. */
      if(!strcmp(argv[2], "origin")) {
        char ob[128];
        if(xctx->fly_nseg > 0 && xctx->fly_seg)
          my_snprintf(ob, S(ob), "%.16g %.16g", xctx->fly_seg[0], xctx->fly_seg[1]);
        else ob[0] = '\0';
        Tcl_SetResult(interp, ob, TCL_VOLATILE);
        return TCL_OK;
      }
      /* `flylines seg0`: the full first drawn segment "x1 y1 x2 y2" (origin -> its destination),
       * or "" when none. Exposes the DESTINATION too, so a render test can catch a cheap-slide
       * that keeps stale destinations (e.g. an over-broad hub-cluster match). Read-only. */
      if(!strcmp(argv[2], "seg0")) {
        char ob[128];
        if(xctx->fly_nseg > 0 && xctx->fly_seg)
          my_snprintf(ob, S(ob), "%.16g %.16g %.16g %.16g",
                      xctx->fly_seg[0], xctx->fly_seg[1], xctx->fly_seg[2], xctx->fly_seg[3]);
        else ob[0] = '\0';
        Tcl_SetResult(interp, ob, TCL_VOLATILE);
        return TCL_OK;
      }
      prepare_netlist_structs(0);   /* populate wire[].node / inst[].node / node_table */
      if(!strcmp(argv[2], "net")) {
        if(argc < 4) {
          Tcl_SetResult(interp, "usage: xschem flylines net <name>", TCL_STATIC);
          return TCL_ERROR;
        }
        /* validate the name is a real net in this schematic (same test hilight_netname uses) */
        if(bus_node_hash_lookup(argv[3], "", XLOOKUP, 0, "", "", "", "")) netname = argv[3];
      } else if(!strcmp(argv[2], "at")) {
        if(argc < 5) {
          Tcl_SetResult(interp, "usage: xschem flylines at <x> <y>", TCL_STATIC);
          return TCL_ERROR;
        } else {
          mx = atof(argv[3]); my = atof(argv[4]);   /* the (x,y) IS the "mouse": cursor hub */
          pick = find_closest_obj(mx, my, 1);
          have_pick = 1;
          netname = flyline_net_of(pick.type, pick.n, pick.col);
        }
      } else {
        Tcl_SetResult(interp, "usage: xschem flylines net <name> | at <x> <y>", TCL_STATIC);
        return TCL_ERROR;
      }
      /* All connectivity / clustering / segment logic lives in flyline.c (shared verbatim with
       * the on-screen overlay). flyline_compute() is pure read-only (invariant C1); here we only
       * format its FlyResult into the query dict:
       *   net {N} global 0|1 capped 0|1 members {{kind idx pin x y}...}
       *   clusters {{members {idx...} anchor {x y}}...} segments {{x1 y1 x2 y2}...}. */
      flyline_compute(netname, have_pick, have_pick ? &pick : NULL, mx, my, &res);
      {
        Tcl_DString memds, cluds, segds;
        char buf[128];
        int a, c, m;
        Tcl_DStringInit(&memds);
        Tcl_DStringInit(&cluds);
        Tcl_DStringInit(&segds);
        /* members in build order (list index == member handle) */
        for(a = 0; a < res.nmem; ++a) {
          my_snprintf(buf, S(buf), "%s{%s %d %d %.16g %.16g}", Tcl_DStringLength(&memds) ? " " : "",
                      res.mem[a].kind == 0 ? "wire" : "pin", res.mem[a].idx, res.mem[a].pin,
                      res.mem[a].x, res.mem[a].y);
          Tcl_DStringAppend(&memds, buf, -1);
        }
        /* one {members {..} anchor {x y}} per cluster, in ordinal order */
        for(c = 0; c < res.nclu; ++c) {
          int first = 1;
          Tcl_DStringAppend(&cluds, c ? " {members {" : "{members {", -1);
          for(m = 0; m < res.nmem; ++m) {
            if(res.clu[m] != c) continue;
            my_snprintf(buf, S(buf), "%s%d", first ? "" : " ", m);
            Tcl_DStringAppend(&cluds, buf, -1);
            first = 0;
          }
          my_snprintf(buf, S(buf), "} anchor {%.16g %.16g}}", res.cx[c], res.cy[c]);
          Tcl_DStringAppend(&cluds, buf, -1);
        }
        /* star segments hub -> nearest other clusters */
        for(a = 0; a < res.nseg; ++a) {
          my_snprintf(buf, S(buf), "%s{%.16g %.16g %.16g %.16g}", Tcl_DStringLength(&segds) ? " " : "",
                      res.sx1[a], res.sy1[a], res.sx2[a], res.sy2[a]);
          Tcl_DStringAppend(&segds, buf, -1);
        }
        Tcl_ResetResult(interp);
        Tcl_AppendResult(interp, "net {", res.net ? res.net : "",
                         "} global ", res.is_global ? "1" : "0", " capped ", res.capped ? "1" : "0",
                         " members {", Tcl_DStringValue(&memds), "} clusters {",
                         Tcl_DStringValue(&cluds), "} segments {",
                         Tcl_DStringValue(&segds), "}", NULL);
        Tcl_DStringFree(&memds);
        Tcl_DStringFree(&cluds);
        Tcl_DStringFree(&segds);
      }
      flyline_result_free(&res);
    }

    /* fullscreen
     *   Toggle fullscreen modes: fullscreen with menu & status, fullscreen, normal */
    else if(!strcmp(argv[1], "fullscreen"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /* ISSUE 1492. toggle_fullscreen() (xinit.c) asks Tk for the toplevel's X id, walks
       * the window tree with XQueryTree(display, ...) -- the measured fault -- and then
       * sends the window manager two _NET_WM_STATE messages through window_state(display,
       * ...). All three need a server, and the Tk toplevel whose id it reads does not
       * exist with has_x 0 either. See doc/claude/issues/1492-*.md */
      if(scheduler_needs_x_reject(interp, "fullscreen")) return TCL_ERROR;
      if(argc > 2) toggle_fullscreen(argv[2]);
      else toggle_fullscreen(".drw");
      Tcl_ResetResult(interp);
    }
    else { *cmd_found = 0;}
  return TCL_OK;
}

/* issue 1618 -- resolve the attribute string of a layered graphic object for
 * `xschem getprop line|poly|arc <layer> <index> [token] [with_quotes]`.
 *
 * Returns the object's prop_ptr and sets *ok = 1. The returned pointer may be
 * NULL even on success: my_strdup() maps an empty attribute string to NULL, so a
 * prop-less object legitimately has none, and every caller must cope (the
 * whole-string form substitutes "", get_tok_value() already accepts NULL).
 *
 * On a layer or index out of range it leaves *ok = 0 and an error message in the
 * interpreter. The bounds discipline is deliberately the issue 0077 one the rect
 * getprop arm uses, and the same guard the sibling `setprop line|arc|poly` arms
 * apply to the same two coordinates -- a read arm that skipped it would
 * reintroduce exactly the 0077 OOB heap read on a new path.
 *
 * ONLY prop_ptr is read. dash, fill and bus are caches DERIVED from prop_ptr by
 * the setprop arms; a read must neither consult nor refresh them, and xLine has
 * no fill field at all, so there is nothing for a "fill" pseudo-token to mean on
 * a line. Geometry (x1/y1, the poly point arrays, the arc r/a/b) does not live in
 * prop_ptr and is reachable through `xschem object`, not here. */
static const char *getprop_gfx_prop(Tcl_Interp *interp, const char *type,
                 const char *layer_arg, const char *index_arg, int *ok)
{
  int count = -1;
  int c = atoi(layer_arg);
  int n = atoi(index_arg);
  *ok = 0;
  if(c >= 0 && c < cadlayers) {
    if(!strcmp(type, "line")) count = xctx->lines[c];
    else if(!strcmp(type, "poly")) count = xctx->polygons[c];
    else count = xctx->arcs[c];
  }
  if(count < 0 || n < 0 || n >= count) {
    Tcl_AppendResult(interp, "xschem getprop: ", type, " not found: ", layer_arg, " ", index_arg, NULL);
    return NULL;
  }
  *ok = 1;
  if(!strcmp(type, "line")) return xctx->line[c][n].prop_ptr;
  else if(!strcmp(type, "poly")) return xctx->poly[c][n].prop_ptr;
  else return xctx->arc[c][n].prop_ptr;
}

/* `xschem g...` commands, moved verbatim from the xschem() dispatcher
 * (dispatcher decomposition batch 2). Sets *cmd_found = 0 when argv[1]
 * matches no command in this group; early returns propagate unchanged. */
static int xschem_cmds_g(Tcl_Interp *interp, int argc, const char *argv[], int *cmd_found)
{
  int i;
    /************ xschem get subcommands *************/
    /* get var
     *   Get C variable/constant 'var' */
    if(!strcmp(argv[1], "get"))
    {
      if(argc > 2) {
        switch(argv[2][0]) {
          case 'a':
          if(!strcmp(argv[2], "actionlog_filename")) { /* path of the open action log, empty if disabled */
            Tcl_SetResult(interp, actionlog_filename, TCL_VOLATILE);
          }
          /* (xschem get actionlog_suppress) how deep the scopes are that write no line into the
           * session log (a replay: `xschem log_action -suppress push`); 0 when lines are written.
           * Asked by a door that writes its line later than its press (issue 2125,
           * ase::ui::run_for_current): a press made inside such a scope writes none. */
          else if(!strcmp(argv[2], "actionlog_suppress")) {
            Tcl_SetResult(interp, my_itoa(actionlog_suppress), TCL_VOLATILE);
          }
          /* (xschem get action_pos) the ONE position a press acts at, as a list `x y` in schematic
           * coordinates (issue 2162): what action_pos() in callback.c answers. The crosshair's
           * point when the crosshair stands for the pointer (action_follows_crosshair()), the
           * unsnapped pointer otherwise; each number written as `xschem get mousex` writes it.
           * A pick written in Tcl that asks "which object does this click take" asks here, so it
           * takes the object the hover outline is on, as a click in C does. It is not the snapped
           * pair: with no crosshair standing for the pointer a pick stays at the pointer itself
           * (issue 1303: a snapped pick names another device). */
          else if(!strcmp(argv[2], "action_pos")) {
            char b[160];
            double ax, ay;
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            action_pos(&ax, &ay);
            my_snprintf(b, S(b), "%.8g %.8g", ax, ay);
            Tcl_SetResult(interp, b, TCL_VOLATILE);
          }
          /* (xschem get annot_show) annotation-class visibility mask: bit0 device OP
           * info -- hide=op AND content-classified branch currents (issue 0678) --
           * bit1 node voltages (hide=voltage and content-classified node voltages).
           * See the shared text visibility predicate in actions.c and the grouping in
           * annot_class_mask beside it, and doc/claude/specs/op_annotation.md. */
          else if(!strcmp(argv[2], "annot_show")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->annot_show), TCL_VOLATILE);
          }
          /* (xschem get annot_root) issue 0688: the ROOT schematic the annotation
           * mask was armed for, or "" when the mask is off or was never armed
           * through `xschem set annot_show` (an xschemrc `set annot_show` is not
           * stamped -- decision D2). This is the witness for "the mask belongs to
           * the loaded sheet": nothing else a script can read distinguishes an
           * armed-here mask from one left over from another cellview. */
          else if(!strcmp(argv[2], "annot_root")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, xctx->annot_root ? xctx->annot_root : "", TCL_VOLATILE);
          }
          /* (xschem get annot_voltage_layer) the layer a CONTENT-classified node
           * voltage renders in, overriding the text's own layer= (issue 0615).
           * Default 9. Out of [1, cadlayers) means no override. See the shared
           * annotation-colour helper in actions.c. */
          else if(!strcmp(argv[2], "annot_voltage_layer")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->annot_voltage_layer), TCL_VOLATILE);
          }
          /* (xschem get annot_overlay_count) monotonic count of OP-annotation
           * blocks the shared reader approved (S9). draw()'s entire body is inside
           * if(has_x), so this is the only seam a headless or scripted check can
           * use to see the screen call site at all. Mirrors `get drawcount`. */
          else if(!strcmp(argv[2], "annot_overlay_count")) {
            char b[32];
            my_snprintf(b, S(b), "%u", annot_overlay_count);
            Tcl_SetResult(interp, b, TCL_VOLATILE);
          }
          /* (xschem get annot_overlay_flushes) monotonic count of WHOLESALE
           * OP-annotation cache flushes (S9b). The COMPANION of the count seam
           * above and not a duplicate of it: `annot_overlay_count` proves blocks
           * were RENDERED, this proves they were not rebuilt from scratch every
           * frame. Without it "invalidate correctly" and "delete the cache" are
           * indistinguishable to every check in the suite, and the measured
           * per-frame cost of the second regresses silently. */
          else if(!strcmp(argv[2], "annot_overlay_flushes")) {
            char b[32];
            my_snprintf(b, S(b), "%u", annot_overlay_flushes);
            Tcl_SetResult(interp, b, TCL_VOLATILE);
          }
          /* (xschem get annot_declutter_count) monotonic count of texts the 1244
           * declutter rung actually removed (issue 1257). The THIRD seam of this
           * family and not a duplicate of either: the two above say how much the
           * annotation overlay painted, this one says how much was taken away.
           * A Tcl status-line producer brackets one `update_all_sym_bboxes` +
           * `redraw` with two reads and believes the DELTA -- so "decluttering is
           * on, so other device text is hidden" is said only where the renderer
           * really hid something, instead of wherever the mask happened to carry
           * two bits. See actions.c for why the answer is a measurement and not a
           * second copy of the gate. */
          else if(!strcmp(argv[2], "annot_declutter_count")) {
            char b[32];
            my_snprintf(b, S(b), "%u", annot_declutter_count);
            Tcl_SetResult(interp, b, TCL_VOLATILE);
          }
          /* the sibling of `get rects` / `get lines` / `get polygons`, which existed;
           * `get arcs` did not, so a Tcl caller asking for an arc count got the empty
           * string with rc 0 (an unknown `get` does not error). Added for the issue-0172
           * emptiness legs, which must assert the arc they placed survived the open. */
          else if(!strcmp(argv[2], "arcs")) { /* (xschem get arcs n) number of arcs on layer 'n' */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(argc > 3) {
              int c = atoi(argv[3]);
              if(c >=0 && c < cadlayers) {
                Tcl_SetResult(interp, my_itoa(xctx->arcs[c]),TCL_VOLATILE);
              } else {
                Tcl_SetResult(interp, "xschem get arcs n: layer number out of range", TCL_STATIC);
                return TCL_ERROR;
              }
            } else {
              Tcl_SetResult(interp, "xschem get arcs n: give a layer number", TCL_STATIC);
              return TCL_ERROR;
            }
          }
          break;

          case 'b':
          if(!strcmp(argv[2], "backup_ahead")) { /* 1 while the sheet holds an edit its autosave file does not hold (the write was skipped or failed), issue 1952 */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->backup_ahead),TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "backlayer")) { /* number of background layer */
            Tcl_SetResult(interp, my_itoa(BACKLAYER), TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "bbox")) { /* bounding box schematic */
            xRect boundbox;
            char res[2048];
            calc_drawing_bbox(&boundbox, 0);
            my_snprintf(res, S(res), "%g %g %g %g", boundbox.x1, boundbox.y1, boundbox.x2, boundbox.y2);
            Tcl_SetResult(interp, res, TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "bbox_hilighted")) { /* bounding box of highlinhted objects */
            xRect boundbox;
            char res[2048];
            calc_drawing_bbox(&boundbox, 2);
            my_snprintf(res, S(res), "%g %g %g %g", boundbox.x1, boundbox.y1, boundbox.x2, boundbox.y2);
            Tcl_SetResult(interp, res, TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "bbox_selected")) { /* bounding box of selected objects */
            xRect boundbox;
            char res[2048];
            calc_drawing_bbox(&boundbox, 1);
            my_snprintf(res, S(res), "%g %g %g %g", boundbox.x1, boundbox.y1, boundbox.x2, boundbox.y2);
            Tcl_SetResult(interp, res, TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "build_date")) { /* time and date this file was built. */
            char date[] =  __DATE__ " : "  __TIME__;
            Tcl_SetResult(interp, date,  TCL_STATIC);
          }
          break;
          case 'c':
          if(!strcmp(argv[2], "cadlayers")) { /* number of layers */
            Tcl_SetResult(interp, my_itoa(cadlayers), TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "case_insensitive")) { /* case_insensitive symbol matching */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->case_insensitive), TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "change_lw")) { /* change line width when zooming */
            if(xctx->change_lw != 0 ) Tcl_SetResult(interp, "1",TCL_STATIC);
            else Tcl_SetResult(interp, "0",TCL_STATIC);
          }
          else if(!strcmp(argv[2], "color_ps")) { /* color postscript flag */
            if(color_ps != 0 ) Tcl_SetResult(interp, "1",TCL_STATIC);
            else Tcl_SetResult(interp, "0",TCL_STATIC);
          }
          else if(!strcmp(argv[2], "constr_mv")) { /* color postscript flag */
            if(xctx->constr_mv != 0 ) Tcl_SetResult(interp, "1",TCL_STATIC);
            else Tcl_SetResult(interp, "0",TCL_STATIC);
          }
          else if(!strcmp(argv[2], "current_dirname")) { /* directory name of current design */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, xctx->current_dirname, TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "current_name")) { /* name of current design (no library path) */
            /* optional <win> arg: read that window's context via the Phase-A context-borrow
             * primitive (no GUI side effects), then restore. Doubles as the borrow probe. */
            Xschem_ctx *borrowed = NULL;
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(argc > 3) borrowed = net_hilight_borrow_ctx(argv[3]);
            Tcl_SetResult(interp, xctx->current_name, TCL_VOLATILE); /* copies before restore */
            net_hilight_restore_ctx(borrowed);
          }
          /* (issue 0207) a byte-equivalent `actionlog_filename` arm used to sit here, under
           * `case 'c':`. The outer switch is on argv[2][0], so this arm was unreachable dead
           * code -- the live one is under `case 'a':` above. Removed, not moved. */
          else if(!strcmp(argv[2], "close_ends")) { /* 1 if `xschem exit closewindow` in the current window would end xschem */
            /* issue 1966: the test of the two arms of `xschem exit` that end the process (the main
             * window's own sheet, and no other schematic to bring into it: a Waveform Viewer is not
             * one, first_swappable_ctx()). Asked by session_close_ask (xschem.tcl) before the main
             * window's close button ends xschem with an unsaved ASE-L session. */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, (!strcmp(xctx->current_win_path, ".drw") &&
              !(get_window_count() > 0 && first_swappable_ctx() >= 0)) ? "1" : "0", TCL_STATIC);
          }
          else if(!strcmp(argv[2], "current_win_path")) { /* path of current tab/window (.drw, .x1.drw, ...) */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, xctx->current_win_path, TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "currsch")) { /* hierarchy level of current schematic (start at 0) */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->currsch),TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "cursor1_x")) { /* cursor 1 position */
            char c[70];
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            my_snprintf(c, S(c), "%g", xctx->graph_cursor1_x);
            Tcl_SetResult(interp, c, TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "cursor2_x")) { /* cursor 2 position */
            char c[70];
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            my_snprintf(c, S(c), "%g", xctx->graph_cursor2_x);
            Tcl_SetResult(interp, c, TCL_VOLATILE);
          }
          break;
          case 'd':
          if(!strcmp(argv[2], "deltax")) { /* current move/copy gesture x delta (diagnostic) */
            char s[128];
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            my_snprintf(s, S(s), "%.16g", xctx->deltax);
            Tcl_SetResult(interp, s, TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "deltay")) { /* current move/copy gesture y delta (diagnostic) */
            char s[128];
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            my_snprintf(s, S(s), "%.16g", xctx->deltay);
            Tcl_SetResult(interp, s, TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "debug_var")) { /* debug level (0 = no debug, 1, 2, 3,...) */
            Tcl_SetResult(interp, my_itoa(debug_var),TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "descend_error")) {
            /* issues 0249/0251/0254: WHY the last descend attempt on THIS context
             * refused. Empty = it succeeded, or none has run. A SECOND channel --
             * the "0"/"1" of `xschem descend` is load-bearing and is never widened.
             * Tokens: maxdepth, busy, no-selection, no-instance-selected,
             * multi-selection, missing-symbol:<name>, not-descendable:<type>,
             * no-schematic, save-cancelled, save-failed, iter-cancelled, load-failed.
             *   busy        = the dispatcher's semaphore gate blocked the call; the
             *                 C function never ran (nothing was attempted).
             *   load-failed = the hierarchy ALREADY ADVANCED and the load then
             *                 failed. Must NOT be read as "nothing happened": the
             *                 caller has to go_back (issue 0250).
             * A refusal RECORDS here whether or not it also speaks -- the annotation
             * class is deliberately silent (test_descend_inert_class.tcl). */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, xctx->descend_err, TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "draw_window")) { /* direct draw into window */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->draw_window),TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "drw_front_win")) { /* path of the context the main window shows: .drw, or with tabs its tab in front */
            Tcl_SetResult(interp, (char *)main_window_ctx_path(), TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "drawwindowid")) { /* X Window id this context draws into; compare numerically to [winfo id <canvas>] */
            char b[32];
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            my_snprintf(b, S(b), "%u", (unsigned int)xctx->window); /* XIDs fit in 32 bits; my_snprintf has no %lx */
            Tcl_SetResult(interp, b, TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "drawcount")) { /* monotonic count of full draw() runs; a test seam to detect a (missing) redraw */
            char b[32];
            my_snprintf(b, S(b), "%u", draw_count);
            Tcl_SetResult(interp, b, TCL_VOLATILE);
          }
          break;
          case 'e':
          if(!strcmp(argv[2], "editing_symbol_view")) {
            /* 1 if the current view is a symbol (.sym), else 0. The AUTHORITATIVE test
             * (checks the real loaded path xctx->sch[currsch]), unlike a `*.sym` match on
             * `current_name`: a library-manager symbol displays as the extension-less
             * "lib/cell" reference (rel_sym_path -> lib_qualified_rel), so a name-string
             * match wrongly reports "schematic" and mis-routes the view-aware Add-Pin verb
             * (addpin::place_verb) to add_sch_pin, a no-op in a symbol view. */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(editing_symbol_view()),TCL_VOLATILE);
          }
          /* issue 1998: what tells that a sheet is as it was at an earlier moment, for every tab
           * and window and every level each holds, the current window included, with no switch.
           * Every mark begins with its kind and the number the engine gave the window's context
           * when it was made (window_number: never given twice, so a tab that was closed and
           * opened again on the same file under the same path has another mark). Then, for the
           * sheet a window shows (`edits`): the window's count of its edits (modify_seq, raised
           * by set_modify() whenever something declares the sheet changed) and its undo position
           * (cur_undo_ptr), the pair the OP annotations trust (op_sig_seq, op_sig_undo). For a
           * sheet above it (`file`), whose edits are in the autosave file the window left on its
           * way down: a sum over that file's bytes (what it holds; `?` when the file is there
           * and cannot be opened), then the file as it is on the disk (backup_file_stamp());
           * nothing after the number when there is no file.
           * File > Quit Xschem notes the mark beside each No (hierarchy_ask, xschem.tcl) and
           * asks again about a sheet whose mark has changed. Reads only. */
          else if(!strcmp(argv[2], "edit_marks")) { /* what tells a sheet changed: list of {win_path level mark}, every tab/window and level */
            extern void backup_file_stamp(const char *bak, char *stamp, int size); /* save.c */
            int i, l;
            const char *wp;
            Xschem_ctx *ctx;
            char bak[PATH_MAX];
            char mark[200];
            Tcl_Obj *result = Tcl_NewListObj(0, NULL);
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
              ctx = get_window_ctx(i, &wp);
              if(!ctx) continue;
              for(l = 0; l <= ctx->currsch && l < CADMAXHIER; ++l) {
                Tcl_Obj *entry;
                if(!ctx->sch[l] || !ctx->sch[l][0]) continue;
                if(l == ctx->currsch) {
                  my_snprintf(mark, S(mark), "edits %d %u %d", ctx->window_number,
                              ctx->modify_seq, ctx->cur_undo_ptr);
                } else if(ctx->sch_backup_copy[l] && (ctx->sch_backup_tab[l] == 1 || ctx->sch_backup_tab[l] == 2)) {
                  /* issue 2040: a level whose file another tab of this xschem wrote or removed
                   * comes back from the bytes this tab kept, whatever happens to the file: the
                   * mark is of those bytes. A No given for such a sheet stood only until the
                   * other tab's Yes removed the file in the same Quit, and was asked again. */
                  unsigned int sum = 2166136261u;
                  size_t k;
                  for(k = 0; k < ctx->sch_backup_copy_len[l]; ++k) {
                    sum ^= (unsigned int)(unsigned char)ctx->sch_backup_copy[l][k]; sum *= 16777619u;
                  }
                  my_snprintf(mark, S(mark), "kept %d %u", ctx->window_number, sum);
                } else {
                  char stamp[160];
                  unsigned int sum = 2166136261u; /* FNV-1a over the file's bytes */
                  int summed = 0; /* 0: the file could not be opened, what it holds is not known */
                  stamp[0] = '\0';
                  if(backup_file_name(bak, S(bak), ctx->sch[l])) {
                    FILE *fd;
                    backup_file_stamp(bak, stamp, S(stamp));
                    if(stamp[0] && (fd = fopen(bak, "rb"))) {
                      int c;
                      while((c = fgetc(fd)) != EOF) { sum ^= (unsigned int)c; sum *= 16777619u; }
                      fclose(fd);
                      summed = 1;
                    }
                  }
                  if(stamp[0] && summed) my_snprintf(mark, S(mark), "file %d %u %s", ctx->window_number, sum, stamp);
                  else if(stamp[0]) my_snprintf(mark, S(mark), "file %d ? %s", ctx->window_number, stamp);
                  else my_snprintf(mark, S(mark), "file %d", ctx->window_number);
                }
                entry = Tcl_NewListObj(0, NULL);
                Tcl_ListObjAppendElement(interp, entry, Tcl_NewStringObj(wp ? wp : "", -1));
                Tcl_ListObjAppendElement(interp, entry, Tcl_NewIntObj(l));
                Tcl_ListObjAppendElement(interp, entry, Tcl_NewStringObj(mark, -1));
                Tcl_ListObjAppendElement(interp, result, entry);
              }
            }
            Tcl_SetObjResult(interp, result);
          }
          else if(!strcmp(argv[2], "en_pin_select")) { /* 1 if clicking a pin selects it (pin_selection.md) */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->en_pin_select),TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "exit_kill_pids")) { /* issue 1964: the process ids that end with xschem */
            Tcl_SetResult(interp, (char *)exit_kill_get(), TCL_VOLATILE);
          }
          break;
          case 'f':
          /* issue 2053: the levels of the current window, the one on screen included, whose
           * file was on the disk when this window read or wrote it and is not there now. `Ask
           * Save` says so for such a sheet (hierarchy_gone_words, xschem.tcl). A sheet that
           * never had a file is not named: a sheet opened under a name with no file has no
           * time of its file (time_last_modify is 0), and the sheet a clear leaves keeps the
           * time of the sheet before it but carries the name only a clear gives
           * (is_untitled_basename()). For a level above the one on screen the time
           * is the one noted on the way down beside its autosave file (level_backup_note(),
           * save.c); a level with no such note is not named. Only "not on the disk" is looked
           * at: stat() of the sheet's path fails because the file, or a folder of its path, is
           * not there (ENOENT, ENOTDIR). A file in a folder that cannot be searched is there,
           * and is not named. Reads only. */
          if(!strcmp(argv[2], "file_gone")) { /* levels whose file was on the disk and is gone (list, top first; empty: none) */
            int i;
            struct stat sb;
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_ResetResult(interp);
            for(i = 0; i <= xctx->currsch && i < CADMAXHIER; ++i) {
              time_t t = 0;
              if(i == xctx->currsch) t = xctx->time_last_modify;
              else if(xctx->sch_backup_known[i]) t = xctx->sch_backup_cell_time[i];
              if(t && xctx->sch[i] && xctx->sch[i][0] && !is_untitled_basename(xctx->sch[i]) &&
                 stat(xctx->sch[i], &sb) && (errno == ENOENT || errno == ENOTDIR)) {
                Tcl_AppendElement(interp, my_itoa(i));
              }
            }
          }
          else if(!strcmp(argv[2], "first_sel")) { /* get data about first selected object */
            char res[40];
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            my_snprintf(res, S(res), "%hu %d %u", xctx->first_sel.type, xctx->first_sel.n, xctx->first_sel.col);
            Tcl_SetResult(interp, res, TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "fix_broken_tiled_fill")) { /* get drawing method setting (for broken GPUs) */
            Tcl_SetResult(interp, my_itoa(fix_broken_tiled_fill),TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "fix_mouse_coord")) { /* get fix_mouse_coord setting (fix for broken RDP)*/
            Tcl_SetResult(interp, my_itoa(fix_mouse_coord),TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "format")) { /* alternate format attribute to use in netlist (or NULL) */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(!xctx->custom_format ) Tcl_SetResult(interp, "<NULL>",TCL_STATIC);
            else Tcl_SetResult(interp, xctx->custom_format,TCL_VOLATILE);
          }
          break;
          case 'g':
          if(!strcmp(argv[2], "graph_lastsel")) { /* number of last graph that was clicked */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->graph_lastsel),TCL_VOLATILE);
          }
          /* xschem get graph_flags
           * The per-session graph interaction flag word (xctx->graph_flags): bits
           * 2/4 = x-cursor A/B drawn, 16/32 = x-cursor A/B being MOVED (grabbed),
           * 64 = measurement tooltip, 128/256 = y-cursor 1/2 drawn, 512/1024 =
           * y-cursor 1/2 being moved. Authoritative legend: callback.c
           * (waves_callback's header comment). NOT xRect.flags, which is the
           * per-graph type/lock word (landmine 6).
           * Added so the ASE viewer's LMB drag-to-reorder seam can tell "this
           * press grabbed a cursor" from "this press landed on empty waveform
           * space" without mirroring cursor state in Tcl (reference backlog #1).
           * Reads a scalar, no side effects — safe to call from a binding. */
          else if(!strcmp(argv[2], "graph_flags")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa((int)xctx->graph_flags), TCL_VOLATILE);
          }
          /* xschem get graph_near_wave <graph_idx> <px> <py> [tol]
           * 1 when the CANVAS PIXEL (px,py) is within `tol` screen pixels
           * (default GRAPH_TRACE_PICK_TOL, 10 -- the one tolerance every
           * trace-picking surface on a strip shares, xschem.h) of a displayed
           * trace of graph <graph_idx>, else 0.
           * Uses the engine's own transform + raw data (draw.c graph_near_wave),
           * so the caller never re-derives the plot box margins in Tcl.
           * The ASE viewer's trace-exclusion zone: near-trace LMB stays with the
           * C engine (cursor grab, wave-bold), empty body space belongs to strip
           * drag-reordering. Deliberately takes the EVENT's pixels rather than the
           * C mouse mirror, which is stale for a press with no preceding Motion. */
          else if(!strcmp(argv[2], "graph_near_wave")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(argc > 5) {
              double tol = (argc > 6) ? atof(argv[6]) : GRAPH_TRACE_PICK_TOL;
              Tcl_SetResult(interp,
                my_itoa(graph_near_wave(atoi(argv[3]), atof(argv[4]), atof(argv[5]), tol)),
                TCL_VOLATILE);
            } else {
              Tcl_SetResult(interp, "0", TCL_STATIC);
            }
          }
          /* xschem get graph_closest_wave <graph_idx> <px> <py>
           * "<dataset> <node_index>" -- draw.c's find_closest_wave() asked as a
           * question rather than driven by a graph gesture (issue 0305, batch F
           * item 2). <node_index> is its node_number out-parameter (the
           * `hilight_wave` index space, -1 for none) and <dataset> its return
           * value (the closest dataset's sweepvar_wrap counter, -1 on refusal).
           * NOT a duplicate of graph_trace_at: that one is graph_point_at(), a
           * different walker with a tolerance and a segment metric. This is the
           * ONLY way to reach find_closest_wave() without a display -- its sole
           * other caller is callback.c's graph `t` key arm, which is why its
           * unbalanced mode-5 restore survived every check in the tree until
           * item 2. Read-only: no highlight, no prop mutation, no redraw, and
           * the mouse mirror and the session's current database are exactly
           * where they were -- the database meaning BOTH halves of the registry
           * cursor, the current slot AND the slot `xschem raw switch_back` goes
           * to (extra_prev_idx). The first cut of this verb restored only the
           * first half, so a switch_back after a query landed one slot away;
           * the walkers now put the pair back (draw.c node_db_prev_restore()).
           * Fails soft ("-1 -1") on a bad index, a non-graph
           * rect, an off-screen or digital strip, or no loaded data. */
          else if(!strcmp(argv[2], "graph_closest_wave")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(argc > 5) {
              char res[60];
              int nn = -1;
              int ds = graph_closest_wave(atoi(argv[3]), atof(argv[4]), atof(argv[5]), &nn);
              my_snprintf(res, S(res), "%d %d", ds, nn);
              Tcl_SetResult(interp, res, TCL_VOLATILE);
            } else {
              Tcl_SetResult(interp, "-1 -1", TCL_STATIC);
            }
          }
          /* xschem get graph_plotbox_at <graph_idx> <px> <py>
           * 1 when the CANVAS PIXEL (px,py) is inside graph <graph_idx>'s PLOT
           * BOX -- the rectangle delineated by the two axes and the two lines
           * opposite them -- else 0. NOT a distance to a trace: the whole
           * interior answers 1, the legend/label margins around it answer 0.
           * Exposes draw.c's graph_plotbox_at (viewer plan item 9's snap-cursor
           * gate) unchanged, INCLUDING its refusals: a bad index, a non-graph
           * rect, an off-screen graph, a DIGITAL strip or no loaded data all
           * answer 0.
           * The ASE viewer's strip context menu (item 8) uses it to stay OUT of
           * the label margin, where a Button3 press is already the wave
           * attributes dialog (callback.c ~896). Tcl cannot re-derive the box:
           * the margins come from the engine's own transform. */
          else if(!strcmp(argv[2], "graph_plotbox_at")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(argc > 5) {
              Tcl_SetResult(interp,
                my_itoa(graph_plotbox_at(atoi(argv[3]), atof(argv[4]), atof(argv[5]))),
                TCL_VOLATILE);
            } else {
              Tcl_SetResult(interp, "0", TCL_STATIC);
            }
          }
          /* xschem get graph_trace_at <graph_idx> <px> <py> [tol]
           * The NODE INDEX (position in the graph's `node` prop token, the same
           * index space as `hilight_wave` / find_closest_wave's node_number) of
           * the trace passing within `tol` screen pixels (default
           * GRAPH_TRACE_PICK_TOL, 10 -- shared with the RMB trace menu, the LMB
           * trace drag and the LMB wave-bold click, xschem.h) of the CANVAS
           * PIXEL (px,py); -1 when none is that close. Nearest wins.
           * Same engine-side machinery as graph_near_wave above (draw.c
           * graph_wave_at), which is the same query without the identity: the
           * ASE viewer uses this one to pick up a trace and drag it onto another
           * strip. Read-only: no highlight, no prop mutation, no redraw. */
          /* xschem get graph_legend_at <graph_idx> <px> <py>
           * The NODE INDEX of the LEGEND entry under the CANVAS PIXEL (px,py),
           * or -1. The legend's own hit test, extracted out of
           * edit_wave_attributes() by issue 0175 so both mouse buttons and Tcl
           * share one answer -- before that it existed only fused to the
           * Button3 action, which is why two comments in wave_viewer.tcl used to
           * say the engine had "no C hit-test API" for the legend.
           * All THREE legend layouts (vertical, digital, horizontal). It does
           * NOT refuse digital strips, unlike graph_plotbox_at / graph_trace_at:
           * a digital strip's body answers -1 everywhere, so its legend is the
           * only place a trace can be picked at all.
           * ⚠ The `node` token, hence this index space, counts NODES, not model
           * traces (landmine 34). Fails closed: a bad index, a non-graph rect,
           * an off-screen graph, `legend=0` or a strip with no `node` token all
           * answer -1. Read-only: no highlight, no prop mutation, no redraw. */
          else if(!strcmp(argv[2], "graph_legend_at")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(argc > 5) {
              Tcl_SetResult(interp,
                my_itoa(graph_legend_at(atoi(argv[3]), atof(argv[4]), atof(argv[5]))),
                TCL_VOLATILE);
            } else {
              Tcl_SetResult(interp, "-1", TCL_STATIC);
            }
          }
          else if(!strcmp(argv[2], "graph_trace_at")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(argc > 5) {
              double tol = (argc > 6) ? atof(argv[6]) : GRAPH_TRACE_PICK_TOL;
              Tcl_SetResult(interp,
                my_itoa(graph_wave_at(atoi(argv[3]), atof(argv[4]), atof(argv[5]), tol)),
                TCL_VOLATILE);
            } else {
              Tcl_SetResult(interp, "-1", TCL_STATIC);
            }
          }
          /* xschem get graph_text_metrics <graph_idx>
           * Item 22: the text sizes and plot-box margins setup_graph_data gives
           * graph <graph_idx>, as a dict:
           *   fixed textpx em_px top_px bottom_px left_px right_px plot_h_px
           *   txtsizelab txtsizex txtsizey txtsizelegend digtxtsizelab
           *   box_x1 box_y1 box_x2 box_y2 ylab_stride ylab_pitch_px
           *   readout_row sweep_row tags_inside
           * (fixed = 1 when the viewer's `textpx` branch was taken; the *_px
           * values are screen pixels at the current zoom; the txtsize* values are
           * xscales and box_* the plot box, both in schematic units). "" for a bad index, a non-graph rect or
           * an off-screen graph. Read-only (draw.c graph_text_metrics). */
          /* item 22 (D7): xschem get graph_drawn <graph_idx>
           * what the LAST ON-SCREEN draw of fixed-text (`textpx`) graph <idx>
           * drew, as a dict: rect / box (container and plot box, screen px),
           * ylab_visible ylab_stride ylab_pitch_px ylab_bottom_y ylab_top_y (the
           * bottom and top visible Y grid lines, screen y) readout_row sweep_row
           * tags_inside, and for each kind in ylab xlab sweep legend readout
           * cursor yline: n_<kind> (count
           * drawn) and <kind> (a list of {x1 y1 x2 y2} text boxes, screen px,
           * measured by text_bbox in the face drawn). "" when there is no record
           * from this window (not fixed-text, not drawn on screen, idx >= 32). */
          else if(!strcmp(argv[2], "graph_drawn")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_ResetResult(interp);
            if(argc > 3) {
              char *res = NULL;
              if(graph_drawn_get(atoi(argv[3]), &res) && res) Tcl_SetResult(interp, res, TCL_VOLATILE);
              my_free(_ALLOC_ID_, &res);
            }
          }
          else if(!strcmp(argv[2], "graph_text_metrics")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_ResetResult(interp);
            if(argc > 3) {
              double v[22];
              if(graph_text_metrics(atoi(argv[3]), v)) {
                char res[1200];
                my_snprintf(res, S(res),
                  "fixed %d textpx %.17g em_px %.17g top_px %.17g bottom_px %.17g "
                  "left_px %.17g right_px %.17g plot_h_px %.17g txtsizelab %.17g "
                  "txtsizex %.17g txtsizey %.17g txtsizelegend %.17g digtxtsizelab %.17g "
                  "box_x1 %.17g box_y1 %.17g box_x2 %.17g box_y2 %.17g "
                  "ylab_stride %d ylab_pitch_px %.17g readout_row %d sweep_row %d tags_inside %d",
                  (int)v[0], v[1], v[2], v[3], v[4], v[5], v[6], v[7], v[8], v[9],
                  v[10], v[11], v[12], v[13], v[14], v[15], v[16], (int)v[17], v[18],
                  (int)v[19], (int)v[20], (int)v[21]);
                Tcl_SetResult(interp, res, TCL_VOLATILE);
              }
            }
          }
          /* ---- axis-region drag zoom, issue 0190 -------------------------
           * doc/claude/specs/waveform_viewer_modes.md §17. Three getters, all
           * FAIL SOFT (a sentinel + TCL_OK, never an error): the ASE viewer
           * wraps them in `catch` and must read a missing verb as "nothing
           * there", never as "locked out". One vocabulary for the whole
           * feature: "" | x | y.
           *
           * xschem get graph_axis_at <graph_idx> <px> <py>
           *   Which axis-number MARGIN that CANVAS PIXEL is in: "" (neither),
           *   "x" (the bottom margin, the X tick numbers) or "y" (the left
           *   margin, the Y tick numbers). Refuses the plot box, everything
           *   outside the container rect, the reorder-grip column at every
           *   height and any pixel `graph_legend_at` claims (for vlegend=1 and
           *   for digital strips the legend IS the left margin). The bottom-LEFT
           *   corner answers "y", matching the shipped RMB left-margin arm.
           *   ⚠ Unlike graph_plotbox_at it does NOT require a loaded raw and
           *   does NOT refuse digital strips -- it is pure geometry. */
          else if(!strcmp(argv[2], "graph_axis_at")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_ResetResult(interp);
            if(argc > 5) {
              int ax = graph_axis_at(atoi(argv[3]), atof(argv[4]), atof(argv[5]));
              if(ax == GRAPH_AXIS_X) Tcl_SetResult(interp, "x", TCL_STATIC);
              else if(ax == GRAPH_AXIS_Y) Tcl_SetResult(interp, "y", TCL_STATIC);
            }
          }
          /* xschem get graph_axis_map <graph_idx> x|y <p0> <p1>
           * The new data window `{lo hi}` a drag from canvas pixel <p0> to <p1>
           * along that axis produces, or {} when the travel is at or below the
           * click threshold / the index is bad / the graph has no transform.
           * THE FORMULA SEAM: the release arm in callback.c and the
           * graph_axis_zoom verb both call the same graph_axis_map(), so a
           * headless suite driving this verb is driving the gesture's own
           * arithmetic -- including BOTH endpoints, which is what a width-only
           * implementation gets wrong.
           * ⚠ The threshold comes from graph_click_tol(), NOT from a literal
           * here. It is the same number the gesture passes (callback.c's
           * file-private GRAPH_CLICK_TOL, kept out of the header so it is not
           * read as GRAPH_TRACE_PICK_TOL's twin); a copy of the VALUE at this
           * seam would let the getter and the gesture disagree silently, which
           * is landmine 45(a) and exactly what the AS* legs exist to prevent. */
          else if(!strcmp(argv[2], "graph_axis_map")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_ResetResult(interp);
            if(argc > 6) {
              int ax = GRAPH_AXIS_NONE;
              double lo = 0.0, hi = 0.0;
              if(argv[4][0] == 'x') ax = GRAPH_AXIS_X;
              else if(argv[4][0] == 'y') ax = GRAPH_AXIS_Y;
              if(graph_axis_map(atoi(argv[3]), ax, atof(argv[5]), atof(argv[6]),
                                &lo, &hi, graph_click_tol())) {
                char res[100];
                my_snprintf(res, S(res), "%.17g %.17g", lo, hi);
                Tcl_SetResult(interp, res, TCL_VOLATILE); /* copies: stack buf is fine */
              }
            }
          }
          /* xschem get graph_axis_wheel_map <graph_idx> x|y <p> in|out
           * The new data window `{lo hi}` ONE CTRL+wheel click at canvas pixel
           * <p> along that axis produces, or {} for an unknown axis word, an
           * unknown direction word, a bad index, a non-graph rect or a graph
           * with no transform (issue 0191, §18).
           * THE FORMULA SEAM, exactly as graph_axis_map above: the Ctrl+wheel
           * arm in callback.c and this getter call the same
           * graph_axis_wheel_map(), so a headless suite driving this verb drives
           * the gesture's own arithmetic -- including the ANCHOR, which is what
           * a width-only implementation gets wrong and what no "the range
           * shrank" assertion can see.
           * ⚠ The DIRECTION WORD is the input, never a factor: the step lives in
           * GRAPH_AXIS_WHEEL_FACTOR inside the formula, so the constant has
           * exactly one home and this seam cannot drive a different step size
           * from the product (landmine 45(a)). */
          else if(!strcmp(argv[2], "graph_axis_wheel_map")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_ResetResult(interp);
            if(argc > 6) {
              int ax = GRAPH_AXIS_NONE, dir = 0;
              double lo = 0.0, hi = 0.0;
              if(!strcmp(argv[4], "x")) ax = GRAPH_AXIS_X;
              else if(!strcmp(argv[4], "y")) ax = GRAPH_AXIS_Y;
              if(!strcmp(argv[6], "in") || !strcmp(argv[6], "up")) dir = 1;
              else if(!strcmp(argv[6], "out") || !strcmp(argv[6], "down")) dir = -1;
              if(dir && graph_axis_wheel_map(atoi(argv[3]), ax, atof(argv[5]), dir, &lo, &hi)) {
                char res[100];
                my_snprintf(res, S(res), "%.17g %.17g", lo, hi);
                Tcl_SetResult(interp, res, TCL_VOLATILE); /* copies: stack buf is fine */
              }
            }
          }
          /* xschem get graph_axis_drag
           * What the last press ARMED: "" (nothing) | "x" | "y". The
           * `graph_marker_drag` twin, and read the same way: the ASE viewer's
           * press seam consults it to decide that C owns the whole gesture
           * (wviewer::axis_grabbed), instead of hit-testing the margins in Tcl
           * and growing a second source of truth for the plot box. */
          else if(!strcmp(argv[2], "graph_axis_drag")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_ResetResult(interp);
            if(xctx->graph_axis_drag == GRAPH_AXIS_X) Tcl_SetResult(interp, "x", TCL_STATIC);
            else if(xctx->graph_axis_drag == GRAPH_AXIS_Y) Tcl_SetResult(interp, "y", TCL_STATIC);
          }
          /* ---- waveform markers, doc/claude/specs/graph_markers.md ----
           * Four read-only getters, all FAIL SOFT (a sentinel + TCL_OK on a
           * short or bad query, never an error): the ASE viewer wraps them in
           * `catch` + `string is integer -strict` and must be able to treat a
           * missing/erroring verb as "nothing there", never as "locked out". */

          /* xschem get graph_marker_at <graph_idx> <px> <py> [tol]
           * Which marker is under that CANVAS PIXEL, and WHICH PART of it:
           * "" (nothing) | "<num> anchor" | "<num> label". The part matters
           * because the two drive DIFFERENT drags -- the anchor slides along its
           * trace, the label just moves. Default tol = GRAPH_MARKER_TOL. */
          else if(!strcmp(argv[2], "graph_marker_at")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(argc > 5) {
              int part = 0, num;
              double tol = (argc > 6) ? atof(argv[6]) : GRAPH_MARKER_TOL;
              num = graph_marker_at(atoi(argv[3]), atof(argv[4]), atof(argv[5]), tol, &part);
              if(num > 0 && part) {
                char res[80];
                my_snprintf(res, S(res), "%d %s", num, part == 1 ? "anchor" : "label");
                Tcl_SetResult(interp, res, TCL_VOLATILE);
              } else {
                Tcl_ResetResult(interp);
              }
            } else {
              Tcl_ResetResult(interp);
            }
          }
          /* xschem get graph_marker_drag -> 0 none | 1 anchor drag | 2 label drag.
           * The cursor_grabbed twin: the ASE press seam consults it to decide
           * that C owns the whole gesture. */
          else if(!strcmp(argv[2], "graph_marker_drag")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->graph_marker_drag), TCL_VOLATILE);
          }
          /* xschem get graph_marker_sel -> the selected marker number, -1 = none.
           * THE HEAD of the set below; unchanged by issue 0189 on purpose. */
          else if(!strcmp(argv[2], "graph_marker_sel")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->graph_marker_sel), TCL_VOLATILE);
          }
          /* xschem get graph_marker_sel_set -> the WHOLE selection as marker
           * numbers, HEAD FIRST, space separated ("2 1"); "" when nothing is
           * selected (issue 0189). Never an error -- fails soft like its four
           * neighbours. The set is UI state and is never in a prop token. */
          else if(!strcmp(argv[2], "graph_marker_sel_set")) {
            int k;
            char nbuf[32];
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_ResetResult(interp);
            for(k = 0; k < xctx->graph_marker_n_sel; k++) {
              my_snprintf(nbuf, S(nbuf), "%d", xctx->graph_marker_sel_set[k]);
              Tcl_AppendElement(interp, nbuf);
            }
          }
          /* xschem get graph_rects -> how many layer-2 rects are GRAPHS.
           * Not the same as `xschem get rects 2` (every rect on the layer): the
           * ASE marker push hook uses this for its model<->rect 1:1 guard, and a
           * single stray non-graph GRIDLAYER rect would permanently disable it. */
          else if(!strcmp(argv[2], "graph_rects")) {
            int gi, cnt = 0;
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            for(gi = 0; gi < xctx->rects[GRIDLAYER]; gi++)
              if(xctx->rect[GRIDLAYER][gi].flags & 1) cnt++;
            Tcl_SetResult(interp, my_itoa(cnt), TCL_VOLATILE);
          }
          /* viewer plan item 9: the snap cursor's current pick, for item 10's
           * status bar. "<graph-index> <node-index> <x> <y>" with x/y the RAW
           * sample values, or "" when nothing is snapped. Read-only, and it
           * NEVER runs the query itself -- it reports what the hover pump last
           * found, so polling it from Tcl costs nothing. */
          else if(!strcmp(argv[2], "graph_snap")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(!xctx->graph_snap_on) {
              Tcl_SetResult(interp, "", TCL_STATIC);
            } else {
              char s[200];
              my_snprintf(s, S(s), "%d %d %.10g %.10g", xctx->graph_snap_gi,
                          xctx->graph_snap_wave, xctx->graph_snap_x, xctx->graph_snap_y);
              Tcl_SetResult(interp, s, TCL_VOLATILE);
            }
          }
          /* xschem get graph_preview
           * Viewer plan item 6, the read-back seam: `<gi> <wave> <scale>` while
           * a shrink preview is armed, else the single word `0`. */
          else if(!strcmp(argv[2], "graph_preview")) {
            char s[128];
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(xctx->graph_preview_scale == 0.0) {
              Tcl_SetResult(interp, "0", TCL_STATIC);
            } else {
              my_snprintf(s, S(s), "%d %d %.10g", xctx->graph_preview_gi,
                          xctx->graph_preview_wave, xctx->graph_preview_scale);
              Tcl_SetResult(interp, s, TCL_VOLATILE);
            }
          }
          /* xschem get graph_preview_set -> the WHOLE previewed set as
           * "<gi> <ni> <gi> <ni> ...", HEAD FIRST; "" when nothing is armed
           * (issue 0192). The graph_marker_sel_set idiom above, for the same
           * reason: the HEAD getter keeps its shipped output shape and the set
           * is read through a NEW verb, so every assertion resting on the old
           * one stays byte-identical. Never an error -- fails soft. */
          else if(!strcmp(argv[2], "graph_preview_set")) {
            int k;
            char nbuf[32];
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_ResetResult(interp);
            for(k = 0; k < xctx->graph_preview_n; k++) {
              my_snprintf(nbuf, S(nbuf), "%d", xctx->graph_preview_set_gi[k]);
              Tcl_AppendElement(interp, nbuf);
              my_snprintf(nbuf, S(nbuf), "%d", xctx->graph_preview_set_wave[k]);
              Tcl_AppendElement(interp, nbuf);
            }
          }
          else if(!strcmp(argv[2], "graph_snap_cursor")) { /* item 9: per-window snap arming */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, xctx->graph_snap != 0 ? "1" : "0", TCL_STATIC);
          }
          else if(!strcmp(argv[2], "graph_shade_color")) {
            /* xschem get graph_shade_color <layer> <pct>: the colour a graph trace of layer
             * <layer> is painted in when its colour token carries the shade <pct> (`<layer>+40`,
             * `<layer>-35`; issue 1780), as #rrggbb. graph_shade() itself is asked and then
             * turned off again, so this is what draw_graph() paints. For the suite. */
            char s[32];
            int l, pct;
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(argc < 5 || (l = atoi(argv[3])) < 0 || l >= cadlayers) {
              Tcl_SetResult(interp, "xschem get graph_shade_color: give a layer number and a percent",
                TCL_STATIC);
              return TCL_ERROR;
            }
            pct = atoi(argv[4]);
            graph_shade(pct, l);
            my_snprintf(s, S(s), "#%02x%02x%02x", xctx->xcolor_array[l].red >> 8,
              xctx->xcolor_array[l].green >> 8, xctx->xcolor_array[l].blue >> 8);
            graph_shade(0, -1);
            Tcl_SetResult(interp, s, TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "gridlayer")) { /* layer number for grid */
            Tcl_SetResult(interp, my_itoa(GRIDLAYER),TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "gc_line_style")) {
            /* Cached X line_style of a layer GC (0=LineSolid, 1=LineOnOffDash,
             * 2=LineDoubleDash; -1 = no X / bad layer). Test seam: draw_selection() strokes
             * the grey selection overlay with gc[SELLAYER], which aliases gc[GRIDLAYER]
             * (both == layer 2). A grid toggle must leave it LineSolid; see
             * doc/claude/issues/0082-grid-toggle-corrupts-selection-gc.md.
             * That is the classic look; the other selection looks stroke with their own GCs,
             * named here as sel, selhalo and selbox (tests/headless/test_grid_toggle_sel_gc.tcl).
             * Usage: xschem get gc_line_style [<layer>|sel|selhalo|selbox]  (default SELLAYER) */
            int ly = SELLAYER, named = 0;
            if(argc > 3) {
              if(!strcmp(argv[3], "sel")) named = 1;
              else if(!strcmp(argv[3], "selhalo")) named = 2;
              else if(!strcmp(argv[3], "selbox")) named = 3;
              else ly = atoi(argv[3]);
            }
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(!has_x || ly < 0 || ly >= cadlayers) {
              Tcl_SetResult(interp, "-1", TCL_STATIC);
            } else {
              XGCValues gcv;
              GC g = named == 1 ? xctx->gc_sel : named == 2 ? xctx->gc_selhalo :
                     named == 3 ? xctx->gc_selbox : xctx->gc[ly];
              XGetGCValues(display, g, GCLineStyle, &gcv);
              Tcl_SetResult(interp, my_itoa(gcv.line_style), TCL_VOLATILE);
            }
          }
          break;
          case 'h':
          if(!strcmp(argv[2], "help")) { /* command help */
            if(help != 0 ) Tcl_SetResult(interp, "1",TCL_STATIC);
            else Tcl_SetResult(interp, "0",TCL_STATIC);
          }
          else if(!strcmp(argv[2], "header_text")) { /* header metadata (license info etc) present in schematic */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(xctx && xctx->header_text) {
              Tcl_SetResult(interp, xctx->header_text, TCL_VOLATILE);
            } else {
              Tcl_SetResult(interp, "", TCL_VOLATILE);
            }
          }
          else if(!strcmp(argv[2], "hierarchy_modified")) { /* current level OR a dirty ancestor (deep close guard) */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(hierarchy_modified()),TCL_VOLATILE);
          }
          /* xschem get hilight_color -> THE CURRENT NET-HIGHLIGHT STYLE CURSOR.
           * `xschem set hilight_color <i>` has existed forever; there was no
           * matching read, so the only way Tcl could observe the cursor was the
           * RETURN VALUE of `incr_hilight_color` / `decr_hilight_color` -- both
           * of which MUTATE it. The waveform viewer's `9` needs "the current
           * style" without moving it (it advances the cursor itself, once, after
           * applying), and a read-modify-read round trip is neither atomic nor
           * safe if it errors in between. Builds the table first, like its two
           * mutating siblings, so a cold read is a real index and not 0 by
           * default. doc/claude/specs/wave_trace_hilight.md D1. */
          else if(!strcmp(argv[2], "hilight_color")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(!xctx->net_hilight_style || xctx->n_net_hilight_styles <= 0) build_net_hilight_styles();
            Tcl_SetResult(interp, my_itoa(xctx->hilight_color), TCL_VOLATILE);
          }
          /* 1 when this window carries a highlight -- its table holds an entry, on any
           * sheet of its hierarchy, or an instance of the sheet shown has a colour -- as
           * of the last pass that worked it out; 0 after the clear-all key (issue 1906: a
           * pick mode's timer asks whether the colours it put up were cleared). It can
           * stay 1 after the last net is un-highlighted one by one. Pin markers are not
           * counted. Read-only. */
          else if(!strcmp(argv[2], "hilight_nets")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, xctx->hilight_nets ? "1" : "0", TCL_STATIC);
          }
          break;
          case 'i':
          if(!strcmp(argv[2], "infowindow_text")) { /* ERC messages */
            if(xctx && xctx->infowindow_text)
              Tcl_SetResult(interp, xctx->infowindow_text, TCL_VOLATILE);
            else
              Tcl_SetResult(interp, "", TCL_STATIC);
          }

          else if(!strcmp(argv[2], "instances")) { /* number of instances in schematic */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->instances), TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "intuitive_interface")) { /* ERC messages */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->intuitive_interface), TCL_VOLATILE);
          }
          break;
          case 'l':
          if(!strcmp(argv[2], "last_created_window")) { /* return win_path of last created tab or window */
            Tcl_SetResult(interp, get_last_created_window_path(), TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "last_command")) { /* armed wire/line COMMAND mode (issue 0240) */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->last_command), TCL_VOLATILE);
          }
          /* issue 1998: how many times a window went down or up a level (level_move_seq,
           * actions.c). Reads only. */
          else if(!strcmp(argv[2], "level_moves")) { /* count of level changes (ways down and up) of all windows */
            extern unsigned int level_move_seq; /* actions.c */
            char s[40];
            my_snprintf(s, S(s), "%u", level_move_seq);
            Tcl_SetResult(interp, s, TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "lastsel")) { /* number of selected objects */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            rebuild_selected_array();
            Tcl_SetResult(interp, my_itoa(xctx->lastsel),TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "line_width")) { /* get line width */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, dtoa(xctx->lw), TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "lines")) { /* (xschem get lines n) number of lines on layer 'n' */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(argc > 3) {
              int c = atoi(argv[3]);
              if(c >=0 && c < cadlayers) {
                Tcl_SetResult(interp, my_itoa(xctx->lines[c]),TCL_VOLATILE);
              } else {
                Tcl_SetResult(interp, "xschem get rects n: layer number out of range", TCL_STATIC);
                return TCL_ERROR;
              }
            } else {
              Tcl_SetResult(interp, "xschem get rects n: give a layer number", TCL_STATIC);
              return TCL_ERROR;
            }
          }
          break;
          case 'm':
          if(!strcmp(argv[2], "median")) { /* (xschem get median v1 v2 ...) median of the given doubles; B1 test seam (wire_stub_netlabel.md §4.2) */
            int n = argc - 3, k;
            double *v;
            char s[64];
            if(n <= 0) {
              Tcl_SetResult(interp, "xschem get median: give one or more numbers", TCL_STATIC);
              return TCL_ERROR;
            }
            v = my_malloc(_ALLOC_ID_, (size_t)n * sizeof(double));
            for(k = 0; k < n; ++k) v[k] = atof(argv[k + 3]);
            my_snprintf(s, S(s), "%g", median_double(v, n));
            my_free(_ALLOC_ID_, &v);
            Tcl_SetResult(interp, s, TCL_VOLATILE);
          }
          if(!strcmp(argv[2], "min_lw")) { /* minimum line width */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, dtoa(xctx->min_lw),TCL_VOLATILE);
          }
          if(!strcmp(argv[2], "modified")) { /* schematic is in modified state (needs a save) */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->modified),TCL_VOLATILE);
          }
          /* 1245 (item B4, issue 1303) -- THE UNSNAPPED PAIR, AND WHY IT HAD TO EXIST.
           * Until 2026-09-04 this dispatcher exposed ONLY mousex_snap/mousey_snap, while a
           * click in C asked what is under the pointer at the UNSNAPPED xctx->mousex/mousey.
           * So a Tcl canvas pick had no way to resolve the point the user's click actually
           * resolved: it had to snap, and snapping moves the point up to half a grid step in
           * each axis -- which is exactly the distance that crosses an instance boundary,
           * because instance bbox edges are not on grid.
           *
           * MEASURED then on the shipped xschem_library/examples/cmos_inv.sch, after an
           * update_all_sym_bboxes, one pixel apart:
           *     exact   175.175 -199.612  ->  'M1'
           *     snapped 180     -200      ->  'R1'
           * a results window headed R1 for a click on M1, with nothing on screen saying so.
           *
           * WHAT A CLICK ASKS SINCE ISSUE 2162. A click in C asks action_pos() (callback.c):
           * the crosshair's point when the crosshair stands for the pointer, this pair
           * otherwise. A pick written in Tcl asks the same through `xschem get action_pos`
           * (above, under 'a'): neither this pair nor the snapped one by itself.
           *
           * This pair stays the pointer itself: what a rubber band, a drag's side and a
           * tooltip read. The snapped pair is for everything that PLACES or MOVES geometry
           * (new_arc/new_rect/new_polygon, the move and copy arms). */
          if(!strcmp(argv[2], "mousex")) { /* last mouse x, UNSNAPPED, schematic coords */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, dtoa(xctx->mousex),TCL_VOLATILE);
          }
          if(!strcmp(argv[2], "mousey")) { /* last mouse y, UNSNAPPED, schematic coords */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, dtoa(xctx->mousey),TCL_VOLATILE);
          }
          if(!strcmp(argv[2], "mousex_snap")) { /* last snapped mouse x, schematic coords */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, dtoa(xctx->mousex_snap),TCL_VOLATILE);
          }
          if(!strcmp(argv[2], "mousey_snap")) { /* last snapped mouse y, schematic coords */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, dtoa(xctx->mousey_snap),TCL_VOLATILE);
          }
          break;
          case 'n':
          if(!strcmp(argv[2], "netlist_name")) { /* netlist name if set. If 'fallback' given get default name */
            if(argc > 3 &&  !strcmp(argv[3], "fallback")) {
              char f[PATH_MAX];
              if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
              if(xctx->netlist_type == CAD_SPICE_NETLIST) {
                my_snprintf(f, S(f), "%s.spice", get_cell(xctx->current_name, 0));
              }
              else if(xctx->netlist_type == CAD_VHDL_NETLIST) {
                my_snprintf(f, S(f), "%s.vhdl", get_cell(xctx->current_name, 0));
              }
              else if(xctx->netlist_type == CAD_VERILOG_NETLIST) {
                my_snprintf(f, S(f), "%s.v", get_cell(xctx->current_name, 0));
              }
              else if(xctx->netlist_type == CAD_SPECTRE_NETLIST) {
                my_snprintf(f, S(f), "%s.spectre", get_cell(xctx->current_name, 0));
              }
              else if(xctx->netlist_type == CAD_TEDAX_NETLIST) {
                my_snprintf(f, S(f), "%s.tdx", get_cell(xctx->current_name, 0));
              }
              else {
                my_snprintf(f, S(f), "%s.unknown", get_cell(xctx->current_name, 0));
              }
              if(xctx->netlist_name[0] == '\0') {
                Tcl_SetResult(interp, f, TCL_VOLATILE);
              } else {
                Tcl_SetResult(interp, xctx->netlist_name, TCL_VOLATILE);
              }
            } else {
              Tcl_SetResult(interp, xctx->netlist_name, TCL_VOLATILE);
            }
          }
          else if(!strcmp(argv[2], "netlist_format_attr")) { /* the format attribute the last netlist of this window was written through (or <NULL>) */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(!xctx->format) Tcl_SetResult(interp, "<NULL>", TCL_STATIC);
            else Tcl_SetResult(interp, xctx->format, TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "never_saved")) { /* 1: the sheet has the tool's untitled name and no file under it (issue 2032) */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, sheet_never_saved() ? "1" : "0", TCL_STATIC);
          }
          else if(!strcmp(argv[2], "netlist_type")) { /* get current netlist type (spice/vhdl/verilog/tedax) */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(xctx->netlist_type == CAD_SPICE_NETLIST) {
              Tcl_SetResult(interp, "spice", TCL_STATIC);
            }
            else if(xctx->netlist_type == CAD_VHDL_NETLIST) {
              Tcl_SetResult(interp, "vhdl", TCL_STATIC);
            }
            else if(xctx->netlist_type == CAD_SPECTRE_NETLIST) {
              Tcl_SetResult(interp, "spectre", TCL_STATIC);
            }
            else if(xctx->netlist_type == CAD_VERILOG_NETLIST) {
              Tcl_SetResult(interp, "verilog", TCL_STATIC);
            }
            else if(xctx->netlist_type == CAD_TEDAX_NETLIST) {
              Tcl_SetResult(interp, "tedax", TCL_STATIC);
            }
            else if(xctx->netlist_type == CAD_SYMBOL_ATTRS) {
              Tcl_SetResult(interp, "symbol", TCL_STATIC);
            }
            else {
              Tcl_SetResult(interp, "unknown", TCL_STATIC);
            }
          }
          else if(!strcmp(argv[2], "net_hilight_animated")) {
            /* 1 if this window should run the net-highlight animation tick: animation
             * enabled, on-screen, idle, and >=1 highlighted net has an animating style
             * (blinking, Pass 2a; or marching, Pass 2b). The Tcl tick polls this to decide
             * whether to keep rescheduling.
             * Optional <win> arg (multi-window anim, Phase B): evaluate THAT window's context
             * via the Phase-A borrow (no GUI side effects), then restore -- so a per-window
             * tick for a non-front window gets its own window's answer, not the front's. With
             * no arg the front (current) behavior is unchanged. */
            Xschem_ctx *borrowed = NULL;
            int animated;
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(argc > 3) borrowed = net_hilight_borrow_ctx(argv[3]);
            /* An explicit <win> that is neither the current window nor a known window path
             * cannot be borrowed (borrow -> NULL). Report "not animating" (0) for that window
             * rather than silently answering about the front -- a tick polling a stale/closed
             * window then stops cleanly instead of mirroring the front's state. (borrow also
             * returns NULL when <win> IS the current window; that case correctly answers about
             * the front, hence the current_win_path check distinguishes the two.) */
            if(argc > 3 && !borrowed && xctx->current_win_path && strcmp(argv[3], xctx->current_win_path))
              animated = 0;
            else
              animated = net_hilight_has_animation();
            net_hilight_restore_ctx(borrowed);
            Tcl_SetResult(interp, animated ? "1" : "0", TCL_STATIC);
          }
          else if(!strcmp(argv[2], "no_draw")) { /* disable drawing */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(xctx->no_draw != 0 )
              Tcl_SetResult(interp, "1",TCL_STATIC);
            else
              Tcl_SetResult(interp, "0",TCL_STATIC);
          }
          else if(!strcmp(argv[2], "no_grid")) { /* per-window grid/origin suppression (item 18) */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, xctx->no_grid != 0 ? "1" : "0", TCL_STATIC);
          }
          /* xschem get no_snap
           * per-window "this canvas has no schematic snap grid" (issue 0177).
           * The blast-radius witness for the whole feature: a viewer window answers 1
           * and every schematic window answers 0, so a test can prove the property is
           * scoped to the context rather than global. */
          else if(!strcmp(argv[2], "no_snap")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, xctx->no_snap != 0 ? "1" : "0", TCL_STATIC);
          }
          else if(!strcmp(argv[2], "ntabs")) { /* get number of additional tabs (0 = only one tab) */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(get_window_count()), TCL_VOLATILE);
          }
          break;
          case 'o':
          if(!strcmp(argv[2], "op_values_old")) { /* issue 1962: 1 when the line `Values of the run before an edit` is on the sheet */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(op_values_mark_shown()),TCL_VOLATILE);
          }
          break;
          case 'p':
          if(!strcmp(argv[2], "pinlayer")) { /* layer number for pins */
            Tcl_SetResult(interp, my_itoa(PINLAYER),TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "pending_fullzoom")) { /* deferred full-zoom counter */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->pending_fullzoom),TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "pin_name_size")) { /* (xschem get pin_name_size inst pin ?win?) name-text yscale of an instance pin (P9, wire_stub_netlabel.md §3.4) */
            char s[64];
            int inst;
            Xschem_ctx *borrowed = NULL;
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(argc <= 4) {
              Tcl_SetResult(interp, "xschem get pin_name_size: give an instance index and a pin index", TCL_STATIC);
              return TCL_ERROR;
            }
            /* optional <win>: read that window's context via the context-borrow primitive (no GUI
             * side effects) so the query is not bound to whatever window is front -- e.g. reading a
             * schematic's instance pins while a symbol window has focus. borrow -> NULL means EITHER
             * <win> is the current window (fine -- answer about it) OR it names no borrowable window
             * (unknown/typo, or a known path whose context slot is momentarily unallocated mid
             * create/teardown); a NULL borrow for a NON-current <win> is a failed borrow, so error
             * rather than silently reading the FRONT window (which would reintroduce the wrong-window
             * bug this arg prevents -- and which net_hilight_win_known alone would miss on the
             * known-but-unallocated slot). Same idiom as `get net_hilight_animated`. Restore before
             * EVERY later return so the borrow/restore stack stays balanced. */
            if(argc > 5) borrowed = net_hilight_borrow_ctx(argv[5]);
            if(argc > 5 && !borrowed && xctx->current_win_path && strcmp(argv[5], xctx->current_win_path)) {
              Tcl_SetResult(interp, "xschem get pin_name_size: unknown or unavailable window path", TCL_STATIC);
              return TCL_ERROR;   /* borrowed == NULL here: nothing to restore */
            }
            inst = atoi(argv[3]);
            if(inst < 0 || inst >= xctx->instances) {
              Tcl_SetResult(interp, "xschem get pin_name_size: instance index out of range", TCL_STATIC);
              net_hilight_restore_ctx(borrowed);
              return TCL_ERROR;
            }
            if(xctx->inst[inst].ptr < 0) {   /* instance whose symbol failed to load: no pins to read */
              Tcl_SetResult(interp, "xschem get pin_name_size: instance has no symbol", TCL_STATIC);
              net_hilight_restore_ctx(borrowed);
              return TCL_ERROR;
            }
            my_snprintf(s, S(s), "%g", get_pin_name_size(xctx->sym + xctx->inst[inst].ptr, atoi(argv[4])));
            Tcl_SetResult(interp, s, TCL_VOLATILE);
            net_hilight_restore_ctx(borrowed);
          }
          else if(!strcmp(argv[2], "paste_from")) { /* pending-merge source: 0 named file, 1 selection
                                                     * transfer, 2 clipboard, 3 merge dialog (xschem.h).
                                                     * Test seam added by issue 0265: the two teardowns
                                                     * merge_file() now runs before arming both call
                                                     * move_objects(ABORT), which zeroes this field, so
                                                     * the restore that puts it back needs an oracle. */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->paste_from), TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "preview_sel_n")) { /* issue 0241 identity stamp: how many objects the
                                                        * live cursor placement / pending merge names, i.e.
                                                        * exactly what a cancel would delete. 0 = nothing
                                                        * stamped. Read-only seam added by issue 0262: the
                                                        * repair (repair_orphan_placement_preview(),
                                                        * callback.c) clears this stamp so a stale one can
                                                        * never delete a now-real object, and without a
                                                        * probe that effect has no oracle. */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->preview_sel_n),TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "polygons")) { /* (xschem get polygons n) number of polygons on layer 'n' */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(argc > 3) {
              int c = atoi(argv[3]);
              if(c >=0 && c < cadlayers) {
                Tcl_SetResult(interp, my_itoa(xctx->polygons[c]),TCL_VOLATILE);
              } else {
                Tcl_SetResult(interp, "xschem get polygons n: layer number out of range", TCL_STATIC);
                return TCL_ERROR;
              }
            } else {
              Tcl_SetResult(interp, "xschem get polygons needs a layer number", TCL_STATIC);
              return TCL_ERROR;
            }
          }
          break;
          case 'r':
          if(!strcmp(argv[2], "raw_level")) { /* hierarchy level where raw file was loaded */
            int ret = -1;
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(xctx->raw) ret = xctx->raw->level;
            Tcl_SetResult(interp, my_itoa(ret),TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "readonly")) { /* window is read-only (file-protected) */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->readonly),TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "rectcolor")) { /* current layer number */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->rectcolor),TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "rects")) { /* (xschem get rects n) number of rectangles on layer 'n' */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(argc > 3) {
              int c = atoi(argv[3]);
              if(c >=0 && c < cadlayers) {
                Tcl_SetResult(interp, my_itoa(xctx->rects[c]),TCL_VOLATILE);
              } else {
                Tcl_SetResult(interp, "xschem get rects n: layer number out of range", TCL_STATIC);
                return TCL_ERROR;
              }
            } else {
              Tcl_SetResult(interp, "xschem get rects n: give a layer number", TCL_STATIC);
              return TCL_ERROR;
            }
          }
          break;
          case 's':
          if(!strcmp(argv[2], "sellayer")) { /* layer number for selection */
            Tcl_SetResult(interp, my_itoa(SELLAYER),TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "selection_look")) {
            /* The selection overlay settings as sel_style_sync() (xinit.c) last resolved them
             * from the Tcl variables, read from the xctx cache: "style <classic|bright|
             * brightbox|halo> text_style <colour|own> text_own_px <px> halo_px <px> box_px <px>".
             * It reports and does not resolve: an erase must use the style its draw used, so a
             * read between the two must not move the cache. The resolution runs on build_colors,
             * change_linewidth() and a full draw(). box_px is set beside the hover GC, with X
             * only. Introspection for tests/headless/test_selection_look_plumbing.tcl. */
            char s[200];
            const char *st;
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            switch(xctx->sel_style) {
              case SEL_STYLE_CLASSIC: st = "classic"; break;
              case SEL_STYLE_BRIGHT: st = "bright"; break;
              case SEL_STYLE_HALO: st = "halo"; break;
              case SEL_STYLE_BRIGHTBOX: st = "brightbox"; break;
              default: st = "unknown"; break;
            }
            my_snprintf(s, S(s), "style %s text_style %s text_own_px %g halo_px %d box_px %d", st,
              xctx->sel_text_style == SEL_TEXT_OWN ? "own" : "colour", xctx->sel_text_own_px,
              xctx->sel_halo_px, xctx->sel_box_px);
            Tcl_SetResult(interp, s, TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "selection_dim")) {
            /* The selection dim as this context has it (doc/claude/specs/selection_dim.md):
             * "wanted <0|1|2> drawn <0|1|2> applied <0|1> hold <0|1> percent <n> built <-1|n>
             * selected <n> stale <0|1>". wanted: what the next full draw would paint (0 plain,
             * 1 dim around the selection, 2 dim around the highlights); drawn: what the frame in
             * the window was painted as; applied: the dim colours are in the layer GCs right
             * now (1 only inside draw()); hold: the peek button is down; percent:
             * selection_dim_percent as read now; built: the percent the dim colour tables
             * were made for, -1 when there are none; stale: a painter outside draw() put
             * undimmed strokes into the dim frame and the repaint is still to come (always 0
             * by the time a command has returned). Introspection for
             * tests/headless/test_selection_dim_1769.tcl. */
            char s[200];
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            rebuild_selected_array();
            my_snprintf(s, S(s),
              "wanted %d drawn %d applied %d hold %d percent %d built %d selected %d stale %d",
              sel_dim_wanted(), xctx->sel_dim_drawn, xctx->sel_dim_applied, xctx->sel_dim_hold,
              sel_dim_percent(), xctx->sel_dim_built ? xctx->sel_dim_pct : -1, xctx->lastsel,
              xctx->sel_dim_stale);
            Tcl_SetResult(interp, s, TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "selection_dim_color")) {
            /* xschem get selection_dim_color <layer>: the colour layer <layer> is painted in
             * inside a dim draw, as #rrggbb, from the tables as they would be built for the
             * percent read now. Does not build or change them. For the same suite. */
            char s[32];
            int l, pct;
            unsigned int c[3], k[3], j;
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(argc < 4 || (l = atoi(argv[3])) < 0 || l >= cadlayers) {
              Tcl_SetResult(interp, "xschem get selection_dim_color: give a layer number", TCL_STATIC);
              return TCL_ERROR;
            }
            if(!has_x) {
              Tcl_SetResult(interp, "xschem get selection_dim_color: needs a display", TCL_STATIC);
              return TCL_ERROR;
            }
            pct = sel_dim_percent();
            c[0] = xctx->xcolor_array[l].red >> 8; c[1] = xctx->xcolor_array[l].green >> 8;
            c[2] = xctx->xcolor_array[l].blue >> 8;
            k[0] = xctx->xcolor_array[BACKLAYER].red >> 8; k[1] = xctx->xcolor_array[BACKLAYER].green >> 8;
            k[2] = xctx->xcolor_array[BACKLAYER].blue >> 8;
            if(l != BACKLAYER) for(j = 0; j < 3; ++j)
              c[j] = (c[j] * (unsigned int)(100 - pct) + k[j] * (unsigned int)pct + 50u) / 100u;
            my_snprintf(s, S(s), "#%02x%02x%02x", c[0], c[1], c[2]);
            Tcl_SetResult(interp, s, TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "semaphore")) { /* used for debug */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->semaphore),TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "statusmsg")) { /* issue 0248: the last line that actually
                                                    * reached .statusbar.1 (a line dropped by a
                                                    * live hold is not recorded) */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, xctx->statusmsg_text, TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "statusmsg_hold")) { /* issue 0248: 1 while a gate/prompt message
                                                         * still owns .statusbar.1 (the coordinate
                                                         * readout defers to it). The only headless
                                                         * seam for that fix -- the status bar text
                                                         * itself is only written when has_x. */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(statusmsg_held()),TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "sympin_drops")) { /* issue 0122 E1: committed Add-Pin/Add-Wire-Label drop count */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->sympin_drops),TCL_VOLATILE);
          }
          /* issue 0246: the same witness split by OWNER. Each form snapshots and compares only
           * its own part, so a sibling form's commit can never drain its queue (this replaces
           * the write-only `::sympin_place` Tcl latch). sympin_drops above stays the total for
           * existing callers: sympin_drops == sympin_drops_pin + sympin_drops_label. */
          else if(!strcmp(argv[2], "sympin_drops_pin")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->sympin_drops_pin),TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "sympin_drops_label")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->sympin_drops_label),TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "sympin_preview")) { /* issue 0240: live form preview flag; it must
                                                         * never outlive START_SYMPIN (issue 0123 desync) */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->sympin_preview),TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "schname")) /* get full path of current sch. if 'n' given get sch of level 'n' */
          {
            int x;
            /* allows to retrieve name of n-th parent schematic */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(argc > 3) x = atoi(argv[3]);
            else x = xctx->currsch;
            if(x < 0 ) x = xctx->currsch + x;
            if(x<=xctx->currsch && x >= 0) {
              Tcl_SetResult(interp, xctx->sch[x], TCL_VOLATILE); /* if xctx->sch[x]==NULL return empty string */
            }
          }
          else if(!strcmp(argv[2], "schprop")) /* get schematic "spice" global attributes */
          {
             Tcl_SetResult(interp, xctx->schprop ? xctx->schprop : "", TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "schvhdlprop")) /* get schematic "vhdl" global attributes */
          {
             Tcl_SetResult(interp, xctx->schvhdlprop ? xctx->schvhdlprop : "", TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "schverilogprop")) /* get schematic "verilog" global attributes */
          {
             Tcl_SetResult(interp, xctx->schverilogprop ? xctx->schverilogprop : "", TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "schspectreprop")) /* get schematic "spectre" global attributes */
          {
             Tcl_SetResult(interp, xctx->schspectreprop ? xctx->schspectreprop : "", TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "schsymbolprop")) /* get schematic "symbol" global attributes */
          {
             Tcl_SetResult(interp, xctx->schsymbolprop ? xctx->schsymbolprop : "", TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "schtedaxprop")) /* get schematic "tedax" global attributes */
          {
             Tcl_SetResult(interp, xctx->schtedaxprop ? xctx->schtedaxprop : "", TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "sch_path")) /* get hierarchy path. if 'n' given get hierpath of level 'n' */
          {
            int x;
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(argc > 3) x = atoi(argv[3]);
            else x = xctx->currsch;
            if(x < 0 ) x = xctx->currsch + x;
            if(x<=xctx->currsch && x >= 0) {
              Tcl_SetResult(interp, xctx->sch_path[x], TCL_VOLATILE);
            }
          }
          else if(!strcmp(argv[2], "sch_inst_number")) /* vector-instance slice descended into to REACH
                          * level 'n' (default: current level) = sch_inst_number[n-1], since descend_schematic
                          * records the slice at the PARENT level (sch_inst_number[currsch] before currsch++).
                          * 1 for a scalar instance; 1 for the top level (n==0, no descent). Exposed for the
                          * headless hierarchy-representation dump test (agent_guide §8 Tier B). NOTE: the
                          * raw array element sch_inst_number[currsch] at the deepest level is unset -- do NOT
                          * default to it (that was an off-by-one copy of the sch_path getter). */
          {
            int x;
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(argc > 3) x = atoi(argv[3]);
            else x = xctx->currsch;
            if(x < 0 ) x = xctx->currsch + x;
            if(x >= 1 && x <= xctx->currsch)
              Tcl_SetResult(interp, my_itoa(xctx->sch_inst_number[x - 1]), TCL_VOLATILE);
            else if(x == 0)
              Tcl_SetResult(interp, "1", TCL_VOLATILE); /* top level has no entering slice */
          }
          else if(!strcmp(argv[2], "sch_to_compare")) /* if set return schematic current design is compared with */
          {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, xctx->sch_to_compare, TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "sim_sch_path")) /* get sim hier path. start from level where raw was loaded */
          {
            int x = xctx->currsch;
            char *path = xctx->sch_path[x] + 1;
            int skip = 0;
            int start_level;
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            start_level = sch_waves_loaded();
            /* skip path components that are above the level where raw file was loaded */
            while(*path && skip < start_level) {
              if(*path == '.') skip++;
              ++path;
            }
            Tcl_SetResult(interp, path, TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "symbols")) { /* number of loaded symbols */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->symbols), TCL_VOLATILE);
          }

          break;
          case 't':
          #ifndef __unix__
          if(!strcmp(argv[2], "temp_dir")) { /* get windows temporary dir */
            if(win_temp_dir[0] != '\0') Tcl_SetResult(interp, win_temp_dir, TCL_VOLATILE);
            else {
              TCHAR tmp_buffer_path[MAX_PATH];
              DWORD ret_val = GetTempPath(MAX_PATH, tmp_buffer_path);
              if(ret_val > MAX_PATH || (ret_val == 0)) {
                Tcl_SetResult(interp, "xschem get temp_dir failed\n", TCL_STATIC);
                fprintf(errfp, "xschem get temp_dir: path error\n");
                tcleval("exit 1");
              }
              else {
                char s[MAX_PATH];
                size_t num_char_converted;
                int err = wcstombs_s(&num_char_converted, s, MAX_PATH, tmp_buffer_path, MAX_PATH); /*unicode TBD*/
                if(err != 0) {
                  Tcl_SetResult(interp, "xschem get temp_dir conversion failed\n", TCL_STATIC);
                  fprintf(errfp, "xschem get temp_dir: conversion error\n");
                  tcleval("exit 1");
                }
                else {
                  change_to_unix_fn(s);
                  size_t slen = strlen(s);
                  if(s[slen - 1] == '/') s[slen - 1] = '\0';
                  my_strncpy(win_temp_dir, s, S(win_temp_dir));
                  dbg(2, "scheduler(): win_temp_dir is %s\n", win_temp_dir);
                  Tcl_SetResult(interp, s, TCL_VOLATILE);
                }
              }
            }
          }
          else
          #endif
          if(!strcmp(argv[2], "text_svg")) { /* return 1 if using <text> elements in svg export */
            if(text_svg != 0 )
              Tcl_SetResult(interp, "1",TCL_STATIC);
            else
              Tcl_SetResult(interp, "0",TCL_STATIC);
          }
          else if(!strcmp(argv[2], "texts")) { /* number of text objects in schematic */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->texts), TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "textlayer")) { /* layer number for texts */
            Tcl_SetResult(interp, my_itoa(TEXTLAYER), TCL_VOLATILE);
          }
          /* top_path="" for main window, ".x1", ".x2", ... for additional windows.
           * always "" in tabbed interface */
          else if(!strcmp(argv[2], "top_path")) { /* get top hier path of current window (always "" for tabbed if) */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, xctx->top_path, TCL_VOLATILE);
          }
          /* same as above but main window returned as "." */
          else if(!strcmp(argv[2], "topwindow")) { /* same as top_path but main window returned as "." */
            char *top_path;
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            top_path =  xctx->top_path[0] ? xctx->top_path : ".";
            Tcl_SetResult(interp, top_path,TCL_VOLATILE);
          }
          break;
          case 'u':
          if(!strcmp(argv[2], "ui_state")) { /* return UI state */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp,  my_itoa(xctx->ui_state), TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "ui_state2")) { /* return the MENUSTART* sub-state word */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp,  my_itoa(xctx->ui_state2), TCL_VOLATILE);
          }
          /* ISSUES 1935, 1936. Read-only, changes nothing. The question a walk through the
           * hierarchy has to ask before it moves: which sheets of this window hold unsaved edits
           * that are in an autosave file THIS SESSION wrote, the one a way back up will read? The
           * answer go_back() itself acts on: for a level above the one shown, the mark descend
           * recorded for it (xctx->sch_backup_mine[]); for the level shown, what descend would
           * record now (level_backup_is_mine()); and in both cases the autosave file still there
           * (issue 1999: or, for a level above, gone without this process' doing with its bytes
           * still held by this window, which the way back up then shows: level_holds_edits()).
           * A file some other session left beside a sheet is not named (go_back() does not adopt
           * it either, issue 1715), nor is a sheet whose edits were never written to its autosave
           * file (edited with the autosave off, or in a folder that cannot be written).
           * The `autosave_backup` setting is NOT consulted (nor by `xschem get hierarchy_modified`
           * since issue 1959; before that one answered for the level shown only with it off):
           * with it off the edits are in the file all the same, and the caller must know that the
           * way up would not read them. */
          else if(!strcmp(argv[2], "unsaved_levels")) { /* levels, the current one included, whose unsaved edits are in an autosave file of this session (list, top first; empty: none) */
            int i;
            char bak[PATH_MAX];
            struct stat sb;
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_ResetResult(interp);
            for(i = 0; i <= xctx->currsch; ++i) {
              int held;
              /* issue 1999: a level above counts by its file or, when the file went without this
               * process' doing, by the bytes this window kept of it (level_holds_edits(), save.c):
               * the way back up shows those */
              if(i < xctx->currsch) held = level_holds_edits(xctx, i);
              else held = level_backup_is_mine() && xctx->sch[i] &&
                          backup_file_name(bak, S(bak), xctx->sch[i]) && !stat(bak, &sb);
              if(held) Tcl_AppendElement(interp, my_itoa(i));
            }
          }
          /* issue 1950: the sheets with unsaved edits that OTHER tabs and windows hold. A netlist
           * of a design reads every sheet below the design from its saved file, so a block edited
           * in another tab is not in it; ASE-L names such a sheet after its netlist
           * (ase::edited_elsewhere_say). For each other tab or window: the sheet it shows when
           * that sheet is flagged modified, and every sheet above it whose edits are in an
           * autosave file of this session (as `unsaved_levels` answers for this window). Reads
           * only. */
          else if(!strcmp(argv[2], "unsaved_elsewhere")) { /* sheets with unsaved edits in OTHER tabs/windows: list of {win_path file level} (empty: none) */
            int i, l;
            const char *wp;
            Xschem_ctx *ctx;
            Tcl_Obj *result = Tcl_NewListObj(0, NULL);
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
              ctx = get_window_ctx(i, &wp);
              if(!ctx || ctx == xctx) continue;
              for(l = 0; l <= ctx->currsch && l < CADMAXHIER; ++l) {
                int held;
                Tcl_Obj *entry;
                if(!ctx->sch[l] || !ctx->sch[l][0]) continue;
                if(l == ctx->currsch) held = ctx->modified;
                else held = level_holds_edits(ctx, l); /* issue 1999: the file, or the bytes kept */
                if(!held) continue;
                entry = Tcl_NewListObj(0, NULL);
                Tcl_ListObjAppendElement(interp, entry, Tcl_NewStringObj(wp ? wp : "", -1));
                Tcl_ListObjAppendElement(interp, entry, Tcl_NewStringObj(ctx->sch[l], -1));
                Tcl_ListObjAppendElement(interp, entry, Tcl_NewIntObj(l));
                Tcl_ListObjAppendElement(interp, result, entry);
              }
            }
            Tcl_SetObjResult(interp, result);
          }
          break;
          case 'v':
          if(!strcmp(argv[2], "view")) { /* origin and zoom to full precision, the value 'xschem set view' takes */
            char s[256];
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            my_snprintf(s, S(s), "%.17g %.17g %.17g", xctx->xorigin, xctx->yorigin, xctx->zoom);
            Tcl_SetResult(interp, s, TCL_VOLATILE);
          }
          else if(!strcmp(argv[2], "version")) { /* return xschem version */
            Tcl_SetResult(interp, XSCHEM_VERSION, TCL_VOLATILE);
          }
          break;
          case 'w':
          /* xschem get wirelabel_preview
           * add_wire_label.md: 1 while the live cursor placement is a CONSTRAINED net label rather
           * than an ordinary pin/symbol -- it is what end_place_move_copy_zoom() reads to route the
           * drop into wire_label_try_commit(). Read-only seam added by issue 0262: left stale by a
           * door it swallows the NEXT symbol drop (the branch claims the click and the commit
           * refuses it), so the repair clears it and that effect needs an oracle. */
          if(!strcmp(argv[2], "wirelabel_preview")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->wirelabel_preview),TCL_VOLATILE);
          }
          /* ---- net-highlight styles on waveform TRACES ----------------------
           * doc/claude/specs/wave_trace_hilight.md §7.1. Three read-only
           * getters, all FAIL SOFT (a sentinel + TCL_OK on a short or bad
           * query, never an error): the ASE viewer wraps them in `catch` and
           * must read a missing verb as "nothing there", never as "locked out"
           * -- the same contract graph_marker_* and graph_axis_* carry. */

          /* xschem get wave_hilights
           * The whole set as `{gi ni style} ...` Tcl sublists, in set order;
           * "" when no trace is highlighted. The `graph_marker list` shape
           * rather than graph_preview_set's flat one, because a triple read
           * back as a flat list is one transcription slip away from a silent
           * off-by-one. */
          else if(!strcmp(argv[2], "wave_hilights")) {
            int k;
            Tcl_Obj *lst;
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            lst = Tcl_NewListObj(0, NULL);
            for(k = 0; k < xctx->wave_hilight_n; k++) {
              Tcl_Obj *e = Tcl_NewListObj(0, NULL);
              Tcl_ListObjAppendElement(interp, e, Tcl_NewIntObj(xctx->wave_hilight_gi[k]));
              Tcl_ListObjAppendElement(interp, e, Tcl_NewIntObj(xctx->wave_hilight_ni[k]));
              Tcl_ListObjAppendElement(interp, e, Tcl_NewIntObj(xctx->wave_hilight_style[k]));
              Tcl_ListObjAppendElement(interp, lst, e);
            }
            Tcl_SetObjResult(interp, lst);
          }
          /* xschem get wave_hilight_at <gi> <ni>
           * The style index of that trace, or -1. Goes through
           * wave_hilight_style_of(), THE predicate -- a second bare comparison
           * here is exactly the drift the source-level leg forbids. */
          else if(!strcmp(argv[2], "wave_hilight_at")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(argc > 4) {
              Tcl_SetResult(interp, my_itoa(wave_hilight_style_of(atoi(argv[3]), atoi(argv[4]))),
                            TCL_VOLATILE);
            } else {
              Tcl_SetResult(interp, "-1", TCL_STATIC);
            }
          }
          /* xschem get wave_hilight_points <gi> <ni>
           * How many points that trace's decimated envelope holds; 0 when there
           * is no envelope to have (bad index, non-graph rect, no raw, an
           * off-screen or digital strip, a bus entry, an unknown vector).
           * THE COST SEAM: it is what lets a headless leg assert that a
           * >= 50 000-sample trace really decimated to <= 2W points and that a
           * sparse one did not decimate at all. It BUILDS the envelope when the
           * cache has none -- the paint path that normally fills the cache is
           * has_x-gated, so a pure cache read would answer 0 forever under
           * --nogui and the whole cost group would pass vacuously. */
          else if(!strcmp(argv[2], "wave_hilight_points")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(argc > 4) {
              Tcl_SetResult(interp, my_itoa(wave_hilight_points(atoi(argv[3]), atoi(argv[4]))),
                            TCL_VOLATILE);
            } else {
              Tcl_SetResult(interp, "0", TCL_STATIC);
            }
          }
          /* xschem get wave_viewer
           * per-window "this context is a waveform viewer, not a schematic" (issue
           * 0172). Set by wviewer::open; the witness a test uses to prove that a
           * viewer window is excluded from the pristine-untitled reuse path while
           * every schematic window still answers 0. */
          else if(!strcmp(argv[2], "wave_viewer")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, xctx->wave_viewer != 0 ? "1" : "0", TCL_STATIC);
          } else if(!strcmp(argv[2], "walk_hold")) { /* how many windows are inside a walk of the hierarchy */
            Tcl_SetResult(interp, my_itoa(windows_in_walk()), TCL_VOLATILE);
          } else if(!strcmp(argv[2], "wirelayer")) { /* layer used for wires */
            Tcl_SetResult(interp, my_itoa(WIRELAYER), TCL_VOLATILE);
          } else if(!strcmp(argv[2], "wires")) { /* number of wires */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->wires), TCL_VOLATILE);
          } else if(!strcmp(argv[2], "window_number")) { /* Cadence-style stable window number of current context */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            Tcl_SetResult(interp, my_itoa(xctx->window_number), TCL_VOLATILE);
          }
          break;
          case 'x':
          if(!strcmp(argv[2], "xschem_web_dirname")) {
            Tcl_SetResult(interp, xschem_web_dirname, TCL_STATIC);
          } else if(!strcmp(argv[2], "xorigin")) { /* x coordinate of origin */
            char s[128];
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            my_snprintf(s, S(s), "%.16g", xctx->xorigin);
            Tcl_SetResult(interp, s,TCL_VOLATILE);
          } else if(!strcmp(argv[2], "x1")) { /* move/copy gesture anchor x (diagnostic) */
            char s[128];
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            my_snprintf(s, S(s), "%.16g", xctx->x1);
            Tcl_SetResult(interp, s,TCL_VOLATILE);
          } else if(!strcmp(argv[2], "x2")) { /* move/copy gesture current x (diagnostic) */
            char s[128];
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            my_snprintf(s, S(s), "%.16g", xctx->x2);
            Tcl_SetResult(interp, s,TCL_VOLATILE);
          }
          break;
          case 'y':
          if(!strcmp(argv[2], "yorigin")) { /* y coordinate of origin */
            char s[128];
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            my_snprintf(s, S(s), "%.16g", xctx->yorigin);
            Tcl_SetResult(interp, s,TCL_VOLATILE);
          } else if(!strcmp(argv[2], "y1")) { /* move/copy gesture anchor y (diagnostic) */
            char s[128];
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            my_snprintf(s, S(s), "%.16g", xctx->y1);
            Tcl_SetResult(interp, s,TCL_VOLATILE);
          } else if(!strcmp(argv[2], "y2")) { /* move/copy gesture current y (diagnostic) */
            char s[128];
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            my_snprintf(s, S(s), "%.16g", xctx->y2);
            Tcl_SetResult(interp, s,TCL_VOLATILE);
          }
          break;
          case 'z':
          if(!strcmp(argv[2], "zoom")) { /* zoom level */
            char s[128];
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            my_snprintf(s, S(s), "%.16g", xctx->zoom);
            Tcl_SetResult(interp, s,TCL_VOLATILE);
          }
          break;
          default:
          *cmd_found = 0;
          break;
        } /* switch */
      }
    }

    /* get_additional_symbols what
     *   create new symbols for instance based implementation selection */
    else if(!strcmp(argv[1], "get_additional_symbols") )
    {
      if(argc > 2) {
        get_additional_symbols(atoi(argv[2]));
      }
      Tcl_ResetResult(interp);
    }

    /* get_cell cell n_dirs
     *   return result of get_cell function */
    else if(!strcmp(argv[1], "get_cell") )
    {
      if(argc > 3) {
        Tcl_SetResult(interp, (char *)get_cell(argv[2], atoi(argv[3])), TCL_VOLATILE);
      }
    }

    /* get_cell_w_ext cell n_dirs
     *   return result of get_cell_w_ext function */
    else if(!strcmp(argv[1], "get_cell_w_ext") )
    {
      if(argc > 3) {
        Tcl_SetResult(interp, (char *)get_cell_w_ext(argv[2], atoi(argv[3])), TCL_VOLATILE);
      }
    }

    /* get_inst_lcv
     *   Return the Cadence library/cell/view of the single selected instance as
     *   a 3-element Tcl list {lib cell view}. Errors out unless exactly one
     *   object is selected and it is an instance. The 'view' is the actual
     *   view-directory name the symbol lives in -- the type is always a symbol
     *   (.sym) view, but the name is arbitrary. Only the Cadence library layout
     *   (<libpath>/<cell>/<view>/<cell>.sym) is supported; an instance whose
     *   symbol is not in a registered library in that layout is an error.
     *   The registry reverse-map lives in Tcl (library_inst_lcv,
     *   library_defs.tcl); this branch validates the selection and delegates,
     *   matching the library/lib_cells/cell_views commands. */
    else if(!strcmp(argv[1], "get_inst_lcv"))
    {
      int n;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      rebuild_selected_array();
      if(xctx->lastsel != 1 || xctx->sel_array[0].type != ELEMENT) {
        Tcl_SetResult(interp,
          "xschem get_inst_lcv: exactly one instance must be selected", TCL_STATIC);
        return TCL_ERROR;
      }
      n = xctx->sel_array[0].n;
      /* delegate the lib/cell/view reverse-map to Tcl, passing the instance's
       * symbol reference (resolved to an abs path Tcl-side via abs_sym_path).
       * issue 0831 -- inst[].name is a symbol reference read straight out of the
       * .sch, i.e. DATA. tcl_call() passes it as a $:: global so a `}` in it is a
       * brace, not a script terminator. tcl_call() RETURNS tclresult() and runs
       * nothing after tcleval(), so the empty-result test below -- the only thing
       * separating "not in a Cadence library" from a hit -- is unchanged. Do not
       * insert anything between this call and that test. */
      tcl_call("library_inst_lcv", xctx->inst[n].name, NULL, NULL);
      if(tclresult()[0] == '\0') {
        Tcl_SetResult(interp,
          "xschem get_inst_lcv: selected instance is not in a Cadence library", TCL_STATIC);
        return TCL_ERROR;
      }
    }
    /************ end xschem get subcommands *************/


    /* get_fqdevice instname param modelparam
     *   get the full pathname of "instname" device
     *   modelparam:
     *     0: current, 1: modelparam, 2: modelvoltage
     *   param: device parameter, like ib, gm, vth
     *   set param to {} (empty str) for just branch current of 2 terminal device
     *   for parameters like "vth" modelparam must be 2
     *   for parameters like "ib" modelparam must be 0
     *   for parameters like "gm" modelparam must be 1
     */
    else if(!strcmp(argv[1], "get_fqdevice"))
    {
      char *fqdev;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 4) {
        fqdev = get_fqdevice(argv[3], atoi(argv[4]), argv[2]);
        Tcl_SetResult(interp, fqdev, TCL_VOLATILE);
        my_free(_ALLOC_ID_, &fqdev);
      } else if(argc > 2) {
        fqdev = get_fqdevice("", 0, argv[2]);
        Tcl_SetResult(interp, fqdev, TCL_VOLATILE);
        my_free(_ALLOC_ID_, &fqdev);
      }
    }

    /* getprop instance|instance_pin|symbol|text|rect|line|poly|arc|wire ref
     *
     * getprop instance inst
     *   Get the full attribute string of 'inst'
     *
     * getprop instance inst attr
     *   Get the value of attribute 'attr'
     *   If 'attr has the form 'cell::sym_attr' look up attribute 'sym_attr'
     *   of the symbol referenced by the instance.
     *
     * getprop instance_notcl inst attr
     *   Same as above but do not perform tcl substitution
     *
     * getprop instance_pin inst pin
     *   Get the full attribute string of pin 'pin' of instance 'inst'
     *   Example: xschem getprop instance_pin x3 MINUS --> name=MINUS dir=in
     *
     * getprop instance_pin inst pin pin_attr
     *   Get attribute 'pin_attr' of pin 'pin' of instance 'inst'
     *   Example: xschem getprop instance_pin x3 MINUS dir --> in
     *
     * getprop symbol sym_name
     *   Get full attribute string of symbol 'sym_name'
     *   example:
     *   xschem getprop symbol comp_ngspice.sym -->
     *     type=subcircuit
     *     format="@name @pinlist @symname
     *        OFFSET=@OFFSET AMPLITUDE=@AMPLITUDE GAIN=@GAIN ROUT=@ROUT COUT=@COUT"
     *     template="name=x1 OFFSET=0 AMPLITUDE=5 GAIN=100 ROUT=1000 COUT=1p"
     *
     * getprop symbol sym_name sym_attr [with_quotes]
     *   Get value of attribute 'sym_attr' of symbol 'sym_name'
     *   'with_quotes' (default:0) is an integer passed to get_tok_value()
     *
     * getprop rect layer num [attr] [with_quotes]
     *   if '1' is given as 'keep' return backslashes and unescaped quotes if present in value
     *   Get attribute 'attr' of rectangle number 'num' on layer 'layer'
     *   If 'attr' is omitted get the full attribute string (issue 1618)
     *
     * getprop line layer num [attr] [with_quotes]
     * getprop poly layer num [attr] [with_quotes]
     * getprop arc  layer num [attr] [with_quotes]
     *   Get attribute 'attr' of the line / polygon / arc number 'num' on layer
     *   'layer'. If 'attr' is omitted get the full attribute string.
     *   'with_quotes' (default:0) is an integer passed to get_tok_value().
     *   These mirror the `setprop line|arc|poly layer num token [value]` arms,
     *   which have existed since audit 0063 -- issue 1618 closed the read side of
     *   that asymmetry. Type name is 'poly', not 'polygon' (matching setprop and
     *   object_type_from_name(); the *creation* verb is `xschem polygon`).
     *   A layer or index out of range is an error, as for rect.
     *
     * getprop text num [attr]
     *   Get attribute 'attr' of text number 'num', 'num' can also be the name attribute
     *   of the text object
     *   if 'attr' is 'txt_ptr' return the text string
     *   if 'attr' is 'size' return the text xscale (display size)
     *   If 'attr' is omitted get the full attribute string (issue 1618)
     *
     * getprop wire num [attr]
     *   Get attribute 'attr' of wire number 'num'
     *   If 'attr' is omitted get the full attribute string (issue 1618)
     *
     * ('inst' can be an instance name or instance number)
     * ('pin' can be a pin name or pin number)
     *
     * The attribute-omitted forms are what let `xschem list_tokens` enumerate an
     * object's attribute names: before issue 1618 that worked for instance and
     * symbol only. An unknown type name still returns TCL_OK with an empty result
     * (the else-if chain has no terminating else) -- filed, not fixed here.
     */
    else if(!strcmp(argv[1], "getprop"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 3) {
        /* This message is the only place the dispatcher states which types getprop
         * serves, so it is extended with the arms, not after them (issue 1618). */
        Tcl_SetResult(interp,
          "xschem getprop needs instance|instance_pin|wire|symbol|text|rect|line|poly|arc",
          TCL_STATIC);
        return TCL_ERROR;
      }
      if(argc > 2 && (!strcmp(argv[2], "instance") || !strcmp(argv[2], "instance_notcl"))) {
        int i;
        int with_quotes = 0;
        const char *tmp;
        if(argc < 4) {
          Tcl_SetResult(interp, "'xschem getprop instance' needs 1 or 2 additional arguments", TCL_STATIC);
          return TCL_ERROR;
        }
        if((i = get_instance(argv[3])) < 0 ) {
          Tcl_AppendResult(interp, "xschem getprop: instance not found:", argv[3], NULL);
          return TCL_ERROR;
        }
        if(!strcmp(argv[2], "instance_notcl")) with_quotes = 2;
        if(argc < 5) {
          Tcl_SetResult(interp, xctx->inst[i].prop_ptr, TCL_VOLATILE);
        } else if(!strcmp(argv[4], "cell::name")) {
          tmp = xctx->inst[i].name;
          Tcl_SetResult(interp, (char *) tmp, TCL_VOLATILE);
        } else if(strstr(argv[4], "cell::") ) {
          tmp = get_tok_value(xctx->sym[xctx->inst[i].ptr].prop_ptr, argv[4]+6, with_quotes);
          dbg(1, "scheduler(): xschem getprop: looking up instance %d prop cell::|%s| : |%s|\n", i, argv[4]+6, tmp);
          Tcl_SetResult(interp, (char *) tmp, TCL_VOLATILE);
        } else {
          Tcl_SetResult(interp, (char *)get_tok_value(xctx->inst[i].prop_ptr, argv[4], with_quotes), TCL_VOLATILE);
        }
      } else if(argc > 2 && !strcmp(argv[2], "instance_pin")) {
        /*   0       1        2         3   4       5     */
        /* xschem getprop instance_pin X10 PLUS [pin_attr]  */
        /* xschem getprop instance_pin X10  1   [pin_attr]  */
        int inst, n;
        size_t tmp;
        char *subtok=NULL;
        const char *value=NULL;
        if(argc < 5) {
          Tcl_SetResult(interp, "xschem getprop instance_pin needs 2 or 3 additional arguments", TCL_STATIC);
          return TCL_ERROR;
        }
        if((inst = get_instance(argv[3])) < 0 ) {
          Tcl_SetResult(interp, "xschem getprop: instance not found", TCL_STATIC);
          return TCL_ERROR;
        }
        n = get_inst_pin_number(inst, argv[4]);
        if(n>=0  && n < (xctx->inst[inst].ptr+ xctx->sym)->rects[PINLAYER]) {
          if(argc < 6) {
           Tcl_SetResult(interp, (xctx->inst[inst].ptr+ xctx->sym)->rect[PINLAYER][n].prop_ptr, TCL_VOLATILE);
          } else {
            tmp = 100 + strlen(argv[4]) + strlen(argv[5]);
            subtok = my_malloc(_ALLOC_ID_,tmp);
            my_snprintf(subtok, tmp, "%s(%s)", argv[5], argv[4]);
            value = get_tok_value(xctx->inst[inst].prop_ptr,subtok,0);
            if(!value[0]) {
              my_snprintf(subtok, tmp, "%s(%d)", argv[5], n);
              value = get_tok_value(xctx->inst[inst].prop_ptr,subtok,0);
            }
            if(!value[0]) {
              value = get_tok_value(xctx->sym[xctx->inst[inst].ptr].rect[PINLAYER][n].prop_ptr,argv[5],0);
            }
            if(value[0] != 0) {
              char *ss;
              int slot;
              if((ss = strchr(xctx->inst[inst].instname, ':')) ) {
                sscanf(ss + 1, "%d", &slot);
                if(strstr(value, ":")) value = find_nth(value, ":", "", 0, slot);
              }
              Tcl_SetResult(interp, (char *)value, TCL_VOLATILE);
            }
            my_free(_ALLOC_ID_, &subtok);
          }
        }
      /* xschem getprop symbol lm358.sym [type] */
      } else if(argc > 2 && !strcmp(argv[2], "symbol")) {
        int i;
        if(argc < 4) {
          Tcl_SetResult(interp, "xschem getprop symbol needs 1 or 2 or 3 additional arguments", TCL_STATIC);
          return TCL_ERROR;
        }

        i = get_symbol(argv[3]);
        if( i == -1) {
          Tcl_SetResult(interp, "Symbol not found", TCL_STATIC);
          return TCL_ERROR;
        }
        if(argc < 5)
          Tcl_SetResult(interp, xctx->sym[i].prop_ptr, TCL_VOLATILE);
        else if(argc == 5)
          Tcl_SetResult(interp, (char *)get_tok_value(xctx->sym[i].prop_ptr, argv[4], 0), TCL_VOLATILE);
        else if(argc > 5)
          Tcl_SetResult(interp, (char *)get_tok_value(xctx->sym[i].prop_ptr, argv[4], atoi(argv[5])), TCL_VOLATILE);

      } else if(argc > 2 && !strcmp(argv[2], "rect")) { /* xschem getprop rect c n [token] */
        if(argc < 5) {
          Tcl_SetResult(interp, "xschem getprop rect needs <color> <n> [token] [with_quotes]", TCL_STATIC);
          return TCL_ERROR;
        } else {
          int with_quotes = 0;
          int c = atoi(argv[3]);
          int n = atoi(argv[4]);
          /* issue 0077: bounds-check the caller-supplied layer/index before subscripting,
           * mirroring the `object #layer,index` range-check. Without this an out-of-range
           * c/n does an OOB read of xctx->rect[c][n].prop_ptr (crash / memory disclosure).
           * issue 1618 moved the arity floor from 6 to 5 (the token is now optional): the
           * guard stays ABOVE the argc split so the whole-string form is bounds-checked too. */
          if(c < 0 || c >= cadlayers || n < 0 || n >= xctx->rects[c]) {
            Tcl_AppendResult(interp, "xschem getprop: rect not found: ", argv[3], " ", argv[4], NULL);
            return TCL_ERROR;
          }
          if(argc < 6) { /* issue 1618: token omitted -> the whole attribute string */
            Tcl_SetResult(interp, (char *)(xctx->rect[c][n].prop_ptr ? xctx->rect[c][n].prop_ptr : ""),
                          TCL_VOLATILE);
          } else {
            if(argc > 6) with_quotes = atoi(argv[6]);
            Tcl_SetResult(interp, (char *)get_tok_value(xctx->rect[c][n].prop_ptr, argv[5], with_quotes),
                          TCL_VOLATILE);
          }
        }
      /* issue 1618: xschem getprop line|poly|arc c n [token] [with_quotes]
       * The three types `setprop` could already write and `getprop` could not read.
       * One arm for all three: they differ only in which xctx array and count the
       * layer/index pair addresses, which getprop_gfx_prop() resolves (and where the
       * issue 0077 bounds guard lives, above the argc split, so BOTH the token and the
       * whole-string form are range-checked). with_quotes is optional argv[6]
       * defaulting to 0, copying the rect arm -- deliberately NOT wire/text's
       * hardcoded 2, whose inconsistency is pre-existing and left alone. */
      } else if(argc > 2 && (!strcmp(argv[2], "line") || !strcmp(argv[2], "poly") ||
                             !strcmp(argv[2], "arc"))) {
        int ok;
        const char *prop;
        if(argc < 5) {
          Tcl_AppendResult(interp, "xschem getprop ", argv[2],
                           " needs <layer> <n> [token] [with_quotes]", NULL);
          return TCL_ERROR;
        }
        prop = getprop_gfx_prop(interp, argv[2], argv[3], argv[4], &ok);
        if(!ok) return TCL_ERROR;
        if(argc < 6) { /* token omitted -> the whole attribute string (may be NULL) */
          Tcl_SetResult(interp, (char *)(prop ? prop : ""), TCL_VOLATILE);
        } else {
          int with_quotes = 0;
          if(argc > 6) with_quotes = atoi(argv[6]);
          Tcl_SetResult(interp, (char *)get_tok_value(prop, argv[5], with_quotes), TCL_VOLATILE);
        }
      } else if(argc > 2 && !strcmp(argv[2], "text")) { /* xschem getprop text n [token] */
        if(argc < 4) {
          Tcl_SetResult(interp, "xschem getprop text needs <n> [token]", TCL_STATIC);
          return TCL_ERROR;
        } else {
          int n = get_text(argv[3]);
          if(n < 0) {
            Tcl_AppendResult(interp, "xschem getprop: text object not found:", argv[3], NULL);
            return TCL_ERROR;
          }
          if(argc < 5) /* issue 1618: token omitted -> the whole attribute string */
            Tcl_SetResult(interp, (char *)(xctx->text[n].prop_ptr ? xctx->text[n].prop_ptr : ""),
                          TCL_VOLATILE);
          else if(!strcmp(argv[4], "txt_ptr"))
            Tcl_SetResult(interp, xctx->text[n].txt_ptr, TCL_VOLATILE);
          else if(!strcmp(argv[4], "size")) { /* pseudo-token: the text's xscale (display size) */
            char buf[40];
            my_snprintf(buf, S(buf), "%.10g", xctx->text[n].xscale);
            Tcl_SetResult(interp, buf, TCL_VOLATILE);
          }
          else
            Tcl_SetResult(interp, (char *)get_tok_value(xctx->text[n].prop_ptr, argv[4], 2), TCL_VOLATILE);
        }
      } else if(argc > 2 && !strcmp(argv[2], "wire")) { /* xschem getprop wire n [token] */
        if(argc < 4) {
          Tcl_SetResult(interp, "xschem getprop wire needs <n> [token]", TCL_STATIC);
          return TCL_ERROR;
        } else {
          int n = atoi(argv[3]);
          /* issue 0077: bounds-check before subscripting (OOB read otherwise). issue 1618
           * moved the arity floor from 5 to 4; the guard stays above the argc split. */
          if(n < 0 || n >= xctx->wires) {
            Tcl_AppendResult(interp, "xschem getprop: wire not found: ", argv[3], NULL);
            return TCL_ERROR;
          }
          if(argc < 5) /* issue 1618: token omitted -> the whole attribute string */
            Tcl_SetResult(interp, (char *)(xctx->wire[n].prop_ptr ? xctx->wire[n].prop_ptr : ""),
                          TCL_VOLATILE);
          else
            Tcl_SetResult(interp, (char *)get_tok_value(xctx->wire[n].prop_ptr, argv[4], 2), TCL_VOLATILE);
        }
      }
    }

    /* get_sch_from_sym inst [symbol]
     *   get schematic associated with instance 'inst'
     *   if inst==-1 and a 'symbol' name is given get sch associated with symbol */
    else if(!strcmp(argv[1], "get_sch_from_sym") )
    {
      int inst = -1;
      int sym = -1;
      char filename[PATH_MAX];
      my_strncpy(filename,  "", S(filename));
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}

      if(argc > 2) {
        if(argc > 3 && atoi(argv[2]) == -1) {
          sym = get_symbol(argv[3]);
          if(sym < 0) {
            Tcl_SetResult(interp, "xschem get_sch_from_sym: symbol not found", TCL_STATIC);
            return TCL_ERROR;
          }
        }
        else {
          inst = get_instance(argv[2]);
          if(inst < 0) {
            Tcl_SetResult(interp, "xschem get_sch_from_sym: instance not found", TCL_STATIC);
            return TCL_ERROR;
          }
        }
        /* ISSUE 1231. On the `get_sch_from_sym -1 <symbol>` path inst is still -1,
         * and this line subscripted xctx->inst[-1] before the && could help --
         * an out-of-bounds read on every single call of the symbol form. Harmless
         * today only because the value read is thrown away when sym is already
         * set; a reader would otherwise assume the sym == -1 test guards it. */
        if(inst >= 0 && xctx->inst[inst].ptr >= 0  && sym == -1) {
          sym = xctx->inst[inst].ptr;
        }
        if(sym >= 0) get_sch_from_sym(filename, sym + xctx->sym, inst, 0);
      }
      Tcl_SetResult(interp, filename, TCL_VOLATILE);
    }

    /* get_sym_type symname
     *   get "type" value from global attributes of symbol,
     *   looking frst in loaded symbols, then looking in symbol file
     *   symbols that are not already loaded in the design will not be loaded */
    else if(!strcmp(argv[1], "get_sym_type") )
    {
      char *s=NULL;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}

      if(argc < 3) {Tcl_SetResult(interp, "Missing arguments", TCL_STATIC);return TCL_ERROR;}
      get_sym_type(argv[2], &s, NULL, NULL, NULL);

      Tcl_SetResult(interp, s, TCL_VOLATILE);
      my_free(_ALLOC_ID_, &s);
    }

    /* get_tok str tok [with_quotes]
     *   get value of token 'tok' in string 'str'
     *   'with_quotes' (default:0) is an integer passed to get_tok_value() */
    else if(!strcmp(argv[1], "get_tok") )
    {
      char *s=NULL;
      int t;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 4) {Tcl_SetResult(interp, "Missing arguments", TCL_STATIC);return TCL_ERROR;}
      if(argc == 5) t = atoi(argv[4]);
      else t = 0;
      my_strdup(_ALLOC_ID_, &s, get_tok_value(argv[2], argv[3], t));
      Tcl_SetResult(interp, s, TCL_VOLATILE);
      my_free(_ALLOC_ID_, &s);
    }

    /* get_tok_size
     *   Get length of last looked up attribute name (not its value)
     *   if returned value is 0 it means that last searched attribute did not exist */
    else if(!strcmp(argv[1], "get_tok_size") )
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      Tcl_SetResult(interp, my_itoa((int)xctx->tok_size), TCL_VOLATILE);
    }

    /* globals
     *   Return various global variables used in the program */
    else if(!strcmp(argv[1], "globals"))
    {
      static char res[8192];
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      Tcl_ResetResult(interp);
      my_snprintf(res, S(res), "*******global variables:*******\n"); Tcl_AppendResult(interp, res, NULL);

      my_snprintf(res, S(res), "areax1=%d\n", xctx->areax1); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "areay1=%d\n", xctx->areay1); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "areax2=%d\n", xctx->areax2); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "areay2=%d\n", xctx->areay2); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "areaw=%d\n", xctx->areaw); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "areah=%d\n", xctx->areah); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "xrect[0].width=%d\n",
              xctx->xrect[0].width); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "xrect[0].height=%d\n",
              xctx->xrect[0].height); Tcl_AppendResult(interp, res, NULL);

      my_snprintf(res, S(res), "INT_LINE_W(lw)=%d\n", INT_LINE_W(xctx->lw)); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "INT_BUS_WIDTH(xctx->lw)=%d\n", INT_BUS_WIDTH(xctx->lw));
              Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "cadhalfdotsize=%g\n", xctx->cadhalfdotsize); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "lw=%g\n", xctx->lw); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "wires=%d\n", xctx->wires); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "instances=%d\n", xctx->instances); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "symbols=%d\n", xctx->symbols); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "lastsel=%d\n", xctx->lastsel); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "texts=%d\n", xctx->texts); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "maxt=%d\n", xctx->maxt); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "maxw=%d\n", xctx->maxw); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "maxi=%d\n", xctx->maxi); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "maxsel=%d\n", xctx->maxsel); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "zoom=%.16g\n", xctx->zoom); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "xorigin=%.16g\n", xctx->xorigin); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "yorigin=%.16g\n", xctx->yorigin); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "maxs=%d\n", xctx->maxs); Tcl_AppendResult(interp, res, NULL);
      for(i=0;i<8; ++i)
      {
        my_snprintf(res, S(res), "rects[%d]=%d\n", i, xctx->rects[i]); Tcl_AppendResult(interp, res, NULL);
        my_snprintf(res, S(res), "lines[%d]=%d\n", i, xctx->lines[i]); Tcl_AppendResult(interp, res, NULL);
        my_snprintf(res, S(res), "maxr[%d]=%d\n", i, xctx->maxr[i]); Tcl_AppendResult(interp, res, NULL);
        my_snprintf(res, S(res), "maxl[%d]=%d\n", i, xctx->maxl[i]); Tcl_AppendResult(interp, res, NULL);
      }
      my_snprintf(res, S(res), "current_dirname=%s\n", xctx->current_dirname); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "current_name=%s\n", xctx->current_name); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "currsch=%d\n", xctx->currsch); Tcl_AppendResult(interp, res, NULL);
      for(i=0;i<=xctx->currsch; ++i)
      { const char *p, *t;
        my_snprintf(res, S(res), "previous_instance[%d]=%d\n",
            i,xctx->previous_instance[i]); Tcl_AppendResult(interp, res, NULL);
        my_snprintf(res, S(res), "sch_path[%d]=%s\n",i,xctx->sch_path[i]?
            xctx->sch_path[i]:"<NULL>"); Tcl_AppendResult(interp, res, NULL);
        my_snprintf(res, S(res), "sch[%d]=%s\n",i,xctx->sch[i]); Tcl_AppendResult(interp, res, NULL);

        p = xctx->hier_attr[i].prop_ptr ? xctx->hier_attr[i].prop_ptr : "<NULL>";
        t = xctx->hier_attr[i].templ ? xctx->hier_attr[i].templ : "<NULL>";
        my_snprintf(res, S(res), "lcc[%d].prop_ptr=%s\n", i, p);
        Tcl_AppendResult(interp, res, NULL);
        my_snprintf(res, S(res), "lcc[%d].templ=%s\n", i, t);
        Tcl_AppendResult(interp, res, NULL);
        /* ISSUE 1201: 1 when the netlister gives the instance this level was
         * entered through a cell body of its own, so its own settings are in
         * the deck. op_annot::model_netlist (GUARD GB) reads it to name a
         * device the way the simulator named it. */
        my_snprintf(res, S(res), "lcc[%d].auto_spec=%d\n", i,
                    xctx->hier_attr[i].auto_spec);
        Tcl_AppendResult(interp, res, NULL);

      }
      my_snprintf(res, S(res), "modified=%d\n", xctx->modified); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "color_ps=%d\n", color_ps); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "hilight_nets=%d\n", xctx->hilight_nets); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "semaphore=%d\n", xctx->semaphore); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "constr_mv=%d\n", xctx->constr_mv); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "ui_state=%d\n", xctx->ui_state); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "ui_state2=%d\n", xctx->ui_state2); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "drag_elements=%d\n", xctx->drag_elements); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "last_command=%d\n", xctx->last_command); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "prep_net_structs=%d\n", xctx->prep_net_structs); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "prep_hi_structs=%d\n", xctx->prep_hi_structs); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "prep_hash_inst=%d\n", xctx->prep_hash_inst); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "prep_hash_wires=%d\n", xctx->prep_hash_wires); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "need_reb_sel_arr=%d\n", xctx->need_reb_sel_arr); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "undo_type=%d\n", xctx->undo_type); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "******* end global variables:*******\n"); Tcl_AppendResult(interp, res, NULL);
      my_snprintf(res, S(res), "XSCHEM_LIBRARY_PATH=%s\n",
        tclgetvar("XSCHEM_LIBRARY_PATH")); Tcl_AppendResult(interp, res, NULL);

#ifdef __unix__
      my_snprintf(res, S(res), "******* Xserver options: *******\n"); Tcl_AppendResult(interp, res, NULL);
      /* ISSUE 1483: these two are the only Xlib calls in `xschem globals`, and they were
       * the only unguarded ones left in the file. `display` is valid ONLY when has_x is 1
       * (xinit.c sets it from Tk_Display() inside `if(has_x)`); with has_x 0 it is either
       * NULL (no DISPLAY -- xserver_ok(), draw.c, never assigns it) or a pointer
       * xserver_ok() already XCloseDisplay()d (--nogui with DISPLAY set). The NULL case
       * segfaulted mid-script on every headless box, taking four T1 suites with it; the
       * freed case silently printed whatever survived in the freed block (measured:
       * XMaxRequestSize=4 against a true 65535). Report the absence instead of faking a
       * number -- the keys stay so a reader still finds them, and a reader scanning for
       * digits correctly finds none. Same idiom as `xschem get gc_line_style` (-1 = no X)
       * and resolve_hilight_style_rgb() (hilight.c).
       * See doc/claude/issues/1483-four-t1-suites-segfault-mid-run-under-nogui-when-display-is-unset-so-a-headless-box-never-sees-zero.md */
      if(has_x) {
        my_snprintf(res, S(res), "XMaxRequestSize=%ld\n", XMaxRequestSize(display));
        Tcl_AppendResult(interp, res, NULL);
        my_snprintf(res, S(res), "XExtendedMaxRequestSize=%ld\n", XExtendedMaxRequestSize(display));
        Tcl_AppendResult(interp, res, NULL);
      } else {
        my_snprintf(res, S(res), "XMaxRequestSize=%s\n", no_x_display);
        Tcl_AppendResult(interp, res, NULL);
        my_snprintf(res, S(res), "XExtendedMaxRequestSize=%s\n", no_x_display);
        Tcl_AppendResult(interp, res, NULL);
      }
      /* ISSUE 1493, and the ONE thing that makes its fix observable from a test.
       * xserver_ok() (draw.c) opens a probe connection, closes it, and now NULLS this
       * global; before that it left it dangling, so has_x 0 had two different pointer
       * states -- NULL with DISPLAY unset, a freed pointer with DISPLAY set plus --nogui
       * or -x -- and a guard missed anywhere faulted on one arm while reading freed
       * memory on the other. That asymmetry is exactly why 1483 lived for months.
       * Reporting the POINTER (not a value read through it -- this line never
       * dereferences) lets a row assert 1493's own step 4: what has_x 0 reports with a
       * DISPLAY set must be what it reports with none. Revert the `display = NULL;` and
       * this line reads `connected` on the --nogui-with-DISPLAY arm while has_x is 0,
       * which is the defect stated in one word.
       * See doc/claude/issues/1493-*.md, and test_callback_argc.tcl's 1493 row. */
      my_snprintf(res, S(res), "display=%s\n", display ? "connected" : no_x_display);
      Tcl_AppendResult(interp, res, NULL);
#endif

      my_snprintf(res, S(res), "******* Compile options:*******\n"); Tcl_AppendResult(interp, res, NULL);
      #ifdef HAS_DUP2
      my_snprintf(res, S(res), "HAS_DUP2=%d\n", HAS_DUP2); Tcl_AppendResult(interp, res, NULL);
      #endif
      #ifdef HAS_PIPE
      my_snprintf(res, S(res), "HAS_PIPE=%d\n", HAS_PIPE); Tcl_AppendResult(interp, res, NULL);
      #endif
      #ifdef HAS_POPEN
      my_snprintf(res, S(res), "HAS_POPEN=%d\n", HAS_POPEN); Tcl_AppendResult(interp, res, NULL);
      #endif
      #if HAS_CAIRO==1
      my_snprintf(res, S(res), "HAS_CAIRO=%d\n", HAS_CAIRO); Tcl_AppendResult(interp, res, NULL);
      #endif
      #ifdef XSCHEM_SHAREDIR
      my_snprintf(res, S(res), "XSCHEM_SHAREDIR=%s\n", XSCHEM_SHAREDIR); Tcl_AppendResult(interp, res, NULL);
      #endif
      #ifdef PREFIX
      my_snprintf(res, S(res), "PREFIX=%s\n", PREFIX); Tcl_AppendResult(interp, res, NULL);
      #endif
      #ifdef USER_CONF_DIR
      my_snprintf(res, S(res), "USER_CONF_DIR=%s\n", USER_CONF_DIR); Tcl_AppendResult(interp, res, NULL);
      #endif
      /* 1608: there was a `#ifdef HAS_SNPRINTF` / "HAS_SNPRINTF=%s" line here. It never
       * printed, because HAS_SNPRINTF is defined nowhere in this tree -- `xschem globals`
       * has always emitted HAS_DUP2, HAS_POPEN and HAS_CAIRO and no HAS_SNPRINTF line. It
       * also handed `%s` whatever integer the macro would have been. Deleted with the dead
       * my_snprintf arm it advertised; the account of that arm is in src/util.c, above
       * my_snprintf_spec_ok(). */
    }

    /* give_up_under_way [save | door | said <what> <saved>]
     *   A move or a copy under way in this window is given up, as Escape gives it up
     *   (the block goes back, what was selected stays selected, no undo step is left),
     *   and one status-line sentence says so. For a script that is about to leave the
     *   sheet, or to read it, on the designer's behalf (issue 2028; ASE-L's walk to
     *   the bench).
     *   save: a symbol, a text or a pin in hand and a paste not yet put down are given
     *     up as well, and nothing is said: for a door that saves after checks of its
     *     own (Check and Save), which then says it with `said`.
     *   said <what> <saved>: the sentence of a save that gave <what> up (the answer of
     *     `save`); <saved> 0 when the save did not happen, 2 when nothing was to write
     *     (the sentence then says only that the checks read the sheet as drawn).
     *   door: for the questions of a close, a Quit, an open or a clear (issue 2113): a move
     *     or a copy is given up; what that leaves alone keeps the rule of issue 1716 (a live
     *     drag is ended as its release would). The sentence is said.
     *   Returns 1 for a move, 2 for a copy, 3 for a placement, 4 for a paste, 0 when
     *   none was under way, -1 when one is under way and could not be given up (a
     *   move with nothing selected): the caller then leaves the sheet alone. */
    else if(!strcmp(argv[1], "give_up_under_way"))
    {
      int gave, all = 0;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 4 && !strcmp(argv[2], "said")) {
        gave = atoi(argv[3]);
        door_gave_up_say(gave, door_save_tail(gave, atoi(argv[4])));
      } else if(argc > 2 && !strcmp(argv[2], "door")) {
        /* issue 2113: before the box of a door that can save (hierarchy_ask, xschem.tcl) */
        int with = 0;
        gave = door_before_box("Close", &with);
        door_before_box_say(gave, with);
      } else {
        if(argc > 2 && !strcmp(argv[2], "save")) all = 1;
        gave = door_gives_up_in_hand(all ? "Save" : "Netlist", all);
        if(!gave && door_in_hand_left(all)) gave = -1;
        if(!all) door_gave_up_say(gave, NULL);
      }
      Tcl_SetResult(interp, my_itoa(gave), TCL_VOLATILE);
    }

    /* go_back [what]
     *   Go up one level (pop) in hierarchy
     *   if integer 'what' given pass it to the go_back() function
     *   what = 1: ask confirm save if current schematic modified.
     *   what = 2: do not reset window title */
    else if(!strcmp(argv[1], "go_back"))
    {
      int what = 1;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2 ) {
        what = atoi(argv[2]);
      }
      /* issue 1994: under the busy mark only the walk of open_carries_above() (actions.c)
       * goes up: its own call, nothing typed or clicked while one of its boxes waits */
      if(xctx->semaphore == 0 || go_back_let_through()) go_back(what);
      Tcl_ResetResult(interp);
    }

    /* grabscreen
     *   grab root window */
    else if(!strcmp(argv[1], "grabscreen"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /* NEW site, found by the item-A map; it is in no issue file. THIS BRANCH IS THE
       * DEFECT, not grabscreen() itself: it arms xctx->ui_state |= GRABSCREEN with no
       * has_x guard, and callback() then dispatches EVERY canvas event into grabscreen()
       * (draw.c) on that bit alone. So `xschem grabscreen` followed by any button event
       * -- two lines in a --script file, both inside catch -- killed the process at
       * WhitePixel(display, screen_number). `grab set -global` is a Tk command with no Tk
       * to run it, and the grab is a pointer grab on a server there isn't one of.
       * grabscreen() carries an entry guard too, for a bit armed before a display went
       * away. See doc/claude/headless_crashes_batch/receipts/A-map.md §2.2
       *
       * ⚠ THE REFUSAL IS INSIDE THE #if (moved there by the fix round). Outside it, a
       * Windows or no-cairo build -- where this branch has always been an empty no-op
       * returning TCL_OK -- would start returning an error whose text names DISPLAY, a
       * thing that platform does not have. The crash being guarded is a unix/cairo one,
       * so the guard belongs on the same arm. */
      #if defined(__unix__) && HAS_CAIRO==1
      if(scheduler_needs_x_reject(interp, "grabscreen")) return TCL_ERROR;
      xctx->ui_state |= GRABSCREEN;
      tclvareval("grab set -global ", xctx->top_path, ".drw", NULL);
      #endif
      Tcl_ResetResult(interp);
    }

    /* graph_coord <graph_idx> <screen_x> <screen_y>
     * Data-space coordinates `<dx> <dy>` of a CANVAS PIXEL inside graph
     * <graph_idx> (a layer-2 rect with flags&1). The inverse of the draw
     * transform: pixel -> xschem (X_TO_XSCHEM) -> graph data (G_X/G_Y), so it
     * accounts for the plot box's 14% margins that only setup_graph_data knows.
     * Added for the ASE viewer's POINTER-ANCHORED zoom (issue 0146): Tcl must not
     * re-derive the margin math (the documented mirror/desync trap, see
     * doc/claude/code_analysis/waveform_subsystem_reference.md §8).
     * Returns {} for a bad index / non-graph rect, so callers can fall back.
     * Uses a LOCAL Graph_ctx: never clobber xctx->graph_struct, which an active
     * draw_graph may be using (landmine 11 in the same reference). */
    else if(!strcmp(argv[1], "graph_coord"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      Tcl_ResetResult(interp);
      if(argc > 4) {
        i = atoi(argv[2]);
        if(i >= 0 && i < xctx->rects[GRIDLAYER] && (xctx->rect[GRIDLAYER][i].flags & 1)) {
          char res[100];
          Graph_ctx gr_ctx;
          Graph_ctx *gr = &gr_ctx;
          double xx = X_TO_XSCHEM(atof(argv[3]));
          double yy = Y_TO_XSCHEM(atof(argv[4]));
          /* setup_graph_data() RETURNS EARLY for an off-screen graph (draw.c, the
           * RECT_OUTSIDE test) WITHOUT computing the cx/dx/cy/dy transform, so
           * zero it first and treat a still-zero scale as "no transform": G_X/G_Y
           * divide by cx/cy, which would otherwise be a garbage/inf anchor. Empty
           * result -> the caller zooms about centre instead. */
          memset(&gr_ctx, 0, sizeof(gr_ctx));
          setup_graph_data(i, 0, gr);
          if(gr->cx != 0.0 && gr->cy != 0.0) {
            my_snprintf(res, S(res), "%.16g %.16g", G_X(xx), G_Y(yy));
            Tcl_SetResult(interp, res, TCL_VOLATILE); /* copies: stack buf is fine */
          }
        }
      }
    }

    /* xschem graph_axis_zoom <graph_idx> x|y <lo> <hi>      (issue 0190)
     *
     * THE APPLY, and the replay form of the LMB axis-margin drag: 1 when
     * anything was written, 0 for a bad/non-graph index. Fails LOUD (usage +
     * TCL_ERROR) on a wrong argc or an unknown axis word -- a script wants a
     * catchable error, which is the same split the graph_marker verbs use.
     *
     * X writes x1/x2 on that rect AND on every PARTICIPATING rect (the shipped
     * predicate of the MMB pan / RMB box zoom), which is why the log line is the
     * verb and not a setprop: one line replays the whole propagation. Y writes
     * y1/y2 -- ypos1/ypos2 on a digital strip -- on that rect only.
     *
     * ⚠ Deliberately NOT scheduler_readonly_reject()ed, unlike graph_marker.
     * A range write is VIEW state the engine has always been allowed to put in
     * a read-only rect (landmine 17 names the box zoom by name); the ASE viewer
     * is read-only for its whole life and its MMB pan and RMB box zoom already
     * write there. Rejecting would break the viewer's own gesture AND abort any
     * replay of the line this verb logs. A marker is durable CONTENT and is
     * gated; a zoom is not. */
    else if(!strcmp(argv[1], "graph_axis_zoom"))
    {
      int ax = GRAPH_AXIS_NONE;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 6) {
        Tcl_SetResult(interp, "xschem graph_axis_zoom: usage: <graph_idx> x|y <lo> <hi>",
                      TCL_STATIC);
        return TCL_ERROR;
      }
      if(!strcmp(argv[3], "x")) ax = GRAPH_AXIS_X;
      else if(!strcmp(argv[3], "y")) ax = GRAPH_AXIS_Y;
      else {
        Tcl_SetResult(interp, "xschem graph_axis_zoom: axis must be x or y", TCL_STATIC);
        return TCL_ERROR;
      }
      Tcl_SetResult(interp,
        my_itoa(graph_axis_zoom(atoi(argv[2]), ax, atof(argv[4]), atof(argv[5]))),
        TCL_VOLATILE);
    }

    /* xschem graph_marker <sub> ...   (doc/claude/specs/graph_markers.md)
     *
     * The MUTATING half of the marker surface -- fails LOUD (usage + TCL_ERROR),
     * unlike the `xschem get graph_marker_*` getters which fail soft. Must live
     * in xschem_cmds_g: the top-level dispatch is on argv[1][0], so a verb in the
     * wrong first-letter function is reachable only as "invalid command".
     *
     * Persistence needs no verb of its own -- `xschem getprop/setprop rect 2 <i>
     * markers` already round-trips the multi-line token exactly.
     *
     *   add       <gi> <px> <py> [-delta]              -> new number | {}
     *   add_at    <gi> <wave> <dset> <point> [-delta]  -> new number | {}
     *   anchor    <num> <dset> <point>                 -> 1|0
     *   move      <num> <px> <py>                      -> 1|0
     *   label     <num> <ldx> <ldy>                    -> 1|0
     *   delete    <num> | -all [<gi>] | -selected      -> 1|0 | count | count
     *   select    <num> [<gi>] | -none                 -> the new selection HEAD
     *             | -pair <num> [<gi>] | -set <n1> ... -> ditto (issue 0189)
     *   list      [<gi>]  -> {{num graph wave dset point x y prev ldx ldy} ...}
     *   text      <num>   -> the rendered label (embedded newlines)
     *
     * The SELECTION IS A SET since issue 0189, held in xctx and never in a
     * token. Every `select` form still returns the HEAD -- read the whole set
     * with `xschem get graph_marker_sel_set`. `-pair` adds the `prev` partner
     * of a difference marker when it resolves; `delete -selected` removes the
     * whole set under ONE undo point.
     */
    else if(!strcmp(argv[1], "graph_marker"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 3) {
        Tcl_SetResult(interp, "xschem graph_marker: usage: add|add_at|anchor|move|label|"
                              "delete|select|list|text ...", TCL_STATIC);
        return TCL_ERROR;
      }
      /* `select` is pure UI state, `list`/`text` are queries: not readonly-gated.
       * Everything else mutates content and is (the ASE viewer defeats the gate
       * deliberately through wviewer::with_edit, the established pattern). */
      if(strcmp(argv[2], "select") && strcmp(argv[2], "list") && strcmp(argv[2], "text")) {
        if(scheduler_readonly_reject(interp, "graph_marker")) return TCL_ERROR;
      }
      Tcl_ResetResult(interp);
      if(!strcmp(argv[2], "add") && argc > 5) {
        int delta = (argc > 6 && !strcmp(argv[6], "-delta"));
        int num = graph_marker_create(atoi(argv[3]), atof(argv[4]), atof(argv[5]), delta);
        /* reset on refusal too: a deeper call may have left something in the
         * interp result, so "" is only really "" if we clear it here.
         * (Until issue 0812 the something was extra_rawfile()'s own
         * `subst { <file> }`, which left the substituted filename there. That
         * tclvareval is gone -- the path is resolved in C now and the result is
         * not touched -- but the reset stays: it costs nothing and this arm
         * must not inherit ANY callee's leftovers.) */
        if(num > 0) Tcl_SetResult(interp, my_itoa(num), TCL_VOLATILE);
        else Tcl_ResetResult(interp);
      }
      /* xschem graph_marker add_at <gi> <wave> <dataset> <point> [-delta] [<x> <y>]
       *
       * The trailing position is issue 0193: a marker sits on the POINT OF THE
       * CURVE the diamond snapped to, which is only a sample when the pointer
       * happened to be at one. (dataset, point) remains the anchor. The tail is
       * scanned rather than positional so every log line written before 0193 --
       * which has no x/y and meant "the sample" -- still replays unchanged, and
       * so `-delta` keeps working on either side of the numbers. */
      else if(!strcmp(argv[2], "add_at") && argc > 6) {
        int delta = 0, have_xy = 0, k;
        double mx = 0.0, my = 0.0;
        for(k = 7; k < argc; k++) {
          if(!strcmp(argv[k], "-delta")) delta = 1;
          else if(!have_xy && k + 1 < argc && strcmp(argv[k + 1], "-delta")) {
            mx = atof(argv[k]); my = atof(argv[k + 1]); have_xy = 1; k++;
          }
        }
        {
          int num = graph_marker_create_at(atoi(argv[3]), atoi(argv[4]), atoi(argv[5]),
                                           atoi(argv[6]), delta, have_xy, mx, my);
          if(num > 0) Tcl_SetResult(interp, my_itoa(num), TCL_VOLATILE);
          else Tcl_ResetResult(interp);
        }
      }
      /* xschem graph_marker anchor <num> <dataset> <point> [<x> <y>] -- same
       * rule: no position means "the sample", which is what the old lines said. */
      else if(!strcmp(argv[2], "anchor") && argc > 5) {
        int have_xy = (argc > 7);
        double mx = have_xy ? atof(argv[6]) : 0.0;
        double my = have_xy ? atof(argv[7]) : 0.0;
        Tcl_SetResult(interp,
          my_itoa(graph_marker_anchor_at(atoi(argv[3]), atoi(argv[4]), atoi(argv[5]),
                                         have_xy, mx, my)),
          TCL_VOLATILE);
      }
      else if(!strcmp(argv[2], "move") && argc > 5) {
        Tcl_SetResult(interp,
          my_itoa(graph_marker_move(atoi(argv[3]), atof(argv[4]), atof(argv[5]))),
          TCL_VOLATILE);
      }
      else if(!strcmp(argv[2], "label") && argc > 5) {
        Tcl_SetResult(interp,
          my_itoa(graph_marker_label_offset(atoi(argv[3]), atof(argv[4]), atof(argv[5]))),
          TCL_VOLATILE);
      }
      else if(!strcmp(argv[2], "delete") && argc > 3) {
        if(!strcmp(argv[3], "-all")) {
          int gi = (argc > 4) ? atoi(argv[4]) : -1;
          Tcl_SetResult(interp, my_itoa(graph_marker_delete_all(gi)), TCL_VOLATILE);
        /* -selected: the whole selection, ONE undo point (issue 0189). Exists so
         * the multi-delete, its undo-point count and its `prev` sweep are
         * assertable in BOTH test arms -- the C Delete key path is DISPLAY-only. */
        } else if(!strcmp(argv[3], "-selected")) {
          Tcl_SetResult(interp, my_itoa(graph_marker_delete_selected()), TCL_VOLATILE);
        } else {
          Tcl_SetResult(interp, my_itoa(graph_marker_delete(atoi(argv[3]))), TCL_VOLATILE);
        }
      }
      else if(!strcmp(argv[2], "select") && argc > 3) {
        int res;
        if(!strcmp(argv[3], "-none")) res = graph_marker_select(-1, -1);
        /* -pair: the double-click policy, scriptable. Adds the `prev` partner
         * only when it resolves -- the immediate pair, never the chain. */
        else if(!strcmp(argv[3], "-pair")) {
          if(argc > 4)
            res = graph_marker_select_pair(atoi(argv[4]),
                    (argc > 5) ? atoi(argv[5]) : xctx->graph_master);
          else res = xctx->graph_marker_sel;
        }
        /* -set: an explicit list, permissive like `select <num>` (D-18). It
         * dedupes and caps; the ORDER given is the selection order. */
        else if(!strcmp(argv[3], "-set")) {
          int nums[GRAPH_MARKER_MAX_SEL];
          int k, n = 0;
          for(k = 4; k < argc && n < GRAPH_MARKER_MAX_SEL; k++) nums[n++] = atoi(argv[k]);
          res = graph_marker_select_set(nums, n, xctx->graph_master);
        }
        else res = graph_marker_select(atoi(argv[3]), (argc > 4) ? atoi(argv[4]) : xctx->graph_master);
        /* EVERY form answers the HEAD, including -pair/-set: the set is read
         * with `xschem get graph_marker_sel_set` (D-16). */
        Tcl_SetResult(interp, my_itoa(res), TCL_VOLATILE);
      }
      else if(!strcmp(argv[2], "list")) {
        int gi, want = (argc > 3) ? atoi(argv[3]) : -1;
        Tcl_Obj *lst = Tcl_NewListObj(0, NULL);
        for(gi = 0; gi < xctx->rects[GRIDLAYER]; gi++) {
          GraphMarker *a = NULL;
          int n = 0, k;
          if(!(xctx->rect[GRIDLAYER][gi].flags & 1)) continue;
          if(want >= 0 && want != gi) continue;
          n = graph_markers_parse(xctx->rect[GRIDLAYER][gi].prop_ptr, &a, &n);
          for(k = 0; k < n; k++) {
            char buf[128];
            Tcl_Obj *rec = Tcl_NewListObj(0, NULL);
            Tcl_ListObjAppendElement(interp, rec, Tcl_NewIntObj(a[k].num));
            Tcl_ListObjAppendElement(interp, rec, Tcl_NewIntObj(gi));
            Tcl_ListObjAppendElement(interp, rec, Tcl_NewIntObj(a[k].wave));
            Tcl_ListObjAppendElement(interp, rec, Tcl_NewIntObj(a[k].dataset));
            Tcl_ListObjAppendElement(interp, rec, Tcl_NewIntObj(a[k].point));
            /* %.17g, not Tcl's 6-significant-digit default: this is the seam the
             * tests assert exactness against */
            my_snprintf(buf, S(buf), "%.17g", a[k].x);
            Tcl_ListObjAppendElement(interp, rec, Tcl_NewStringObj(buf, -1));
            my_snprintf(buf, S(buf), "%.17g", a[k].y);
            Tcl_ListObjAppendElement(interp, rec, Tcl_NewStringObj(buf, -1));
            Tcl_ListObjAppendElement(interp, rec, Tcl_NewIntObj(a[k].prev));
            my_snprintf(buf, S(buf), "%.10g", a[k].ldx);
            Tcl_ListObjAppendElement(interp, rec, Tcl_NewStringObj(buf, -1));
            my_snprintf(buf, S(buf), "%.10g", a[k].ldy);
            Tcl_ListObjAppendElement(interp, rec, Tcl_NewStringObj(buf, -1));
            Tcl_ListObjAppendElement(interp, lst, rec);
          }
          if(a) my_free(_ALLOC_ID_, &a);
        }
        Tcl_SetObjResult(interp, lst);
      }
      else if(!strcmp(argv[2], "text") && argc > 3) {
        char buf[512];
        if(graph_marker_text(atoi(argv[3]), buf, S(buf)))
          Tcl_SetResult(interp, buf, TCL_VOLATILE);
        else Tcl_ResetResult(interp);
      }
      else {
        Tcl_SetResult(interp, "xschem graph_marker: usage: add|add_at|anchor|move|label|"
                              "delete|select|list|text ...", TCL_STATIC);
        return TCL_ERROR;
      }
    }
    else { *cmd_found = 0;}
  return TCL_OK;
}


/* Cadence-style interactive net (un)highlight, shared by the '9' (add) and '8' (remove)
 * commands which live in different first-letter dispatch groups. Noun-verb when a
 * net/label/pin is selected (act on it; highlight keeps the selection and advances the
 * style per net); else verb-noun: enter the click-loop mode with a statusbar + CIW
 * prompt (clicks handled in callback.c::net_hilight_mode_click, ESC exits). */
static void net_hilight_interactive(int add)
{
  int n, has_net = 0;
  rebuild_selected_array();
  for(n = 0; n < xctx->lastsel; ++n)
    if(xctx->sel_array[n].type == WIRE || xctx->sel_array[n].type == ELEMENT) { has_net = 1; break; }
  if(has_net) { /* noun-verb */
    if(add) {
      hilight_net_styled();           /* re-style + advance cursor per net (shared), keep selection */
      redraw_hilights(0);
    } else {
      unhilight_net(1); /* noun-verb: remove highlight but keep the selection (like key 9) */
    }
    /* self-log at core (0067): the Cadence-rc keys 9/8 are raw `bind .drw <Key> {xschem
     * <sub>}` -- they bypass dispatch_input_action, so only this core self-log records
     * them. Log the real command (like the registered `xschem hilight` on K); it replays
     * against the replay-time selection (the same accepted selection-dependency, 0005).
     * ONLY the noun-verb branch acts immediately -- the verb-noun branch below merely
     * ENTERS interactive click-mode (a gesture start; each click's effect is 0005/0069),
     * so it stays silent, matching the Phase-3 log-the-effect-not-the-start rule. */
    log_action(add ? "xschem hilight_net_interactive" : "xschem unhilight_net_interactive");
  } else {      /* verb-noun: enter interactive mode */
    if(add) { xctx->ui_state &= ~NET_UNHILIGHT; xctx->ui_state |= NET_HILIGHT; }
    else    { xctx->ui_state &= ~NET_HILIGHT;   xctx->ui_state |= NET_UNHILIGHT; }
    tclvareval(xctx->top_path, ".statusbar.10 configure -state active -text {",
      add ? "HIGHLIGHT NET! (click a net or label, ESC to end) "
          : "UNHIGHLIGHT NET! (click a net or label, ESC to end) ", "}", NULL);
    tcleval(add
      ? "if {[info procs ciw_echo] ne {}} {ciw_echo {Highlight net: click a net or label to highlight it; press ESC to end.}}"
      : "if {[info procs ciw_echo] ne {}} {ciw_echo {Unhighlight net: click a highlighted net or label to clear it; press ESC to end.}}");
  }
}

/* `xschem h...` commands, moved verbatim from the xschem() dispatcher
 * (dispatcher decomposition batch 3). Sets *cmd_found = 0 when argv[1]
 * matches no command in this group; early returns propagate unchanged. */
static int xschem_cmds_h(Tcl_Interp *interp, int argc, const char *argv[], int *cmd_found)
{
    /* hash_file file [skip_path_lines]
     *   Do a simple hash of 'file'
     *   'skip_path_lines' is an integer (default: 0) passed to hash_file() */
    if(!strcmp(argv[1], "hash_file"))
    {
      unsigned int h;
      char s[40];
      if(argc > 2) {
        if(argc > 3) {
          h = hash_file(argv[2], atoi(argv[3]));
        } else {
          h = hash_file(argv[2], 0);
        }
        my_snprintf(s, S(s), "%u", h);
        Tcl_SetResult(interp, s, TCL_VOLATILE);
      }
    }

    /* hash_string str
     *   Do a simple hashing of string 'str' */
    else if(!strcmp(argv[1], "hash_string"))
    {
      if(argc > 2) {
        unsigned int h;
        char s[50];
        h = str_hash(argv[2]);
        my_snprintf(s, S(s), "%u", h);
        Tcl_SetResult(interp, s, TCL_VOLATILE);
      }
    }

    /* help
     *  Print command help */
    else if(!strcmp(argv[1], "help"))
    {
      xschem_cmd_help(argc, argv);
    }

    /* hover
     *   The hover (awareness) highlight. Return the uniform descriptor dict of the
     *   object currently under the tracking cursor (same {type index layer id name}
     *   format as `xschem object`), or "" if none. Read-only — the outline itself
     *   is driven by motion events (draw_hover()). */
    else if(!strcmp(argv[1], "hover"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(xctx->hover_type) {
        char buf[512];
        object_descriptor(buf, S(buf), xctx->hover_type, xctx->hover_n, xctx->hover_col);
        Tcl_SetResult(interp, buf, TCL_VOLATILE);
      } else {
        Tcl_ResetResult(interp);
      }
    }

    /* hier_instances [top]
     *   List every schematic of the hierarchy with its instances, reading the
     *   design the way a SPICE netlist of it would, and leave the window as it
     *   was: nothing is drawn, the zoom, the selection, the highlights, the
     *   modified flag, the undo history and the redo history are untouched.
     *   Returns one element per schematic:
     *     {file {{name symbol type subfile attributes template format} ...}}
     *   name        the instance name
     *   symbol      its symbol reference
     *   type        the type of its symbol
     *   subfile     the schematic a descend into it loads, when a SPICE netlist
     *               expands it as a subcircuit; empty otherwise
     *   attributes  the instance attribute string
     *   template    the template attribute of its symbol
     *   format      the SPICE format the netlister writes the instance through
     *   The first element is the sheet shown, as it is in memory (an unsaved
     *   edit counts). If 'top' is given and is another schematic file it comes
     *   second, read from disk. Then every schematic under them, each once.
     *   A schematic file reached under two spellings (a '..' on the way, a
     *   symbolic link) is one schematic, listed once.
     *   A 'top' that is not a readable schematic file (a symbol, a directory,
     *   no file) is an error that names it. So is asking while a placement, a
     *   move, a drawing or a selection box is under way in the window.
     *   Example: xschem hier_instances
     *   -->
     *   {/home/.../amp.sch {{x1 stage.sym subcircuit /home/.../stage.sch
     *     {name=x1 w=wn} {name=x1 w=1u} {@name @pinlist @symname w=@w}} ...}}
     *   {/home/.../stage.sch {{M1 nmos.sym nmos {} {name=M1 w=w} ...} ...}} */
    else if(!strcmp(argv[1], "hier_instances"))
    {
      Tcl_DString ds;
      const char *why = "";
      int refused;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      Tcl_ResetResult(interp);
      Tcl_DStringInit(&ds);
      /* a busy window is refused HERE, before the walk takes the window for itself
       * (window_hold(), issue 1924): hier_instances() runs with the count raised by one */
      if(xctx->semaphore) {
        why = "xschem hier_instances: the window is busy; ask again when the command under way has ended";
        refused = 1;
      } else {
        Xschem_ctx *held = window_hold();
        refused = hier_instances(&ds, argc > 2 ? argv[2] : NULL, &why);
        window_release(held);
      }
      if(refused) {
        Tcl_DStringFree(&ds);
        Tcl_SetResult(interp, (char *)why, TCL_VOLATILE);
        return TCL_ERROR;
      }
      Tcl_DStringResult(interp, &ds);
    }

    /* hier_psprint [file]
     *   Hierarchical postscript / pdf print
     *   if 'file' is not given show a fileselector dialog box
     *   The window is left as it was: the zoom and origin, the selection and
     *   the directory of the sheet shown come back with the sheet. */
    else if(!strcmp(argv[1], "hier_psprint"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        my_strncpy(xctx->plotfile, argv[2], S(xctx->plotfile));
      }
      {
        /* issue 2028: what is under way is given up before the walk reads the sheet back, as
         * at a netlist: the walk made a move in mid-air a finished edit, and a symbol in
         * hand an instance of the sheet (door_gives_up_in_hand(), callback.c) */
        int gave_up = door_gives_up_in_hand("Hierarchy print", 1);
        Xschem_ctx *held = window_hold(); /* issue 1924: as the `netlist` arm */
        hier_psprint(NULL, 1);
        window_release(held);
        /* a paste is on no sheet afterwards: said, with the way to place it again, as a save says it */
        door_gave_up_say(gave_up, gave_up == 4 ?
          "the hierarchy print is made without it; paste or merge it again to place it" :
          "the hierarchy print is made from the sheet as drawn");
      }
      Tcl_ResetResult(interp);
    }

    /* highlight_scope [clear | ids | <scope> <displayed_id>]
     *   The apply-scope highlight overlay (the white outline on edit targets).
     *   With <scope> <displayed_id>: resolve the SAME set apply_symbol_prop
     *   would write (shared scope_targets(), so outlined==applied) relative to
     *   the displayed instance's stable id, store it as the overlay, redraw, and
     *   return the resolved stable-id list. No args: return the overlay count.
     *   'ids': return the stored stable-id list. 'clear': empty + redraw. */
    else if(!strcmp(argv[1], "highlight_scope"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc == 2) {
        Tcl_SetResult(interp, my_itoa(xctx->scope_hi_n), TCL_VOLATILE);
      } else if(!strcmp(argv[2], "clear")) {
        clear_scope_highlight();
        draw();
        Tcl_ResetResult(interp); /* draw() leaves a stale tcleval result */
      } else if(!strcmp(argv[2], "ids")) {
        int k;
        for(k = 0; k < xctx->scope_hi_n; ++k)
          Tcl_AppendElement(interp, my_itoa((int)xctx->scope_hi_id[k]));
      } else if(argc == 4) {
        int idx = inst_index_from_id((unsigned int)strtoul(argv[3], NULL, 10));
        int *targets, n, k;
        if(idx < 0) { Tcl_SetResult(interp, "", TCL_STATIC); return TCL_OK; }
        rebuild_selected_array(); /* 'selected' scope reads the live selection */
        targets = my_malloc(_ALLOC_ID_, (xctx->instances + 1) * sizeof(int));
        n = scope_targets(idx, argv[2], targets);
        clear_scope_highlight();
        for(k = 0; k < n; ++k) add_scope_highlight(ELEMENT, xctx->inst[targets[k]].id);
        my_free(_ALLOC_ID_, &targets);
        draw();
        /* build the result AFTER draw() (its internal tcleval()s clobber the
         * interp result); report from the stored overlay = the resolved set. */
        Tcl_ResetResult(interp);
        for(k = 0; k < xctx->scope_hi_n; ++k)
          Tcl_AppendElement(interp, my_itoa((int)xctx->scope_hi_id[k]));
      } else {
        Tcl_SetResult(interp,
          "xschem highlight_scope needs: [clear | ids | <scope> <displayed_id>]", TCL_STATIC);
        return TCL_ERROR;
      }
    }

    /* highlight_pin_scope [clear | ids | <scope>]
     *   Pin analog of highlight_scope: outline the symbol pins an Apply with <scope>
     *   (current|selected|all) would touch, resolved by the SHARED pin_scope_resolve() so the
     *   outlined set == the applied set by construction. Stores the pins' rect[PINLAYER] stable
     *   ids in the same overlay store (draw_scope_highlight's xRECT case renders them), redraws,
     *   and returns the resolved id list. No args: overlay count. 'ids': stored ids. 'clear':
     *   empty + redraw. (doc/claude/specs/symbol_editor_apply_scope.md §5.4) */
    else if(!strcmp(argv[1], "highlight_pin_scope"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc == 2) {
        Tcl_SetResult(interp, my_itoa(xctx->scope_hi_n), TCL_VOLATILE);
      } else if(!strcmp(argv[2], "clear")) {
        clear_scope_highlight();
        draw();
        Tcl_ResetResult(interp); /* draw() leaves a stale tcleval result */
      } else if(!strcmp(argv[2], "ids")) {
        int k;
        for(k = 0; k < xctx->scope_hi_n; ++k)
          Tcl_AppendElement(interp, my_itoa((int)xctx->scope_hi_id[k]));
      } else if(argc == 3) {
        int *targets, n, k, primary;
        n = pin_scope_resolve(argv[2], &primary, &targets);
        clear_scope_highlight();
        for(k = 0; k < n; ++k)
          add_scope_highlight(xRECT, xctx->rect[PINLAYER][targets[k]].id);
        my_free(_ALLOC_ID_, &targets);
        draw();
        /* build the result AFTER draw() (its internal tcleval()s clobber the interp
         * result); report from the stored overlay = the resolved set. */
        Tcl_ResetResult(interp);
        for(k = 0; k < xctx->scope_hi_n; ++k)
          Tcl_AppendElement(interp, my_itoa((int)xctx->scope_hi_id[k]));
      } else {
        Tcl_SetResult(interp,
          "xschem highlight_pin_scope needs: [clear | ids | <scope>]", TCL_STATIC);
        return TCL_ERROR;
      }
    }

    /* highlight_objects <type> <id> [<type> <id> ...]
     *   The GENERAL overlay primitive: outline an explicit list of drawable
     *   objects (any of wire|instance|rect|line|poly|arc), each by its stable id,
     *   in its natural shape. The property form only ever feeds instances (via
     *   highlight_scope), but this proves the per-type dispatch — notably a WIRE
     *   outlined as its line segment. Returns the resulting overlay count. */
    else if(!strcmp(argv[1], "highlight_objects"))
    {
      int j;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 3 || ((argc - 2) % 2) != 0) {
        Tcl_SetResult(interp,
          "xschem highlight_objects needs: <type> <id> [<type> <id> ...]", TCL_STATIC);
        return TCL_ERROR;
      }
      clear_scope_highlight();
      for(j = 2; j + 1 < argc; j += 2) {
        int type = object_type_from_name(argv[j]);
        if(type >= 0)
          add_scope_highlight(type, (unsigned int)strtoul(argv[j + 1], NULL, 10));
      }
      draw();
      Tcl_SetResult(interp, my_itoa(xctx->scope_hi_n), TCL_VOLATILE);
    }

    /* hilight [drill]
     *   Highlight selected element/pins/labels/nets
     *   if 'drill' is given propagate net highlights through conducting elements
     *   (elements that have the 'propag' attribute on pins ) */
    else if(!strcmp(argv[1], "hilight"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      xctx->enable_drill = 0;
      if(argc >=3 && !strcmp(argv[2], "drill")) xctx->enable_drill = 1;
      hilight_net(0);
      redraw_hilights(0);
      net_hilight_anim_update(); /* Pass 2a: the standard highlight path may add a blink style */
      net_hilight_sync_descend_windows(); /* issue 0073: push into linked descend children */
      Tcl_ResetResult(interp);
    }
    /* hilight_net_interactive
     *   Cadence-style key '9': noun-verb if a net/label/pin is selected (highlight it,
     *   advancing the style cursor per net, leaving the selection intact); else verb-noun
     *   (enter interactive highlight mode: each click highlights the net under the cursor
     *   with the next style, until ESC). */
    else if(!strcmp(argv[1], "hilight_net_interactive"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      net_hilight_interactive(1);
      Tcl_ResetResult(interp);
    }
    /* hilight_instname [-fast] [-layer <n>] inst
     *   Highlight instance 'inst'
     * if '-fast' is specified do not redraw
     *   'inst' can be an instance name or number
     *   -layer <n>  highlight in the plain color of drawing layer n instead of the next
     *               style from the net-hilight style table, and do NOT advance the style
     *               cursor. Same mechanism and same rationale as hilight_netname -layer
     *               (see there): a negative hilight value means "layer color, no style".
     *               Used by the ASE Direct Plot signal picker to paint a current-probe
     *               source body in the color its waveform trace will use. */
    else if(!strcmp(argv[1], "hilight_instname"))
    {
      const char *instname=NULL;
      int i, fast = 0, layer = 0;

      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      for(i = 2; i < argc; i++) {
        if(argv[i][0] == '-') {
          if(!strcmp(argv[i], "-fast")) {
            fast = 1;
          } else if(!strcmp(argv[i], "-layer") && i + 1 < argc) {
            layer = atoi(argv[++i]);
            if(layer <= 0 || layer >= cadlayers) {
              Tcl_SetResult(interp, "hilight_instname: -layer must be in 1..cadlayers-1", TCL_STATIC);
              return TCL_ERROR;
            }
          }
        } else {
          instname = argv[i];
          break;
        }
      }
      if(instname) {
        int inst;
        char *type;
        int incr_hi;
        int saved_col = xctx->hilight_color;
        xctx->enable_drill=0;
        incr_hi = tclgetboolvar("incr_hilight");
        /* an explicit layer neither uses nor advances the style cursor */
        if(layer) { xctx->hilight_color = -layer; incr_hi = 0; }
        prepare_netlist_structs(0);
        if((inst = get_instance(instname)) < 0 ) {
          xctx->hilight_color = saved_col; /* restore on the error path too */
          Tcl_SetResult(interp, "xschem hilight_instname: instance not found", TCL_STATIC);
          return TCL_ERROR;
        } else if(INST_UNBOUND(inst)) {
          /* its symbol is not loaded: there is no type to read and nothing to light (issue 1903;
           * the read below crashed on such an instance) */
          xctx->hilight_color = saved_col;
          Tcl_SetResult(interp, "xschem hilight_instname: the instance's symbol is not loaded", TCL_STATIC);
          return TCL_ERROR;
        } else {
          type = (xctx->inst[inst].ptr+ xctx->sym)->type;
          if( type && xctx->inst[inst].node && IS_LABEL_SH_OR_PIN(type) ) { /* instance must have a pin! */
                /* sets xctx->hilight_nets=1 */
            if(!bus_hilight_hash_lookup(xctx->inst[inst].node[0], xctx->hilight_color, XINSERT_NOREPLACE)) {
              dbg(1, "xschem hilight_instname: node=%s\n", xctx->inst[inst].node[0]);
              if(incr_hi) incr_hilight_color();
            }
          } else {
            dbg(1, "xschem hilight_instname: setting hilight flag on inst %d\n",inst);
            /* xctx->hilight_nets=1; */  /* done in hilight_hash_lookup() */
            xctx->inst[inst].color = xctx->hilight_color;
            hilight_inst_own(inst, xctx->hilight_color); /* issue 1918 */
            if(incr_hi) incr_hilight_color();
          }
          dbg(1, "hilight_nets=%d\n", xctx->hilight_nets);
          if(!fast) {
            if(xctx->hilight_nets) propagate_hilights(1, 0, XINSERT_NOREPLACE);
            redraw_hilights(0);
            net_hilight_sync_descend_windows(); /* issue 0073: push into linked descend children */
          }
        }
        xctx->hilight_color = saved_col; /* no-op unless -layer overrode it */
      }
      Tcl_ResetResult(interp);
    }

    /* hilight_buried <instname>
     *   Read-only query: return the style index of a highlighted net buried in the
     *   named instance's subtree (a net not exposed at the instance's pins), or -1 if
     *   none. Derived state recomputed in propagate_hilights(); this only reads
     *   inst[i].buried_hilight. See doc/claude/specs/buried_net_hilight.md */
    else if(!strcmp(argv[1], "hilight_buried"))
    {
      int inst, val = -1;
      char res[30];
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 3) {
        Tcl_SetResult(interp, "xschem hilight_buried: missing instance name", TCL_STATIC);
        return TCL_ERROR;
      }
      prepare_netlist_structs(0);
      if((inst = get_instance(argv[2])) >= 0) val = xctx->inst[inst].buried_hilight;
      my_snprintf(res, S(res), "%d", val);
      Tcl_SetResult(interp, res, TCL_VOLATILE);
    }

    /* hilight_snapshot [-clear]
     *   The highlights of the current window and of every other window of the same
     *   design (the same top sheet), as a value `xschem hilight_restore` puts back
     *   (issue 1906): for each of those windows, the current one first, its path and a
     *   record
     *       file <top sheet> path <sheet shown> color <style cursor> drill <0|1>
     *       nets {{<path> <token> <value> <oldvalue> <time> <seq>} ...}
     *       markers {{<path> <instance> <pin> <layer> <tag>} ...}
     *       own {{<path> <token>} ...}
     *   -- the highlight table of every sheet of the hierarchy, instances with it, the
     *   pin markers, and which rows of `nets` are an instance the user highlighted by
     *   itself (issue 1918). A build without issue 1918 writes no `own` and skips it when
     *   it reads one; `xschem hilight_restore` reads a record with or without it.
     *   Read-only without -clear. With -clear those windows are then
     *   cleared: the current one and the ones linked to it by a descend as the clear-all
     *   key clears them (`xschem unhilight_all`), the others directly; with no line in
     *   the action log: a pick mode's own step, not the user's.
     *   Example: set h [xschem hilight_snapshot -clear] ; ... ; xschem hilight_restore $h */
    else if(!strcmp(argv[1], "hilight_snapshot"))
    {
      Tcl_DString ds;
      int clear = 0;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 3 || (argc == 3 && strcmp(argv[2], "-clear"))) {
        Tcl_SetResult(interp, "usage: xschem hilight_snapshot [-clear]", TCL_STATIC);
        return TCL_ERROR;
      }
      if(argc == 3) clear = 1;
      Tcl_DStringInit(&ds);
      hilight_snapshot(&ds);
      if(clear) hilight_clear_design();
      Tcl_ResetResult(interp);
      Tcl_DStringResult(interp, &ds);
    }

    /* hilight_restore [-fast] <snapshot>
     *   Put the highlights of `xschem hilight_snapshot` back (issue 1906). Each window
     *   the value has a record for that is still open on the same top sheet is cleared
     *   and gets its highlights and pin markers as they were; a window that is gone, or
     *   that another document fills now, is skipped. Where a window shows another sheet
     *   than it did then, that sheet gets what a descend would have given it. A window
     *   of the same design that has no record, opened or filled with the design since
     *   the value was taken, is given what a window opened now would show. The windows
     *   on screen are redrawn; with -fast the current one is not.
     *   Returns the number of windows put back as they were. A value that does not read as a
     *   snapshot, numbers included, is an error and changes nothing. */
    else if(!strcmp(argv[1], "hilight_restore"))
    {
      int fast = 0, n;
      const char *snap = NULL;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc == 4 && !strcmp(argv[2], "-fast")) { fast = 1; snap = argv[3]; }
      else if(argc == 3 && strcmp(argv[2], "-fast")) snap = argv[2];
      if(!snap) {
        Tcl_SetResult(interp, "usage: xschem hilight_restore [-fast] <snapshot>", TCL_STATIC);
        return TCL_ERROR;
      }
      n = hilight_restore_snapshot(interp, snap, fast);
      if(n < 0) return TCL_ERROR;
      Tcl_SetResult(interp, my_itoa(n), TCL_VOLATILE);
    }

    /* hilight_netname [-fast] [-style <n> | -layer <n>] net
     *   Highlight net name 'net'
     *   if '-fast' is given do not redraw hilights after operation
     *   -style <n>  highlight with net-hilight-style index n (the style table decides
     *               color/width/dash/animation); does not advance the style cursor
     *   -layer <n>  highlight in the PLAIN COLOR OF DRAWING LAYER n, bypassing the style
     *               table entirely (no width/dash/blink). Needed by callers that must
     *               match a color chosen elsewhere in layer terms -- the ASE Direct Plot
     *               signal picker paints each wire in the layer its waveform trace will
     *               use (doc/claude/issues/0153-*), and layers 4/5 of the viewer palette
     *               have no style-table entry at all (default styles cover layers >= 7
     *               only, hilight.c default_net_hilight_styles). Implemented with the
     *               NEGATIVE hilight value the engine already uses for this exact
     *               purpose (get_color/hilight_pixel_of: value < 0 -> layer -value),
     *               as draw.c's auto_hilight_graph_nodes path does via
     *               hilight_graph_node(). Layer 0 is the background and is refused
     *               (-0 == 0 == style 0). */
    else if(!strcmp(argv[1], "hilight_netname"))
    {
      int ret = 0, fast = 0, i, style = 0, have_style = 0;
      const char *net = NULL;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      for(i = 2; i < argc; i++) {
        if(argv[i][0] == '-') {
          if(!strcmp(argv[i], "-fast")) {
            fast = 1;
          } else if(!strcmp(argv[i], "-style") && i + 1 < argc) {
            style = atoi(argv[++i]); /* explicit style index; does not advance the cursor */
            if(style < 0) {
              Tcl_SetResult(interp, "hilight_netname: -style index must be >= 0", TCL_STATIC);
              return TCL_ERROR;
            }
            have_style = 1;
          } else if(!strcmp(argv[i], "-layer") && i + 1 < argc) {
            int layer = atoi(argv[++i]);
            if(layer <= 0 || layer >= cadlayers) {
              Tcl_SetResult(interp, "hilight_netname: -layer must be in 1..cadlayers-1", TCL_STATIC);
              return TCL_ERROR;
            }
            style = -layer; /* negative hilight value = plain layer color, no style */
            have_style = 1;
          }
        } else {
          net = argv[i];
          break;
        }
      }
      if(net && have_style) {
        /* highlight with an explicit style/layer: set the cursor, then restore it so the
         * style cursor is neither used nor advanced (waveform-viewer / scripted bridge) */
        int saved = xctx->hilight_color;
        xctx->hilight_color = style;
        ret = hilight_netname(net, fast);
        xctx->hilight_color = saved;
      } else if(net) {
        ret = hilight_netname(net,  fast);
      }
      Tcl_SetResult(interp, ret ? "1" : "0" , TCL_STATIC);
    }
    else { *cmd_found = 0;}
  return TCL_OK;
}

/* `xschem i...` commands, moved verbatim from the xschem() dispatcher
 * (dispatcher decomposition batch 3). Sets *cmd_found = 0 when argv[1]
 * matches no command in this group; early returns propagate unchanged. */
static int xschem_cmds_i(Tcl_Interp *interp, int argc, const char *argv[], int *cmd_found)
{
    /* incr_hilight_color
     *   Step the net-highlight style cursor forward one (wrapping modulo the number
     *   of styles) and return the resulting style index. This normally happens
     *   automatically per highlight; exposed for symmetry with decr_hilight_color.
     *   See doc/claude/specs/hilight_style_decrement.md */
    if(!strcmp(argv[1], "incr_hilight_color"))
    {
      char res[30];
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(!xctx->net_hilight_style || xctx->n_net_hilight_styles <= 0) build_net_hilight_styles();
      incr_hilight_color();
      my_snprintf(res, S(res), "%d", xctx->hilight_color);
      Tcl_SetResult(interp, res, TCL_VOLATILE);
    }
    /* instname_hilighted inst
     *   1 if instance 'inst' (a name or a number) is highlighted, else 0 (issue
     *   1903). A net label or a schematic pin answers for its net, and for a highlight
     *   of its own that a search gave it (issue 1918); an instance whose
     *   symbol is not loaded answers 0. An unknown instance is an error. READ-ONLY: it
     *   draws nothing and logs nothing. */
    else if(!strcmp(argv[1], "instname_hilighted"))
    {
      int inst;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 3) {
        Tcl_SetResult(interp, "usage: xschem instname_hilighted inst", TCL_STATIC);
        return TCL_ERROR;
      }
      prepare_netlist_structs(0);
      if((inst = get_instance(argv[2])) < 0) {
        Tcl_SetResult(interp, "xschem instname_hilighted: instance not found", TCL_STATIC);
        return TCL_ERROR;
      }
      Tcl_SetResult(interp, instname_hilighted(inst) ? "1" : "0", TCL_STATIC);
    }
    /* inst_name_text inst
     *   For the named/indexed instance, find the symbol text that displays the net/pin
     *   NAME (the "@lab" text of a pin / net label) and return "<index> <size>", where
     *   size is its current effective display size -- the per-instance text_size_<n>
     *   override if present, else the symbol's default text xscale (via
     *   get_sym_text_size). Returns "" when the symbol has no @lab text (e.g. a normal
     *   component), so callers skip non-label instances. Read-only.
     *   Used by the CTRL+Plus/Minus text-size feature, doc/claude/specs/text_size_scroll.md */
    else if(!strcmp(argv[1], "inst_name_text"))
    {
      int i, j, symn, idx = -1;
      double xs, ys;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 3) {
        Tcl_SetResult(interp, "xschem inst_name_text needs <inst>", TCL_STATIC); return TCL_ERROR;
      }
      i = get_instance(argv[2]);
      if(i < 0) {
        Tcl_AppendResult(interp, "xschem inst_name_text: instance not found: ", argv[2], NULL);
        return TCL_ERROR;
      }
      symn = xctx->inst[i].ptr;
      if(symn >= 0) {
        for(j = 0; j < xctx->sym[symn].texts; ++j) {
          const char *tp = xctx->sym[symn].text[j].txt_ptr;
          if(tp && !strcmp(tp, "@lab")) { idx = j; break; }
        }
      }
      if(idx < 0) {
        Tcl_ResetResult(interp);
      } else {
        char buf[60];
        get_sym_text_size(i, idx, &xs, &ys);
        my_snprintf(buf, S(buf), "%d %.10g", idx, xs);
        Tcl_SetResult(interp, buf, TCL_VOLATILE);
      }
    }
    #if HAS_CAIRO==1
    /* image [invert|white_transp|black_transp|transp_white|transp_black|write_back|
     *        blend_white|blend_black]
     *   Apply required changes to selected images
     *   invert: invert colors
     *   white_transp: transform white color to transparent (alpha=0)
     *   black_transp: transform black color to transparent (alpha=0)
     *   transp_white: transform transparent to white color
     *   transp_black: transform transparent to black color
     *   blend_white:  blend with white background and remove alpha
     *   blend_black:  blend with black background and remove alpha
     *   write_back:   write resulting image back into `image_data` attribute
     */
    else if(!strcmp(argv[1], "image"))
    {
      /* Refactor B atom 20 (audit §40): the FIRST HAS_CAIRO-gated migration and the first verb with
       * a read-only-SAFE query sub-form. Only the MUTATING tail routes through the boundary; the two
       * pre-mutation read-only-safe replies stay RAW here IN FRONT of it -- `help` (a static usage
       * string) and the argc<3 "Missing arguments" validation -- because the boundary's ONE readonly
       * gate (scheduler.c:1031) is unconditional per-verb: routing `image help` through it would
       * REFUSE a pure query on a read-only cell (the read-only-safe-query over-reject the atom-19
       * handoff flagged). This is the wire_cut §37 form-split (coord form -> boundary, no-mutation
       * gesture-start -> raw) applied to a query/mutate split. Everything past help -- the
       * `No images selected` precondition, the flag parse, the CONDITIONAL push_undo + the
       * edit_image loop over the selected GRIDLAYER image rects, set_modify-only-on-write_back, and
       * the ONE faithful `xschem image <flag>...` log site -- lives in perform_action/run_core. The
       * boundary ADDS the C read-only gate the verb NEVER HAD (a correctness fix: pre-migration
       * `image invert` MUTATED a read-only cell). !xctx stays first to preserve the pre-migration
       * precedence (not_avail BEFORE help). */
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 3) {
        Tcl_SetResult(interp, "Missing arguments", TCL_STATIC);
        return TCL_ERROR;
      }
      if(!strcmp(argv[2], "help")) {
        Tcl_SetResult(interp,
           "xschem image [invert|white_transp|black_transp|transp_white|transp_black|\n"
           "              blend_white|blend_black|write_back]",
            TCL_STATIC);
        return TCL_OK;
      }
      return perform_action("image", argc, argv);
    }
    #endif
    /* instance sym_name x y rot flip [prop] [n]
     *   Place a new instance of symbol 'sym_name' at position x,y,
     *   rotation and flip  set to 'rot', 'flip'
     *   if 'prop' is given it is the new instance attribute
     *   string (default: symbol template string)
     *   if 'n' is given it must be 0 on first call
     *   and non zero on following calls
     *   It is used only for efficiency reasons if placing multiple instances */
    else if(!strcmp(argv[1], "instance"))
    {
      int placed = 0; /* issue 0125: rc of place_symbol, 1-placed / 0-refused */
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(scheduler_readonly_reject(interp, "instance")) return TCL_ERROR;
      if(argc==7) {
       /*           pos sym_name      x                y             rot       */
        placed = place_symbol(-1, argv[2], atof(argv[3]), atof(argv[4]), (short)atoi(argv[5]),
               /* flip              prop draw first to_push_undo */
               (short)atoi(argv[6]),NULL,  3,   1,      1);
      } else if(argc==8) {
        placed = place_symbol(-1, argv[2], atof(argv[3]), atof(argv[4]), (short)atoi(argv[5]),
               (short)atoi(argv[6]), argv[7], 3, 1, 1);
      } else if(argc==9) {
        int x = !(atoi(argv[8]));
        placed = place_symbol(-1, argv[2], atof(argv[3]), atof(argv[4]), (short)atoi(argv[5]),
               (short)atoi(argv[6]), argv[7], 0, x, 1);
      }
      /* issue 0125: a refusal (symbol-view guard, empty name, scope-ammeter bail) must not
       * dirty the buffer; it used to set_modify(1) unconditionally and leak a stale result */
      if(placed) set_modify(1);
      /* W3: a placed instance may drop a pin / net-label onto a wire -> split it into
       * inter-attachment segments (maintain = split + pin-aware merge); if it lands off any
       * wire nothing changes. Gated on autotrim_wires; place_symbol already pushed undo, so
       * this rides the same transaction. See doc/claude/specs/wire_segment_splitting.md (W3). */
      if(placed && tclgetboolvar("autotrim_wires")) maintain_wire_segments();
      Tcl_SetResult(interp, placed ? "1" : "0", TCL_STATIC); /* issue 0125: 1-placed / 0-refused */
    }

    /* instance_at <x> <y>
     *   The name of the instance whose bounding box contains the schematic-coordinate
     *   point (x,y), or "" if there is none. READ-ONLY: it selects nothing and changes
     *   nothing -- this is the probe half of the verb-noun descend pick, and the
     *   deliberate opposite of `select_at`, which is the mutating coordinate pick.
     *   Locked instances are reported (selection is the lock, issue 0160; a probe that
     *   never selects cannot make one editable).
     *   doc/claude/issues/0200-descend-has-no-verb-noun-pick.md */
    else if(!strcmp(argv[1], "instance_at"))
    {
      int i;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 4) {
        Tcl_SetResult(interp, "xschem instance_at: x and y required", TCL_STATIC);
        return TCL_ERROR;
      }
      i = find_closest_instance(atof(argv[2]), atof(argv[3]), 1);
      Tcl_ResetResult(interp);
      if(i >= 0 && xctx->inst[i].instname) Tcl_AppendResult(interp, xctx->inst[i].instname, NULL);
    }

    /* instance_bbox inst
     *   return instance and symbol bounding boxes
     *   'inst' can be an instance name or number */
    else if(!strcmp(argv[1], "instance_bbox"))
    {
      int i;
      char s[200];
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        if((i = get_instance(argv[2])) < 0 ) {
          Tcl_SetResult(interp, "xschem instance_bbox: instance not found", TCL_STATIC);
          return TCL_ERROR;
        }

        my_snprintf(s, S(s), "Instance: %g %g %g %g", xctx->inst[i].x1, xctx->inst[i].y1,
                                                       xctx->inst[i].x2, xctx->inst[i].y2);
        Tcl_AppendResult(interp, s, NULL);
        my_snprintf(s, S(s), "\nSymbol: %g %g %g %g",
   	  (xctx->inst[i].ptr+ xctx->sym)->minx,
   	  (xctx->inst[i].ptr+ xctx->sym)->miny,
   	  (xctx->inst[i].ptr+ xctx->sym)->maxx,
   	  (xctx->inst[i].ptr+ xctx->sym)->maxy);
        Tcl_AppendResult(interp, s, NULL);
      }
    }

    /* instance_id inst
     *   return the session-stable id of the given instance ('inst' is an
     *   instance name or array index, resolved via get_instance), or -1 if it
     *   does not resolve. Ids are stamped at instance creation (store.c
     *   inst_register), never reused within a window/tab session and not
     *   persisted in .sch files. Resolve back with `xschem instance_index id`.
     *   The id is the durable machine handle; the name is the human /
     *   cross-session form (reusable, renamable) — see
     *   doc/claude/code_analysis/instance_identity_decision.md */
    else if(!strcmp(argv[1], "instance_id"))
    {
      int i;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        i = get_instance(argv[2]);
        if(i >= 0) {
          char s[30];
          my_snprintf(s, S(s), "%u", xctx->inst[i].id);
          Tcl_SetResult(interp, s, TCL_VOLATILE);
        } else {
          Tcl_SetResult(interp, "-1", TCL_STATIC);
        }
      }
    }
    /* instance_index id
     *   return the current array index of the instance whose session-stable id
     *   (see `xschem instance_id`) is given, or -1 if no live instance carries
     *   that id (deleted, or invalidated by a disk-undo restore) */
    else if(!strcmp(argv[1], "instance_index"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        unsigned int id = (unsigned int)strtoul(argv[2], NULL, 10);
        Tcl_SetResult(interp, my_itoa(inst_index_from_id(id)), TCL_VOLATILE);
      }
    }

    /* instance_coord [instance]
     *   Return instance name, symbol name, x placement coord, y placement coord, rotation and flip
     *   of selected instances
     *   if 'instance' is given (instance name or number) return data about specified instance
     *   Example:
     *     xschem [~] xschem instance_coord
     *     {R5} {res.sym} 260 260 0 0
     *     {C1} {capa.sym} 150 150 1 1 */
    else if(!strcmp(argv[1], "instance_coord"))
    {
      xSymbol *symbol;
      short flip, rot;
      double x0,y0;
      int n, i = 0;
      int user_inst = -1;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        i = get_instance(argv[2]);
        if(i < 0) {
          Tcl_SetResult(interp, "xschem instance_net: instance not found", TCL_STATIC);
          return TCL_ERROR;
        }
        user_inst = i;
      }

      rebuild_selected_array();
      for(n=0; user_inst >=0 || n < xctx->lastsel; ++n) {
        if(user_inst >=0 || xctx->sel_array[n].type == ELEMENT) {
          char srot[16], sflip[16], sx0[70], sy0[70];
          if(user_inst == -1) i = xctx->sel_array[n].n;
          else i = user_inst;
          x0 = xctx->inst[i].x0;
          y0 = xctx->inst[i].y0;
          rot = xctx->inst[i].rot;
          flip = xctx->inst[i].flip;
          symbol = xctx->sym + xctx->inst[i].ptr;
          my_snprintf(srot, S(srot), "%d", rot);
          my_snprintf(sflip, S(sflip), "%d", flip);
          my_snprintf(sx0, S(sx0), "%g", x0);
          my_snprintf(sy0, S(sy0), "%g", y0);
          Tcl_AppendResult(interp, "{", xctx->inst[i].instname, "} ", "{", symbol->name, "} ",
             sx0, " ", sy0, " ", srot, " ", sflip, "\n", NULL);
          if(user_inst >= 0) break;
        }
      }
    }

    /* instance_list
     *   Return a list of 3-items. Each 3-item is
     *   an instance name followed by the symbol reference and symbol type.
     *   Example: xschem instance_list -->
     *     {x1}  {sky130_tests/bandgap.sym} {subcircuit}
     *     {...} {...}                      {...}
     *     ...
     */
    else if(!strcmp(argv[1], "instance_list"))
    {
      int i;
      char *s = NULL;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      for(i = 0; i < xctx->instances; ++i) {
        const char *name = xctx->inst[i].name ? xctx->inst[i].name : "";
        char *instname = xctx->inst[i].instname ? xctx->inst[i].instname : "";
        char *type = (xctx->inst[i].ptr + xctx->sym)->type;
        type = type ? type : "";
        if(i > 0) my_mstrcat(_ALLOC_ID_, &s, "\n", NULL);
        my_mstrcat(_ALLOC_ID_, &s,  "{", instname, "} {", name, "} {", type, "}", NULL);
      }
      Tcl_SetResult(interp, (char *)s, TCL_VOLATILE);
      my_free(_ALLOC_ID_, &s);
    }
    /* instance_net inst pin
     *   Return the name of the net attached to pin 'pin' of instance 'inst'
     *   Example: xschem instance_net x3 MINUS --> REF */
    else if(!strcmp(argv[1], "instance_net"))
    {
      /* xschem instance_net inst pin */
      int no_of_pins, i, p, multip;
      const char *str_ptr=NULL;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 4) {
        Tcl_SetResult(interp, "xschem instance_net needs 2 additional arguments", TCL_STATIC);
        return TCL_ERROR;
      }
      if((i = get_instance(argv[2])) < 0 ) {
        Tcl_SetResult(interp, "xschem instance_net: instance not found", TCL_STATIC);
        return TCL_ERROR;
      }
      prepare_netlist_structs(0);
      no_of_pins= (xctx->inst[i].ptr+ xctx->sym)->rects[PINLAYER];
      for(p=0;p<no_of_pins;p++) {
        if(!strcmp(get_tok_value(xctx->sym[xctx->inst[i].ptr].rect[PINLAYER][p].prop_ptr, "name",0), argv[3])) {
          str_ptr =  net_name(i,p, &multip, 0, 1);
          break;
        }
      } /* /20171029 */
      if(p>=no_of_pins) {
        Tcl_SetResult(interp, "Pin not found", TCL_STATIC);
        return TCL_ERROR;
      }
      Tcl_SetResult(interp, (char *)str_ptr, TCL_VOLATILE);
    }

    /* instance_nodemap inst [pin]
     *   Return the instance name followed by a list of 'pin net' associations
     *   example:  xschem instance_nodemap x3
     *   --> x3 PLUS LED OUT LEVEL MINUS REF
     *   instance x3 pin PLUS is attached to net LED, pin OUT to net LEVEL and so on...
     *   If 'pin' is given restrict map to only that pin */
    else if(!strcmp(argv[1], "instance_nodemap"))
    {
    /* xschem instance_nodemap [instance_name] */
      int p, no_of_pins;
      int inst = -1, first=1;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      prepare_netlist_structs(0);
      if(argc > 2) {
        inst = get_instance(argv[2]);
        if(inst >=0) {
          Tcl_AppendResult(interp,  xctx->inst[inst].instname, " ",  NULL);
          no_of_pins= (xctx->inst[inst].ptr+ xctx->sym)->rects[PINLAYER];
          for(p=0;p<no_of_pins;p++) {
            const char *pin;
            pin = get_tok_value(xctx->sym[xctx->inst[inst].ptr].rect[PINLAYER][p].prop_ptr, "name",0);
            if(!pin[0]) pin = "--ERROR--";
            if(argc > 3 && strcmp(argv[3], pin)) continue;
            if(first == 0) Tcl_AppendResult(interp, " ", NULL);
            Tcl_AppendResult(interp, pin, " ",
                  xctx->inst[inst].node && xctx->inst[inst].node[p] ? xctx->inst[inst].node[p] : "{}", NULL);
            first = 0;
          }
        }
      }
    }

    /* instance_number inst [n]
     *   QUERY form (argc == 3): return the array position of instance 'inst'.
     *   MUTATE form (argc  > 3): set instance 'inst' to array position 'n'.
     *
     *   Refactor B atom 23 (audit §43): a QUERY/MUTATE SPLIT (the image §40 template applied
     *   to a query vs a mutation). ONLY the MUTATE form crosses the perform_action boundary --
     *   the argc>3 tail delegates for the boundary's ONE readonly gate + the ONE self-logged
     *   `xschem instance_number <inst> <n>` line. The read-only-SAFE QUERY form (argc==3) stays
     *   RAW IN FRONT of the boundary: routing it through perform_action would (a) let the
     *   boundary's unconditional readonly gate OVER-REJECT a pure position read-back on a
     *   read-only cell, and (b) let its success-path Tcl_ResetResult WIPE the position result
     *   that callers consume (`idx` in the tests, the z-order read-back). NOTE this verb owns
     *   NO push_undo/set_modify -- the shared change_elem_order() core (editprop.c) brackets the
     *   mutate (it calls push_undo() on the mutate path + set_modify(1), the latter gated on its
     *   local `modified`); and that raw change_elem_order() sub-step stays SILENT below the
     *   boundary (the atom-11 shared-sub-step
     *   lock -- it logs nothing, the `instance_number` verb logs its own line). No scattered
     *   readonly/log/push_undo remains here. */
    else if(!strcmp(argv[1], "instance_number"))
    {
      int i;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 3) {
        Tcl_SetResult(interp, "xschem instance_number 1 additional argument", TCL_STATIC);
        return TCL_ERROR;
      }
      if((i = get_instance(argv[2])) < 0 ) {
        Tcl_SetResult(interp, "xschem instance_number: instance not found", TCL_STATIC);
        return TCL_ERROR;
      }
      /* MUTATE form: route through the boundary (readonly gate + self-log). */
      if(argc > 3) return perform_action("instance_number", argc, argv);
      /* QUERY form (argc == 3): read-only-safe array-position read-back, kept RAW in front. */
      Tcl_SetResult(interp, my_itoa(i), TCL_VOLATILE);
    }

    /* instance_pin_coord inst attr value
     *   Return the name and coordinates of pin with
     *   attribute 'attr' set to 'value' of instance 'inst'
     *   'inst can be an instance name or a number
     *   Example: xschem instance_pin_coord x3 name MINUS --> {MINUS} 600 -840 */
    else if(!strcmp(argv[1], "instance_pin_coord"))
    {
    /*   0            1           2       3     4
     * xschem instance_pin_coord m12  pinnumber 2
     * xschem instance_pin_coord U3:2 pinnumber 5
     * xschem instance_pin_coord m12 name d
     * returns pin_name x y */
      xSymbol *symbol;
      xRect *rct;
      double pinx0, piny0;
      char num[60];
      int p, i, no_of_pins, slot;
      const char *pin;
      char *ss;
      char *tmpstr = NULL;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 5) {
        Tcl_SetResult(interp,
          "xschem instance_pin_coord requires an instance, a pin attribute and a value", TCL_STATIC);
        return TCL_ERROR;
      }
      i = get_instance(argv[2]);
      if(i < 0) {
        Tcl_SetResult(interp, "", TCL_STATIC);
        return TCL_OK;
      }
      symbol = xctx->sym + xctx->inst[i].ptr;
      no_of_pins= symbol->rects[PINLAYER];
      rct=symbol->rect[PINLAYER];
      /* slotted devices: name= U1:2, pinnumber=2:5 */
      slot = -1;
      tmpstr = my_malloc(_ALLOC_ID_, sizeof(xctx->inst[i].instname));
      if((ss=strchr(xctx->inst[i].instname, ':')) ) {
        sscanf(ss+1, "%s", tmpstr);
        if(isonlydigit(tmpstr)) {
          slot = atoi(tmpstr);
        }
      }
      for(p = 0;p < no_of_pins; p++) {
        pin = get_tok_value(rct[p].prop_ptr,argv[3],0);
        if(slot > 0 && !strcmp(argv[3], "pinnumber") && strstr(pin, ":")) pin = find_nth(pin, ":", "", 0, slot);
        if(!strcmp(pin, argv[4])) break;
      }
      if(p >= no_of_pins) {
        Tcl_SetResult(interp, "", TCL_STATIC);
        return TCL_OK;
      }
      get_inst_pin_coord(i, p, &pinx0, &piny0);
      my_snprintf(num, S(num), "{%s} %g %g", get_tok_value(rct[p].prop_ptr, "name", 0), pinx0, piny0);
      Tcl_SetResult(interp, num, TCL_VOLATILE);
      my_free(_ALLOC_ID_, &tmpstr);
    }

    /* instance_pins inst
     *   Return list of pins of instance 'inst'
     *   'inst can be an instance name or a number */
    else if(!strcmp(argv[1], "instance_pins"))
    {
      char *pins = NULL;
      int p, i, no_of_pins;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        prepare_netlist_structs(0);
        if((i = get_instance(argv[2])) < 0 ) {
          Tcl_SetResult(interp, "xschem instance_pins: instance not found", TCL_STATIC);
          return TCL_ERROR;
        }
        no_of_pins= (xctx->inst[i].ptr+ xctx->sym)->rects[PINLAYER];
        for(p=0;p<no_of_pins;p++) {
          const char *pin;
          pin = get_tok_value(xctx->sym[xctx->inst[i].ptr].rect[PINLAYER][p].prop_ptr, "name",0);
          if(!pin[0]) pin = "--ERROR--";
          my_mstrcat(_ALLOC_ID_, &pins, "{", pin, "}", NULL);
          if(p< no_of_pins-1) my_strcat(_ALLOC_ID_, &pins, " ");
        }
        Tcl_SetResult(interp, pins, TCL_VOLATILE);
        my_free(_ALLOC_ID_, &pins);
      }
    }

    /* instance_pos inst
     *   Get number (position) of instance name 'inst' */
    else if(!strcmp(argv[1], "instance_pos"))
    {
      int i;
      char s[30];
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        i = get_instance(argv[2]);
        my_snprintf(s, S(s), "%d", i);
        Tcl_SetResult(interp, s, TCL_VOLATILE);
      }
    }

    /* instances_to_net net
     *   Return list of instances names and pins attached to net 'net'
     *   Example: xschem instances_to_net PANEL
     *    --> { {Vsw} {plus} {580} {-560} } { {p2} {p} {660} {-440} }
     *        { {Vpanel1} {minus} {600} {-440} } */
    else if(!strcmp(argv[1], "instances_to_net"))
    {
      xSymbol *symbol;
      xRect *rct;
      double pinx0, piny0;
      char *pins = NULL;
      int p, i, no_of_pins;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      prepare_netlist_structs(0);
      if(argc < 3) {
        Tcl_SetResult(interp, "xschem instances_to_net requires a net name argument", TCL_STATIC);
        return TCL_ERROR;
      }
      for(i = 0;i < xctx->instances; ++i) {
        symbol = xctx->sym + xctx->inst[i].ptr;
        no_of_pins= symbol->rects[PINLAYER];
        rct=symbol->rect[PINLAYER];
        for(p = 0;p < no_of_pins; p++) {
          const char *pin;
          char xx[70], yy[70];
          pin = get_tok_value(rct[p].prop_ptr, "name",0);
          if(!pin[0]) pin = "--ERROR--";
          if(xctx->inst[i].node[p] && !strcmp(xctx->inst[i].node[p], argv[2]) &&
             !IS_LABEL_SH_OR_PIN( (xctx->inst[i].ptr+xctx->sym)->type )) {
            my_mstrcat(_ALLOC_ID_, &pins, "{ {", xctx->inst[i].instname, "} {", pin, NULL);
            get_inst_pin_coord(i, p, &pinx0, &piny0);
            my_strncpy(xx, dtoa(pinx0), S(xx));
            my_strncpy(yy, dtoa(piny0), S(yy));
            my_mstrcat(_ALLOC_ID_, &pins, "} {", xx, "} {", yy, "} } ", NULL);
          }
        }
      }
      Tcl_SetResult(interp, pins ? pins : "", TCL_VOLATILE);
      my_free(_ALLOC_ID_, &pins);
    }

    /* is_generator symbol
     *   tell if 'symbol' is a generator (symbol(param1,param2,...) */
    else if(!strcmp(argv[1], "is_generator"))
    {
      char s[30];
      if(argc > 2) {
        my_snprintf(s, S(s), "%d", is_generator(argv[2]));
        Tcl_SetResult(interp, s, TCL_VOLATILE);
      }
    }
    else { *cmd_found = 0;}
  return TCL_OK;
}

/* Match the conventional scratch-buffer name produced by clear_schematic:
 * "untitled.sch" / "untitled-<n>.sch" (and the .sym variants). Compared on the
 * BASENAME, not strstr of the whole path, so a real file under a directory whose
 * name merely contains "untitled" is not mistaken for a scratch buffer (issue 0023). */
int is_untitled_basename(const char *path) /* issue 2032: asked by sheet_never_saved() (actions.c) too */
{
  const char *base, *p;
  if(!path) return 0;
  base = strrchr(path, '/');
  base = base ? base + 1 : path;
  if(strncmp(base, "untitled", 8)) return 0;
  p = base + 8;
  if(*p == '-') {                       /* untitled-<n> */
    p++;
    if(*p < '0' || *p > '9') return 0;
    while(*p >= '0' && *p <= '9') p++;
  }
  return (!strcmp(p, ".sch") || !strcmp(p, ".sym"));
}

/* True if the current window holds a pristine, reusable "untitled" scratch buffer:
 * top level, never modified, empty (no instances/wires), and the conventional
 * untitled name (or none). Editor behavior (NEdit/Notepad++): the launch placeholder
 * is consumed by the first file opened, so untitled.sch never sits alongside a real
 * file. A scratch buffer the user has actually drawn in is `modified`, so it is NOT
 * reused (their work is preserved; the open goes to a new window/tab instead). */
static int is_pristine_untitled(void)
{
  int i;
  if(!xctx) return 0;
  /* issue 0172: a waveform-viewer window is NEVER a reuse target. It is a schematic
   * buffer by construction -- top level, named untitled, no instances, no wires -- and
   * wviewer::with_edit (contract D1) ends every mutation with `xschem set_modify 0`, so
   * `modified` is 0 for the buffer's whole life: a viewer never ages out of "pristine"
   * the way a scratch buffer does the moment the user draws in it. A real schematic was
   * therefore loaded INTO a live viewer, destroying its graph rects and leaving the
   * document under the viewer's bindtag and menubar, where Ctrl-D (wviewer::clear_all)
   * wipes it. The test lives HERE, in the shared predicate, rather than in the three
   * callers (the `xschem load -gui` routing, `load_new_window <file>`, and
   * `load_new_window` via the file dialog) so all three doors close at once and the
   * next caller cannot reintroduce the hijack. */
  /* Every refusal names itself at dbg level 1: "why did opening a file give me a new
   * window instead of reusing my blank one?" must be one `xschem -d 1` away, not an
   * afternoon of git log. Level 1 costs nothing in normal use (dbg() returns
   * immediately when debug_var < level). */
  if(xctx->wave_viewer) {
    dbg(1, "is_pristine_untitled(): NO -- this window is a waveform viewer\n");
    return 0;
  }
  if(xctx->currsch != 0) {
    dbg(1, "is_pristine_untitled(): NO -- not top level (currsch=%d)\n", xctx->currsch);
    return 0;
  }
  if(xctx->modified) {
    dbg(1, "is_pristine_untitled(): NO -- buffer is modified\n");
    return 0;
  }
  if(xctx->instances != 0 || xctx->wires != 0) {
    dbg(1, "is_pristine_untitled(): NO -- buffer has content (instances=%d wires=%d)\n",
        xctx->instances, xctx->wires);
    return 0;
  }
  /* ...and "pristine" means the buffer is actually EMPTY, not merely free of instances
   * and wires (issue 0172). Drawing normally sets `modified`, which is what used to
   * make the rest of the object arrays redundant -- but any path that clears it (the
   * viewer's D1 contract; a script calling `xschem set_modify 0`) then handed a buffer
   * with content in it to the next open, silently. rects/lines/polygons/arcs are
   * per-layer counters, so this is a per-layer scan; a freshly created untitled buffer
   * is 0 in every one of them (measured, startup and after `xschem clear force`). */
  if(xctx->texts != 0) {
    dbg(1, "is_pristine_untitled(): NO -- buffer has %d text object(s)\n", xctx->texts);
    return 0;
  }
  for(i = 0; i < cadlayers; i++) {
    if(xctx->rects && xctx->rects[i]) {
      dbg(1, "is_pristine_untitled(): NO -- %d rect(s) on layer %d\n", xctx->rects[i], i);
      return 0;
    }
    if(xctx->lines && xctx->lines[i]) {
      dbg(1, "is_pristine_untitled(): NO -- %d line(s) on layer %d\n", xctx->lines[i], i);
      return 0;
    }
    if(xctx->polygons && xctx->polygons[i]) {
      dbg(1, "is_pristine_untitled(): NO -- %d polygon(s) on layer %d\n", xctx->polygons[i], i);
      return 0;
    }
    if(xctx->arcs && xctx->arcs[i]) {
      dbg(1, "is_pristine_untitled(): NO -- %d arc(s) on layer %d\n", xctx->arcs[i], i);
      return 0;
    }
  }
  if(!xctx->sch[xctx->currsch]) {           /* NULL-safe (issue 0023) */
    dbg(1, "is_pristine_untitled(): NO -- no schematic name\n");
    return 0;
  }
  {
    int pristine = (xctx->sch[xctx->currsch][0] == '\0' ||
                    is_untitled_basename(xctx->sch[xctx->currsch]));
    dbg(1, "is_pristine_untitled(): %s -- empty buffer named \"%s\"%s\n",
        pristine ? "YES" : "NO", xctx->sch[xctx->currsch],
        pristine ? " (reused in place)" : " (not an untitled basename)");
    return pristine;
  }
}

/* `xschem l...` commands, moved verbatim from the xschem() dispatcher
 * (dispatcher decomposition batch 3). Sets *cmd_found = 0 when argv[1]
 * matches no command in this group; early returns propagate unchanged. */
static int xschem_cmds_l(Tcl_Interp *interp, int argc, const char *argv[], int *cmd_found)
{
    /* line [x1 y1 x2 y2] [pos] [propstring] [draw]
     * line
     * line gui
     *   if 'x1 y1 x2 y2'is given place line on current
     *   layer (rectcolor) at indicated coordinates.
     *   if 'pos' is given insert at given position in line array.
     *   if 'pos' set to -1 append to last element in line array.
     *   'pos' must be -1 or 0 ... number of lines on the layer; any other
     *   position is refused with an error and nothing is stored.
     *   'propstring' is the attribute string. Set to empty if not given.
     *   if 'draw' is set to 1 (default) draw the new object, else don't
     *   If no coordinates are given start a GUI operation of line placement
     *   if `gui` argument is given start a line GUI placement with 1st point
     *   set to current mouse coordinates */
    if(!strcmp(argv[1], "line"))
    {
      double x1,y1,x2,y2;
      int pos, save;
      int draw = 1;
      const char *prop_str = NULL;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(scheduler_readonly_reject(interp, "line")) return TCL_ERROR;
      if(argc > 5) {
        x1=atof(argv[2]);
        y1=atof(argv[3]);
        x2=atof(argv[4]);
        y2=atof(argv[5]);
        ORDER(x1,y1,x2,y2);
        pos=-1;
        if(argc > 6) {
          /* issue 1719: a position outside -1, 0 .. count is refused, see scheduler_insert_pos() */
          char what[60];
          my_snprintf(what, S(what), "lines on layer %d", xctx->rectcolor);
          if(!scheduler_insert_pos(interp, "line", argv[6], xctx->lines[xctx->rectcolor], what,
               "line x1 y1 x2 y2 [pos] [propstring] [draw] "
               "(the layer is the current one: xschem set rectcolor <layer>)", &pos)) return TCL_ERROR;
        }
        if(argc > 7) prop_str = argv[7];
        if(argc > 8) draw = atoi(argv[8]);
        xctx->push_undo(); /* issue 0127: checkpoint like interactive new_line + the wire coord arm */
        storeobject(pos, x1,y1,x2,y2,LINE,xctx->rectcolor,0,prop_str);
        if(draw) {
          save = xctx->draw_window; xctx->draw_window = 1;
          drawline(xctx->rectcolor,NOW, x1,y1,x2,y2, 0.0, 0, NULL);
          xctx->draw_window = save;
        }
        set_modify(1);
      }
      else if(argc == 3 && !strcmp(argv[2], "gui")) {
        int prev_state;
        int infix_interface = tclgetboolvar("infix_interface");
        /* issue 0243 F2 -- see leave_placement_for() (callback.c). Only the ARM forms below gate:
         * the `argc > 5` coordinate form above commits a line outright and is the replay seam. */
        leave_shape_draw_for("Line");   /* issue 0269 -- phase 3, the SHAPE twin: see leave_shape_draw_for() (callback.c) */
        leave_other_draw_for("Line", 0);   /* issue 2115: a wire begun is given up */
        if(!leave_placement_for("Line")) return TCL_OK;
        /* issue 0265 / plan_modal_gesture_exclusion.md phase 4 -- a DRAW cancels a live merge, the
         * direction that was missing (the reverse already worked: merge_file() calls
         * leave_placement_for(), which is the wire/line teardown too). Same branch discipline as
         * the placement gate: ARM forms only, never the coordinate commit form above. */
        if(!leave_merge_for("Line")) return TCL_OK;
        prev_state = xctx->ui_state;
        if(infix_interface) {
          start_line(xctx->mousex_snap, xctx->mousey_snap);
          if(prev_state == STARTLINE) {
            tcleval("set constr_mv 0" );
            xctx->constr_mv=0;
          }
        } else {
          xctx->last_command = 0;
          xctx->ui_state |= MENUSTART;
          xctx->ui_state2 = MENUSTARTLINE;
        }
      }
      else {
        leave_shape_draw_for("Line");   /* issue 0269 -- phase 3, the SHAPE twin: see leave_shape_draw_for() (callback.c) */
        leave_other_draw_for("Line", 0);   /* issue 2115: a wire begun is given up */
        if(!leave_placement_for("Line")) return TCL_OK;  /* issue 0243 F2 */
        if(!leave_merge_for("Line")) return TCL_OK;      /* issue 0265 -- phase 4 */
        xctx->last_command = 0;
        xctx->ui_state |= MENUSTART;
        xctx->ui_state2 = MENUSTARTLINE;
      }
    }

    /* line_id layer index
     *   session-stable id of the line at (layer, index), or -1 if out of range.
     *   Shared graphical id space; resolve back with `xschem line_index id` */
    else if(!strcmp(argv[1], "line_id"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 3) {
        int c = atoi(argv[2]), n = atoi(argv[3]);
        if(c >= 0 && c < cadlayers && n >= 0 && n < xctx->lines[c]) {
          char s[30];
          my_snprintf(s, S(s), "%u", xctx->line[c][n].id);
          Tcl_SetResult(interp, s, TCL_VOLATILE);
        } else {
          Tcl_SetResult(interp, "-1", TCL_STATIC);
        }
      }
    }
    /* line_index id
     *   current "{layer index}" of the line with that id, or -1 if none */
    else if(!strcmp(argv[1], "line_index"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        unsigned int id = (unsigned int)strtoul(argv[2], NULL, 10);
        int layer, idx = gfx_index_from_id(LINE, id, &layer);
        if(idx < 0) {
          Tcl_SetResult(interp, "-1", TCL_STATIC);
        } else {
          char s[40];
          my_snprintf(s, S(s), "%d %d", layer, idx);
          Tcl_SetResult(interp, s, TCL_VOLATILE);
        }
      }
    }
    /* line_width n
     *   set line width to floating point number 'n' */
    else if(!strcmp(argv[1], "line_width"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        double w;
        w = atof(argv[2]);
        change_linewidth(w);
        tclsetdoublevar("line_width", w);
        Tcl_ResetResult(interp);
      }
    }

    /* list_hierarchy
     *   List all schematics at or below current hierarchy with modification times.
     *   The window is left as it was: nothing is drawn, the zoom and origin, the
     *   selection and the directory of the sheet shown come back with the sheet.
     *   Example: xschem list_hiearchy
     *   -->
     *   20230302_003134  {/home/.../ngspice/solar_panel.sch}
     *   20230211_010031  {/home/.../ngspice/pv_ngspice.sch}
     *   20221011_175308  {/home/.../ngspice/diode_ngspice.sch}
     *   20221014_091945  {/home/.../ngspice/comp_ngspice.sch}
     */
    else if(!strcmp(argv[1], "list_hierarchy"))
    {
      char *res = NULL;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      Tcl_ResetResult(interp);
      {
        int gave_up = door_gives_up_in_hand("Hierarchy list", 1); /* issue 2028: as the print */
        Xschem_ctx *held = window_hold(); /* issue 1924: as the `netlist` arm */
        hier_psprint(&res, 2);
        window_release(held);
        door_gave_up_say(gave_up, gave_up == 4 ?
          "the hierarchy list is made without it; paste or merge it again to place it" :
          "the hierarchy list is made from the sheet as drawn");
      }
      Tcl_SetResult(interp, res, TCL_VOLATILE);
      my_free(_ALLOC_ID_, &res);
    }

    /* list_hilights [sep | all | all_nets | all_inst]
     *    Sorted list of non port or non top level current level highlight nets,
     *    separated by character 'sep' (default: space)
     *    if `all_inst` is given list all instance hilights
     *    if `all_nets` is given list all net hilights
     *    if `all` is given list all hash content */
    else if(!strcmp(argv[1], "list_hilights"))
    {
      const char *sep = "{ }";
      int i, all = 0;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      for(i = 2; i < argc; i++) {
        if(!strcmp(argv[i], "all")) all = 3;
        else if(!strcmp(argv[i], "all_inst")) all = 2;
        else if(!strcmp(argv[i], "all_nets")) all = 1;
        else sep = argv[i];
      }
      list_hilights(all);
      if(!all) tclvareval("join [lsort -decreasing -dictionary {", tclresult(), "}] ", sep, NULL);
    }

    /* list_nets
     *    List all nets with type (in / out / inout / net) */
    else if(!strcmp(argv[1], "list_nets"))
    {
      char *result = NULL;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      list_nets(&result);
      Tcl_SetResult(interp, result, TCL_VOLATILE);
      my_free(_ALLOC_ID_, &result);
    }

    /* list_tokens str with_quotes
     *   List tokens in string 'str'
     *   with_quotes:
     *   0: eat non escaped quotes (")
     *   1: return unescaped quotes as part of the token value if they are present
     *   2: eat backslashes */
    else if(!strcmp(argv[1], "list_tokens"))
    {
      if(argc > 3) {
        Tcl_ResetResult(interp);
        Tcl_SetResult(interp, (char *)list_tokens(argv[2], atoi(argv[3])), TCL_VOLATILE);
      }
    }

    /* load [-nosymbols|-gui|-noundoreset|-nofullzoom|-keep_symbols] f
     *   Load a new file 'f'.
     *   '-gui': ask to save modified file or warn if opening an already
     *       open file or opening a new(not existing) file.
     *   '-noundoreset': do not reset the undo history
     *   '-lastclosed': open last closed file
     *   '-lastopened': open last opened file
     *   '-nosymbols': do not load symbols (used if loading a symbol instead of
     *       a schematic)
     *   '-nofullzoom': do not do a full zoom on new schematic.
     *   '-nodraw': do not draw.
     *   '-keep_symbols': retain symbols that are already loaded.
     *   '-readonly': open the loaded file in read mode (read-only) regardless of its writability
     *       -- used by the reopen shortcuts (Open Most Recent / Last Closed / Recent menu) so
     *       reopening defaults to a safe browse view; edit with Ctrl-2 / View > Toggle Read Only.
     */
    else if(!strcmp(argv[1], "load") )
    {
      int load_symbols = 1, force = 1, undo_reset = 1, nofullzoom = 0, nodraw = 0;
      int keep_symbols = 0, first, readonly_open = 0;
      int lastclosed = 0, lastopened = 0;
      int reopen_door = 0;          /* issue 1954: -lastclosed or -lastopened was given */
      int first_loaded = 0;
      int loaded_any = 0;           /* a file was really loaded by this call (issue 1761) */
      int inplace = 0;              /* -inplace: force legacy in-place load (opt out of routing) */
      const char *target_win = NULL; /* -window <winpath>: reuse a specific existing window */
      int i;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}

      for(i = 2; i < argc; i++) {
        if(argv[i][0] == '-') {
          if(!strcmp(argv[i], "-nosymbols")) {
            load_symbols = 0 ;
          } else if(!strcmp(argv[i], "-gui")) {
            force = 0;
          } else if(!strcmp(argv[i], "-lastclosed")) {
            lastclosed = 1;
          } else if(!strcmp(argv[i], "-lastopened")) {
            lastopened = 1;
          } else if(!strcmp(argv[i], "-noundoreset")) {
            undo_reset = 0;
          } else if(!strcmp(argv[i], "-nofullzoom")) {
            nofullzoom = 1;
          } else if(!strcmp(argv[i], "-nodraw")) {
            nofullzoom = 1; nodraw = 1;
          } else if(!strcmp(argv[i], "-keep_symbols")) {
            keep_symbols = 1;
          } else if(!strcmp(argv[i], "-readonly")) {
            readonly_open = 1;
          } else if(!strcmp(argv[i], "-inplace")) {
            inplace = 1;
          } else if(!strcmp(argv[i], "-window")) {
            /* -window <winpath>: consume the next arg as the target window path
             * (a .drw / .x1.drw Tk path, not a filename) */
            if(i + 1 < argc) target_win = argv[++i];
          }
        } else {
          break;
        }
      }
      first = i;
      /* -lastopened/-lastclosed come ONLY from the reopen shortcuts (Open Most Recent Ctrl+Shift+O /
       * Open Last Closed Ctrl+Shift+T / the Recent menu), which default to read mode. Treat them as
       * -readonly so EVERY dispatch site gets it -- the keyboard handlers (callback.c case 'O'/'T')
       * run `xschem load -gui -lastopened` directly, bypassing the actions.csv command, so threading
       * the flag only through the menu rows is not enough. Edit with Ctrl-2 / View > Toggle Read Only. */
      if(lastclosed || lastopened) readonly_open = 1;
      reopen_door = lastclosed || lastopened;
      if(argc==first && !(lastclosed || lastopened)) {
        if(tclgetboolvar("new_file_browser")) {
          tcleval("file_chooser");
        } else {
          ask_new_file(0, NULL);
          tcleval("load_additional_files");
        }
      } else {
      /* Window routing (doc/claude/specs/load_window_routing.md): a user-facing
       * open must not clobber an occupied editor window. Scripted / internal
       * in-place loads always carry a hint flag (-nodraw / -nofullzoom /
       * -keep_symbols / -noundoreset / -nosymbols / -inplace) and are exempt. */
      int inplace_hint = inplace || !load_symbols || nodraw || nofullzoom ||
                         keep_symbols || !undo_reset;
      int route_newwin = 0;
      int target_done = 0;
      int target_said_no = 0; /* issue 1980: `No` at the -window target's `save file?` */
      /* issue 1994: a plain `xschem load` that a person typed is asked `save file?` first, as
       * at File > Open (typed_load_asks(), actions.c); a script's is not, as ever */
      int typed = force && has_x && typed_load_asks();
      int above = 0;          /* issue 1994: answers about the edited sheets above are held */

      if(has_x && target_win && target_win[0]) {
        /* -window <winpath>: reuse the named existing window. Switch to it and,
         * if its cellview is modified, pop "Save changes?" (ask_save). Cancel
         * aborts the load and leaves the target untouched. */
        int n = get_tab_or_window_number(target_win);
        char *tgt_path = (n >= 0) ? get_window_path(n) : NULL;
        Xschem_ctx *tctx = (n >= 0) ? get_window_ctx(n, NULL) : NULL;
        char orig_win[WINDOW_PATH_SIZE];
        orig_win[0] = '\0';
        if(xctx->current_win_path) my_strncpy(orig_win, xctx->current_win_path, S(orig_win));
        if(!tctx || !tgt_path || !tgt_path[0]) {
          Tcl_SetResult(interp, "xschem load -window: no such window", TCL_STATIC);
          return TCL_ERROR;
        }
        if(orig_win[0] && strcmp(tgt_path, orig_win)) {
          new_schematic("switch", tgt_path, "", 0);
        }
        if(xctx->modified && save(1, 0) == -1) { /* user clicked Cancel: abort, restore focus */
          if(orig_win[0] && strcmp(tgt_path, orig_win)) new_schematic("switch", orig_win, "", 0);
          Tcl_ResetResult(interp);
          return TCL_OK;
        }
        target_said_no = xctx->modified && save_answered_no(); /* issue 1980 */
        target_done = 1; /* save prompt already handled; don't re-prompt below */
      } else {
        /* Route only INTERACTIVE opens (-gui, so force==0): the File>Open / recent /
         * Library-Manager paths. Bare `xschem load <f>` (force==1) and scripted loads
         * stay in place -- the whole regression suite drives repeated bare loads into
         * one window and relies on that. A -gui open reuses the current window only
         * when it is a pristine empty untitled scratch; otherwise it opens a new one. */
        route_newwin = has_x && !force && !inplace_hint && !is_pristine_untitled();
        /* preset first_loaded so the FIRST file opens via new_schematic (a new
         * window/tab), exactly like the 2nd..Nth file already does today, instead
         * of loading in place over the occupied current window */
        if(route_newwin) first_loaded = 1;
      }

      for(i = first; i < argc || lastclosed || lastopened; i++) {
        char f[PATH_MAX + 100];
        int asked_save; /* issue 1980: `save file?` is put to the user below */
        int go_on = 1;      /* issue 1994: 0 when a question was answered Cancel */
        int answered_no = 0; /* `No` at `save file?`, read before another question is put */

        if(lastclosed) {
          my_strncpy(f, tcleval("get_lastclosed"), S(f));
          i--;
          lastclosed = 0;
          /* issue 0839: the resolver answering "nothing to reopen" is a NO-OP,
           * not a load of the empty path. Falling through used to reach
           * load_schematic() with f="" -- abs_sym_path("") does not stop it and
           * the two f[0] tests below only skip the open-probe and the
           * already-open warning -- and then handed that "" to
           * update_recent_file, which PERSISTED it into
           * $USER_CONF_DIR/recent_files, where it broke every subsequent
           * Ctrl+Shift+O. get_lastopened's guard makes an already-poisoned list
           * inert; this one stops the empty load itself. */
          if(!f[0]) break;
        } else if(lastopened) {
          my_strncpy(f, tcleval("get_lastopened"), S(f));
          i--;
          lastopened = 0;
          if(!f[0]) break;                                     /* issue 0839, as above */
        } else {
          /* issue 0816: `~/` is expanded in C. This used to be
           * `regsub {^~/} {<path>} {<home>/}` handed to tcleval(), which SPLICES
           * the path into a Tcl script inside a brace group -- a path containing
           * `}` closed the group and the rest of it EXECUTED (measured on this
           * verb). expand_tilde() (util.c) is the same transformation with nothing
           * to escape from, and it is tilde-ONLY, exactly as the regsub was: a
           * brace-quoted word never did variable substitution either. */
          expand_tilde(argv[i], f, (int)S(f));
        }
        /* route_newwin: not clobbering the current window, so never prompt to save it.
         * target_done: the -window target's save prompt was already handled above. */
        asked_save = !(route_newwin || target_done || (force && !typed) || !has_x || !xctx->modified);
        /* issue 2030: a load a person typed of a file that is there and cannot be read is
         * refused with the sentence of File > Open, before any question: it made an empty
         * sheet under the file's name. A name that is not there starts a cell, as before */
        if(typed && f[0]) {
          char fa[PATH_MAX + 100];
          my_strncpy(fa, abs_sym_path(f, ""), S(fa));
          if(load_refused_there(fa)) go_on = 0;
        }
        /* issue 1994: inside a block a load that takes the window to its top sheet (the level
         * is set to 0 below) leaves every sheet above too. At a door a hand uses (a typed
         * load; -gui through a key, a menu or a reopen shortcut: issue 1954's mark) the edited
         * sheets above are asked about as well, with the close's questions, BEFORE the one
         * about the sheet on screen (which saves at its Yes): nothing is saved until the last
         * question is answered. A script's load, with -gui too, asks what it asked */
        above = 0;
        if(go_on && has_x && !route_newwin && !target_done && !first_loaded &&
           undo_reset && xctx->currsch > 0 &&
           (typed || (!force && (reopen_door || !strcmp(tcleval("already_open_by_hand"), "1"))))) {
          above = open_asks_above();
          if(above == -1) go_on = 0;
        }
        if(go_on && asked_save && save(1, 0) == -1) go_on = 0; /* save(1)==-1 --> user cancel */
        else if(go_on) answered_no = asked_save && save_answered_no();
        /* issue 2029: a typed load that did not run (refused above, or a question answered
         * Cancel): the Command window writes it into the action log as a comment
         * (typed_line_declined(), actions.c) */
        if(typed && !go_on) typed_line_declined();
        if(go_on) {
          char win_path[WINDOW_PATH_SIZE];
          int skip = 0;
          int full = 0; /* issue 2075: 1 when this load needs a new tab and every place is taken */
          /* issue 1980: `No` at `save file?` of a load over this window (Toggle view at the top
           * level is one): noted here, used where the load replaces the sheet */
          int said_no = answered_no || target_said_no;
          if(has_x) tcleval("store_geom [xschem get topwindow] [xschem get current_name]");
          dbg(1, "scheduler(): load: filename=%s\n", f);
          my_strncpy(f,  abs_sym_path(f, ""), S(f));
          /* interactive open (-gui) of a file load_schematic() can't open: alert and skip,
           * rather than letting it rename the current (e.g. pristine untitled) buffer to a
           * missing/unreadable path -- that strands the buffer and cascades into broken
           * untitled-reuse and window-close. Probe with the same my_fopen() test
           * load_schematic() uses (covers missing AND unreadable, every path form). Generators
           * (run via popen) and web urls are not local files and are exempt. Scripted loads
           * (no -gui) keep the legacy create-on-missing behavior. */
          if(!force && f[0] && !is_generator(f) && !is_from_web(f)) {
            FILE *probe = my_fopen(f, fopen_read_mode);
            if(probe) fclose(probe);
            else {
              /* issue 2030: the sentence of File > Open (load_refused_say with the door
               * `load`, xschem.tcl) in the place of `Unable to open file: <path>`, which
               * named no cure: a recent-file entry, a plain load typed in the Command window */
              if(has_x) tcl_call("load_refused_say", "load", f, NULL);
              else dbg(0, "xschem load -gui: unable to open file: %s\n", f);
              skip = 1;
            }
          }
          /* issue 2075: a load that needs a new tab (first_loaded) asks nothing when every
           * place is taken: `Already open` was asked, answered, and the open then refused. The
           * maker below says the sentence (no_place_left(), xinit.c), as it did after the box. */
          full = first_loaded && no_place_left(0);
          if(full) { /* nothing is asked for a tab that cannot be made */ }
          else if(!force && !skip && f[0] && check_loaded(f, win_path) &&
              xctx->current_win_path && strcmp(win_path, xctx->current_win_path)) {
            if(has_x) {
              if(!already_open_box(f)) skip = 1; /* issue 1954: asked as before, with the one text */
            }
            else dbg(0, "xschem load: %s already open: %s\n", f, win_path);
          }
          /* issue 1954, the two new cases (already_open_ask, xinit.c): a window went down from the
           * sheet, or this window holds it and the open makes another window or tab. Asked only at
           * a door a hand uses; the case above is as it was. */
          else if(!force && !skip && f[0]) {
            /* -lastopened and -lastclosed come only from the reopen shortcuts (the keys, the File
             * menu's entries): the flag is the mark of a door a hand uses */
            int go;
            if(reopen_door) tcleval("hand_mark_push");
            go = already_open_ask(f, route_newwin);
            if(reopen_door) tcleval("hand_mark_pop");
            if(!go) skip = 1;
          }
          if(!skip) {
            int ret;
            /* issue 1980: the load now replaces the sheet whose edits the user's `No` threw
             * away: their autosave file is noted (discard_backup_note(), actions.c) and goes
             * after the load below, if that load gave the sheet. Here, before the level is set
             * to 0: the sheet on screen is the one the answer was about. */
            /* issue 1994: the answers about the sheets above are carried out now (the saves,
             * then what was answered No): the window then stands at its top sheet, and what
             * the answers dropped was removed by the close's own rule */
            if(above == 1) {
              above = 0;
              if(!open_carries_above()) break;
              said_no = 0;
            }
            /* issue 1996: what was begun on the sheet that leaves is given up. Not at the
             * tool's own passing loads (-nodraw, -noundoreset: a walk that loads a sheet and
             * loads the one that was there again): the sheet in the window is not replaced
             * for the user there, and the command that was on stays on */
            if(!first_loaded && !route_newwin && !nodraw && undo_reset) give_up_in_hand();
            if(!first_loaded) {
              if(said_no) discard_backup_note();
              else discard_backup_forget(); /* a note that stands is not this load's */
            }
            /* when routing to a new window the current window is left as-is;
             * its hilights/selection must not be touched */
            if(!route_newwin) {
              clear_all_hilights();
              /* issue 1724: another document is about to fill this context, so its
               * pin markers go too -- a marker at path "." would otherwise sit on a
               * same-named instance of the new sheet. Here and not in
               * clear_all_hilights(), which also runs on borrowed contexts. */
              pin_marker_clear(NULL);
              unselect_all(1);
            }
            /* no implicit undo: if needed do it before loading */
            /* if(!undo_reset) xctx->push_undo(); */
            if(!first_loaded) {
              if(undo_reset) xctx->currsch = 0;
              if(!keep_symbols) remove_symbols();
              if(!nofullzoom) {
                xctx->zoom=CADINITIALZOOM;
                xctx->mooz=1/CADINITIALZOOM;
                xctx->xorigin=CADINITIALX;
                xctx->yorigin=CADINITIALY;
              }
            }
            dbg(1, "scheduler: undo_reset=%d\n", undo_reset);

            if(first_loaded) {
              int dr = nofullzoom * 2 + !nodraw;
              /* issue 1959: is this open a hand's (issue 1954's mark, or a reopen shortcut)? */
              int hand = has_x && !force &&
                         (reopen_door || !strcmp(tcleval("already_open_by_hand"), "1"));
              Xschem_ctx *asked_in = xctx;
              ret = new_schematic("create", "noconfirm", f, dr);
              /* issue 2000: not when no tab was made (every place taken, the sentence was
               * said): the tab in front is then the one the door was pressed in, and a reopen
               * shortcut (-lastclosed, -lastopened, -readonly) must not make IT read-only and
               * announce it as opened (the `load_new_window` arm has the same guard) */
              if(xctx != asked_in) loaded_any = 1;
              if(undo_reset) {
                tcl_call("update_recent_file", f, NULL, NULL);
              }
              /* issue 1959: the offer of an earlier session's autosave file, as the open into
               * the window in front makes it below. File > Open in a window that holds a sheet
               * makes a tab or window, and was never asked here. Only at a door a hand uses, the
               * rule of issue 1954's question: ASE-L's own open of the design window
               * (ase::ui::design_window) comes this way too, and is not one. */
              if(ret && hand && xctx->sch[xctx->currsch] && !strcmp(xctx->sch[xctx->currsch], f)) {
                tcl_call("xschem_recover_backup", xctx->sch[xctx->currsch], NULL, NULL);
              }
            } else {
              first_loaded = 1;
              loaded_any = 1;
              text_unworked_hand(1); /* issue 1972: a hand loads this sheet */
              ret = load_schematic(load_symbols, f, undo_reset, !force);
              discard_backup_after_load(ret); /* issue 1980: with no note before, nothing */
              text_unworked_hand(0);
              /* action-log (file-menu plan): -gui marks the interactive menu
               * invocations (recent / last-closed / most-recent / context
               * menu / file_chooser) whose filename resolves here. Replay
               * lines never carry -gui, so replays don't re-log. */
              if(!force && has_x && tcl_braceable(f)) log_action("xschem load {%s}", f);
              dbg(1, "xschem load: f=%s, ret=%d\n", f, ret);
              if(undo_reset) {
                tcl_call("update_recent_file", f, NULL, NULL);
                my_strdup(_ALLOC_ID_, &xctx->sch_path[xctx->currsch], ".");
                if(xctx->portmap[xctx->currsch].table) str_hash_free(&xctx->portmap[xctx->currsch]);
                str_hash_init(&xctx->portmap[xctx->currsch], HASHSIZE);
                xctx->sch_path_hash[xctx->currsch] = 0;
                xctx->sch_inst_number[xctx->currsch] = 1;
              }
              if(nofullzoom) {
                if(!nodraw) draw();
              } else zoom_full(1, 0, 1 + 2 * tclgetboolvar("zoom_full_center"), 0.97);
              /* Crash recovery: an interactive open (-gui) of a cell that still has a
               * cellName~.sch autosave backup means the previous session ended without
               * saving (a clean discard/save removes the ~). Offer to restore it. Only
               * in GUI + interactive mode -- never on scripted/replay loads or headless.
               * doc/claude/specs/descend_hierarchy_in_memory.md (B8) */
              if(!force && has_x) {
                tcl_call("xschem_recover_backup", xctx->sch[xctx->currsch], NULL, NULL);
              }
            }
          }
        }
      } /* for(i = first ...) */
      } /* else (routing branch) */
      /* -readonly (reopen shortcuts: Open Most Recent / Last Closed / Recent menu): force the freshly
       * loaded buffer into read mode regardless of file writability, so reopening defaults to a safe
       * browse view. Edit it with Ctrl-2 / View > Toggle Read Only (mirrors descend_readonly). */
      /* issue 1761: `loaded_any`, not `first_loaded`. An open routed to a new window presets
       * first_loaded before anything is loaded, so a file that was then skipped (it cannot be
       * opened, or the "already open" question was answered Cancel) left the context on the
       * window the user was in, and that window was made read-only and announced as opened. */
      if(readonly_open && loaded_any) {
        if(!xctx->readonly) {
          xctx->readonly = 1;
          set_modify(-1); /* refresh window title to show the read-only marker */
        }
        /* issue 0845 (the user's ruling, 2026-08-26): the read-only default is CORRECT --
         * its silence was not. The window title was the only surface that said so, and a
         * title bar is the one thing nobody reads; a whole netlist/run/annotate session
         * went by on a read-only design before an action-log trace found it. Say it out
         * loud through the house notify channel (CIW + durable log + statusbar short form).
         *
         * `!force` == an interactive -gui open: the three doors. A scripted load or an
         * action-log replay must stay silent. Placed OUTSIDE the !xctx->readonly branch on
         * purpose, so a NON-WRITABLE file reopened through one of these doors -- already
         * read-only from save.c's file-protection fallback, so the block above is a no-op
         * -- is announced too. It is the same surprise either way. */
        if(!force) tcl_call("reopen_readonly_notice", xctx->sch[xctx->currsch], NULL, NULL);
      }
      Tcl_SetResult(interp, xctx->sch[xctx->currsch], TCL_STATIC);
    }

    /* load_backup <cellfile> [notitle]
     *   Load <cellfile>'s "~" autosave backup as the current buffer's content while
     *   keeping the buffer's logical identity = <cellfile> (flagged modified). Used
     *   by crash recovery on open (xschem_recover_backup). Returns 1 if a backup
     *   existed and was loaded, 0 otherwise. */
    else if(!strcmp(argv[1], "load_backup"))
    {
      int ret = 0, set_title = 1;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 3) {
        Tcl_SetResult(interp, "xschem load_backup needs a cell filename", TCL_STATIC);
        return TCL_ERROR;
      }
      if(argc > 3) set_title = atoi(argv[3]);
      ret = load_backup_as(argv[2], set_title);
      if(ret) draw();
      Tcl_SetResult(interp, dtoa(ret), TCL_VOLATILE);
    }

    /* load_new_window [-lastclosed | -lastopened] [f]
     *   Load schematic in a new tab/window. If 'f' not given prompt user
     *   -lastclosed or -lastopened can be used to open the last closed or last opened file
     *   if 'f' is given as empty '{}' then open untitled.sch */
    else if(!strcmp(argv[1], "load_new_window") )
    {
      char f[PATH_MAX + 100];
      int cancel = 0;
      int reopen = 0; /* -lastopened/-lastclosed: a reopen shortcut, open the new window read-only */
      int force_window = 0; /* -window: open a real top-level even in tabbed mode */
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        int i;
        for(i = 2; i < argc; i++) {

          if(!strcmp(argv[i], "-window")) {
            force_window = 1;
            continue;
          } else if(!strcmp(argv[i], "-lastclosed")) {
            my_strncpy(f, tcleval("get_lastclosed"), S(f));
            reopen = 1;
            /* issue 0839: nothing to reopen -> do nothing. Without this the
             * empty f falls past the `if(f[0])` below into its else arm, which
             * creates a BLANK untitled window -- so "reopen my last file" with
             * an exhausted list answered with an empty editor. */
            if(!f[0]) continue;
          } else if(!strcmp(argv[i], "-lastopened")) {
            my_strncpy(f, tcleval("get_lastopened"), S(f));
            reopen = 1;
            if(!f[0]) continue;                                /* issue 0839, as above */
          } else if(!is_from_web(argv[i])) {
            char t[PATH_MAX + 100];   /* C89: declaration at the top of this block */
            /* issue 0816: `~/` is expanded in C. This used to be
             * `regsub {^~/} {<path>} {<home>/}` handed to tcleval(), which SPLICES
             * the path into a Tcl script inside a brace group -- a path containing
             * `}` closed the group and the rest of it EXECUTED (measured on this
             * verb). expand_tilde() (util.c) is the same transformation with nothing
             * to escape from, and it is tilde-ONLY, exactly as the regsub was: a
             * brace-quoted word never did variable substitution either. */
            /* ⚠ expand_tilde() closes the regsub splice, NOT the one inside
             * abs_sym_path() (src/actions.c), which used to splice its own
             * argument into `abs_sym_path {%s} {%s}` -- so this verb stayed
             * exploitable until issue 0825 fixed that wrapper too. Two frames,
             * both had to change; see the 0812 note at the annotate_op branch
             * for the same lesson learned the expensive way. */
            expand_tilde(argv[i], t, (int)S(t));
            /* tclvareval("file normalize {", tclresult(), "}", NULL); */
            my_strncpy(f, abs_sym_path(t, ""), S(f));
          } else {
            my_strncpy(f, argv[i], S(f));
          }
          if(f[0]) {
           char win_path[WINDOW_PATH_SIZE];
           int no_tab = 0; /* issue 2000: 1 when a tab was asked for and none was made */
           /* issue 2075: with every place taken nothing is asked for a tab that cannot be made
            * (`Already open` came, was answered, and the open was then refused). The maker
            * below says the sentence, as it did after the box. An untouched untitled tab is
            * taken over by the open and needs no place: asked as before. */
           int full = !(is_pristine_untitled() && tcl_braceable(f)) && no_place_left(0);
           dbg(1, "f=%s\n", f);
           /* issue 2112: A LINE A PERSON TYPED FOR A FILE THAT IS THERE AND CANNOT BE READ MAKES
            * NO TAB. It made a tab with an empty sheet under the file's name and said nothing.
            * Asked as the typed load into the window asks it (load_refused_there(), actions.c,
            * issue 2030: the sentence of File > Open), before any question, and only of a line
            * a person typed (typed_load_asks()): a script's line, the keys of the reopen
            * shortcuts and a session with no display are answered as before; a name that is
            * not there still starts a cell in a new tab. In an untouched untitled window the
            * line loads into that window (below) and the typed load refuses it there itself,
            * so it is not asked twice. The line is noted as one that did not run, for the
            * session log. */
           if(has_x && !(is_pristine_untitled() && tcl_braceable(f)) &&
              typed_load_asks() && load_refused_there(f)) {
             typed_line_declined();
             continue;
           }
           if(full) { /* nothing is asked */ }
           else if(check_loaded(f, win_path) && xctx->current_win_path && strcmp(win_path, xctx->current_win_path)) {
             /* issue 2109: not when File > Open asked this box at this press and was answered OK */
             if(!already_open_answered(f) && !already_open_box(f)) continue; /* issue 1954: asked as before, with the one text */
           }
           /* issue 1954, the two new cases, at a door a hand uses only; the case above is as it was */
           else {
             /* -lastopened and -lastclosed (reopen): the flag is the mark of a door a hand uses */
             int go;
             if(reopen) tcleval("hand_mark_push");
             go = already_open_ask(f, 1);
             if(reopen) tcleval("hand_mark_pop");
             if(!go) continue;
           }
           /* reuse a pristine untitled scratch buffer rather than leaving it
            * orphaned beside the file being opened (editor behavior). Only when the
            * path can be safely brace-wrapped; otherwise fall through to new_schematic
            * (which takes f as a C string, no Tcl quoting) so a brace/backslash in the
            * path can't corrupt the load command (issue 0022). */
           {
             /* issue 1959: asked now, before the open moves the mark's script */
             int hand = has_x && (reopen || !strcmp(tcleval("already_open_by_hand"), "1"));
             if(is_pristine_untitled() && tcl_braceable(f)) tclvareval("xschem load {", f, "}", NULL);
             else {
               Xschem_ctx *asked_in = xctx;
               new_schematic(force_window ? "create_window" : "create", "noconfirm", f, 1);
               no_tab = (xctx == asked_in); /* issue 2000: refused (every place taken) */
             }
             /* issue 1959: the offer of an earlier session's autosave file, at a door a hand uses */
             if(hand && xctx && xctx->sch[xctx->currsch] && !strcmp(xctx->sch[xctx->currsch], f)) {
               tcl_call("xschem_recover_backup", xctx->sch[xctx->currsch], NULL, NULL);
             }
           }
           tcl_call("update_recent_file", f, NULL, NULL);
           /* a reopen-shortcut new-window open is read mode by default, like the in-window reopen.
            * issue 2000: not when no tab was made: the tab in front is then the one the door was
            * pressed in, and it stays as it was */
           if(reopen && !no_tab && xctx && !xctx->readonly) { xctx->readonly = 1; set_modify(-1); }
          } else {
            new_schematic(force_window ? "create_window" : "create", NULL, NULL, 1);
          }
        }
      } else {
        tcleval("load_file_dialog {Load file} *.\\{sch,sym,tcl\\} INITIALLOADDIR");
        if(tclresult()[0]) {
          my_snprintf(f, S(f), "%s", tclresult());
        } else {
          cancel = 1;
        }
        /* issue 1954, the two new cases on the file dialog's road into a new window. The dialog's
         * button is a door a hand uses, so the request is marked here. The older case (another
         * window SHOWS the sheet) was never asked on this road and is not asked now. */
        if(!cancel && f[0] && has_x) {
          char fa[PATH_MAX + 100];
          char wp[WINDOW_PATH_SIZE];
          my_strncpy(fa, abs_sym_path(f, ""), S(fa));
          /* issue 1995: a name the file dialog gave that cannot be read makes no tab (File >
           * Open in new window, Alt+O); a name given to the command is as it was */
          if(load_refused_unreadable("open", fa)) cancel = 1;
          /* issue 2075: nothing is asked for a tab that cannot be made (every place taken);
           * the maker below says the sentence */
          else if(!(is_pristine_untitled() && tcl_braceable(f)) && no_place_left(0)) { /* nothing is asked */ }
          else if(!(check_loaded(fa, wp) && xctx->current_win_path && strcmp(wp, xctx->current_win_path))) {
            int go;
            tcleval("hand_mark_push");
            go = already_open_ask(fa, 1);
            tcleval("hand_mark_pop");
            if(!go) cancel = 1;
          }
        }
        if(!cancel) {
          if(f[0]) {
           dbg(1, "f=%s\n", f);
           /* reuse a pristine untitled scratch buffer (editor behavior); brace-wrap
            * only when safe, else fall through to new_schematic (issue 0022) */
           if(is_pristine_untitled() && tcl_braceable(f)) tclvareval("xschem load {", f, "}", NULL);
           else new_schematic("create", "noconfirm", f, 1);
           /* action-log (file-menu plan): dialog-resolved new-window open;
            * the with-filename arm above is the replay form and stays silent */
           if(tcl_braceable(f)) log_action("xschem load_new_window {%s}", f);
           tcl_call("update_recent_file", f, NULL, NULL);
           /* issue 1959: the file dialog's button is a door a hand uses: the offer of an earlier
            * session's autosave file, when the sheet asked for is the one in front now */
           if(has_x && xctx && xctx->sch[xctx->currsch]) {
             char fo[PATH_MAX + 100];
             my_strncpy(fo, abs_sym_path(f, ""), S(fo));
             if(!strcmp(xctx->sch[xctx->currsch], fo)) {
               tcl_call("xschem_recover_backup", xctx->sch[xctx->currsch], NULL, NULL);
             }
           }
          } else {
            new_schematic("create", NULL, NULL, 1);
          }
        }
      }
      Tcl_ResetResult(interp);
    }

    /* log f
     *   If 'f' is given output stderr messages to file 'f'
     *   if 'f' is not given and a file log is open, close log
     *   file and resume logging to stderr */
    else if(!strcmp(argv[1], "log"))
    { /* added check to avoid multiple open */
      if(argc > 2 && errfp == stderr ) {
        char f[PATH_MAX + 100];
        FILE *fp;

        /* issue 0816: `~/` is expanded in C. This used to be
         * `regsub {^~/} {<path>} {<home>/}` handed to tcleval(), which SPLICES
         * the path into a Tcl script inside a brace group -- a path containing
         * `}` closed the group and the rest of it EXECUTED (measured on this
         * verb). expand_tilde() (util.c) is the same transformation with nothing
         * to escape from, and it is tilde-ONLY, exactly as the regsub was: a
         * brace-quoted word never did variable substitution either. */
        expand_tilde(argv[2], f, (int)S(f));
        fp = fopen(f, "w");
        if(fp) errfp = fp;
        else dbg(0, "xschem log: problems opening file %s\n", f);
    }
      else if(argc==2 && errfp != stderr) { fclose(errfp); errfp=stderr; }
    }

    /* log_action [-noecho] text
     *   Append 'text' as one line to the ACTION log (Xschem.log, the replayable
     *   session record -- distinct from the 'log'/'log_write' debug stream) and
     *   mirror it to the CIW log pane. With -noecho the line goes to the file
     *   only: used by the CIW command entry, which echoes typed commands itself.
     *   No-op when action logging is disabled. */
    else if(!strcmp(argv[1], "log_action"))
    {
      /* -emitted: report whether the core self-logged the just-run command, so a
       * Tcl wrapper can skip its own duplicate line (self-log-at-core dedup). */
      if(argc > 2 && !strcmp(argv[2], "-emitted")) {
        Tcl_SetResult(interp, actionlog_cmd_logged ? "1" : "0", TCL_STATIC);
        return TCL_OK;
      }
      if(argc > 3 && !strcmp(argv[2], "-noecho")) log_action_noecho("%s", argv[3]);
      /* -result/-error TEXT: record command OUTPUT as source-able comment lines
       * (D1, issue 0070); the pane echo is done by the Tcl caller. */
      else if(argc > 3 && !strcmp(argv[2], "-result")) log_output(0, argv[3]);
      else if(argc > 3 && !strcmp(argv[2], "-error"))  log_output(1, argv[3]);
      /* -suppressecho 0|1: while 1, a core self-log writes the file but not the
       * CIW mirror (the CIW entry already echoed the typed input line). */
      else if(argc > 3 && !strcmp(argv[2], "-suppressecho")) actionlog_suppress_echo = atoi(argv[3]);
      /* -suppress push|pop: re-entrant scope guard (issue 0071 Refactor A step 2).
       * Wrap a REPLAY (source a log with the log still OPEN) or a COMPOSITE op so
       * its sub-lines re-EXECUTE but do NOT re-LOG. A DEPTH COUNTER -> nested
       * scopes (replay { composite { core } }) stay suppressed until the OUTERMOST
       * pop. This is the SAFE surface (`replay_action_log`, xschem.tcl, uses it);
       * `xschem set actionlog_suppress N` below is the absolute (hard-reset) form.
       * NOT self-logged and never mints a line -- a control command, and once >0
       * every log_action is a no-op anyway. Distinct from -suppressecho (which
       * still writes the file). */
      else if(argc > 3 && !strcmp(argv[2], "-suppress")) {
        if(!strcmp(argv[3], "push"))      actionlog_suppress_push();
        else if(!strcmp(argv[3], "pop"))  actionlog_suppress_pop();
        else actionlog_suppress = atoi(argv[3]);   /* -suppress 0|1 absolute */
      }
      /* -reset: clear the dedup flag before a wrapper evaluates a command. */
      /* issue 2117: `-reset` is where a typed line of the Command window and a menu's pick BEGIN
       * (ciw_exec, menu_invoke_logged, menu_action_logged), before their command runs: a line
       * they write is theirs, not the line of the start of a thing that was already in hand */
      else if(argc > 2 && !strcmp(argv[2], "-reset")) { actionlog_cmd_logged = 0; hand_start_event(); }
      /* -nothing: THIS PICK'S WHOLE RECORD IS NO LINE (issue 2032). The dedup flag is raised
       * with nothing written, so that the wrappers which log a pick only when nothing logged
       * itself (menu_action_logged, menu_invoke_logged in action_registry.tcl) add no line:
       * the Save as form given up at File > Save on a never-saved sheet. */
      else if(argc > 2 && !strcmp(argv[2], "-nothing")) actionlog_cmd_logged = 1;
      /* (issue 0207) A value-taking flag with its VALUE MISSING must NOT fall through to the
       * bare-line arm below. Every flag arm above is gated on argc > 3, so
       * `xschem log_action -result` with no text used to write the literal line `-result`
       * into Xschem.log -- and replaying that file then executes `-result` as a command and
       * aborts the `source`. The ASE seam (ase::echo, src/ase.tcl) calls this API from ~80
       * catch-wrapped sites with variable-derived text, so a legitimately empty variable made
       * it reachable. A missing value now logs NOTHING, which is the honest meaning of an
       * empty message. Only the KNOWN value-taking flags are swallowed: an unrecognised
       * argv[2] still reaches the bare-line arm, as before. */
      else if(argc > 2 && (!strcmp(argv[2], "-noecho")       || !strcmp(argv[2], "-result") ||
                           !strcmp(argv[2], "-error")        || !strcmp(argv[2], "-suppressecho") ||
                           !strcmp(argv[2], "-suppress"))) { /* flag without a value: no-op */ }
      else if(argc > 2) log_action("%s", argv[2]);
      Tcl_ResetResult(interp);
    }

    /* load_symbol [symbol_file]
     *   Load specified symbol_file
     *   Returns:
     *     >= 0: symbol is already loaded or has been loaded
     *     <  0: symbol was not loaded
     */
    else if(!strcmp(argv[1], "load_symbol") )
    {
      int res = -2;
      struct stat buf;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        int i = get_symbol(rel_sym_path(argv[2]));
        if(i < 0 ) {
          if(!stat(argv[2], &buf)) { /* file exists */
            res = load_sym_def(rel_sym_path(argv[2]), NULL);
            if(res == 0) res = -1;
          } else {
            res = -3;
          }
        } else {
          res = 1;
        }
      }
      Tcl_SetResult(interp, my_itoa(res), TCL_VOLATILE);
    }

    /* log_write text
     *   write given string to log file, so tcl can write messages on the log file
     */
    else if(!strcmp(argv[1], "log_write"))
    {
      if(argc > 2) {
        dbg(0, "%s\n", argv[2]);
      }
    }

    /* logic_get_net net_name
     *   Get logic state of net named 'net_name'
     *   Returns 0, 1, 2, 3 for logic levels 0, 1, X, Z or nothing if no net found.
     */
    else if(!strcmp(argv[1], "logic_get_net"))
    {
      static char s[2];

      my_strncpy(s, "2", S(s));
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      Tcl_ResetResult(interp);
      if(argc > 2) {
        Hilight_hashentry  *entry;
        entry = bus_hilight_hash_lookup(argv[2], 0, XLOOKUP);
        if(entry) {
          switch(entry->value) {
            case -5:
            s[0] = '1';
            break;
            case -12:
            s[0] = '0';
            break;
            case -1:
            s[0] = '2'; /* Unknown (X) */
            break;
            case -13:
            s[0] = '3'; /* Hi-Z (Z) */
            break;
            default:
            s[0] = '2';
            break;
          }
        }
        Tcl_SetResult(interp, s, TCL_VOLATILE);
      }
    }

    /* logic_set_net net_name n [num]
     *   set 'net_name' to logic level 'n' 'num' times.
     *   'n':
     *       0  set to logic value 0
     *       1  set to logic value 1
     *       2  set to logic value X
     *       3  set to logic value Z
     *      -1  toggle logic valie (1->0, 0->1)
     *   the 'num' parameter is essentially useful only with 'toggle' (-1)  value
     */
    else if(!strcmp(argv[1], "logic_set_net"))
    {
      int num =  1;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 4 ) num = atoi(argv[4]);
      if(argc > 3) {
        int n;
        if(!scheduler_logic_level(interp, "logic_set_net", argv[3], &n)) return TCL_ERROR;
        logic_set(n, num, argv[2]);
      }
      Tcl_ResetResult(interp);
    }

    /* logic_set n [num]
     *   set selected nets, net labels or pins to logic level 'n' 'num' times.
     *   'n':
     *       0  set to logic value 0
     *       1  set to logic value 1
     *       2  set to logic value X
     *       3  set to logic value Z
     *      -1  toggle logic valie (1->0, 0->1)
     *   the 'num' parameter is essentially useful only with 'toggle' (-1)  value
     */
    else if(!strcmp(argv[1], "logic_set"))
    {
      int num =  1;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 3 ) num = atoi(argv[3]);
      if(argc > 2) {
        int n;
        if(!scheduler_logic_level(interp, "logic_set", argv[2], &n)) return TCL_ERROR;
        logic_set(n, num, NULL);
      }
      Tcl_ResetResult(interp);
    }

    /* libraries
     *   Read-only library registry query (library-manager Phase 1). Returns a
     *   Tcl list of {name path} pairs for every defined library. The registry =
     *   library.defs files listed in $XSCHEM_LIBRARY_DEFS plus auto-discovered
     *   dirs carrying a library.tag on the search path. Implemented in Tcl
     *   (src/library_defs.tcl); see doc/claude/code_analysis/library_manager_design.md. */
    else if(!strcmp(argv[1], "libraries"))
    {
      tcleval("library_list");
    }

    /* library <name>
     *   Absolute path of the named library, or "" if it is not defined. */
    else if(!strcmp(argv[1], "library"))
    {
      /* issue 0831 -- the library name is argv DATA (see tcl_call(), util.c). */
      if(argc > 2) tcl_call("library_resolve", argv[2], NULL, NULL);
      else Tcl_ResetResult(interp);
    }

    /* lib_cells <library>
     *   Sorted list of cells in a library (subdirs holding a view directory).
     *   Backs the Library Manager tree (library-manager Phase 7a). */
    else if(!strcmp(argv[1], "lib_cells"))
    {
      /* issue 0831 -- the library name is argv DATA (see tcl_call(), util.c). */
      if(argc > 2) tcl_call("library_cells", argv[2], NULL, NULL);
      else Tcl_ResetResult(interp);
    }

    /* library_manager [lcv]
     *   Open the Library Manager window (or, if already open, raise it and move
     *   focus into it -- see libmgr::open). Logs itself so the launch is a
     *   replayable action (CIW + Xschem.log) and can be bound to a key.
     *   The optional argument is a list: a single element is a library name; a
     *   {lib cell} or {lib cell view} list pre-selects and scrolls to that
     *   entry -- handy for locating a cell (e.g. `xschem library_manager
     *   [xschem get_inst_lcv]`). See doc/claude/specs/library_manager_launch.md. */
    else if(!strcmp(argv[1], "library_manager"))
    {
      if(has_x) {
        /* Log the argument-bearing form so the CIW / action-log line reproduces the
         * located cell (issue 0055), not just "open the manager". The lcv is one Tcl
         * list arg -- brace it, matching the adjacent libmgr::open call. */
        if(argc > 2) {
          log_action("xschem library_manager {%s}", argv[2]);
          /* issue 0831 -- the lcv list is argv DATA (see tcl_call(), util.c). */
          tcl_call("libmgr::open", argv[2], NULL, NULL);
        } else {
          log_action("xschem library_manager");
          tcleval("libmgr::open");
        }
      }
    }
    else { *cmd_found = 0;}
  return TCL_OK;
}

/* `xschem m...` commands, moved verbatim from the xschem() dispatcher
 * (dispatcher decomposition batch 3). Sets *cmd_found = 0 when argv[1]
 * matches no command in this group; early returns propagate unchanged. */
static int xschem_cmds_m(Tcl_Interp *interp, int argc, const char *argv[], int *cmd_found)
{
    /* make_sch
     *   Make a schematic from selected symbol */
    if(!strcmp(argv[1], "make_sch")) /* make schematic from selected symbol 20171004 */
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      create_sch_from_sym(); /* self-logs `xschem make_sch` at its core on success */
      Tcl_ResetResult(interp);
    }

    /* make_sch_from_sel
     *   Create an LCC instance from selection and place it instead of selection
     *   also ask if a symbol (.sym) file needs to be created */
    else if(!strcmp(argv[1], "make_sch_from_sel"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /* mutates current buffer (delete selection + place LCC symbol) -> refuse on
       * read-only (issue 0041 hole; the Ctrl+H registered action now also carries
       * mutates=1). */
      if(scheduler_readonly_reject(interp, "make_sch_from_sel")) return TCL_ERROR;
      make_schematic_symbol_from_sel(); /* self-logs at its core on the real edit only */
      Tcl_ResetResult(interp);
    }

    /* make_symbol
     *   From current schematic (circuit.sch) create a symbol (circuit.sym)
     *   using ipin.sym, opin.sym, iopin.sym in schematic
     *   to deduce symbol interface pins. */
    else if(!strcmp(argv[1], "make_symbol"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(has_x) tcleval("tk_messageBox -type okcancel -parent [xschem get topwindow] "
                        "-message {do you want to make symbol view ?}");
      if(!has_x || strcmp(tclresult(), "ok")==0) {
        /* don't overwrite a read-only schematic on disk (0041 sibling hole): the
         * on-disk file already matches the buffer since read-only blocks edits, so
         * the symbol still generates from it. make_symbol() self-logs. */
        if(!xctx->readonly) save_schematic_asked(xctx->sch[xctx->currsch]); /* issue 2028 */
        make_symbol();
      }
      Tcl_ResetResult(interp);
    }

    /* merge [f]
     *   Merge another file. if 'f' not given prompt user. */
    else if(!strcmp(argv[1], "merge"))
    {
      char f[PATH_MAX + 100];
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(scheduler_readonly_reject(interp, "merge")) return TCL_ERROR;
      if(argc < 3) {
        merge_file(0, "");  /* 2nd param not used for merge 25122002 */
      }
      else {
        /* issue 0816: `~/` is expanded in C. This used to be
         * `regsub {^~/} {<path>} {<home>/}` handed to tcleval(), which SPLICES
         * the path into a Tcl script inside a brace group -- a path containing
         * `}` closed the group and the rest of it EXECUTED (measured on this
         * verb). expand_tilde() (util.c) is the same transformation with nothing
         * to escape from, and it is tilde-ONLY, exactly as the regsub was: a
         * brace-quoted word never did variable substitution either. */
        expand_tilde(argv[2], f, (int)S(f));
        merge_file(0, f);
      }
      Tcl_ResetResult(interp);
    }

    /* move_instance inst x y rot flip [nodraw] [noundo]
     *   resets instance coordinates, and rotaton/flip. A dash will keep existing value
     *   if 'nodraw' is given do not draw the moved instance
     *   if 'noundo' is given operation is not undoable
     * Routes through the perform_action boundary (Refactor B atom 19 -- the NINETEENTH per-verb
     * migration, a HIGHER-FRICTION coverage gain now the friction-free pool is EMPTY; a PURE SCRIPTED
     * instance-reposition verb with an INLINE mutation body, a CONDITIONAL noundo/nodraw push/draw (the
     * C5 sub-mode) and an instance-name referent). run_core MOVES the WHOLE INLINE body IN -- the argc<7
     * "needs: inst x y rot flip [nodraw] [noundo]" validation (early TCL_ERROR BEFORE any mutation, which
     * also prevents an OOB argv read in core_log_action on a short call), the nodraw/noundo flag parse,
     * the get_instance "instance not found" validation, the CONDITIONAL single push_undo (`if(undo)`,
     * owned here -- no self-undo core), the dashed x/y/rot/flip sets, symbol_bbox + prep-flag resets, and
     * the CONDITIONAL `if(dr) draw()`. core_log_action logs the FAITHFUL FULL CALL `xschem move_instance
     * <inst> <x> <y> <rot> <flip> [nodraw] [noundo]` (via log_action_argv/Tcl_Merge, instance name
     * metachar-safe, a `mi` array distinct from av/ev/pp; nodraw/noundo LOGGED not gated -- the wire_cut
     * noalign approach, since there is NO internal machinery caller, unlike replace_symbol's fast) on
     * success only. The mutation body is INLINE so it is strictly 1:1 with the verb (C3). The !xctx guard
     * + the per-verb scheduler_readonly_reject are DROPPED (the boundary re-checks both -- a readonly
     * CONSOLIDATION, not a new gate: the old branch already refused on a read-only cell, and the readonly
     * guard test locks it). NO set_modify (the branch had none). No scattered readonly/log/push_undo here. */
    else if(!strcmp(argv[1], "move_instance"))
      return perform_action("move_instance", argc, argv);
    /* move_objects [dx dy] [kissing] [stretch]
     *   Start a move operation on selection and let user terminate the operation in the GUI
     *   if kissing is given add nets to pins that touch other instances or nets
     *   if stretch is given stretch connected nets to follow instace pins
     *   if dx and dy are given move by that amount. */
    else if(!strcmp(argv[1], "move_objects"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(scheduler_readonly_reject(interp, "move_objects")) return TCL_ERROR;
      /* Headless incremental-drag seam (incremental_wire_reroute.md Phase II). Drive a stretch
       * drag one snap step at a time -- the way the GUI does on each Motion event -- so a test can
       * commit the SAME gesture BOTH stepwise (a move_objects(RUBBER) per snap grid) and one-shot
       * at release, and assert the resulting .sch is byte-identical. Sub-verbs:
       *   move_objects start <ax> <ay> [kissing] [stretch]  arm + move_objects(START) at anchor
       *   move_objects step  <x>  <y>                        one move_objects(RUBBER) at (x,y)
       *   move_objects end   [<dx> <dy>]                     move_objects(END) (explicit delta if given)
       * The one-shot release form `move_objects <dx> <dy> [kissing] [stretch]` is the final else. */
      if(argc > 2 && !strcmp(argv[2], "start")) {
        int i, k2 = 0, s2 = 0;
        for(i = 5; i < argc; i++) {                 /* flags after the two anchor coords */
          if(!strcmp(argv[i], "kissing")) k2 = 1;
          else if(!strcmp(argv[i], "stretch")) s2 = 1;
        }
        if(argc > 4) { xctx->mousex_snap = atof(argv[3]); xctx->mousey_snap = atof(argv[4]); }
        if(k2) xctx->connect_by_kissing = 2;        /* arm BEFORE select_attached_nets (tap-arm skip) */
        if(s2) select_attached_nets();
        move_objects(START, 0, 0, 0);
        /* START does not initialise x2/y2; seed them to the anchor so the first `step`
         * (necessarily a different snap) always passes the RUBBER no-motion guard. */
        xctx->x2 = xctx->x1; xctx->y2 = xctx->y1;
      }
      else if(argc > 2 && !strcmp(argv[2], "step")) {
        if(argc > 4) { xctx->mousex_snap = atof(argv[3]); xctx->mousey_snap = atof(argv[4]); }
        move_objects(RUBBER, 0, 0, 0);
      }
      else if(argc > 2 && !strcmp(argv[2], "end")) {
        if(argc > 4) move_objects(END, 0, atof(argv[3]), atof(argv[4]));
        else         move_objects(END, 0, 0, 0);
      }
      else if(argc > 2 && !strcmp(argv[2], "abort")) {
        move_objects(ABORT, 0, 0, 0);
      }
      else {
        int nparam = 0, kissing = 0, stretch = 0, i;
        int rot = 0, flip = 0, rotl = 0, has_anchor = 0, k;
        double ax = 0.0, ay = 0.0;
        if(argc > 2) {
          for(i = 2; i < argc; i++) {
            if(!strcmp(argv[i], "kissing")) {kissing = 1; nparam++;}
            if(!strcmp(argv[i], "stretch")) {stretch = 1; nparam++;}
          }
        }
        /* issue 0266: refuse an argument shape this form cannot mean, instead of letting atof()
         * turn the typo into a 0.0 delta or letting the argument COUNT alone arm a deferred menu
         * move. PLACEMENT IS LOAD-BEARING: this sits BEFORE the two side effects below, so a
         * rejected line leaves no connect_by_kissing arm and no select_attached_nets() selection
         * growth behind (test_paste_modify_flag_0244.tcl F15 is the witness). See the rejecter's
         * header comment for the four measured silent wrong answers it closes. */
        if(move_objects_args_reject(interp, argc, argv, nparam)) return TCL_ERROR;
        /* arm kissing BEFORE select_attached_nets so the latter can see it and skip
         * grabbing a through-run tap arm (a stub will replace it). See wire_through_tap_arm(). */
        if(kissing) xctx->connect_by_kissing = 2;
        if(stretch) select_attached_nets();
        if(argc > 3 + nparam) {
          /* mid-move rotate/flip replay (issue 0069 atom 13): optional `rot flip [local]
           * [-anchor ax ay]` after the delta, mirroring the paste arm. `local` = per-object
           * pivot (ROTATELOCAL); `-anchor` pins the shared group-rotate pivot (x1/y1) that a
           * replay's START would otherwise seed from the replay-time cursor. Guarded so a
           * plain `move_objects dx dy [kissing]` line parses identically to before. */
          k = 4;
          if(argc > 5 && argv[4][0] != '-' && argv[5][0] != '-' &&
             strcmp(argv[4], "kissing") && strcmp(argv[4], "stretch") &&
             strcmp(argv[5], "kissing") && strcmp(argv[5], "stretch")) {
            rot = atoi(argv[4]) & 0x3;
            flip = atoi(argv[5]) & 0x1;
            k = 6;
            if(argc > k && !strcmp(argv[k], "local")) { rotl = 1; k++; }
          }
          for(; k < argc; k++) {
            if(!strcmp(argv[k], "-anchor") && k + 2 < argc) {
              ax = atof(argv[k + 1]); ay = atof(argv[k + 2]); has_anchor = 1; k += 2;
            }
          }
          move_objects(START,0,0,0);
          /* unconditional: the line is the FULL transform record -- a stale rotatelocal /
           * move_rot from a prior gesture must not leak into this one (paste-arm discipline) */
          xctx->move_rot = (short)rot;
          xctx->move_flip = (short)flip;
          xctx->rotatelocal = (short)rotl;
          if(has_anchor) { xctx->x1 = ax; xctx->y1 = ay; }
          move_objects( END,0,atof(argv[2]), atof(argv[3]));
        }
        else {
          /* MENU "Move objects" arms a DEFERRED move (mouse over the menu); the canvas click
           * starts it. The M KEY is made immediate separately in callback.c case 'm'. */
          xctx->ui_state |= MENUSTART;
          xctx->ui_state2 = MENUSTARTMOVE;
        }
      }
      Tcl_ResetResult(interp);
    }
    /* my_strtok_r str delim quote keep_quote
     * test for my_strtok_r() function */
    else if(!strcmp(argv[1], "my_strtok_r"))
    {
      if(argc > 5) {
        char *strcopy = NULL, *strptr = NULL, *saveptr = NULL, *tok;

        my_strdup2(_ALLOC_ID_, &strcopy, argv[2]);
        strptr = strcopy;

        while( (tok = my_strtok_r(strptr, argv[3], argv[4], atoi(argv[5]), &saveptr)) ) {
          strptr = NULL;
          Tcl_AppendResult(interp, "{", tok, "}\n", NULL);
        }
        my_free(_ALLOC_ID_, &strptr);

      }
    }
    else { *cmd_found = 0;}
  return TCL_OK;
}

/* `xschem n...` commands, moved verbatim from the xschem() dispatcher
 * (dispatcher decomposition batch 3). Sets *cmd_found = 0 when argv[1]
 * matches no command in this group; early returns propagate unchanged. */
/* --- net-as-object read API (step-3 direction (c2)) -----------------------
 * A net is DERIVED — no struct, no array, no id of its own. Its durable handle
 * is the stable id of a wire or label-instance ON it (an "anchor"); resolving
 * an anchor re-runs connectivity and yields the net's CURRENT token + members.
 * These helpers are READ-ONLY and assume the caller has already run
 * prepare_netlist_structs(0) (and rebuild_selected_array() if it reads the
 * selection) — the §2c coherence rule (tcl_introspection_wire.md, NC3).
 * See doc/claude/code_analysis/net_identity_decision.md (c2, ratified). */

/* Resolve a net selector to its current net token, or NULL if it does not
 * resolve (dangling anchor / unknown pin). 'base' is the argv index of the
 * first selector word. Forms:
 *   @wire <id>        -> the net wire-id <id> is on (xctx->wire[i].node)
 *   @inst <id> <pin>  -> the net at instance-id <id>'s named pin
 *   <token>           -> the token itself (a net name; the human form)
 * The returned pointer is owned by xctx (.node) or argv — do NOT free it; it is
 * valid only until the next connectivity rebuild. */
static const char *net_selector_token(int argc, const char *argv[], int base)
{
  if(base >= argc) return NULL;
  if(!strcmp(argv[base], "@wire")) {
    int i;
    if(base + 1 >= argc) return NULL;
    i = wire_index_from_id((unsigned int)strtoul(argv[base + 1], NULL, 10));
    if(i < 0) return NULL;
    return xctx->wire[i].node;                 /* may be NULL: wire on no net */
  } else if(!strcmp(argv[base], "@inst")) {
    int i, p, no_of_pins;
    if(base + 2 >= argc) return NULL;
    i = inst_index_from_id((unsigned int)strtoul(argv[base + 1], NULL, 10));
    if(i < 0 || xctx->inst[i].ptr < 0) return NULL;
    no_of_pins = xctx->sym[xctx->inst[i].ptr].rects[PINLAYER];
    for(p = 0; p < no_of_pins; p++) {
      if(!strcmp(get_tok_value(xctx->sym[xctx->inst[i].ptr].rect[PINLAYER][p].prop_ptr, "name", 0),
                 argv[base + 2])) break;
    }
    if(p >= no_of_pins) return NULL;            /* no such pin */
    if(xctx->inst[i].node && xctx->inst[i].node[p]) return xctx->inst[i].node[p];
    return NULL;
  } else {
    return argv[base];                          /* a net name (token) */
  }
}

/* Append the bare descriptor of the net named 'token' to the interp result:
 *   name {<token>} nwires N npins M anchor {wire <id>} | {inst <id> <pin>} | {}
 * Counts wire segments and instance pins on the net; the anchor prefers a
 * label/pin DRIVER (lowest instance id, the net's authority per §2d), else the
 * lowest-id wire, else {} (an anchorless net). Ids are stable step-1/2 ids. */
static void net_emit_descriptor(Tcl_Interp *interp, const char *token)
{
  int i, p, no_of_pins, nwires = 0, npins = 0;
  int anc_wire_id = -1;                          /* lowest wire id on the net */
  int anc_inst_id = -1;                          /* lowest label/pin driver id */
  const char *anc_pin = NULL;
  char buf[512];
  for(i = 0; i < xctx->wires; i++) {
    if(xctx->wire[i].node && !strcmp(xctx->wire[i].node, token)) {
      nwires++;
      if(anc_wire_id < 0 || (int)xctx->wire[i].id < anc_wire_id) anc_wire_id = (int)xctx->wire[i].id;
    }
  }
  for(i = 0; i < xctx->instances; i++) {
    const char *type;
    if(xctx->inst[i].ptr < 0 || !xctx->inst[i].node) continue;
    type = xctx->sym[xctx->inst[i].ptr].type;
    no_of_pins = xctx->sym[xctx->inst[i].ptr].rects[PINLAYER];
    for(p = 0; p < no_of_pins; p++) {
      if(xctx->inst[i].node[p] && !strcmp(xctx->inst[i].node[p], token)) {
        npins++;
        if(type && IS_LABEL_SH_OR_PIN(type) &&
           (anc_inst_id < 0 || (int)xctx->inst[i].id < anc_inst_id)) {
          anc_inst_id = (int)xctx->inst[i].id;
          anc_pin = get_tok_value(xctx->sym[xctx->inst[i].ptr].rect[PINLAYER][p].prop_ptr, "name", 0);
        }
      }
    }
  }
  if(anc_inst_id >= 0)
    my_snprintf(buf, S(buf), "name {%s} nwires %d npins %d anchor {inst %d %s}",
                token, nwires, npins, anc_inst_id, anc_pin ? anc_pin : "");
  else if(anc_wire_id >= 0)
    my_snprintf(buf, S(buf), "name {%s} nwires %d npins %d anchor {wire %d}",
                token, nwires, npins, anc_wire_id);
  else
    my_snprintf(buf, S(buf), "name {%s} nwires %d npins %d anchor {}",
                token, nwires, npins);
  Tcl_AppendResult(interp, buf, NULL);
}

/* Add 'tok' to the distinct-token list (*seen, *nseen) if non-empty and not
 * already present. Stores the pointer (owned by xctx), not a copy; used by
 * `xschem nets` to dedup. Returns 1 if newly added, 0 otherwise. */
static int net_token_add(const char ***seen, int *nseen, const char *tok)
{
  int k;
  if(!tok || !tok[0]) return 0;
  for(k = 0; k < *nseen; k++) if(!strcmp((*seen)[k], tok)) return 0;
  my_realloc(_ALLOC_ID_, seen, (*nseen + 1) * sizeof(char *));
  (*seen)[*nseen] = tok;
  (*nseen)++;
  return 1;
}

static int xschem_cmds_n(Tcl_Interp *interp, int argc, const char *argv[], int *cmd_found)
{
    /* net <selector>
     *   Return the uniform descriptor of ONE net, or "" if it does not resolve.
     *   A net is derived, so it is addressed by an ANCHOR (a stored-object
     *   handle on it) or by its current name. <selector> is one of
     *     @wire <id>          the net the wire with stable id <id> is on
     *     @inst <id> <pin>    the net at instance-id <id>'s named pin
     *     <token>             by current net name (the human form; may alias)
     *   The descriptor is {name {<tok>} nwires N npins M anchor {wire <id>} |
     *   {inst <id> <pin>} | {}}. Read-only. See `xschem nets` /
     *   `xschem net_members`; doc/claude/code_analysis/net_identity_decision.md (c2). */
    if(!strcmp(argv[1], "net"))
    {
      const char *token;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 3) {
        Tcl_SetResult(interp, "xschem net needs a selector "
                      "(@wire <id> | @inst <id> <pin> | <token>)", TCL_STATIC);
        return TCL_ERROR;
      }
      prepare_netlist_structs(0);
      Tcl_ResetResult(interp);  /* prepare_netlist_structs leaves "0" in result */
      token = net_selector_token(argc, argv, 2);
      if(token) net_emit_descriptor(interp, token);
      /* else leave the result empty — a dangling anchor / unknown net */
    }

    /* net_hilight_test_now <ms> [<win>]
     *   TEST HOOK (Pass 2a): force the net-highlight blink phase to a fixed time so a render
     *   can deterministically sample an ON-phase vs OFF-phase frame. A negative <ms> (or no
     *   arg) turns the override off (back to wall-clock). Never used in production.
     *   The forced time is per-Xschem_ctx; the optional <win> sets it on THAT window's context
     *   (Phase-A borrow) so a background window's animation frame can be driven from the front
     *   (multi-window anim, Phase C). */
    else if(!strcmp(argv[1], "net_hilight_test_now"))
    {
      char *endp = NULL;
      double ms;
      Xschem_ctx *borrowed = NULL;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /* strtod (not atof) so a non-numeric arg is rejected rather than parsed as 0.0, which
       * would silently activate the override at t=0 instead of erroring. */
      if(argc > 2) ms = strtod(argv[2], &endp);
      else { ms = -1.0; endp = NULL; }
      if(argc > 2 && (endp == argv[2] || *endp != '\0')) {
        Tcl_SetResult(interp, "net_hilight_test_now: <ms> must be a number", TCL_STATIC);
        return TCL_ERROR;
      }
      /* an explicit <win> that names no open window must error, not silently force the time on
       * the FRONT context (borrow -> NULL is "already current" OR "unknown"; disambiguate). */
      if(argc > 3 && !net_hilight_win_known(argv[3])) {
        Tcl_SetResult(interp, "net_hilight_test_now: unknown window path", TCL_STATIC);
        return TCL_ERROR;
      }
      if(argc > 3) borrowed = net_hilight_borrow_ctx(argv[3]);
      if(ms >= 0.0) {
        xctx->net_hilight_test_active = 1;
        xctx->net_hilight_test_ms = ms;
      } else {
        xctx->net_hilight_test_active = 0;
        xctx->net_hilight_test_ms = 0.0;
      }
      net_hilight_restore_ctx(borrowed);
      Tcl_ResetResult(interp);
    }

    /* net_hilight_anim_update_all
     *   (Re)evaluate and arm/cancel the net-highlight animation tick for EVERY open window
     *   (multi-window anim, Phase D). Thin Tcl entry to the C fan-out so a change to a GLOBAL
     *   animation input (e.g. toggling the net_hilight_animate kill-switch) refreshes all
     *   windows, not just the front. Background tabs are skipped inside the fan-out. */
    else if(!strcmp(argv[1], "net_hilight_anim_update_all"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      net_hilight_anim_update();
      Tcl_ResetResult(interp);
    }

    /* net_hilight_sync_suspend / net_hilight_sync_resume
     *   Bracket a bulk-highlight loop (many `xschem hilight_netname` in a row) so the expensive
     *   cross-window descend-child sync runs ONCE at the end instead of per net (issue 0073 §9d /
     *   review perf). Nestable (counter). The Tcl caller MUST pair them with a catch so a mid-loop
     *   error still resumes (else the counter stays >0 and suppresses all later syncs). */
    else if(!strcmp(argv[1], "net_hilight_sync_suspend"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      net_hilight_sync_suspend();
      Tcl_ResetResult(interp);
    }
    else if(!strcmp(argv[1], "net_hilight_sync_resume"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      net_hilight_sync_resume();
      Tcl_ResetResult(interp);
    }

    /* net_hilight_relay_enable [<0|1>]
     *   Toggle (or query) the deep-gap net-highlight relay (issue 0073 §9c fix): translating an
     *   EXACT highlight across a linked-window gap of more than one hierarchy level by transiently
     *   loading the intermediate schematics. With no arg, returns the current 0/1 state. Also the
     *   test sabotage seam: setting it 0 forces the clear-through-only fallback. */
    else if(!strcmp(argv[1], "net_hilight_relay_enable"))
    {
      if(argc >= 3) net_hilight_set_relay_enable(atoi(argv[2]));
      Tcl_SetResult(interp, net_hilight_get_relay_enable() ? "1" : "0", TCL_STATIC);
    }

    /* net_hilight_sync_force_headless <0|1>
     *   TEST-ONLY (issue 0073 §8 Tier C): force the cross-window highlight sync + deep-gap relay to
     *   run under --nogui (has_x==0) over logical contexts, so it can be exercised in the fast headless
     *   suite. The sync's draws self-skip (no save_pixmap headless). Never set in production. */
    else if(!strcmp(argv[1], "net_hilight_sync_force_headless"))
    {
      if(argc >= 3) net_hilight_set_sync_force_headless(atoi(argv[2]));
      Tcl_ResetResult(interp);
    }

    /* net_hilight_dump_pixmap <file> [<win>]
     *   TEST HOOK (Pass 2-multiwin, Phase C): write the LIVE backing pixmap (save_pixmap) of
     *   <win> (default: current window) to a PNG, WITHOUT re-rendering. Unlike `xschem print
     *   png` (which calls draw() and so captures steady highlights), this captures exactly the
     *   pixels a preceding `redraw_hilight_region` painted -- the blink/march phase -- so a
     *   per-window animation frame can be byte-compared (cmp) and front/background cross-talk
     *   detected. Never used in production. */
    else if(!strcmp(argv[1], "net_hilight_dump_pixmap"))
    {
      Xschem_ctx *borrowed = NULL;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 3) {
        Tcl_SetResult(interp, "net_hilight_dump_pixmap: missing <file>", TCL_STATIC);
        return TCL_ERROR;
      }
      /* an explicit <win> that names no open window must error, not silently dump the FRONT
       * window's pixmap (which would make the byte-compare test the wrong surface). */
      if(argc > 3 && !net_hilight_win_known(argv[3])) {
        Tcl_SetResult(interp, "net_hilight_dump_pixmap: unknown window path", TCL_STATIC);
        return TCL_ERROR;
      }
      if(argc > 3) borrowed = net_hilight_borrow_ctx(argv[3]);
      /* Fail LOUDLY on any non-write rather than returning OK with no file: a test that then
       * cmp's a stale/missing PNG would otherwise get a false verdict. */
#if defined(__unix__) && HAS_CAIRO==1
      if(has_x && xctx->save_pixmap) {
        cairo_surface_t *sfc = cairo_xlib_surface_create(display, xctx->save_pixmap, visual,
                                 xctx->xrect[0].width, xctx->xrect[0].height);
        cairo_status_t st = cairo_surface_write_to_png(sfc, argv[2]);
        cairo_surface_destroy(sfc);
        net_hilight_restore_ctx(borrowed);
        if(st != CAIRO_STATUS_SUCCESS) {
          Tcl_AppendResult(interp, "net_hilight_dump_pixmap: PNG write failed: ",
                           cairo_status_to_string(st), NULL);
          return TCL_ERROR;
        }
        Tcl_ResetResult(interp);
      } else {
        net_hilight_restore_ctx(borrowed);
        Tcl_SetResult(interp, "net_hilight_dump_pixmap: no pixmap to dump "
                      "(no X, or window not drawn yet)", TCL_STATIC);
        return TCL_ERROR;
      }
#else
      net_hilight_restore_ctx(borrowed);
      Tcl_SetResult(interp, "net_hilight_dump_pixmap: requires a unix cairo build", TCL_STATIC);
      return TCL_ERROR;
#endif
    }

    /* net_hilight_march_offset <idx>
     *   INTROSPECTION/TEST HOOK (Pass 2b): return the marching-ants dash scroll offset
     *   (dash-length units, reduced into [0,P)) computed for net highlight style <idx> at the
     *   current animation time (honoring the net_hilight_test_now override). 0 for a
     *   non-marching / empty-dash style. Lets the deterministic offset formula be asserted
     *   numerically without pixel analysis. */
    else if(!strcmp(argv[1], "net_hilight_march_offset"))
    {
      char *endp = NULL;
      long idx;
      char buf[64];
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 3) {
        Tcl_SetResult(interp, "net_hilight_march_offset: missing <idx>", TCL_STATIC);
        return TCL_ERROR;
      }
      idx = strtol(argv[2], &endp, 10);
      if(endp == argv[2] || *endp != '\0') {
        Tcl_SetResult(interp, "net_hilight_march_offset: <idx> must be an integer", TCL_STATIC);
        return TCL_ERROR;
      }
      if(!xctx->net_hilight_style || xctx->n_net_hilight_styles <= 0) build_net_hilight_styles();
      if(idx < 0 || idx >= xctx->n_net_hilight_styles) {
        Tcl_SetResult(interp, "net_hilight_march_offset: <idx> out of range", TCL_STATIC);
        return TCL_ERROR;
      }
      my_snprintf(buf, S(buf), "%.6f",
        net_hilight_march_offset(&xctx->net_hilight_style[(int)idx], net_hilight_now_ms()));
      Tcl_SetResult(interp, buf, TCL_VOLATILE);
    }

    /* nets [-selected]
     *   Return a Tcl LIST of net descriptors, one per DISTINCT net (deduped by
     *   token). With -selected, restrict to nets touched by the current
     *   selection (selected wires + selected instances' pins). Each element is a
     *   {name {<tok>} nwires N npins M anchor {..}} dict. Read-only.
     *   -selected rebuilds the selection array first, so a COLD call is correct
     *   (the §2c fix resolved_net lacks — see test NC3 vs NH5). */
    else if(!strcmp(argv[1], "nets"))
    {
      int only_sel = 0, a, i, p, no_of_pins, first = 1;
      const char **seen = NULL;
      int nseen = 0;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      for(a = 2; a < argc; a++) if(!strcmp(argv[a], "-selected")) only_sel = 1;
      prepare_netlist_structs(0);
      if(only_sel) rebuild_selected_array();
      Tcl_ResetResult(interp);  /* prepare_netlist_structs leaves "0" in result */
      for(i = 0; i < xctx->wires; i++) {
        if(only_sel && xctx->wire[i].sel != SELECTED) continue;
        net_token_add(&seen, &nseen, xctx->wire[i].node);
      }
      for(i = 0; i < xctx->instances; i++) {
        if(only_sel && xctx->inst[i].sel != SELECTED) continue;
        if(xctx->inst[i].ptr < 0 || !xctx->inst[i].node) continue;
        no_of_pins = xctx->sym[xctx->inst[i].ptr].rects[PINLAYER];
        for(p = 0; p < no_of_pins; p++) net_token_add(&seen, &nseen, xctx->inst[i].node[p]);
      }
      for(i = 0; i < nseen; i++) {
        if(!first) Tcl_AppendResult(interp, " ", NULL);
        Tcl_AppendResult(interp, "{", NULL);
        net_emit_descriptor(interp, seen[i]);
        Tcl_AppendResult(interp, "}", NULL);
        first = 0;
      }
      if(seen) my_free(_ALLOC_ID_, &seen);
    }

    /* net_members <selector>
     *   Return the membership of a net BY HANDLE:
     *     {wires {<id> <id> ...} pins {{<inst-id> <pin>} ...}}
     *   <selector> is as for `xschem net`. wires lists the stable ids of the
     *   wire segments on the net; pins lists {stable-instance-id pin-name} for
     *   every instance pin on it (including the driving label/pin). Read-only;
     *   composes with `xschem object <type> @id`. */
    else if(!strcmp(argv[1], "net_members"))
    {
      const char *token;
      int i, p, no_of_pins, first;
      char num[64];
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 3) {
        Tcl_SetResult(interp, "xschem net_members needs a selector "
                      "(@wire <id> | @inst <id> <pin> | <token>)", TCL_STATIC);
        return TCL_ERROR;
      }
      prepare_netlist_structs(0);
      token = net_selector_token(argc, argv, 2);
      Tcl_ResetResult(interp);  /* prepare_netlist_structs leaves "0" in result */
      if(!token) return TCL_OK;                  /* empty: dangling / unknown */
      Tcl_AppendResult(interp, "wires {", NULL);
      first = 1;
      for(i = 0; i < xctx->wires; i++) {
        if(xctx->wire[i].node && !strcmp(xctx->wire[i].node, token)) {
          my_snprintf(num, S(num), "%d", (int)xctx->wire[i].id);
          if(!first) Tcl_AppendResult(interp, " ", NULL);
          Tcl_AppendResult(interp, num, NULL);
          first = 0;
        }
      }
      Tcl_AppendResult(interp, "} pins {", NULL);
      first = 1;
      for(i = 0; i < xctx->instances; i++) {
        if(xctx->inst[i].ptr < 0 || !xctx->inst[i].node) continue;
        no_of_pins = xctx->sym[xctx->inst[i].ptr].rects[PINLAYER];
        for(p = 0; p < no_of_pins; p++) {
          if(xctx->inst[i].node[p] && !strcmp(xctx->inst[i].node[p], token)) {
            const char *pin = get_tok_value(xctx->sym[xctx->inst[i].ptr].rect[PINLAYER][p].prop_ptr, "name", 0);
            my_snprintf(num, S(num), "%d", (int)xctx->inst[i].id);
            if(!first) Tcl_AppendResult(interp, " ", NULL);
            Tcl_AppendResult(interp, "{", num, " ", pin, "}", NULL);
            first = 0;
          }
        }
      }
      Tcl_AppendResult(interp, "}", NULL);
    }

    /* net_label [type]
     *   Place a new net label
     *   'type': 1: place a 'lab_pin.sym' label
     *           0: place a 'lab_wire.sym' label
     *   User should complete the placement in the GUI. */
    else if(!strcmp(argv[1], "net_label"))
    {
      if(scheduler_readonly_reject(interp, "net_label")) return TCL_ERROR;
      if(argc > 2) {
        place_net_label(atoi(argv[2]));
      }
    }

    /* net_at x y
     *   Return 1 if (x,y) lands on copper -- ON a wire or EXACTLY on a (non-selected) instance
     *   pin -- else 0. The predicate behind the Add-Wire-Label drop constraint
     *   (doc/claude/specs/add_wire_label.md); exposed for tests/scripts. Read-only. */
    else if(!strcmp(argv[1], "net_at"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 3) {
        Tcl_SetResult(interp,
          point_on_wire_or_pin(atof(argv[2]), atof(argv[3])) ? "1" : "0", TCL_STATIC);
      } else {
        Tcl_SetResult(interp, "usage: xschem net_at x y", TCL_STATIC);
        return TCL_ERROR;
      }
    }

    /* net_name_at <x> <y> | net_name_at -wire <index>
     *   The RAW net token of a WIRE, or "" if there is none there. READ-ONLY: it selects
     *   nothing and changes nothing -- the probe half of the ASE signal pick, and the
     *   deliberate opposite of `select_at` + `nets -selected`, which was the mutating way
     *   to ask the same question.
     *
     *   Coordinate form: "" unless the closest object at (x,y) is a wire. Index form: the
     *   token of wire <index> directly -- for a caller that has ALREADY hit-tested and
     *   holds the row (`xschem object_at` returns `wire <index> ...`). Prefer it: the
     *   coordinate form runs a SECOND, independent hit test, and `find_closest_text`
     *   expands floater text through Tcl on every pass, so a floater whose expansion
     *   changed between the two passes could win the cascade the second time and turn a
     *   resolved wire into a silent "". Wire indices are stable across
     *   prepare_netlist_structs (it names nodes; it never stores, splits or trims wires),
     *   so an index taken before the prep is still the same wire after it.
     *
     *   "" also when the wire has no node at all -- i.e. one the ACTIVE netlist type skips
     *   (spice_ignore / lvs_ignore, netlist.c skip_wire). Note a merely dangling wire is
     *   NOT that case: name_unlabeled_nets gives it a `#netN` token like any other.
     *   doc/claude/issues/0204-sod-pick-mutates-the-selection.md
     *
     *   NOT `net_at`: that name was already taken by the branch immediately above -- an
     *   on-copper boolean PREDICATE, nothing to do with naming a net.
     *
     *   Three details are copied from the selection-based idiom it replaces, and each one
     *   is load-bearing:
     *   - WIRE ONLY. On a device BODY `nets -selected` reports every net the device
     *     touches, and a two-pin device shorted onto one net reports exactly one -- so a
     *     count test alone misclassified a non-source device click as a voltage pick
     *     (test_ase_unnamed_net AN7b). A wire lies on exactly one net by construction, so
     *     the type gate IS the correctness argument. The COORDINATE form enforces it here
     *     rather than leaving it to the caller; the index form cannot -- addressing
     *     xctx->wire[n] IS the gate, and it is the caller's job to have got that index
     *     from a wire row (as sod_net_at does, from its `$hit`).
     *   - find_closest_obj, not find_closest_wire: the caller asked "what is under this
     *     point", and a wire crossing a symbol must NOT win over the symbol. Restricting
     *     the cascade would resolve a net for clicks that did not land on a wire at all.
     *   - override_lock 0 in the COORDINATE form, matching select_at exactly, so a
     *     lock=true wire still resolves nothing there and issue 0160's locked-wire path
     *     keeps going through `xschem flylines at` (which does override the lock) exactly
     *     as it does today. The index form has no lock semantics at all -- the lock lives
     *     only inside find_closest_obj, which it does not run -- so `-wire <n>` on a
     *     locked wire DOES return its token. That is consistent, not an oversight: a lock
     *     gates edits, and this verb cannot edit. It is invisible to the ASE pick, whose
     *     index always comes from an override_lock=0 `object_at` row. Making the whole
     *     family agree on override_lock=1 is issue 0205, because that changes what a
     *     locked object CLASSIFIES as, which is user-visible.
     *
     *   The token is returned with its `#` and in its original case -- the same string
     *   `xschem nets` reports as the descriptor `name`, since both read xctx->wire[].node
     *   verbatim. prepare_netlist_structs(0) first, so a COLD call on a freshly loaded
     *   schematic is correct (the same reason `nets` does it). */
    else if(!strcmp(argv[1], "net_name_at"))
    {
      int n = -1;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 4) {
        Tcl_SetResult(interp, "usage: xschem net_name_at x y | xschem net_name_at -wire n",
                      TCL_STATIC);
        return TCL_ERROR;
      }
      /* prepare FIRST, pick SECOND -- the order `flylines at` uses, and it matters:
       * prepare_netlist_structs() runs delete_netlist_structs() internally, which frees
       * every .node string, so a pointer taken before the call could not be trusted
       * after it. (An INDEX can: prep never changes xctx->wires or the wire order.) */
      prepare_netlist_structs(0);
      if(!strcmp(argv[2], "-wire")) {
        n = atoi(argv[3]);
      } else {
        Selected s = find_closest_obj(atof(argv[2]), atof(argv[3]), 0);
        if(s.type == WIRE) n = s.n;
      }
      /* Reset AFTER the pick, not before: find_closest_text() expands floater text
       * (get_text_floater -> translate), which evaluates Tcl and can leave a result
       * behind. prepare_netlist_structs itself now ends clean (issue 0155). */
      Tcl_ResetResult(interp);
      if(n >= 0 && n < xctx->wires && xctx->wire[n].node && xctx->wire[n].node[0])
        Tcl_AppendResult(interp, xctx->wire[n].node, NULL);
    }

    /* netname_hilighted [-path <p>] net
     *   1 if net 'net' is highlighted, else 0 (issue 1903). 'net' is the net's token
     *   on its sheet, with its '#' when the net is unnamed; a bus token answers for
     *   any of its bits. -path <p>: the net of the sheet at hierarchy path p (as
     *   `xschem get sch_path` gives it) instead of the sheet shown.
     *   READ-ONLY: it draws nothing and logs nothing. */
    else if(!strcmp(argv[1], "netname_hilighted"))
    {
      int i;
      const char *net = NULL, *path = NULL;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /* the net is the last word; `-path` wants a word after it that is not the last */
      for(i = 2; i < argc - 1; i++) {
        if(!strcmp(argv[i], "-path") && i + 1 < argc - 1) path = argv[++i];
        else break;
      }
      if(i == argc - 1 && strcmp(argv[i], "-path")) net = argv[i];
      if(!net) {
        Tcl_SetResult(interp, "usage: xschem netname_hilighted [-path p] net", TCL_STATIC);
        return TCL_ERROR;
      }
      Tcl_SetResult(interp, netname_hilighted(net, path) ? "1" : "0", TCL_STATIC);
    }

    /* nets_in <x1> <y1> <x2> <y2> [-touch]
     *   The nets a rectangle takes, by the area select's own tests (issue 1902): a wire
     *   that lies wholly inside the box, and a net label or a schematic pin whose
     *   bounding box does. With -touch: every wire the box crosses or holds, and every
     *   such symbol whose bounding box or whose name text it touches (issue 1904). Those
     *   are select_inside()'s and select_touch()'s tests for the same objects. The corners
     *   may come in any order.
     *   Returns a list with one row per object,
     *       <net> <x> <y> <kind> <index>
     *   the net's token as `net_name_at` gives it (with its `#`, in its own case), the
     *   upper left end of the part of the wire that is in the box (the end with the
     *   smaller y, then the smaller x) or the symbol's origin, `wire` or `instance`,
     *   and the object's index. An object the active netlist type gives no net is left
     *   out. Several rows may name one net: the caller chooses the order and drops the
     *   repeats.
     *   READ-ONLY: it selects nothing, draws nothing and logs nothing. A lock=true
     *   object answers like any other: a lock gates edits, and this cannot edit.
     *   A corner that is no number, and a seventh word that is not -touch, are errors.
     *   Example: xschem nets_in -10 -10 200 100 -touch
     *            --> {out 0 0 wire 3} {#net2 40 20 wire 5} {out 120 0 instance 7} */
    else if(!strcmp(argv[1], "nets_in"))
    {
      double x1, y1, x2, y2;
      int i, touch = 0;
      char num[200];
      Tcl_DString ds;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 6) {
        Tcl_SetResult(interp, "usage: xschem nets_in x1 y1 x2 y2 [-touch]", TCL_STATIC);
        return TCL_ERROR;
      }
      if(Tcl_GetDouble(interp, argv[2], &x1) != TCL_OK || Tcl_GetDouble(interp, argv[3], &y1) != TCL_OK ||
         Tcl_GetDouble(interp, argv[4], &x2) != TCL_OK || Tcl_GetDouble(interp, argv[5], &y2) != TCL_OK) {
        return TCL_ERROR; /* Tcl's own sentence names the word that is no number */
      }
      RECTORDER(x1, y1, x2, y2);
      if(argc > 6) {
        if(argc == 7 && !strcmp(argv[6], "-touch")) touch = 1;
        else {
          Tcl_SetResult(interp, "usage: xschem nets_in x1 y1 x2 y2 [-touch]", TCL_STATIC);
          return TCL_ERROR;
        }
      }
      prepare_netlist_structs(0); /* names the nets; frees and rebuilds every .node string */
      Tcl_DStringInit(&ds);
      for(i = 0; i < xctx->wires; i++) {
        double lx1 = xctx->wire[i].x1, ly1 = xctx->wire[i].y1;
        double lx2 = xctx->wire[i].x2, ly2 = xctx->wire[i].y2;
        if(!xctx->wire[i].node || !xctx->wire[i].node[0]) continue;
        if(touch) {
          if(!lineclip(&lx1, &ly1, &lx2, &ly2, x1, y1, x2, y2)) continue;
        } else if(!RECT_INSIDE(lx1, ly1, lx2, ly2, x1, y1, x2, y2)) continue;
        if(ly2 < ly1 || (ly2 == ly1 && lx2 < lx1)) { lx1 = lx2; ly1 = ly2; }
        Tcl_DStringStartSublist(&ds);
        Tcl_DStringAppendElement(&ds, xctx->wire[i].node);
        my_snprintf(num, S(num), "%.16g", lx1); Tcl_DStringAppendElement(&ds, num);
        my_snprintf(num, S(num), "%.16g", ly1); Tcl_DStringAppendElement(&ds, num);
        Tcl_DStringAppendElement(&ds, "wire");
        my_snprintf(num, S(num), "%d", i); Tcl_DStringAppendElement(&ds, num);
        Tcl_DStringEndSublist(&ds);
      }
      for(i = 0; i < xctx->instances; i++) {
        char *type;
        if(xctx->inst[i].ptr < 0) continue;
        type = (xctx->inst[i].ptr + xctx->sym)->type;
        if(!type || !IS_LABEL_SH_OR_PIN(type)) continue;
        if(!xctx->inst[i].node || !xctx->inst[i].node[0] || !xctx->inst[i].node[0][0]) continue;
        if(touch) {
          if(!inst_touched_by_rect(i, x1, y1, x2, y2)) continue; /* also by its text (issue 1904) */
        } else if(!RECT_INSIDE(xctx->inst[i].xx1, xctx->inst[i].yy1, xctx->inst[i].xx2, xctx->inst[i].yy2,
                               x1, y1, x2, y2)) continue;
        Tcl_DStringStartSublist(&ds);
        Tcl_DStringAppendElement(&ds, xctx->inst[i].node[0]);
        my_snprintf(num, S(num), "%.16g", xctx->inst[i].x0); Tcl_DStringAppendElement(&ds, num);
        my_snprintf(num, S(num), "%.16g", xctx->inst[i].y0); Tcl_DStringAppendElement(&ds, num);
        Tcl_DStringAppendElement(&ds, "instance");
        my_snprintf(num, S(num), "%d", i); Tcl_DStringAppendElement(&ds, num);
        Tcl_DStringEndSublist(&ds);
      }
      Tcl_ResetResult(interp);
      Tcl_DStringResult(interp, &ds);
    }

    /* net_pin_mismatch
     *   Highlight nets attached to selected symbols with
     *   a different name than symbol pin */
    else if(!strcmp(argv[1], "net_pin_mismatch"))
    {
      hilight_net_pin_mismatches();
    }

    /* netlist [-keep_symbols|-noalert|-messages|-erc | -nohier | -internal] [filename]
     *   do a netlist of current schematic in currently defined netlist format
     *   if 'filename'is given use specified name for the netlist
     *   if 'filename' contains path components place the file in specified path location.
     *   if only a name is given and no path ('/') components are given use the
     *   default netlisting directory.
     *   This means that 'xschem netlist test.spice' and 'xschem netlist ./test.spice'
     *   will create the netlist in different places.
     *   netlisting directory is reset to previous setting after completing this command
     *   If -messages is given return the ERC messages instead of just a fail (1)
     *   or no fail (0) code.
     *   If -erc is given it means netlister is called from gui, enable show infowindow
     *   If -nohier is given netlist only current level
     *   If -noalert is given no modal box is raised: not for a netlist file that can
     *   not be opened, and not for a netlist directory that can not be made. That
     *   one is said on stderr, the command returns 1, and with -messages it returns
     *   a sentence that names the directory.
     *   If -keep_symbols is given no not purge symbols encountered traversing the
     *   design hierarchy
     *   If -internal is given the netlist is one the program writes for its own reading
     *   and not the user's: the Netlist button keeps its colour and the user's
     *   netlist_postprocess hook is not run
     *   What is selected on the sheet is selected after the netlist too, whatever
     *   the netlist answers. Only a hierarchical netlist asked while a move, a copy
     *   or a drawing is under way still ends it and unselects. */
    else if(!strcmp(argv[1], "netlist") )
    {
      char *saveshow = NULL;
      int err = 0;
      int hier_netlist = 1;
      int i, messages = 0;
      int alert = 1;
      int keep_symbols=0, save_keep;
      int erc = 0;
      int internal = 0; /* issue 1909: not the user's netlist (ASE-L's Find reads it and removes it) */
      char *buttons[2] = {NULL, NULL};
      char *nodir_msg = NULL; /* the sentence for a netlist directory that cannot be used */
      const char *fname = NULL;
      const char *path;
      char savedir[PATH_MAX];
      int done_netlist = 0;
      int gave_up = 0; /* issue 2028: what was under way and was given up before the netlist */
      void *sel_kept = NULL; /* issue 1923: the selection, off the sheet while the driver runs */
      Xschem_ctx *held; /* issue 1924: the window this netlist was asked in */
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /* issue 1924: from here to window_release() below no other window becomes current,
       * whatever the pointer or the keyboard focus does while an alert of the netlister or of
       * the netlist directory is up; every road of this arm passes both (window_hold()) */
      held = window_hold();
      yyparse_error = 0;
      my_strdup(_ALLOC_ID_, &saveshow, tclgetvar("show_infowindow_after_netlist"));
      /* the options are read BEFORE the netlist directory is asked for (issue 1916): with
       * -noalert a directory that cannot be made raises no modal box, here or below
       * (set_netlist_dir_alert()) */
      for(i = 2; i < argc; i++) {
        if(argv[i][0] == '-') {
          if(!strcmp(argv[i], "-messages")) {
            messages = 1;
          } else if(!strcmp(argv[i], "-erc")) {
            erc = 1;
          } else if(!strcmp(argv[i], "-keep_symbols")) {
            keep_symbols = 1;
          } else if(!strcmp(argv[i], "-noalert")) {
            alert = 0;
          } else if(!strcmp(argv[i], "-nohier")) {
            hier_netlist = 0;
          } else if(!strcmp(argv[i], "-internal")) {
            internal = 1;
          }
        } else {
          fname = argv[i];
          break;
        }
      }
      set_netlist_dir_alert(0, NULL, alert);

      my_strncpy(savedir, tclgetvar("netlist_dir"), S(savedir));
      if(erc == 0) tclsetvar("show_infowindow_after_netlist", "never");
      if(fname) {
        my_strncpy(xctx->netlist_name, get_cell_w_ext(fname, 0), S(xctx->netlist_name));
        path = tcl_call("file dirname", fname, NULL, NULL);
        if(strchr(fname, '/')) {
          set_netlist_dir_alert(1, path, alert);
        }
      }
      if(set_netlist_dir_alert(0, NULL, alert) ) {
        done_netlist = 1;

        /* ISSUE 0263 -- a live placement preview / pending paste must not reach the netlister.
         * MEASURED (2026-08-09): with an Add-Wire-Label preview named FOO riding the cursor on a
         * cell whose one unnamed net carries two resistors, `xschem netlist` emitted
         * `R1 FOO GND 1k` / `R2 FOO GND 2k` instead of `R1 net1 GND 1k` / `R2 net1 GND 2k` -- the
         * preview is a fully formed lab_pin in xctx->inst[], so name_nodes_of_pins_labels_and_-
         * propagate() (netlist.c) takes its lab as a node name and name_attached_nets() stamps it
         * on the whole net. skip_instance() filters only *_IGNORE/*_SHORT/LVS, so nothing
         * downstream can tell the difference, and every backend (spice/spectre/tedax/verilog/vhdl)
         * emits the same wrong deck with no error anywhere.
         * AND IT IS A DOOR, terminal, not merely a wrong read -- which is why the fix is a
         * TEARDOWN here and not a filter in the emit loops (0263's own option 1). The
         * hierarchical driver push_undo()s the document WITH the preview (spice_netlist.c),
         * unselect_all(1)s -- which zeroes ui_state wholesale (select.c), a live preview being
         * always selected -- then pop_undo(2,0) runs clear_drawing(), which clears
         * sympin_preview / wirelabel_preview / the preview_sel stamp (actions.c), and finally
         * pop_undo(4,0) restores the snapshot with the preview baked in as an ordinary object.
         * Measured: ui_state 16424 -> 0, sympin_preview 1 -> 0, three ESCs later the stray
         * `lab_pin.sym {l1 FOO}` is STILL there with modified == 0, and the abandoned gesture also
         * leaks a fluid snapshot that outlives the next file load. A preview_sel-keyed filter
         * cannot fix any of that -- and preview_sel is itself destroyed by the driver's own
         * clear_drawing(), so the predicate would not even survive the pass that needs it.
         * SITED HERE, not at branch entry: on the dir-unwritable path (the else below) the netlist
         * never runs, and a verb that did nothing must not consume the user's gesture.
         * Placement teardown FIRST, merge second -- they share xctx->preview_sel and the placement
         * stamp is a superset (see abort_pending_merge(), callback.c).
         * Only these two gates: leave_wire_draw_for()/leave_shape_draw_for() are deliberately NOT
         * called. A rubber-band draw parks no object in inst[]/wire[], so the netlister cannot see
         * it, and unselect_all() zeroes ui_state only when something is selected (select.c), which
         * a bare draw is not -- so the round trip provably cannot clobber a draw either. Ending an
         * in-flight draw on every `n` would be user-visible harm for zero correctness gain.
         * Both gates are no-ops when nothing is armed, so idle netlists (the committed goldens,
         * tests/netlisting, the `-keep_symbols` cellview/reroute calls in xschem.tcl) are
         * byte-identical and silent. The `-keep_symbols` axis is NOT excluded: that axis exists
         * for action-log replay fidelity, not for gesture ownership -- a wrong deck is wrong
         * whoever asked for it.
         * The Shift-N current-level key is the same verb by another door and is gated the same way
         * at its callback.c handler. The CLI `-n` batch (xinit.c) is deliberately ungated: it runs
         * BEFORE `--script` is sourced, so no gesture can exist there.
         * RESIDUE, recorded not fixed: leave_placement_for() early-returns on xctx->readonly (the
         * teardown IS a delete()) and on the already-stripped 0262 orphan state, so a netlist taken
         * in either state still emits the stray object; and `save` had the identical blindness
         * (issue 0358) until issue 2028. See doc/claude/issues/0263-*.md. */
        leave_placement_for("Netlist");
        leave_merge_for("Netlist");
        /* issue 2028: a move or a copy under way is given up too, as Escape gives it up, before
         * the drivers save and read back the sheet as the move's live step has it; said once,
         * below, when the netlist is made (door_gives_up_in_hand(), callback.c). After the two
         * teardowns above, which keep their own sentence, and before the selection is parked:
         * a move that is given up keeps its selection, and the netlist then keeps it too */
        gave_up = door_gives_up_in_hand("Netlist", 0);

        save_keep = tclgetboolvar("keep_symbols");
        if(keep_symbols) tclsetboolvar("keep_symbols", keep_symbols);
        if(internal) sim_buttons_keep(0, buttons);
        /* issue 1923: the selection is the same before and after a netlist. After the two
         * teardowns above (what a placement or a paste rides is selected, and is deleted by
         * them), around the driver and nothing else: netlist_sel_keep(), spice_netlist.c */
        sel_kept = netlist_sel_keep();
        netlist_reread_changed_symbols(); /* issue 2151: a symbol saved elsewhere since the sheet read it is read first (save.c) */
        netlist_unworked_begin(keep_symbols || internal); /* issue 1989: a device whose line cannot be worked out is said once, below */
        if(xctx->netlist_type == CAD_SPICE_NETLIST)
          err = global_spice_netlist(hier_netlist, alert);
        else if(xctx->netlist_type == CAD_VHDL_NETLIST)
          err = global_vhdl_netlist(hier_netlist, alert);
        else if(xctx->netlist_type == CAD_VERILOG_NETLIST)
          err = global_verilog_netlist(hier_netlist, alert);
        else if(xctx->netlist_type == CAD_SPECTRE_NETLIST)
          err = global_spectre_netlist(hier_netlist, alert);
        else if(xctx->netlist_type == CAD_TEDAX_NETLIST)
          err = global_tedax_netlist(hier_netlist, alert); /* issue 1923: its answer was dropped */
        else
          if(has_x) tcleval("tk_messageBox -type ok -parent [xschem get topwindow] "
                            "-message {Please Set netlisting mode (Options menu)}");
        netlist_sel_back(sel_kept);
        netlist_unworked_end(); /* issue 1989 */
        door_gave_up_say(gave_up, "the netlist is made from the sheet as drawn"); /* issue 2028 */
        op_values_netlisted(); /* issue 1962: the sheet of this netlist is what the next values are held against */
        tclsetboolvar("keep_symbols", save_keep);

        if(erc == 0) {
          my_strncpy(xctx->netlist_name, "", S(xctx->netlist_name));
        }
      }
      else {
         /* -noalert (issue 1916): no modal box. The sentence goes to stderr, and below it is
          * the command's answer under -messages; it names the directory and the way out. */
         my_mstrcat(_ALLOC_ID_, &nodir_msg, "xschem netlist: can not write into the netlist directory '",
                    tclgetvar("netlist_dir"), "': it is not there and could not be made. "
                    "Set another one (Simulation > Set netlist Dir), or give the netlist a file name "
                    "in a directory that is there or can be made.", NULL);
         if(has_x && alert) tcleval("alert_ {Can not write into the netlist directory. Please check} {}");
         else dbg(0, "%s\n", nodir_msg);
         err = 1;
      }
      if(internal) {
        /* the button says whether the USER's netlist is there and good; this one is neither:
         * no colour of its own, and the colours the netlister's walk reset are put back */
        if(done_netlist) sim_buttons_keep(1, buttons);
      } else if(err) {
        if(has_x) {
          tclvareval("catch {", xctx->top_path, ".menubar entryconfigure Netlist -background red}", NULL);
          tclvareval("set tctx::", xctx->current_win_path, "_netlist red", NULL);
        }
      } else {
        if(has_x) {
          tclvareval("catch {", xctx->top_path, ".menubar entryconfigure Netlist -background Green}", NULL);
          tclvareval("set tctx::", xctx->current_win_path, "_netlist Green", NULL);
        }
      }
      /* issue 1924: the netlist is written and its window is the current one again. Before the
       * user's netlist_postprocess hook, which runs as it always did: with the window free */
      window_release(held);
      tclsetvar("show_infowindow_after_netlist", saveshow);
      if(!internal) tcleval("eval_netlist_postprocess");
      set_netlist_dir_alert(1, savedir, alert);
      /* action-log (issue 0062 last silent toolbar/menu row / issue 0071 atom 14):
       * this `netlist` branch IS 1:1 with the user verb `xschem netlist` -- it is the
       * replay form reached by the toolbar (xschem.tcl toolbar_add Netlist), the menu,
       * the plain `n` key (bound to toolbar.netlist -> the dispatch after-eval dedup
       * skips the wrapper copy since we set actionlog_cmd_logged here) and scripted
       * calls. So the branch self-logs the resolved output-affecting form (the atom-3/4
       * branch-self-log shape, NOT a coordinate-bypass verb -- netlist is a real
       * re-executable action like `save`, so it correctly re-logs on replay). The
       * global_*_netlist() cores are SHARED (this branch + the Shift-N key +
       * the CLI -n batch), so they must NOT self-log; the Shift-N current-level key
       * logs its own `-nohier` equivalent at its callback.c handler (keyboard-bypass).
       * MACHINERY GATE (mirrors the atom-4 `save fast` axis): `-keep_symbols` is passed
       * ONLY by the cellview/reroute machinery (xschem.tcl reroute_inst / cellview
       * relabel, which netlist a temporarily-loaded file between unlogged
       * `load -keep_symbols` calls), so a keep_symbols pass stays SILENT or a replayed
       * line would fire against the wrong file / flood. The dir-unwritable early return
       * (done_netlist == 0) logs nothing. */
      if(done_netlist && !keep_symbols) {
        const char *av[5];
        int ac = 0;
        av[ac++] = "xschem";
        av[ac++] = "netlist";
        if(erc) av[ac++] = "-erc";
        if(!hier_netlist) av[ac++] = "-nohier";
        if(fname) av[ac++] = fname;
        log_action_argv(ac, (const char *const *)av);
      }
      if(done_netlist) {
        if(messages) {
          Tcl_SetResult(interp, xctx->infowindow_text, TCL_VOLATILE);
        } else {
         Tcl_SetResult(interp, my_itoa(err), TCL_VOLATILE);
        }
      } else {
        /* no netlist: the answer is the failure, not what the last command above left
         * (it was the name of the netlist directory given back); issue 1916 */
        if(messages) Tcl_SetResult(interp, nodir_msg ? nodir_msg : "1", TCL_VOLATILE);
        else Tcl_SetResult(interp, "1", TCL_STATIC);
      }
      if(nodir_msg) my_free(_ALLOC_ID_, &nodir_msg);
      my_free(_ALLOC_ID_, &saveshow);
    }

    /* new_process [f]
     *   Start a new xschem process for a schematic.
     *   If 'f' is given load specified schematic. */
    else if(!strcmp(argv[1], "new_process"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        char f[PATH_MAX + 100];
        /* issue 0816: `~/` is expanded in C. This used to be
         * `regsub {^~/} {<path>} {<home>/}` handed to tcleval(), which SPLICES
         * the path into a Tcl script inside a brace group -- a path containing
         * `}` closed the group and the rest of it EXECUTED (measured on this
         * verb). expand_tilde() (util.c) is the same transformation with nothing
         * to escape from, and it is tilde-ONLY, exactly as the regsub was: a
         * brace-quoted word never did variable substitution either. */
        expand_tilde(argv[2], f, (int)S(f));
        new_xschem_process(f, 0);
      } else new_xschem_process("", 0);
      Tcl_ResetResult(interp);
    }

    /* new_schematic create|destroy|destroy_all|switch win_path file [draw]
     *   Open/destroy a new tab or window
     *     create: create new empty window or with 'file' loaded if 'file' given.
     *             The win_path must be given (even {} is ok).
     *             '1' win_path ({1}) will avoid warnings if opening the
     *             same file multiple times.
     *     destroy: destroy tab/window identified by win_path. Example:
     *              xschem new_schematic destroy .x1.drw
     *     destroy_all: close all tabs/additional windows
     *              if the 'force'argument is given do not issue a warning if modified
     *              tabs are about to be closed.
     *     switch: switch context to specified 'win_path' window or specified schematic name
     *              If 'draw' is given and set to 0 do not redraw after switching tab
     *              (only tab i/f)
     *              if win_path set to "previous" switch to previous schematic.
     *   Main window/tab has win_path set to .drw,
     *   Additional windows/tabs have win_path set to .x1.drw, .x2.drw and so on...
     */
    else if(!strcmp(argv[1], "new_schematic"))
    {
      int r = -1;
      int dr = 1;
      char s[20];
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {

        if(argc >= 6 ) dr = atoi(argv[5]);
        if(argc == 3) r = new_schematic(argv[2], NULL, NULL, 1);
        else if(argc == 4) r = new_schematic(argv[2], argv[3], NULL, 1);
        else if(argc >= 5) {
          char f[PATH_MAX + 100];
          char t[PATH_MAX + 100];   /* C89: declaration at the top of this block */
          /* issue 0816: `~/` is expanded in C. This used to be
           * `regsub {^~/} {<path>} {<home>/}` handed to tcleval(), which SPLICES
           * the path into a Tcl script inside a brace group -- a path containing
           * `}` closed the group and the rest of it EXECUTED (measured on this
           * verb). expand_tilde() (util.c) is the same transformation with nothing
           * to escape from, and it is tilde-ONLY, exactly as the regsub was: a
           * brace-quoted word never did variable substitution either. */
          /* ⚠ same two-frame caveat as the `load_new_window` branch: the
           * splice inside abs_sym_path() itself is issue 0825, not this line. */
          expand_tilde(argv[4], t, (int)S(t));
          my_strncpy(f, abs_sym_path(t, ""), S(f));
          r = new_schematic(argv[2], argv[3], f, dr);
        }
        my_snprintf(s, S(s), "%d", r);
        Tcl_SetResult(interp, s, TCL_VOLATILE);
      }
    }
    else { *cmd_found = 0;}
  return TCL_OK;
}

/* `xschem o...` commands, moved verbatim from the xschem() dispatcher
 * (dispatcher decomposition batch 3). Sets *cmd_found = 0 when argv[1]
 * matches no command in this group; early returns propagate unchanged. */
/* Map a uniform-API type name ("wire"/"instance"/"rect"/"line"/"poly"/"arc"/
 * "text") to its internal type constant, or -1 if unknown. Used by the
 * `xschem object`/`objects` read API. */
static int object_type_from_name(const char *s)
{
  if(!strcmp(s, "wire"))     return WIRE;
  if(!strcmp(s, "instance")) return ELEMENT;
  if(!strcmp(s, "rect"))     return xRECT;
  if(!strcmp(s, "line"))     return LINE;
  if(!strcmp(s, "poly"))     return POLYGON;
  if(!strcmp(s, "arc"))      return ARC;
  if(!strcmp(s, "text"))     return xTEXT;
  return -1;
}

/* Build the uniform descriptor of one object into 'buf' as a BARE Tcl dict:
 *   type T index I layer C id ID name {N}
 * (no outer braces — the single-object `object` command returns this verbatim;
 * the `objects` list enumerator wraps each in {...} to make a list element.)
 * 'type' is one of WIRE/ELEMENT/xRECT/LINE/POLYGON/ARC/xTEXT; i is the array
 * index; c is the layer (the real per-layer layer for graphical types, the
 * fixed display layer otherwise, or the text's own .layer). id is the stable
 * id (-1 for text, which has none yet); name is the instance name (empty for
 * every other type). The id is held as int and printed %d so -1 renders
 * correctly, matching the `selection` enumerator. */
static void object_descriptor(char *buf, int bufsz, int type, int i, int c)
{
  const char *tname, *name = "";
  int id = -1;
  switch(type) {
    case WIRE:    tname = "wire";     id = (int)xctx->wire[i].id; break;
    case ELEMENT: tname = "instance"; id = (int)xctx->inst[i].id;
                  name = xctx->inst[i].instname ? xctx->inst[i].instname : ""; break;
    case xRECT:   tname = "rect";     id = (int)xctx->rect[c][i].id; break;
    case LINE:    tname = "line";     id = (int)xctx->line[c][i].id; break;
    case POLYGON: tname = "poly";     id = (int)xctx->poly[c][i].id; break;
    case ARC:     tname = "arc";      id = (int)xctx->arc[c][i].id;  break;
    case xTEXT:   tname = "text";     id = (int)xctx->text[i].id; break;
    default:      tname = "unknown";  break;
  }
  my_snprintf(buf, bufsz, "type %s index %d layer %d id %d name {%s}",
              tname, i, c, id, name);
}

static int xschem_cmds_o(Tcl_Interp *interp, int argc, const char *argv[], int *cmd_found)
{
    /* object <type> <selector>
     *   return the uniform descriptor dict of ONE object, or "" if it does not
     *   resolve. <type> is wire|instance|rect|line|poly|arc|text. <selector> is
     *     @<id>            resolve by stable id (the durable handle)
     *     #<index>         resolve by array index (flat types: wire/instance/text)
     *     #<layer>,<index> resolve by per-layer position (rect/line/poly/arc)
     *     <name>           resolve by name (instance only)
     *   The dict is {type T index I layer C id ID name {N}}. Read-only.
     *   See `xschem objects` for the bulk enumerator. */
    if(!strcmp(argv[1], "object"))
    {
      int type, i = -1, c = WIRELAYER;
      const char *sel;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 4) {
        Tcl_SetResult(interp, "xschem object needs <type> <selector>", TCL_STATIC);
        return TCL_ERROR;
      }
      if((type = object_type_from_name(argv[2])) < 0) {
        Tcl_SetResult(interp, "xschem object: unknown type", TCL_STATIC);
        return TCL_ERROR;
      }
      sel = argv[3];
      if(sel[0] == '@') {                       /* by stable id */
        unsigned int id = (unsigned int)strtoul(sel + 1, NULL, 10);
        switch(type) {
          case WIRE:    i = wire_index_from_id(id); c = WIRELAYER; break;
          case ELEMENT: i = inst_index_from_id(id); c = WIRELAYER; break;
          case xRECT: case LINE: case POLYGON: case ARC:
                        i = gfx_index_from_id(type, id, &c); break;
          case xTEXT:   i = text_index_from_id(id);
                        if(i >= 0) c = xctx->text[i].layer; break;
        }
      } else if(sel[0] == '#') {                /* by index or layer,index */
        const char *comma = strchr(sel + 1, ',');
        if(comma) { c = atoi(sel + 1); i = atoi(comma + 1); }
        else      { i = atoi(sel + 1); }
        /* range-check and fix up the layer for flat types */
        switch(type) {
          case WIRE:    if(i < 0 || i >= xctx->wires) i = -1; c = WIRELAYER; break;
          case ELEMENT: if(i < 0 || i >= xctx->instances) i = -1; c = WIRELAYER; break;
          case xTEXT:   if(i < 0 || i >= xctx->texts) i = -1;
                        else c = xctx->text[i].layer; break;
          case xRECT:   if(c < 0 || c >= cadlayers || i < 0 || i >= xctx->rects[c]) i = -1; break;
          case LINE:    if(c < 0 || c >= cadlayers || i < 0 || i >= xctx->lines[c]) i = -1; break;
          case POLYGON: if(c < 0 || c >= cadlayers || i < 0 || i >= xctx->polygons[c]) i = -1; break;
          case ARC:     if(c < 0 || c >= cadlayers || i < 0 || i >= xctx->arcs[c]) i = -1; break;
        }
      } else {                                  /* by name (instance only) */
        if(type == ELEMENT) { i = get_instance(sel); c = WIRELAYER; }
        else i = -1;
      }
      if(i >= 0) {
        char row[256];
        object_descriptor(row, S(row), type, i, c);
        Tcl_SetResult(interp, row, TCL_VOLATILE);
      }
      /* else: leave the result empty — a dangling/unknown reference */
    }

    /* object_at <x> <y>
     *   The object closest to schematic coordinate (x,y) as one BARE `type index col id`
     *   row -- byte-identical to what `xschem select_at <x> <y>` returns -- or "" on a
     *   miss. READ-ONLY: it selects nothing, draws nothing and logs nothing. This is the
     *   probe half of a click: the same pairing `instance_at` is to the instance pick
     *   (issue 0200), generalised to all seven drawable types.
     *   doc/claude/issues/0204-sod-pick-mutates-the-selection.md
     *
     *   Identical classification to select_at, on purpose: same find_closest_obj cascade,
     *   same override_lock=0 (so a lock=true object still reads as a miss here, and every
     *   locked-object contract issue 0160 pinned stays exactly where it is).
     *
     *   `col` is reconstructed rather than read from sel_array, which a probe has no
     *   business rebuilding: rebuild_selected_array (move.c) stores WIRELAYER for wires
     *   and instances and TEXTLAYER for texts, and the per-layer types already carry
     *   their own layer out of find_closest_obj. So the row matches an `xschem selection`
     *   row field for field without a selection ever existing. */
    else if(!strcmp(argv[1], "object_at"))
    {
      Selected s;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 4) {
        Tcl_SetResult(interp, "xschem object_at: x and y required", TCL_STATIC);
        return TCL_ERROR;
      }
      s = find_closest_obj(atof(argv[2]), atof(argv[3]), 0);
      /* load-bearing: find_closest_text() expands floater text (get_text_floater ->
       * translate), which evaluates Tcl and can leave a result behind. */
      Tcl_ResetResult(interp);
      if(s.type) {
        const char *tname;
        int id = -1, n = s.n, c = (int)s.col;
        char row[100];
        switch(s.type) {
          case WIRE:    tname = "wire";     c = WIRELAYER; id = (int)xctx->wire[n].id; break;
          case ELEMENT: tname = "instance"; c = WIRELAYER; id = (int)xctx->inst[n].id; break;
          case xTEXT:   tname = "text";     c = TEXTLAYER; id = (int)xctx->text[n].id; break;
          case xRECT:   tname = "rect";     id = (int)xctx->rect[c][n].id; break;
          case LINE:    tname = "line";     id = (int)xctx->line[c][n].id; break;
          case POLYGON: tname = "poly";     id = (int)xctx->poly[c][n].id; break;
          case ARC:     tname = "arc";      id = (int)xctx->arc[c][n].id; break;
          default:      tname = "unknown";  break;
        }
        my_snprintf(row, S(row), "%s %d %d %d", tname, n, c, id);
        Tcl_SetResult(interp, row, TCL_VOLATILE);
      }
    }

    /* objects [-type T] [-selected] [-layer L]
     *   return a Tcl LIST of uniform descriptor dicts, one per object, across
     *   all seven drawable types (wire, instance, text, rect, line, poly, arc).
     *   Filters (combinable):
     *     -type T      only objects of type T (a type name as in `object`)
     *     -selected    only currently-selected objects
     *     -layer L     only objects whose reported layer == L
     *   Each element is {type T index I layer C id ID name {N}}. Read-only. */
    else if(!strcmp(argv[1], "objects"))
    {
      int filt_type = -1, filt_layer = -1, only_sel = 0;
      int a, c, i, first = 1;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      for(a = 2; a < argc; a++) {
        if(!strcmp(argv[a], "-type") && a + 1 < argc) {
          filt_type = object_type_from_name(argv[++a]);
          if(filt_type < 0) { Tcl_SetResult(interp, "xschem objects -type: unknown type", TCL_STATIC); return TCL_ERROR; }
        }
        else if(!strcmp(argv[a], "-layer") && a + 1 < argc) filt_layer = atoi(argv[++a]);
        else if(!strcmp(argv[a], "-selected")) only_sel = 1;
      }
      #define OBJ_EMIT(TYPE, IDX, LAY) do { \
          char row[256]; \
          object_descriptor(row, S(row), (TYPE), (IDX), (LAY)); \
          if(!first) Tcl_AppendResult(interp, " ", NULL); \
          Tcl_AppendResult(interp, "{", row, "}", NULL); first = 0; \
        } while(0)
      /* flat types: wire, instance, text */
      if(filt_type == -1 || filt_type == WIRE)
        for(i = 0; i < xctx->wires; i++) {
          if(only_sel && xctx->wire[i].sel != SELECTED) continue;
          if(filt_layer != -1 && filt_layer != WIRELAYER) continue;
          OBJ_EMIT(WIRE, i, WIRELAYER);
        }
      if(filt_type == -1 || filt_type == ELEMENT)
        for(i = 0; i < xctx->instances; i++) {
          if(only_sel && xctx->inst[i].sel != SELECTED) continue;
          if(filt_layer != -1 && filt_layer != WIRELAYER) continue;
          OBJ_EMIT(ELEMENT, i, WIRELAYER);
        }
      if(filt_type == -1 || filt_type == xTEXT)
        for(i = 0; i < xctx->texts; i++) {
          if(only_sel && xctx->text[i].sel != SELECTED) continue;
          if(filt_layer != -1 && filt_layer != xctx->text[i].layer) continue;
          OBJ_EMIT(xTEXT, i, xctx->text[i].layer);
        }
      /* per-layer graphical types */
      for(c = 0; c < cadlayers; c++) {
        if(filt_layer != -1 && filt_layer != c) continue;
        if(filt_type == -1 || filt_type == xRECT)
          for(i = 0; i < xctx->rects[c]; i++) {
            if(only_sel && xctx->rect[c][i].sel != SELECTED) continue;
            OBJ_EMIT(xRECT, i, c);
          }
        if(filt_type == -1 || filt_type == LINE)
          for(i = 0; i < xctx->lines[c]; i++) {
            if(only_sel && xctx->line[c][i].sel != SELECTED) continue;
            OBJ_EMIT(LINE, i, c);
          }
        if(filt_type == -1 || filt_type == POLYGON)
          for(i = 0; i < xctx->polygons[c]; i++) {
            if(only_sel && xctx->poly[c][i].sel != SELECTED) continue;
            OBJ_EMIT(POLYGON, i, c);
          }
        if(filt_type == -1 || filt_type == ARC)
          for(i = 0; i < xctx->arcs[c]; i++) {
            if(only_sel && xctx->arc[c][i].sel != SELECTED) continue;
            OBJ_EMIT(ARC, i, c);
          }
      }
      #undef OBJ_EMIT
    }

    /* only_probes
     * dim schematic to better show highlights */
    else if(!strcmp(argv[1], "only_probes"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      xctx->only_probes = !xctx->only_probes;
      tclsetboolvar("only_probes", xctx->only_probes);
      toggle_only_probes();
      Tcl_ResetResult(interp);
    }

    /* origin x y [zoom]
     *   Move origin to 'x, y', optionally changing zoom level to 'zoom'
     *   A dash ('-') given for x or y will keep existing value */
    else if(!strcmp(argv[1], "origin"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 3) {
        if(strcmp(argv[2], "-")) xctx->xorigin = atof(argv[2]);
        if(strcmp(argv[3], "-")) xctx->yorigin = atof(argv[3]);
        if(argc > 4) {
          xctx->zoom = atof(argv[4]);
          xctx->mooz=1/xctx->zoom;
        }
        draw();
      }
      Tcl_ResetResult(interp);
    }
    else { *cmd_found = 0;}
  return TCL_OK;
}

/* `xschem p...` commands, moved verbatim from the xschem() dispatcher
 * (dispatcher decomposition batch 3). Sets *cmd_found = 0 when argv[1]
 * matches no command in this group; early returns propagate unchanged. */
static int xschem_cmds_p(Tcl_Interp *interp, int argc, const char *argv[], int *cmd_found)
{
    /* pan up|down|left|right
     *   Pan the viewport half a step in the given direction (the wheel-pan
     *   action; full-step arrow scrolling is `xschem scroll`).
     * pan dx dy
     *   Shift the view origin by (dx, dy) schematic units -- the replay form
     *   of a middle-button drag-pan recorded in the action log (Phase 3). */
    if(!strcmp(argv[1], "pan"))
    {
      char *end1, *end2;
      double dx, dy;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 3 &&
         (dx = strtod(argv[2], &end1), dy = strtod(argv[3], &end2),
          end1 != argv[2] && end2 != argv[3])) {
        xctx->xorigin += dx;
        xctx->yorigin += dy;
        draw();
        redraw_w_a_l_r_p_z_rubbers(1);
      } else if(argc < 3 || !view_pan_dir(argv[2])) {
        Tcl_SetResult(interp, "xschem pan: expected up|down|left|right or dx dy", TCL_STATIC);
        return TCL_ERROR;
      }
      Tcl_ResetResult(interp);
    }

    /* parse_cmd
     *   debug command to test parse_cmd_string()
     *   splits a command string into argv-like arguments
     *   return # of args in *argc
     *   argv[*argc] is always set to NULL */
    else if(!strcmp(argv[1], "parse_cmd"))
    {
      if(argc > 2) {
        int c, i;
        char **av;
        av = parse_cmd_string(argv[2], &c);
        for(i = 0; i < c; ++i) {
          dbg(0, "--> %s\n", av[i]);
        }
      }
    }

    /* parselabel str
     *   Debug command to test vector net syntax parser */
    else if(!strcmp(argv[1], "parselabel"))
    {
      if(argc > 2) {
        parse(argv[2]);
      }
    }

    /* paste [x y [rot flip [local]] [-anchor ax ay] [-file {f}]]
     *   Paste clipboard. If 'x y' not given user should complete placement in the GUI.
     *   With 'x y' this is the action-log REPLAY form of a paste/merge drop (issue
     *   0069): it completes an already-pending STARTMERGE at delta x y, or, with none
     *   pending, merges the clipboard (default) / file 'f' (-file) first. 'rot flip'
     *   replay a mid-gesture rotate/flip ('local' = per-object pivot, in-place
     *   variant); '-anchor ax ay' pins the shared rotation pivot (the clipboard's G
     *   record is regenerated by a replayed `xschem copy`, so the pivot must ride the
     *   line -- see end_move_copy_logged). Calls merge_file + move_objects(END)
     *   directly -- never the gesture funnel (end_move_copy_logged) -- so a replayed
     *   line never re-logs (coordinate-form-bypass invariant); do NOT add a
     *   log_action here. */
    else if(!strcmp(argv[1], "paste"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(scheduler_readonly_reject(interp, "paste")) return TCL_ERROR;
      if(argc > 3) {
        char f[PATH_MAX + 100];
        const char *mfile = NULL;
        int k = 4, rot = 0, flip = 0, rotl = 0, has_anchor = 0;
        double ax = 0.0, ay = 0.0;
        if(argc > 5 && argv[4][0] != '-' && argv[5][0] != '-') {
          rot = atoi(argv[4]) & 0x3;
          flip = atoi(argv[5]) & 0x1;
          k = 6;
          if(argc > k && !strcmp(argv[k], "local")) { rotl = 1; k++; }
        }
        for(; k < argc; k++) {
          if(!strcmp(argv[k], "-anchor") && k + 2 < argc) {
            ax = atof(argv[k + 1]); ay = atof(argv[k + 2]);
            has_anchor = 1; k += 2;
          }
          else if(!strcmp(argv[k], "-file") && k + 1 < argc) {
            mfile = argv[k + 1]; k++;
          }
        }
        if(!(xctx->ui_state & STARTMERGE)) {
          if(mfile) {
            /* logged -file names are already resolved (merge_file stashes what it
             * opened); expand ~/ only for hand-written lines, so a brace-y absolute
             * path never goes through tcleval */
            if(mfile[0] == '~' && mfile[1] == '/') {
              my_snprintf(f, S(f), "%s/%s", home_dir, mfile + 2);
            } else {
              my_strncpy(f, mfile, S(f));
            }
            merge_file(8, f); /* named file; bit 3 avoids move_objects(RUBBER,...) */
          } else {
            merge_file(10, ".sch"); /* set bit 3 to avoid doing move_objects(RUBBER,...) */
          }
        }
        /* a failed merge (missing clipboard/file) sets no STARTMERGE: skip the END,
         * or it would translate whatever selection happens to exist by the delta */
        if(xctx->ui_state & STARTMERGE) {
          xctx->deltax = atof(argv[2]);
          xctx->deltay = atof(argv[3]);
          xctx->move_rot = (short)rot;
          xctx->move_flip = (short)flip;
          /* unconditional: the line is the FULL transform record -- a pending
           * gesture's interactive rotatelocal must not leak into a no-local line */
          xctx->rotatelocal = (short)rotl;
          if(has_anchor) { xctx->x1 = ax; xctx->y1 = ay; }
          move_objects(END, 0, 0.0, 0.0);
        }
      } else {
        merge_file(2, ".sch");
      }
      Tcl_ResetResult(interp);
    }

    /* pick_band start <x> <y> | rubber | end | cancel | active
     *   A rubber band on the canvas that selects nothing (issue 1902): the rectangle
     *   of a pick mode. It is the area select's own band -- select_rect(), with the
     *   same look, the same state bit and the same way of being erased -- with the
     *   selecting taken out, so the editor's selection is as it was when the band goes.
     *   start: begin a band anchored at the schematic point (x,y). Returns 1, or 0 and
     *     starts nothing while the editor is in the middle of a gesture of its own (or
     *     a band is up already).
     *   rubber: move the band's free corner to the pointer the engine last heard of.
     *     Returns 1, or 0 when no band is up.
     *   end: erase the band and return its box and direction,
     *       <x1> <y1> <x2> <y2> <dir>
     *     in schematic units with x1 <= x2 and y1 <= y2; dir is 1 when the free corner
     *     ended left of the anchor, else 0. Returns "" when no band is up.
     *   cancel: erase the band. Returns 1, or 0 when no band was up.
     *   active: 1 while a band is up, else 0.
     *   Not written to the action log: a band is a gesture in progress.
     *   Example: xschem pick_band start 0 0 ; (pointer moves to -40,30)
     *            xschem pick_band rubber --> 1
     *            xschem pick_band end --> -40 0 0 30 1 */
    else if(!strcmp(argv[1], "pick_band"))
    {
      const char *sub = argc > 2 ? argv[2] : "";
      int up;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      up = (xctx->nl_probe && (xctx->ui_state & STARTSELECT)) ? 1 : 0;
      if(!strcmp(sub, "start")) {
        if(argc < 5) {
          Tcl_SetResult(interp, "usage: xschem pick_band start x y", TCL_STATIC);
          return TCL_ERROR;
        }
        /* SELECTION only says that something is selected; any other bit is a gesture */
        if(up || (xctx->ui_state & ~SELECTION)) {
          Tcl_SetResult(interp, "0", TCL_STATIC);
        } else {
          select_rect(0, START, 1);
          xctx->nl_xr = xctx->nl_xr2 = atof(argv[3]);
          xctx->nl_yr = xctx->nl_yr2 = atof(argv[4]);
          xctx->nl_dir = 0;
          xctx->nl_probe = 1;
          Tcl_SetResult(interp, "1", TCL_STATIC);
        }
      } else if(!strcmp(sub, "rubber")) {
        if(up) {
          xctx->nl_dir = (xctx->mousex < xctx->nl_xr) ? 1 : 0;
          /* with no display there is nothing to draw: the free corner alone moves */
          if(has_x) select_rect(0, RUBBER, 1);
          else { xctx->nl_xr2 = xctx->mousex; xctx->nl_yr2 = xctx->mousey; }
        }
        Tcl_SetResult(interp, up ? "1" : "0", TCL_STATIC);
      } else if(!strcmp(sub, "end") || !strcmp(sub, "cancel")) {
        int end = !strcmp(sub, "end");
        char box[200];
        box[0] = '\0';
        if(up) {
          int dir = (xctx->nl_xr2 < xctx->nl_xr) ? 1 : 0;
          if(has_x) select_rect(0, END, -1); /* orders the box, erases the band, clears the flag */
          else {
            RECTORDER(xctx->nl_xr, xctx->nl_yr, xctx->nl_xr2, xctx->nl_yr2);
            xctx->ui_state &= ~STARTSELECT;
            xctx->nl_sem = 0;
            xctx->nl_probe = 0;
          }
          my_snprintf(box, S(box), "%.16g %.16g %.16g %.16g %d",
                      xctx->nl_xr, xctx->nl_yr, xctx->nl_xr2, xctx->nl_yr2, dir);
        }
        if(end) Tcl_SetResult(interp, box, TCL_VOLATILE);
        else Tcl_SetResult(interp, up ? "1" : "0", TCL_STATIC);
      } else if(!strcmp(sub, "active")) {
        Tcl_SetResult(interp, up ? "1" : "0", TCL_STATIC);
      } else {
        Tcl_SetResult(interp,
          "usage: xschem pick_band start x y | rubber | end | cancel | active", TCL_STATIC);
        return TCL_ERROR;
      }
    }

    /* pin_at <x> <y> [-all]
     *   The instance pin under the schematic-coordinate point (x,y), or "" if there
     *   is none. Answers by the pin-select click's own rule, find_closest_pin(): the
     *   pin's point must lie within the pick radius of (x,y), a lock=true instance's
     *   pins do not answer, and no pin answers while the pin layer is disabled.
     *   Returns one row
     *     <inst> <pin> <instname> <pinname> <px> <py>
     *   the instance and pin indexes, their names, and the pin's own point.
     *   With -all it returns a LIST of such rows, one per pin within the radius,
     *   nearest first (at equal distance the lowest instance index, then the lowest
     *   pin index), so its first row is the plain form's answer. That is for a caller
     *   that must choose among pins sharing a point -- a device pin abutting a net
     *   label's -- which the single nearest pin cannot express.
     *   READ-ONLY: it selects nothing, draws nothing and logs nothing; this is the
     *   probe half of a pin click, as `object_at` is of an object click. Unlike the
     *   click it does not depend on en_pin_select.
     *   Example, at the P pin of a resistor R1 that a net label l3 sits on:
     *     xschem pin_at 0 -30      --> 1 0 R1 P 0 -30
     *     xschem pin_at 0 -30 -all --> {1 0 R1 P 0 -30} {3 0 l3 p 0 -30} */
    else if(!strcmp(argv[1], "pin_at"))
    {
      Selected one, *hits = NULL;
      Tcl_DString ds;
      char num[60];
      char *endx = NULL, *endy = NULL;
      double mx = 0.0, my = 0.0, px, py;
      int k, n, all, bad;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      all = (argc == 5 && !strcmp(argv[4], "-all"));
      bad = (argc < 4 || argc > 5 || (argc == 5 && !all));
      /* each coordinate must be a number and nothing else: strtod has to consume
       * the word up to its NUL. atof() read `-all` in the y slot (a forgotten y),
       * `foo`, an empty word and `500x` as a coordinate and answered a pin for a
       * point the caller never asked about. */
      if(!bad) {
        mx = strtod(argv[2], &endx);
        my = strtod(argv[3], &endy);
        bad = (endx == argv[2] || *endx != '\0' || endy == argv[3] || *endy != '\0');
      }
      if(bad) {
        Tcl_SetResult(interp, "usage: xschem pin_at x y [-all]", TCL_STATIC);
        return TCL_ERROR;
      }
      if(all) {
        n = find_pins_at(mx, my, &hits);
      } else {
        n = find_closest_pin(mx, my, &one);
        hits = &one;
      }
      /* the names go out through Tcl_DStringAppendElement so an instance or pin
       * called `x17[1:0]` / `A[3:0]`, or one holding a space, stays ONE list element */
      Tcl_DStringInit(&ds);
      for(k = 0; k < n; ++k) {
        int i = hits[k].n, p = (int)hits[k].col;
        if(all) Tcl_DStringStartSublist(&ds);
        my_snprintf(num, S(num), "%d", i);
        Tcl_DStringAppendElement(&ds, num);
        my_snprintf(num, S(num), "%d", p);
        Tcl_DStringAppendElement(&ds, num);
        Tcl_DStringAppendElement(&ds, xctx->inst[i].instname ? xctx->inst[i].instname : "");
        Tcl_DStringAppendElement(&ds,
          get_tok_value((xctx->inst[i].ptr + xctx->sym)->rect[PINLAYER][p].prop_ptr, "name", 0));
        get_inst_pin_coord(i, p, &px, &py);
        my_snprintf(num, S(num), "%.16g", px);
        Tcl_DStringAppendElement(&ds, num);
        my_snprintf(num, S(num), "%.16g", py);
        Tcl_DStringAppendElement(&ds, num);
        if(all) Tcl_DStringEndSublist(&ds);
      }
      if(all) my_free(_ALLOC_ID_, &hits);
      Tcl_ResetResult(interp);
      Tcl_DStringResult(interp, &ds);
    }

    /* pin_escape_normal inst attr value
     *   Return the outward escape normal (a unit axis vector "nx ny") of the pin whose
     *   attribute 'attr' equals 'value' on instance 'inst' (nice_drag_rerouting §6,
     *   geometry-only). Example: xschem pin_escape_normal m1 name d --> 0 -1
     *   Empty string if the instance or pin is not found. */
    else if(!strcmp(argv[1], "pin_escape_normal"))
    {
      xSymbol *symbol;
      xRect *rct;
      double nx, ny;
      char num[60];
      int p, i, no_of_pins;
      const char *pin;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 5) {
        Tcl_SetResult(interp,
          "xschem pin_escape_normal requires an instance, a pin attribute and a value", TCL_STATIC);
        return TCL_ERROR;
      }
      i = get_instance(argv[2]);
      if(i < 0) { Tcl_SetResult(interp, "", TCL_STATIC); return TCL_OK; }
      symbol = xctx->sym + xctx->inst[i].ptr;
      no_of_pins = symbol->rects[PINLAYER];
      rct = symbol->rect[PINLAYER];
      for(p = 0; p < no_of_pins; p++) {
        pin = get_tok_value(rct[p].prop_ptr, argv[3], 0);
        if(!strcmp(pin, argv[4])) break;
      }
      if(p >= no_of_pins) { Tcl_SetResult(interp, "", TCL_STATIC); return TCL_OK; }
      get_pin_escape_normal(i, p, &nx, &ny);
      my_snprintf(num, S(num), "%g %g", nx, ny);
      Tcl_SetResult(interp, num, TCL_VOLATILE);
    }

    /* pin_marker add [-fast] [-layer N] [-tag T] inst pin
     * pin_marker remove [-fast] inst pin
     * pin_marker clear [-fast] [-tag T] [-all]
     * pin_marker list
     *   The markers on chosen instance pins (issue 1724): a thin upright ellipse
     *   round the pin, in the colour of layer N. The list belongs to the current
     *   window/tab context and is keyed by (hierarchy path, instance name, pin
     *   index), so a marker survives descend and return, undo and redo. It is not
     *   saved with the file, takes no undo slot and does not set the modified flag.
     *   'inst' is an instance name or index, as other commands take it. 'pin' is a
     *   pin index (any all-digit word is an index) or a pin name.
     *   add: mark the pin; default layer 16, default tag {}. Marking a pin that is
     *     already marked replaces its layer and tag. Returns 1 for a new marker, 0
     *     for a replaced one. An unknown instance, an unknown or out-of-range pin
     *     and a layer outside 1 .. (number of layers - 1) are errors.
     *   remove: unmark the pin. Returns 1 if a marker was removed, else 0.
     *   clear: drop every marker of the current context, or with -tag only those
     *     carrying tag T; -all does so in every window and tab. Returns the number
     *     of markers dropped.
     *   list: one row per marker of the current context, oldest first:
     *       {path instname pin layer tag x y}
     *     x y is the pin's point, or {} {} when the marker is not on the sheet being
     *     shown (another hierarchy level, or its instance is gone).
     *   add redraws; remove and clear redraw when they dropped a marker; with
     *   -fast none of them draws.
     *   Not written to the action log: a marker is a cue derived from a pick.
     *   Example: xschem pin_marker add -layer 16 -tag save R1 P --> 1
     *            xschem pin_marker list --> {. R1 0 16 save 0 -30}
     *   Loading another file and `xschem clear` drop the current context's
     *   markers too; `xschem unhilight_all` drops them and those of the windows
     *   linked to this one by a descend. */
    else if(!strcmp(argv[1], "pin_marker"))
    {
      static const char pm_usage[] =
        "usage: xschem pin_marker add [-fast] [-layer N] [-tag T] inst pin | "
        "remove [-fast] inst pin | clear [-fast] [-tag T] [-all] | list";
      const char *sub;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      sub = argc > 2 ? argv[2] : "";

      if(!strcmp(sub, "add") || !strcmp(sub, "remove")) {
        int is_add = !strcmp(sub, "add");
        int fast = 0, layer = 16, i, k, p = -1, rects = 0, res, bad = 0;
        const char *tag = "", *iname, *path;
        char *end;
        long lv;
        char msg[PATH_MAX];

        /* the last two words are the instance and the pin, whatever they look like;
         * every word between the verb and them must be an option */
        if(argc < 5) bad = 1;
        for(k = 3; !bad && k < argc - 2; ++k) {
          if(!strcmp(argv[k], "-fast")) fast = 1;
          else if(is_add && !strcmp(argv[k], "-layer") && k + 1 < argc - 2) {
            lv = strtol(argv[++k], &end, 10);
            if(end == argv[k] || *end != '\0' || lv < 1 || lv >= cadlayers) {
              my_snprintf(msg, S(msg), "xschem pin_marker: layer %s is not in 1 .. %d",
                          argv[k], cadlayers - 1);
              Tcl_SetResult(interp, msg, TCL_VOLATILE);
              return TCL_ERROR;
            }
            layer = (int)lv;
          }
          else if(is_add && !strcmp(argv[k], "-tag") && k + 1 < argc - 2) tag = argv[++k];
          else bad = 1;
        }
        if(bad) { Tcl_SetResult(interp, (char *)pm_usage, TCL_STATIC); return TCL_ERROR; }
        /* the default layer is out of range too when the user runs with few layers */
        if(is_add && layer >= cadlayers) {
          my_snprintf(msg, S(msg), "xschem pin_marker: layer %d is not in 1 .. %d",
                      layer, cadlayers - 1);
          Tcl_SetResult(interp, msg, TCL_VOLATILE);
          return TCL_ERROR;
        }
        path = xctx->sch_path[xctx->currsch] ? xctx->sch_path[xctx->currsch] : ".";
        i = get_instance(argv[argc - 2]);
        if(i >= 0 && xctx->inst[i].ptr >= 0) {
          rects = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
          if(isonlydigit(argv[argc - 1])) {
            lv = strtol(argv[argc - 1], &end, 10);
            p = (lv >= 0 && lv < rects) ? (int)lv : -1;
          } else {
            xRect *rct = (xctx->inst[i].ptr + xctx->sym)->rect[PINLAYER];
            for(p = 0; p < rects; ++p) {
              if(!strcmp(get_tok_value(rct[p].prop_ptr, "name", 0), argv[argc - 1])) break;
            }
            if(p >= rects) p = -1;
          }
        }
        if(is_add) {
          if(i < 0) {
            my_snprintf(msg, S(msg), "xschem pin_marker: instance not found: %s", argv[argc - 2]);
            Tcl_SetResult(interp, msg, TCL_VOLATILE);
            return TCL_ERROR;
          }
          iname = xctx->inst[i].instname;
          if(!iname || !iname[0]) {
            /* the key is the NAME: an instance without one cannot be found again */
            my_snprintf(msg, S(msg), "xschem pin_marker: instance %s has no name", argv[argc - 2]);
            Tcl_SetResult(interp, msg, TCL_VOLATILE);
            return TCL_ERROR;
          }
          if(p < 0) {
            my_snprintf(msg, S(msg), "xschem pin_marker: instance %s has no pin %s (it has %d)",
                        iname, argv[argc - 1], rects);
            Tcl_SetResult(interp, msg, TCL_VOLATILE);
            return TCL_ERROR;
          }
          res = pin_marker_add(path, iname, p, layer, tag);
          if(!fast) draw();
        } else {
          /* a marker whose instance was renamed or deleted since is still in the
           * list, so an instance word that resolves to nothing is taken as the
           * marker's own name, and an all-digit pin word as its index */
          iname = (i >= 0 && xctx->inst[i].instname) ? xctx->inst[i].instname : argv[argc - 2];
          if(p < 0 && isonlydigit(argv[argc - 1])) {
            lv = strtol(argv[argc - 1], &end, 10);
            p = (lv >= 0 && lv <= INT_MAX) ? (int)lv : -1;
          }
          res = p >= 0 ? pin_marker_remove(path, iname, p) : 0;
          if(res && !fast) draw();
        }
        Tcl_SetResult(interp, my_itoa(res), TCL_VOLATILE);
      }

      else if(!strcmp(sub, "clear")) {
        int fast = 0, all = 0, k, n, others = 0, bad = 0;
        const char *tag = NULL;

        for(k = 3; !bad && k < argc; ++k) {
          if(!strcmp(argv[k], "-fast")) fast = 1;
          else if(!strcmp(argv[k], "-all")) all = 1;
          else if(!strcmp(argv[k], "-tag") && k + 1 < argc) tag = argv[++k];
          else bad = 1;
        }
        if(bad) { Tcl_SetResult(interp, (char *)pm_usage, TCL_STATIC); return TCL_ERROR; }
        n = pin_marker_clear(tag);
        if(all) {
          /* every other window/tab context, by editing its own fields: no borrow of
           * the global xctx, so nothing of the current window is disturbed */
          for(k = 0; k < MAX_NEW_WINDOWS; ++k) {
            Xschem_ctx *ctx = get_window_ctx(k, NULL);
            if(!ctx || ctx == xctx) continue;
            others += pin_marker_clear_in(ctx, tag);
          }
        }
        if(!fast) {
          if(n) draw();
          /* the other windows are repainted the way a net-highlight style edit
           * repaints them: each visible one borrowed and drawn, a hidden tab left
           * for its next switch */
          if(others) net_hilight_redraw_other_windows();
        }
        Tcl_SetResult(interp, my_itoa(n + others), TCL_VOLATILE);
      }

      else if(!strcmp(sub, "list") && argc == 3) {
        Tcl_DString ds;
        char num[60];
        double px, py;
        int k;

        Tcl_DStringInit(&ds);
        for(k = 0; k < xctx->pin_markers; ++k) {
          const Pin_marker *m = &xctx->pin_marker[k];
          Tcl_DStringStartSublist(&ds);
          Tcl_DStringAppendElement(&ds, m->path);
          Tcl_DStringAppendElement(&ds, m->instname);
          my_snprintf(num, S(num), "%d", m->pin);
          Tcl_DStringAppendElement(&ds, num);
          my_snprintf(num, S(num), "%d", m->layer);
          Tcl_DStringAppendElement(&ds, num);
          Tcl_DStringAppendElement(&ds, m->tag);
          if(pin_marker_resolve(m, &px, &py) >= 0) {
            my_snprintf(num, S(num), "%.16g", px);
            Tcl_DStringAppendElement(&ds, num);
            my_snprintf(num, S(num), "%.16g", py);
            Tcl_DStringAppendElement(&ds, num);
          } else {
            Tcl_DStringAppendElement(&ds, "");
            Tcl_DStringAppendElement(&ds, "");
          }
          Tcl_DStringEndSublist(&ds);
        }
        Tcl_ResetResult(interp);
        Tcl_DStringResult(interp, &ds);
      }

      else {
        Tcl_SetResult(interp, (char *)pm_usage, TCL_STATIC);
        return TCL_ERROR;
      }
    }

    /* pinlist inst [attr]
     *   List all pins of instance 'inst'
     *   if no 'attr' is given return full attribute string,
     *   else return value for attribute 'attr'.
     *   Example: xschem pinlist x3 name
     *   -->  { {0} {PLUS} } { {1} {OUT} } { {2} {MINUS} }
     *   Example: xschem pinlist x3 dir
     *   -->  { {0} {in} } { {1} {out} } { {2} {in} }
     *   Example: xschem pinlist x3
     *   --> { {0} {name=PLUS dir=in } } { {1} {name=OUT dir=out } }
     *       { {2} {name=MINUS dir=in } }
     */
    /* pin_names [on|off|auto|cycle]
     *   P5 global pin-name visibility tri-state (doc/claude/specs/cadence_pin_name_text.md
     *   §4.8). Sets the show_pin_names Tcl var (on=force-show all owned pins, off=force-hide,
     *   auto=defer to each pin's show_pinname), reconciles the symbol's name views and
     *   redraws. "cycle" advances auto->on->off->auto. With no arg just returns the
     *   current mode. Pure view op: no undo, no modify. */
    else if(!strcmp(argv[1], "pin_names"))
    {
      const char *cur;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      cur = tclgetvar("show_pin_names");
      if(!cur || (strcmp(cur, "on") && strcmp(cur, "off") && strcmp(cur, "auto"))) {
        cur = "auto";
        tclsetvar("show_pin_names", cur);   /* normalize an unset/bogus value so the var,
                                             * the menu radios and pin_name_shown() agree */
      }
      if(argc > 2) {
        const char *mode = argv[2];
        if(!strcmp(mode, "cycle"))
          mode = !strcmp(cur, "auto") ? "on" : !strcmp(cur, "on") ? "off" : "auto";
        if(strcmp(mode, "on") && strcmp(mode, "off") && strcmp(mode, "auto")) {
          Tcl_SetResult(interp, "xschem pin_names: expected on|off|auto|cycle", TCL_STATIC);
          return TCL_ERROR;
        }
        if(strcmp(mode, cur)) {             /* only reconcile+redraw on an actual change */
          tclsetvar("show_pin_names", mode);
          pin_names_sync_cache();           /* keep the cache correct even in schematic mode,
                                             * where reconcile_all early-returns (symbol-only) */
          pin_views_reconcile_all();
          draw();
          cur = mode;
        }
      }
      Tcl_SetResult(interp, (char *)cur, TCL_VOLATILE);
    }

    /* pin_scope_prop_uniform <scope> <token>
     *   Returns "1" if <token>'s value is identical across every pin in <scope>
     *   (current|selected|all), else "0". An empty or single-pin scope is "1" (uniform by
     *   construction). Drives the pin form's Name-greying rule: the Name entry is disabled iff
     *   NOT uniform (a >1-pin scope with differing names), editable otherwise
     *   (symbol_editor_apply_scope.md §4.2/§5.3). Uses the same pin_scope_targets() resolver as
     *   apply_pin_prop so the decision matches what an Apply would touch. Read-only. */
    else if(!strcmp(argv[1], "pin_scope_prop_uniform"))
    {
      int i, n, ntargets, primary = -1, uniform = 1;
      int *targets;
      const char *scope, *tok, *val;
      char *first = NULL;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 4) {
        Tcl_SetResult(interp, "xschem pin_scope_prop_uniform needs: scope token", TCL_STATIC);
        return TCL_ERROR;
      }
      scope = argv[2]; tok = argv[3];
      ntargets = pin_scope_resolve(scope, &primary, &targets);
      for(i = 0; i < ntargets; i++) {
        n = targets[i];
        val = get_tok_value(xctx->rect[PINLAYER][n].prop_ptr, tok, 0);
        if(i == 0) my_strdup(_ALLOC_ID_, &first, val);   /* copy: get_tok_value's buffer is reused */
        else if(!first || strcmp(first, val)) { uniform = 0; break; }
      }
      if(first) my_free(_ALLOC_ID_, &first);
      my_free(_ALLOC_ID_, &targets);
      Tcl_SetResult(interp, uniform ? "1" : "0", TCL_STATIC);
    }

    /* pin_stub_geom: (xschem pin_stub_geom inst pin stublen) "x1 y1 x2 y2 dx dy" -- the stub
     * segment for that instance pin extended outward by stublen: start = pin abs coord, end =
     * start + outward*stublen, (dx dy) = the absolute outward unit direction. B4, §4.3. */
    else if(!strcmp(argv[1], "pin_stub_geom"))
    {
      Pin_stub_geom g;
      char b[160];
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc <= 4) {
        Tcl_SetResult(interp, "xschem pin_stub_geom: give an instance index, pin index and stub length", TCL_STATIC);
        return TCL_ERROR;
      }
      if(compute_pin_stub_geom(atoi(argv[2]), atoi(argv[3]), atof(argv[4]), &g)) {
        my_snprintf(b, S(b), "%g %g %g %g %g %g", g.x1, g.y1, g.x2, g.y2, g.dx, g.dy);
        Tcl_SetResult(interp, b, TCL_VOLATILE);
      } else {
        Tcl_SetResult(interp, "", TCL_STATIC);
      }
    }
    /* pin_stub_sizing: (xschem pin_stub_sizing) "size textheight stublen" the wire-stubber would
     * use for the current selection's targets -- median pin-name size, label line height, and the
     * grid-snapped stub length (>2*height). Empty when nothing is selected. B3, §4.2. */
    else if(!strcmp(argv[1], "pin_stub_sizing"))
    {
      Pin_stub_target *t = NULL;
      Pin_stub_sizing sz;
      int nt;
      char b[96];
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      nt = collect_pin_stub_targets(&t);
      if(nt > 0 && compute_pin_stub_sizing(t, nt, &sz)) {
        my_snprintf(b, S(b), "%g %g %g", sz.size, sz.text_h, sz.stub_len);
        Tcl_SetResult(interp, b, TCL_VOLATILE);
      } else {
        Tcl_SetResult(interp, "", TCL_STATIC);
      }
      if(t) my_free(_ALLOC_ID_, &t);
    }
    /* pin_stub_targets: (xschem pin_stub_targets) the (instance, pin) pairs the wire-stubber
     * would process for the current selection, as a Tcl list of {inst pin} pairs -- selected
     * pins win, else a whole instance's not-already-wired pins. B2, wire_stub_netlabel.md §4.1.
     * Read-only dry-run of the selection scan (the mutating `add_pin_stubs` lands at B6). */
    else if(!strcmp(argv[1], "pin_stub_targets"))
    {
      Pin_stub_target *t = NULL;
      int nt, k;
      char *res = NULL;
      char b[64];
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      nt = collect_pin_stub_targets(&t);
      for(k = 0; k < nt; ++k) {
        my_snprintf(b, S(b), "%s{%d %d}", k ? " " : "", t[k].inst, t[k].pin);
        my_mstrcat(_ALLOC_ID_, &res, b, NULL);
      }
      if(t) my_free(_ALLOC_ID_, &t);
      Tcl_SetResult(interp, res ? res : "", TCL_VOLATILE);
      my_free(_ALLOC_ID_, &res);
    }

    else if(!strcmp(argv[1], "pinlist"))
    {
      int i, p, no_of_pins, first = 1;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        if((i = get_instance(argv[2])) < 0 ) {
          Tcl_SetResult(interp, "xschem pinlist: instance not found", TCL_STATIC);
          return TCL_ERROR;
        }
        no_of_pins= (xctx->inst[i].ptr+ xctx->sym)->rects[PINLAYER];
        for(p=0;p<no_of_pins;p++) {
          if(first == 0) Tcl_AppendResult(interp, " ", NULL);
          if(argc > 3 && argv[3][0]) {
            Tcl_AppendResult(interp, "{ {", my_itoa(p), "} {",
              get_tok_value(xctx->sym[xctx->inst[i].ptr].rect[PINLAYER][p].prop_ptr, argv[3], 0),
              "} }", NULL);
          } else {
            Tcl_AppendResult(interp, "{ {", my_itoa(p), "} {",
               (xctx->inst[i].ptr+ xctx->sym)->rect[PINLAYER][p].prop_ptr, "} }", NULL);
          }
          first = 0;
        }
      }
    }

    /* place_symbol [sym_name] [prop]
     *   Start a GUI placement operation of specified 'sym_name' symbol.
     *   If 'sym_name' not given prompt user
     *   'prop' is the attribute string of the symbol.
     *   If not given take from symbol template attribute.
     */
    else if(!strcmp(argv[1], "place_symbol"))
    {
      int ret;
      Xschem_ctx *own; /* issue 2078: the window this command marks busy */
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(scheduler_readonly_reject(interp, "place_symbol")) return TCL_ERROR;
      /* issue 0243 F1 -- see leave_wire_draw_for(). ALL three arg forms arm a cursor placement
       * (they differ only in whether the symbol/prop is given up front), so all three are gated;
       * scripted instantiation that commits outright goes through `xschem instance`, not here. */
      leave_wire_draw_for("Insert symbol");
      leave_shape_draw_for("Insert symbol");   /* issue 0269 -- phase 3, the SHAPE twin: see leave_shape_draw_for() (callback.c) */
      /* issue 0242 -- see leave_placement_for(). place_symbol reaches the orphan WITHOUT an
       * unselect_all: it just ORs PLACE_SYMBOL over the live preview below, so the two placements
       * share one STARTMOVE and the first one's instance is left committed when the second is
       * dropped or aborted. Gated with all three arg forms, like the wire gate above. */
      leave_placement_for("Insert symbol");
      /* issue 0265 -- and a pending PASTE, the door this verb reaches the SAME way it reaches the
       * placement one: place_symbol() runs its own unselect_all, which zeroes ui_state wholesale
       * and dropped STARTMERGE with no delete() (measured: merge, place_symbol -> ui 296 -> 8232,
       * merged wire committed, ESC then removes only the symbol). */
      leave_merge_for("Insert symbol");
      own = xctx;
      own->semaphore++;
      rebuild_selected_array();
      if(xctx->lastsel && xctx->sel_array[0].type==ELEMENT) {
        /* issue 0831 -- the symbol reference is .sch DATA and the old splice sat inside
         * a `[file dirname {...}]` COMMAND SUBSTITUTION, so a `}` or a `[` in it was
         * script (issues 0827 + 0829 at one site). The substitution is deleted outright:
         * the dirname is taken by tcl_call() and the result assigned with tclsetvar(),
         * which is Tcl_SetVar/TCL_GLOBAL_ONLY -- exactly what the old global-level `set`
         * did. abs_sym_path() returns tclresult() and tcl_call()'s tclsetvar() writes
         * through the interpreter, invalidating it, so each result is copied out before
         * the next call (the token.c sanitize() rule, util.c:1122). Heap copies, not a
         * fixed buffer: a symbol reference has no length bound and a bounded copy would
         * truncate silently. NB tcl_hook2() still evaluates a `tcleval(`-prefixed name
         * here -- that is by design (issue 0823) and no conversion changes it. */
        char *symref = NULL;
        char *instdir = NULL;
        my_strdup2(_ALLOC_ID_, &symref,
             abs_sym_path(tcl_hook2(xctx->inst[xctx->sel_array[0].n].name), ""));
        my_strdup2(_ALLOC_ID_, &instdir, tcl_call("file dirname", symref, NULL, NULL));
        tclsetvar("INITIALINSTDIR", instdir);
        my_free(_ALLOC_ID_, &symref);
        my_free(_ALLOC_ID_, &instdir);
      }
      xctx->mx_double_save = xctx->mousex_snap;
      xctx->my_double_save = xctx->mousey_snap;
      if(argc > 3) {
        /*               pos  name     x                  y               rot flip prop   draw first to_push_undo */
        ret = place_symbol(-1,argv[2],xctx->mousex_snap, xctx->mousey_snap, 0, 0,  argv[3], 4,   1,    1);
      } else if(argc > 2) {
        ret = place_symbol(-1,argv[2],xctx->mousex_snap, xctx->mousey_snap, 0, 0,  NULL,    4,   1,    1);
      } else {
        xctx->last_command = 0;
        ret = place_symbol(-1,NULL,   xctx->mousex_snap, xctx->mousey_snap, 0, 0,  NULL,    4,   1,    1);
      }
      if(ret) {
        xctx->mousey_snap = xctx->my_double_save;
        xctx->mousex_snap = xctx->mx_double_save;
        move_objects(START,0,0,0);
        stamp_placement_preview();  /* issue 0241 -- see stamp_placement_preview() in select.c */
        xctx->ui_state |= PLACE_SYMBOL;
      }
      window_mark_lower(own); /* on the window that was marked, whatever is in front now */
      Tcl_ResetResult(interp);
    }

    /* place_text
     *   Start a GUI placement of a text object */
    else if(!strcmp(argv[1], "place_text"))
    {
      Xschem_ctx *own; /* issue 2078: the window this command marks busy */
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /* phase 2 -- see leave_wire_draw_for(). The scriptable twin of `case 't'` (callback.c) and
       * of context-menu pick 6; all three arm a PLACE_TEXT cursor placement. */
      leave_wire_draw_for("Place text");
      leave_shape_draw_for("Place text");   /* issue 0269 -- phase 3, the SHAPE twin: see leave_shape_draw_for() (callback.c) */
      /* issue 0242 -- see leave_placement_for(). Gated before the unselect_all(1) below AND
       * before place_text()'s modal text dialog, so a CANCELLED dialog cannot leave the terminal
       * state (measured ui=0 with sympin_preview stuck at 1: the deselect had already dropped
       * START_SYMPIN, and no PLACE_TEXT was ever armed to give abort_operation() something to
       * tear down). Same pick-time rule as `Add image`. */
      leave_placement_for("Place text");
      leave_merge_for("Place text");   /* issue 0265 -- and a pending paste, before the same
                                        * unselect_all(1) and the same modal dialog */
      own = xctx;
      own->semaphore++;
      xctx->last_command = 0;
      unselect_all(1);
      xctx->mx_double_save = xctx->mousex_snap;
      xctx->my_double_save = xctx->mousey_snap;
      if(place_text(0, xctx->mousex_snap, xctx->mousey_snap)) { /* 1 = draw text 24122002 */
        xctx->mousey_snap = xctx->my_double_save;
        xctx->mousex_snap = xctx->mx_double_save;
        move_objects(START,0,0,0);
        stamp_placement_preview();  /* issue 0241 -- see stamp_placement_preview() in select.c */
        xctx->ui_state |= PLACE_TEXT;
      }
      window_mark_lower(own); /* on the window that was marked, whatever is in front now */
      Tcl_ResetResult(interp);
    }

    /* polygon x1 y1 x2 y2 x3 y3 ... [prop]
     *   Place a polygon with the given points on the current layer
     *   (rectcolor); an odd trailing argument is the attribute string.
     *   This is the replay form of a drawn polygon in the action log
     *   (Phase 3 slice B). Coordinates are stored as given -- pass the first
     *   point again as the last to close the polygon.
     * polygon [gui]
     *   Start a GUI placement of a polygon
     *   if `gui` argument is given start a polygon GUI placement with 1st point
     *   set to current mouse coordinates */
    /* poly_id layer index
     *   session-stable id of the polygon at (layer, index), or -1 if out of
     *   range. Shared graphical id space; resolve back with `poly_index id` */
    else if(!strcmp(argv[1], "poly_id"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 3) {
        int c = atoi(argv[2]), n = atoi(argv[3]);
        if(c >= 0 && c < cadlayers && n >= 0 && n < xctx->polygons[c]) {
          char s[30];
          my_snprintf(s, S(s), "%u", xctx->poly[c][n].id);
          Tcl_SetResult(interp, s, TCL_VOLATILE);
        } else {
          Tcl_SetResult(interp, "-1", TCL_STATIC);
        }
      }
    }
    /* poly_index id
     *   current "{layer index}" of the polygon with that id, or -1 if none */
    else if(!strcmp(argv[1], "poly_index"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        unsigned int id = (unsigned int)strtoul(argv[2], NULL, 10);
        int layer, idx = gfx_index_from_id(POLYGON, id, &layer);
        if(idx < 0) {
          Tcl_SetResult(interp, "-1", TCL_STATIC);
        } else {
          char s[40];
          my_snprintf(s, S(s), "%d %d", layer, idx);
          Tcl_SetResult(interp, s, TCL_VOLATILE);
        }
      }
    }
    else if(!strcmp(argv[1], "polygon"))
    {
      char *endp;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(scheduler_readonly_reject(interp, "polygon")) return TCL_ERROR;
      if(argc > 7 && (strtod(argv[2], &endp), endp != argv[2])) {
        int i, points = 0, save;
        const char *prop = NULL;
        double *px, *py;
        for(i = 2; i + 1 < argc; i += 2) {     /* count leading coordinate pairs */
          strtod(argv[i], &endp);
          if(endp == argv[i]) break;
          points++;
        }
        if(i < argc) prop = argv[i];           /* odd trailing arg = attributes */
        if(points < 3) {
          Tcl_SetResult(interp, "xschem polygon: need at least 3 x y points", TCL_STATIC);
          return TCL_ERROR;
        }
        px = my_malloc(_ALLOC_ID_, points * sizeof(double));
        py = my_malloc(_ALLOC_ID_, points * sizeof(double));
        for(i = 0; i < points; ++i) {
          px[i] = atof(argv[2 + 2*i]);
          py[i] = atof(argv[3 + 2*i]);
        }
        store_poly(-1, px, py, points, xctx->rectcolor, 0, (char *)prop);
        save = xctx->draw_window; xctx->draw_window = 1;
        drawpolygon(xctx->rectcolor, NOW, px, py, points, 0, 0, 0.0, 0);
        xctx->draw_window = save;
        my_free(_ALLOC_ID_, &px);
        my_free(_ALLOC_ID_, &py);
        set_modify(1);
        Tcl_ResetResult(interp);
      }
      else if(argc > 2 && !strcmp(argv[2], "gui")) {
        int infix_interface = tclgetboolvar("infix_interface");
        /* phase 1 -- see leave_wire_draw_for(). This is also the `P` key: Shift+P is bound to the
         * registry action tools.insert_polygon, whose command IS `xschem polygon gui`. */
        leave_wire_draw_for("Polygon");
        leave_shape_draw_for("Polygon");   /* issue 0269 -- phase 3, all four gates at every shape arm: see the ctx-menu Rectangle pick (callback.c) */
        leave_placement_for("Polygon");
        leave_merge_for("Polygon");
        if(infix_interface) {
          xctx->mx_double_save=xctx->mousex_snap;
          xctx->my_double_save=xctx->mousey_snap;
          xctx->last_command = 0;
          new_polygon(PLACE, xctx->mousex_snap, xctx->mousey_snap);
        } else {
          xctx->ui_state |= MENUSTART;
          xctx->ui_state2 = MENUSTARTPOLYGON;
        }
      } else {
        leave_wire_draw_for("Polygon");   /* truncated coordinate forms arm here too */
        leave_shape_draw_for("Polygon");   /* issue 0269 -- phase 3, all four gates at every shape arm: see the ctx-menu Rectangle pick (callback.c) */
        leave_placement_for("Polygon");
        leave_merge_for("Polygon");
        xctx->ui_state |= MENUSTART;
        xctx->ui_state2 = MENUSTARTPOLYGON;
      }
    }

    /* preview_window create|draw|destroy|close [win_path] [file]
     *   destroy: will delete preview schematic data and destroy container window
     *   close: same as destroy but leave the container window.
     *   Used in fileselector to show a schematic preview.
     */
    else if(!strcmp(argv[1], "preview_window"))
    {
      int res = 0;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /* 1492's family again, and already a KNOWN headless death: the comment block in
       * tests/headless/test_raw_read_dispatch.tcl names this verb beside
       * compare_schematics as one it cannot drive. preview_window() (xinit.c) opens with
       * Tk_NameToWindow(interp, win_path, mainwindow) on a NULL `mainwindow` -- Tk was
       * never initialised with has_x 0 -- so `xschem preview_window create .x .x.drw`
       * killed the process (measured, gdb: #0 Tk_NameToWindow #1 preview_window
       * #2 xschem_cmds_p). Like the other four this verb IS its X effect: it makes a Tk
       * child window exist and paints a schematic into it. Its only callers are the file
       * chooser, the insert dialog and the bindkey cheat sheet (src/xschem.tcl), none of
       * which can open without Tk, so nothing product-side moves. preview_window() takes
       * its own entry guard for any future caller.
       * See doc/claude/issues/1492-*.md and receipts/A-verify.md */
      if(scheduler_needs_x_reject(interp, "preview_window")) return TCL_ERROR;
      if(argc == 3) res = preview_window(argv[2], "", NULL);
      else if(argc == 4) res = preview_window(argv[2], argv[3], NULL);
      else if(argc == 5) {
        char f[PATH_MAX + 100];
        /* issue 0816: `~/` is expanded in C. This used to be
         * `regsub {^~/} {<path>} {<home>/}` handed to tcleval(), which SPLICES
         * the path into a Tcl script inside a brace group -- a path containing
         * `}` closed the group and the rest of it EXECUTED (measured on this
         * verb). expand_tilde() (util.c) is the same transformation with nothing
         * to escape from, and it is tilde-ONLY, exactly as the regsub was: a
         * brace-quoted word never did variable substitution either. */
        expand_tilde(argv[4], f, (int)S(f));
        res = preview_window(argv[2], argv[3], f);
      }
      Tcl_SetResult(interp, my_itoa(res), TCL_VOLATILE);
    }


    /* print png|svg|ps|pdf|ps_full|pdf_full img_file [img_x img_y] [x1 y1 x2 y2]
     *   If img_x and img_y are set to 0 (recommended for svg and ps/pdf)
     *   they will be calculated by xschem automatically
     *   if img_x and img_y are given they will set the bitmap size, if
     *   area to export is not given then use the selection boundbox if
     *   a selection exists or do a full zoom.
     *   Export current schematic to image.
     *                            img x   y size    xschem area to export
     *      0     1    2    3         4   5             6    7   8   9
     *   xschem print png file.png  [400 300]       [ -300 -200 300 200 ]
     *   xschem print svg file.svg  [400 300]       [ -300 -200 300 200 ]
     *   xschem print ps  file.ps   [400 300]       [ -300 -200 300 200 ]
     *   xschem print eps file.eps  [400 300]       [ -300 -200 300 200 ]
     *   xschem print pdf file.pdf  [400 300]       [ -300 -200 300 200 ]
     *   xschem print ps_full  file.ps
     *   xschem print pdf_full file.pdf
     *   xschem print svg_view|png_view|pdf_view [img_file]
     *      the view as the window shows it, whatever is selected; the
     *      selection is kept (what File > Image export does, issue 2004)
     */
    else if(!strcmp(argv[1], "print") )
    {
      Zoom_info zi;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 3) {
        Tcl_SetResult(interp, "xschem print needs at least 1 more arguments: plot_type", TCL_STATIC);
        return TCL_ERROR;
      }
      /* P6: the svg/ps export paths (svg_draw_symbol/ps_draw_symbol) don't go through draw(),
       * so refresh the pin-name visibility cache here (png uses the screen draw() path). */
      pin_names_sync_cache();
      /* S7: same reason -- the annotation-class mask is a cache and the export back ends
       * never refresh it. Without this the FIRST export after any Tcl-side change renders
       * with the previous value, which is the measured show_hidden_texts defect (0453). */
      annot_show_sync_cache();
      if(argc > 3) {
        my_strncpy(xctx->plotfile, tcl_call("file normalize", argv[3], NULL, NULL),
                   S(xctx->plotfile));
      }
      /* issue 2004: the words of the three entries File > Image export > `SVG Export`,
       * `PNG Export` and `PDF/PS Export`. They write the view, as the entries' descriptions
       * say and as the print keys do (handle_key_press() calls the same three functions),
       * and never look at the selection: the plain words below take the selection's area
       * when something is selected and unselect it, which after `q` and `OK` in the
       * property form wrote the edited device alone. The plain words keep that rule for
       * scripts; the cut-out has menu entries of its own (export_selection,
       * src/action_registry.tcl). */
      if(!strcmp(argv[2], "svg_view")) svg_draw();
      else if(!strcmp(argv[2], "png_view")) print_image();
      else if(!strcmp(argv[2], "pdf_view")) ps_draw(7, 0, 0);
      else if(!strcmp(argv[2], "pdf") || !strcmp(argv[2],"ps") || !strcmp(argv[2],"eps")) {
        double save_lw = xctx->lw;
        int save_min_lw = xctx->min_lw; /* given back with it: linewidth_back(), issue 1916 */
        int fullzoom = 0;
        int w = 0, h = 0;
        int eps = 0;
        double x1 = 0., y1 = 0., x2 = 0., y2 = 0.;

        if(!strcmp(argv[2],"eps")) eps = 1;
        if(eps && xctx->lastsel == 0) {
          if(has_x) tcleval("alert_ {EPS export works only on a selection} {}");
          else  dbg(0, "EPS export works only on a selection\n");
        } else if(argc == 6 && eps == 0) {
          if(xctx->lastsel) {
            xRect boundbox;
            calc_drawing_bbox(&boundbox, 1);
            x1 =boundbox.x1;
            y1 =boundbox.y1;
            x2 =boundbox.x2;
            y2 =boundbox.y2;
          } else {
            fullzoom = 2; /* 2: set paper size to bounding box instead of a4/letter */
          }
          w = atoi(argv[4]);
          h = atoi(argv[5]);
          if(w == 0) w = xctx->xrect[0].width;
          if(h == 0) h = xctx->xrect[0].height;
          save_restore_zoom(1, &zi);
          set_viewport_size(w, h, xctx->lw);
          if(xctx->lastsel) {
            zoom_box(x1, y1, x2, y2, 1.0);
            unselect_all(0);
          }
          else zoom_full(0, 0, 2 * tclgetboolvar("zoom_full_center"), 0.97);
          resetwin(1, 1, 1, w, h);
          ps_draw(7, fullzoom, eps);
          save_restore_zoom(0, &zi);
          resetwin(1, 1, 1, xctx->xrect[0].width, xctx->xrect[0].height);
          linewidth_back(save_lw, save_min_lw);
        } else if(argc == 10 || xctx->lastsel) {
          if(xctx->lastsel) {
            xRect boundbox;
            calc_drawing_bbox(&boundbox, 1);
            unselect_all(0);
            x1 =boundbox.x1;
            y1 =boundbox.y1;
            x2 =boundbox.x2;
            y2 =boundbox.y2;
            w = (int) fabs(x2 - x1);
            h = (int) fabs(y2 - y1);
          } else {
            w = atoi(argv[4]);
            h = atoi(argv[5]);
            x1 = atof(argv[6]);
            y1 = atof(argv[7]);
            x2 = atof(argv[8]);
            y2 = atof(argv[9]);
          }
          fullzoom = 2;
          if(w == 0) w = (int) fabs(x2 - x1);
          if(h == 0) h = (int) fabs(y2 - y1);
          save_restore_zoom(1, &zi);
          set_viewport_size(w, h, xctx->lw);
          zoom_box(x1, y1, x2, y2, 1.0);
          resetwin(1, 1, 1, w, h);
          ps_draw(7, fullzoom, eps);
          save_restore_zoom(0, &zi);
          resetwin(1, 1, 1, xctx->xrect[0].width, xctx->xrect[0].height);
          linewidth_back(save_lw, save_min_lw);
        } else {
          fullzoom = 0;
          ps_draw(7, fullzoom, eps);
        }
      }
      else if(!strcmp(argv[2], "pdf_full") || !strcmp(argv[2],"ps_full")) {
        int fullzoom = 1;
        ps_draw(7, fullzoom, 0);
      }
      else if(!strcmp(argv[2], "png")) {
        double save_lw = xctx->lw;
        int save_min_lw = xctx->min_lw; /* given back with it: linewidth_back(), issue 1916 */
        int w = 0, h = 0;
        double x1 = 0., y1 = 0., x2 = 0., y2 = 0.;
        if(argc == 6) {
          if(xctx->lastsel) {
            xRect boundbox;
            calc_drawing_bbox(&boundbox, 1);
            x1 =boundbox.x1;
            y1 =boundbox.y1;
            x2 =boundbox.x2;
            y2 =boundbox.y2;
          }
          w = atoi(argv[4]);
          h = atoi(argv[5]);
          if(w == 0) w = xctx->xrect[0].width;
          if(h == 0) h = xctx->xrect[0].height;
          save_restore_zoom(1, &zi);
          set_viewport_size(w, h, xctx->lw);
          if(xctx->lastsel) {
            zoom_box(x1, y1, x2, y2, 1.0);
            unselect_all(0);
          }
          else zoom_full(0, 0, 2 * tclgetboolvar("zoom_full_center"), 0.97);
          resetwin(1, 1, 1, w, h);
          print_image();
          save_restore_zoom(0, &zi);
          resetwin(1, 1, 1, xctx->xrect[0].width, xctx->xrect[0].height);
          linewidth_back(save_lw, save_min_lw);
        } else if(argc == 10 || xctx->lastsel) {
          if(xctx->lastsel) {
            xRect boundbox;
            calc_drawing_bbox(&boundbox, 1);
            unselect_all(0);
            x1 =boundbox.x1;
            y1 =boundbox.y1;
            x2 =boundbox.x2;
            y2 =boundbox.y2;
            w = (int) fabs(x2 - x1);
            h = (int) fabs(y2 - y1);
          } else {
            w = atoi(argv[4]);
            h = atoi(argv[5]);
            x1 = atof(argv[6]);
            y1 = atof(argv[7]);
            x2 = atof(argv[8]);
            y2 = atof(argv[9]);
          }
          if(w == 0) w = (int) fabs(x2 - x1);
          if(h == 0) h = (int) fabs(y2 - y1);
          dbg(1, "w=%d h=%d, lw=%g bbox=%g %g %g %g\n", w, h, xctx->lw, x1, y1, x2, y2);
          save_restore_zoom(1, &zi);
          set_viewport_size(w, h, xctx->lw);
          zoom_box(x1, y1, x2, y2, 1.0);
          resetwin(1, 1, 1, w, h);
          print_image();
          save_restore_zoom(0, &zi);
          resetwin(1, 1, 1, xctx->xrect[0].width, xctx->xrect[0].height);
          linewidth_back(save_lw, save_min_lw);
        } else {
          print_image();
        }
      }
      else if(!strcmp(argv[2], "svg")) {
        double save_lw = xctx->lw;
        int save_min_lw = xctx->min_lw; /* given back with it: linewidth_back(), issue 1916 */
        int w = 0, h = 0;
        double x1 = 0., y1 = 0., x2 = 0., y2 = 0.;
        if(argc == 6) {
          if(xctx->lastsel) {
            xRect boundbox;
            calc_drawing_bbox(&boundbox, 1);
            x1 =boundbox.x1;
            y1 =boundbox.y1;
            x2 =boundbox.x2;
            y2 =boundbox.y2;
          }
          w = atoi(argv[4]);
          h = atoi(argv[5]);
          if(w == 0) w = xctx->xrect[0].width;
          if(h == 0) h = xctx->xrect[0].height;
          save_restore_zoom(1, &zi);
          set_viewport_size(w, h, xctx->lw);
          if(xctx->lastsel) {
            zoom_box(x1, y1, x2, y2, 1.0);
            unselect_all(0);
          }
          else zoom_full(0, 0, 2 * tclgetboolvar("zoom_full_center"), 0.97);
          resetwin(1, 1, 1, w, h);
          svg_draw();
          save_restore_zoom(0, &zi);
          resetwin(1, 1, 1, xctx->xrect[0].width, xctx->xrect[0].height);
          linewidth_back(save_lw, save_min_lw);
        } else if(argc == 10 || xctx->lastsel) {
          if(xctx->lastsel) {
            xRect boundbox;
            calc_drawing_bbox(&boundbox, 1);
            unselect_all(0);
            x1 =boundbox.x1;
            y1 =boundbox.y1;
            x2 =boundbox.x2;
            y2 =boundbox.y2;
            w = (int) fabs(x2 - x1);
            h = (int) fabs(y2 - y1);
          } else {
            w = atoi(argv[4]);
            h = atoi(argv[5]);
            x1 = atof(argv[6]);
            y1 = atof(argv[7]);
            x2 = atof(argv[8]);
            y2 = atof(argv[9]);
          }
          if(w == 0) w = (int) fabs(x2 - x1);
          if(h == 0) h = (int) fabs(y2 - y1);
          dbg(1, "w=%d, h=%d\n", w, h);
          save_restore_zoom(1, &zi);
          set_viewport_size(w, h, xctx->lw);
          zoom_box(x1, y1, x2, y2, 1.0);
          resetwin(1, 1, 1, w, h);
          svg_draw();
          save_restore_zoom(0, &zi);
          resetwin(1, 1, 1, xctx->xrect[0].width, xctx->xrect[0].height);
          linewidth_back(save_lw, save_min_lw);
        } else {
          svg_draw();
        }
      }
      draw();
      Tcl_ResetResult(interp);
    }

    /* print_hilight_net show
     *   from highlighted nets/pins/labels:
     *   show == 0   ==> create pins from highlight nets
     *   show == 1   ==> show list of highlight net in a dialog box
     *   show == 2   ==> create labels with i prefix from hilight nets
     *   show == 3   ==> show list of highlight net with path and label
     *                  expansion in a dialog box
     *   show == 4   ==> create labels without i prefix from hilight nets
     *   for show = 0, 2, 4 user should complete GUI placement
     *   of created objects */
    else if(!strcmp(argv[1], "print_hilight_net"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        print_hilight_net(atoi(argv[2]));
        /* self-log at core (0061): the sym.list menu items + script. Modes 0/2/4
         * create pins/labels (mutate), 1/3 print; all are deterministic + replayable.
         * Tcl-backed registered keys eval this same command -> deduped here. */
        log_action("xschem print_hilight_net %d", atoi(argv[2]));
      }
    }

    /* print_spice_element inst
     *   Print spice raw netlist line for instance (number or name) 'inst' */
    else if(!strcmp(argv[1], "print_spice_element") )
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        int inst;
        if((inst = get_instance(argv[2])) < 0 ) {
          Tcl_SetResult(interp, "xschem replace_symbol: instance not found", TCL_STATIC);
          return TCL_ERROR;
        }
        print_spice_element(stderr, inst);
      }
    }


    /* propagate_hilights [set clear]
     *   Debug: wrapper to propagate_hilights() function */
    else if(!strcmp(argv[1], "propagate_hilights"))
    {
      int set = 1, clear = 0;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 3) {
         set = atoi(argv[2]);
         clear = atoi(argv[3]);
      }
      propagate_hilights(set, clear, XINSERT_NOREPLACE);
    }

    /* push_undo
     *   Push current state on undo stack */
    else if(!strcmp(argv[1], "push_undo"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      xctx->push_undo();
      Tcl_ResetResult(interp);
    }
    else { *cmd_found = 0;}
  return TCL_OK;
}

/* RE-READ THE CURRENT DATABASE IN PLACE, for a case-mode change.
 * doc/claude/specs/raw_case_mode.md section 3.
 *
 * A case-mode change is a RE-READ, never a flag flip: folding is destructive, so
 * a control that only moved a flag would be lying about every database read
 * before it moved. This is that re-read, shared by `xschem raw case <mode>` and
 * by `xschem raw read ... -case <mode>` when the file it names is already
 * loaded (where extra_rawfile() only SWITCHES, so without this the option would
 * be exactly the flag flip the design forbids).
 *
 * TWO THINGS IT MUST NOT DO, both of which it used to:
 *
 * 1. DESTROY THE DATABASE ON A RE-READ THAT CANNOT SUCCEED. The registry dedups
 *    on filename+sim_type, so the old entry has to go before the new one can be
 *    read -- which put extra_rawfile(3, ...) ahead of any knowledge that the
 *    read would work. An unreadable backing file then annihilated the loaded
 *    data and reported it as the string "0". That is not exotic: a re-running
 *    simulator replaces its raw file, `raw new` invents a database whose
 *    "rawfile" is a bare label, and raw_read_from_attr() unlink()s the temp file
 *    whose name it leaves behind, so an embedded spice_data raw is ALWAYS in
 *    that state. So: probe the file open FIRST, and refuse with a Tcl error --
 *    leaving the database untouched -- when it cannot be read.
 *
 * 2. RE-READ WITH THE PROMOTED sim_type. read_dataset() rewrites a multi-point
 *    "Operating Point" raw's sim_type to "dc", and the type argument is matched
 *    against the Plotname line, so asking for "dc" can never match that file:
 *    an ordinary multi-point .op database failed here every time, and (1) then
 *    destroyed it. raw->req_sim_type is what the caller originally asked for and
 *    is the right argument to read with; raw->sim_type stays the right key to
 *    find the entry to delete.
 *
 * Returns 1 on success. On 0 it has set a Tcl error message; the caller returns
 * TCL_ERROR. `type_override`, when non-NULL and non-empty, is the type the
 * caller just named on the command line and wins over req_sim_type. */
static int raw_case_reread(Tcl_Interp *interp, const char *type_override)
{
  Raw *raw = xctx->raw;
  char fname[PATH_MAX], delotype[100], rdtype[100];
  double s1, s2;
  FILE *fd;
  int ret, keep_explicit;

  if(!raw) {
    Tcl_SetResult(interp, "xschem raw case: no raw file loaded", TCL_STATIC);
    return 0;
  }
  if(!raw->rawfile) {
    Tcl_SetResult(interp,
      "xschem raw case: current database has no backing file to re-read", TCL_STATIC);
    return 0;
  }
  /* copy first: free_rawfile() frees all of these out from under us */
  my_strncpy(fname, raw->rawfile, S(fname));
  my_strncpy(delotype, raw->sim_type ? raw->sim_type : "", S(delotype));
  if(type_override && type_override[0]) my_strncpy(rdtype, type_override, S(rdtype));
  else my_strncpy(rdtype, raw->req_sim_type ? raw->req_sim_type : "", S(rdtype));
  s1 = raw->sweep1;
  s2 = raw->sweep2;
  /* The user's explicit mode statement (casemode item 3) is a property of THIS
   * DATABASE, not of the bytes on disk, so it does not survive the destroy and
   * re-read below unless it is carried. Losing it here would mean an unrelated
   * `raw case` set silently discarding something the user said. hdr_case_mode
   * is deliberately NOT carried: the re-read parses the header again, which is
   * the authority for it. */
  keep_explicit = raw->explicit_case_mode;

  /* PROBE BEFORE DESTROYING -- see (1) above. A plain open is enough for every
   * measured loss (deleted file, unlinked embedded temp, synthetic label) and
   * costs no second parse of the data. */
  fd = my_fopen(fname, fopen_read_mode);
  if(!fd) {
    Tcl_ResetResult(interp);
    Tcl_AppendResult(interp, "xschem raw case: cannot re-read \"", fname,
                     "\": the database is left as it was", NULL);
    return 0;
  }
  fclose(fd);

  extra_rawfile(3, fname, delotype[0] ? delotype : NULL, -1.0, -1.0);
  /* no RAW_READ_REBIND: the delete above guarantees this is a REAL read, so the
   * dedupe arm the bit guards is unreachable from here and raw_read() does its
   * own stamp. Spelled out so the omission reads as a decision, not an oversight. */
  ret = extra_rawfile(1, fname, rdtype[0] ? rdtype : NULL, s1, s2);
  /* the old `raw` is dangling from here on -- the delete freed it */
  if(!ret) {
    Tcl_ResetResult(interp);
    Tcl_AppendResult(interp, "xschem raw case: re-reading \"", fname,
                     "\" failed", NULL);
    return 0;
  }
  if(xctx->raw) xctx->raw->explicit_case_mode = keep_explicit;
  return ret;
}

/* `xschem r...` commands, moved verbatim from the xschem() dispatcher
 * (dispatcher decomposition batch 3). Sets *cmd_found = 0 when argv[1]
 * matches no command in this group; early returns propagate unchanged. */
static int xschem_cmds_r(Tcl_Interp *interp, int argc, const char *argv[], int *cmd_found)
{

    /* raw what ...
     *     what = add | annot | case | casemode | clear | datasets | index | info | loaded | list |
     *            new | points | rawfile | del | read | set | rename |
     *            sim_type | switch | switch_back | table_read | totals_as_op | vcd_read |
     *            value | values | pos_at | vars |
     *
     *   xschem raw vcd_read filename
     *     read a Verilog VCD file as another database in the registry, with sim_type
     *     "vcd". Same as `xschem raw read filename vcd`. Digital signals become ordinary
     *     Raw vectors: 0 -> 0.0, 1 -> 1.0, X -> 0.5, Z -> 0.3; a bus becomes a composite
     *     vector plus one vector per bit (`count` and `count[3]`..`count[0]`).
     *     See src/vcd_read.c and doc/claude/specs/mixed_signal_signal_browser.md.
     *
     *   xschem raw read filename [type [sweep1 sweep2]] [-case mode] [-asis]
     *     if sweep1, sweep2 interval is given in 'read' subcommand load only the interval
     *     sweep1 <= sweep_var < sweep2
     *     type is the analysis type to load (tran, dc, ac, op, ...). If not given load first found in
     *     raw file.
     *     A file that is already loaded under that type is made current and not read
     *     again -- except that a read naming `op` reads the file again when the loaded
     *     table holds the noise totals a read naming no type took as `op` (see `xschem
     *     raw totals_as_op`), and is then given the operating point. -asis keeps the
     *     loaded table as it stands in that case too; with -case as well, that table
     *     is read again the way it was first read.
     *     -case mode sets the case sensitivity of name lookup in the database just read;
     *     mode is fold | preserve | distinguish | 0 | 1, and it is an OPTION, so it may
     *     appear anywhere after `read`. See doc/claude/specs/raw_case_mode.md
     *
     *   xschem raw case [mode]
     *     with no argument: 1 if name lookup in the current database is case-sensitive,
     *     else 0. With a mode (fold | preserve | distinguish | 0 | 1): set it, which
     *     RE-READS the file rather than flipping a flag, and raises a Tcl error --
     *     leaving the database untouched -- if the file cannot be re-read.
     *     See doc/claude/specs/raw_case_mode.md
     *
     *   xschem raw casemode [<mode> | -source | -all | -explicit | -header |
     *                        -schematic | -sniff | -floor]
     *     the MODE THE FILE WAS WRITTEN IN, resolved from four sources in order
     *     (explicit setting, `Option: casemode=` header, schematic-name
     *     comparison, capital sniff), or `unknown` -- which is a real answer and
     *     is never silently `fold`. Reporting only; it does not touch the
     *     lookup flag `raw case` owns. Full contract at the implementation
     *     below and in doc/claude/specs/raw_case_mode.md section 10.
     *
     *   xschem raw clear [rawfile [type]]
     *     unload given file and type. If type not given delete all type sfrom rawfile
     *     If a number 'n' is given as 'rawfile' delete the 'nth' raw file
     *     if no file is given unload all raw files.
     *
     *   xschem raw del name
     *     delete named vector from current raw file
     *
     *   xschem raw rename old_name new_name
     *     rename a node in the loaded raw file.
     *
     *   xschem raw info
     *     print information about loaded raw files and show the currently active one.
     *
     *   xschem raw rekey n name
     *     give the n-th loaded raw file (as `xschem raw info` numbers them) the
     *     name 'name' in place of its file's path. The data stays in memory as it
     *     is; a later read of the file it came from is then a new raw file, and a
     *     graph node `vec%name type` goes on drawing the renamed one. Returns 1,
     *     or 0 (nothing changed) for a bad index, an empty name, or a name another
     *     loaded raw file of the same type has. The waveform viewer keeps an
     *     earlier run's data this way (wviewer::hold_manual).
     *
     *   xschem raw totals_as_op [n]
     *     1 if the current raw data (or the n-th, as `xschem raw info` numbers them) holds
     *     the noise totals of a results file under the type `op` because a read that
     *     named no type took them, else 0.
     *
     *   xschem raw new name type sweepvar start end step
     *     create a new raw file with sweep variable 'sweepvar' with number=(end - start) / step datapoints
     *     from start value 'start' and step 'step'
     *
     *   xschem raw list
     *     get list of saved simulation variables
     *
     *   xschem raw vars
     *     get number of simulation variables
     *
     *   xschem raw switch [n | rawfile type]
     *     make the indicated 'rawfile, type' the active one
     *     else if a number n is specified make the n-th raw data the active one.
     *     if no file or number is specified then switch to the next rawdata in the list.
     *
     *   xschem switch_back
     *     switch to previously active rawdata.
     *
     *   xschem raw datasets
     *     get number of datasets (simulation runs)
     *
     *   xschem raw value node n [dset] [full]
     *     return n-th value of 'node' in raw file ('full': the shortest of
     *     %.15g/%.16g/%.17g that reads back as the same double, else %.8g)
     *     dset is the dataset to look into in case of multiple runs (first run = 0).
     *     if dset = -1 consider n as the absolute position into the whole data file
     *     (all datasets combined).
     *     If n is given as empty string {} return value at cursor b,
     *     dset not used in this case
     *
     *   xschem raw loaded
     *     return hierarchy level where raw file was loaded or -1 if no raw loaded
     *
     *   xschem raw rawfile
     *      return raw filename
     *
     *   xschem raw sim_type
     *      return raw loaded simulation type (ac, op, tran, ...)
     *
     *   xschem raw index node
     *     get index of simulation variable 'node'.
     *     Example:  raw index v(led) --> 46
     *
     *   xschem raw values node [dset]
     *     print all simulation values of 'node' for dataset 'dset' (default dset=0)
     *     dset= -1: print all values for all datasets
     *
     *   xschem raw pos_at node value [dset] [from_start] [to_end]
     *     returns the position, starting from 0 or from_start if given, to the end of dataset
     *     or to_end if given of the first point 'p' where node[p] and node[p+1] bracket value.
     *     If dset not given assume dset 0 (first one)
     *     This is usually done on the sweep (time) variable in transient sims where timestep is
     *     not uniform
     *
     *   xschem raw points [dset]
     *     print simulation points for dataset 'dset' (default: all dataset points combined)
     *
     *   xschem raw set node n value [dset]
     *     change loaded raw file data node[n] to value
     *     dset is the dataset to look into in case of multiple runs (first run = 0)
     *     dset = -1: consider n as the absolute position in the whole raw file
     *     (all datasets combined)
     *
     *   xschem raw table_read tablefile
     *     read a tabular data file.
     *     First line is the header line containing variable names.
     *     data is presented in column format after the header line
     *     First column is sweep (x-axis) variable
     *     Double empty lines start a new dataset
     *     Single empty lines are ignored
     *     Datasets can have different # of lines.
     *     new dataset do not start with a header row.
     *     Lines beginning with '#' are comments and ignored
     *
     *        time    var_a   var_b   var_cnode in the loaded raw file.
     *     # this is a comment, ignored
     *         0.0     0.0     1.8    0.3
     *       <single empty line: ignored>
     *         0.1     0.0     1.5    0.6
     *         ...     ...     ...    ...
     *       <empty line>
     *       <Second empty line: start new dataset>
     *         0.0     0.0     1.8    0.3
     *         0.1     0.0     1.5    0.6
     *         ...     ...     ...    ...
     *
     *   xschem raw add varname [expr] [sweep_var]
     *     add a 'varname' vector with all values set to 0 to loaded raw file if expr not given
     *     otherwise initialize data with values calculated from expr.
     *     if expr is given and also sweep_var is given use indicated sweep_var for expressions
     *     that need it. If sweep_var not given use first raw file variable as sweep variable.
     *     If varname is already existing and expr given recalculate data
     *     Example: xschem raw add power {outm outp - i(@r1[i]) *}
     *
     */
    /* recompute_inst_bbox [inst]
     *   Recompute the cached bounding box (x1/y1/x2/y2, which includes the instance's
     *   texts) of one instance (by name or index) or, with no arg, of every currently
     *   SELECTED instance. Does NOT push undo or redraw — it just refreshes the bbox
     *   the hit-test/selection/redraw machinery relies on. Needed after a batch of
     *   `setprop -fast instance` edits (the fast path skips symbol_bbox) so a single
     *   undo can cover a multi-object gesture while hit-testing stays correct.
     *   See doc/claude/specs/bus_thickness_scroll.md / its undo update. */
    if(!strcmp(argv[1], "recompute_inst_bbox"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /* 1252 (item A5-c): the OTHER Tcl-reachable symbol_bbox() door. symbol_bbox()
       * consults the declutter's per-instance gate (ruling D-6), which reads the overlay
       * cache -- and item A3 wired that cache's epoch sync into `update_all_sym_bboxes`
       * and the three draw/export entry points, NOT here. Measured: warm at mask 9, move
       * the epoch with no draw and no export, and this door answered a box 173 units
       * narrower in x2 than `update_all_sym_bboxes` did, with `xschem instance_at
       * 430 -245` returning EMPTY where the fresh door returned the instance --
       * findnet.c's find_closest_element uses POINTINSIDE against exactly that box as its
       * candidate gate, so it is a PICK that disagrees, not merely a number. Row A40
       * drives both doors, stale one first (any sync repairs the cache, so order is
       * load-bearing). Deliberately NOT inside symbol_bbox() itself -- 39 callers, six in
       * save.c, and the re-entrancy guard exists because filling the cache evaluates
       * ::op_annot::text, which re-enters that machinery. And deliberately WITHOUT
       * annot_show_sync_cache() beside it: that one ends in the 0688 mask backstop, which
       * can CLEAR the mask, and this verb is documented as not redrawing or pushing undo.
       * A sync only flushes when the epoch actually moved, so this costs a struct compare
       * on every other call. */
      annot_overlay_sync();
      if(argc > 2) {
        int i = get_instance(argv[2]);
        if(i < 0) { Tcl_SetResult(interp, "xschem recompute_inst_bbox: instance not found",
                                   TCL_STATIC); return TCL_ERROR; }
        symbol_bbox(i, &xctx->inst[i].x1, &xctx->inst[i].y1, &xctx->inst[i].x2, &xctx->inst[i].y2);
      } else {
        int i;
        rebuild_selected_array();
        for(i = 0; i < xctx->lastsel; ++i) {
          if(xctx->sel_array[i].type == ELEMENT) {
            int n = xctx->sel_array[i].n;
            symbol_bbox(n, &xctx->inst[n].x1, &xctx->inst[n].y1, &xctx->inst[n].x2, &xctx->inst[n].y2);
          }
        }
      }
      Tcl_ResetResult(interp);
    }
    else if(!strcmp(argv[1], "raw") || !strcmp(argv[1], "raw_query"))
    {
      double sweep1 = -1.0, sweep2 = -1.0;
      int err = 0;
      int ret = 0;
      int i;
      Raw *raw = xctx->raw;
      Tcl_ResetResult(interp);
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 3 && !strcmp(argv[2], "table_read")) {
        /* RAW_READ_REBIND: a `read` verb is the user saying "this file is the
         * current result, HERE", so a dedupe hit re-binds (R110). src/draw.c's
         * graph walkers reach the same arm and deliberately do not set it. */
        ret = extra_rawfile(1 | RAW_READ_REBIND, argv[3], "table", sweep1, sweep2);
        Tcl_SetResult(interp, my_itoa(ret), TCL_VOLATILE);
      } else if(argc > 3 && !strcmp(argv[2], "vcd_read")) {
        /* identical to `xschem raw read <file> vcd`; spelled out for symmetry with
         * table_read and so the type token cannot be mistyped by a caller */
        ret = extra_rawfile(1 | RAW_READ_REBIND, argv[3], "vcd", sweep1, sweep2);
        Tcl_SetResult(interp, my_itoa(ret), TCL_VOLATILE);
      } else if(argc > 3 && !strcmp(argv[2], "read")) {
        /* xschem raw read <file> [<type>] [<sweep1> <sweep2>] [-case <mode>]
         *                 [-end <seconds>]
         *
         * `-case` is an OPTION, extracted before the positionals are counted,
         * so it may appear anywhere after the subcommand and the three shipped
         * positional forms are byte-identical to what they were. Parsing it
         * positionally would have made `raw read f tran -case distinguish` feed
         * "-case" to atof_spice() as sweep1. <mode> is fold | preserve |
         * distinguish (or 0 | 1); only `distinguish` sets Raw.case_sensitive.
         * NOTHING here folds a name any more -- see read_dataset() in save.c
         * and doc/claude/specs/raw_case_mode.md
         *
         * `-end <seconds>` (issue 1465) is an option for the same reason: the
         * RUN END a VCD database is extended to. vcd_read() ends a trace at the
         * file's last `#t` (its DECISION 2), and ngspice's `eprvcd` writes the
         * last VALUE CHANGE as that timestamp, never the end of the run -- so a
         * value held from 26.3 ns to the end of a 30 ns transient was drawn as a
         * trace that stops at 26.3 ns. Only the caller holding the analog
         * database of the same run knows where the run ended (ase::attach_dbs),
         * so it says so here. It only ever EXTENDS, and every reader but
         * vcd_read() ignores it. Reset on every path out, so it cannot reach a
         * later read that did not ask for it.
         *
         * `-asis` (issue 1657) is an option too: "if this file is loaded under
         * this type, make that table current as it stands". Without it a read
         * that names `op` and meets a table that an untyped read took from the
         * noise totals reads the file again and is given the operating point
         * (the read arm of extra_rawfile(), src/save.c). A caller that only
         * puts the user's table back after borrowing the registry must not turn
         * that into a re-read: calc::aq_restore (src/calculator.tcl) says
         * `-asis`. A file that is not loaded is read as always. */
        const char *pos[8];
        int npos = 0, k, cs = -1, n_before, asis = 0, rdflags;
        double vend = -1.0;
        for(k = 3; k < argc; ++k) {
          if(!strcmp(argv[k], "-asis")) {
            asis = 1;
          } else if(!strcmp(argv[k], "-end")) {
            if(k + 1 >= argc) {
              Tcl_SetResult(interp, "xschem raw read: -end needs a time in seconds", TCL_STATIC);
              return TCL_ERROR;
            }
            vend = atof_spice(argv[++k]);
          } else if(!strcmp(argv[k], "-case")) {
            if(k + 1 >= argc) {
              Tcl_SetResult(interp, "xschem raw read: -case needs a mode", TCL_STATIC);
              return TCL_ERROR;
            }
            cs = raw_case_mode_parse(argv[++k]);
            if(cs < 0) {
              Tcl_SetResult(interp,
                "xschem raw read: -case mode must be fold, preserve, distinguish, 0 or 1",
                TCL_STATIC);
              return TCL_ERROR;
            }
          } else if(npos < 8) pos[npos++] = argv[k];
        }
        if(npos < 1) {
          Tcl_SetResult(interp, "xschem raw read: no file given", TCL_STATIC);
          return TCL_ERROR;
        }
        if(npos > 3) {
          sweep1 = atof_spice(pos[2]);
          sweep2 = atof_spice(pos[3]);
        }
        n_before = xctx->extra_raw_n;
        vcd_read_set_end(vend);
        /* issue 1657: a type word is the request naming the type, unless the
         * caller said `-asis` (RAW_READ_NAMED_TYPE, src/xschem.h) */
        rdflags = 1 | RAW_READ_REBIND;
        if(npos > 1 && pos[1][0] && !asis) rdflags |= RAW_READ_NAMED_TYPE;
        ret = extra_rawfile(rdflags, pos[0], npos > 1 ? pos[1] : NULL, sweep1, sweep2);
        /* extra_rawfile(what == 1) makes the database it just read the CURRENT
         * one, so xctx->raw is the Raw this option is about. On a failed read it
         * is the restored previous one and must not be stamped. */
        if(ret && cs >= 0 && xctx->raw) {
          /* IF THE FILE WAS ALREADY LOADED AND extra_rawfile() ONLY SWITCHED TO
           * IT, nothing was read and stamping the flag here would be precisely
           * the flag-flip-without-a-re-read that `xschem raw case` is forbidden
           * to do. Measured: with an in-memory `raw rename` outstanding, `raw
           * read <same file> -case distinguish` left the rename in place and
           * moved the flag 0 -> 1. Route it through the same re-read, so
           * `-case` means one thing by either verb.
           * doc/claude/specs/raw_case_mode.md section 3.
           *
           * "ONLY SWITCHED" IS TWO TESTS SINCE ISSUE 1657. The registry did not
           * grow, AND the call did not read a loaded table again in place
           * (extra_rawfile_reread()): a read naming `op` that met the noise
           * totals has parsed the file into the same slot, so the count stands
           * still although the table is fresh from the file. Sending that one
           * through raw_case_reread() as well read the file a second time and,
           * through its clear arm, moved the table to the end of the registry
           * (row M-case-option of tests/headless/test_raw_ascii_point_bounds.tcl).
           *
           * WITH `-asis` THE RE-READ ASKS AS THE TABLE WAS ASKED, not with the
           * type word of this command: `-asis` says "the loaded table as it
           * stands", and for a table that holds the noise totals the type word
           * `op` would bring the operating point instead. */
          if(xctx->extra_raw_n == n_before && !extra_rawfile_reread()) {
            ret = raw_case_reread(interp, (npos > 1 && !asis) ? pos[1] : NULL);
            if(!ret) { vcd_read_set_end(-1.0); return TCL_ERROR; }
          }
          if(xctx->raw) xctx->raw->case_sensitive = cs;
        }
        vcd_read_set_end(-1.0);
        Tcl_SetResult(interp, my_itoa(ret), TCL_VOLATILE);
      } else if(argc > 2 && !strcmp(argv[2], "switch")) {
        if(argc > 4) {
          ret = extra_rawfile(2, argv[3], argv[4], -1.0, -1.0);
        } else if(argc > 3) {
          ret = extra_rawfile(2, argv[3], NULL, -1.0, -1.0);
        } else {
          ret = extra_rawfile(2, NULL, NULL, -1.0, -1.0);
        }
        /* only update_op() if switching INTO a 1-point OP or DC.
         *
         * ⚠ IT USED TO ASK THE OUTGOING DATABASE HOW MANY POINTS IT HAD, and
         * that is issue 0513, filed 2026-08-19 and open ever since. `raw` is snapshotted BEFORE extra_rawfile()
         * switches, so `raw->allpoints` describes the database being LEFT while
         * `xctx->raw->sim_type` describes the one being ENTERED -- one condition
         * straddling two databases, and the comment above it stating the
         * intention the code did not implement. Switching from a 20500-point
         * transient into the 1-point operating point behind it in the same file
         * therefore published NOTHING: the schematic kept `annot_p` at -1 and
         * every node read `?` while the mask said values were showing.
         * (save.c's 0836 comment records this straddle as a hazard it had to
         * work around; it was never fixed as a defect of its own.)
         *
         * Both halves now ask xctx->raw, which is the shape the `select` arm
         * below has always had. */
        if(ret && xctx->raw && xctx->raw->rawfile && xctx->raw->allpoints == 1 &&
           xctx->raw->sim_type &&
           (!strcmp(xctx->raw->sim_type, "op") || !strcmp(xctx->raw->sim_type, "dc"))) {
          update_op();
        }
        Tcl_SetResult(interp, my_itoa(ret), TCL_VOLATILE);
      } else if(argc > 2 && !strcmp(argv[2], "select")) {
        /* xschem raw select <file> [<type>]   -- R301, results batch item 3.
         * doc/claude/specs/results_selection.md section 5.
         *
         * "This is the result I am working against now": read it if it is not
         * loaded, switch to it if it is, and re-bind it -- and every other
         * analysis of the same run (R301a) -- to the schematic that is current
         * now. NEVER CLEARS (F7). <type> is optional (R301b); it names ONE
         * analysis of the run, and is still needed to read a table or a VCD
         * that is not loaded yet, because the type is the reader dispatch key
         * (issue 0290).
         *
         * RETURNS 2 (switched: already loaded, nothing parsed), 1 (read: a file
         * was parsed) or 0 (refused). A Tcl caller testing the result as a
         * boolean gets "selected" for both 1 and 2, which is what nearly every
         * caller wants; the two are distinguishable for the one caller --
         * results::select (R302) -- that has to say which happened.
         *
         * A read adds a slot, with ONE EXCEPTION (issue 1657, the user's ruling
         * of 2026-11-21): a select that NAMES `op` and meets a loaded table
         * that a read naming no type took from the noise totals reads the file
         * again into that table's slot, frees the table it replaces, and
         * answers 1. raw_select() in src/save.c; R301 of the selection spec.
         *
         * NOT `raw_read`, which is one underscore away and CLEARS THE WHOLE
         * REGISTRY before reading (L2, issue 0508). Apart from that one
         * exception nothing in this arm frees a database. */
        if(argc < 4) {
          Tcl_SetResult(interp, "xschem raw select: no file given", TCL_STATIC);
          return TCL_ERROR;
        }
        ret = raw_select(argv[3], argc > 4 ? argv[4] : NULL);
        /* the same follow-up the `switch` arm above does, for the same reason:
         * a one-point OP or DC database is an operating point, and making it
         * the current result is exactly when its numbers should reach the
         * schematic.
         *
         * GATED ON xctx->raw AFTER THE CALL, and that is NOT how the `switch`
         * arm above is written: it tests `raw->allpoints` on the local `raw`,
         * captured at the top of this dispatcher -- the database it is LEAVING
         * -- while reading `xctx->raw->sim_type`, the one it is ARRIVING at.
         * Measured on the pristine binary: with a 3-point transient current,
         * `raw switch <op.raw> op` does not publish at all. That is issue 0513;
         * the arm is left alone here (R111, and scope), and this arm asks both
         * halves of the question about the same database. SEL194/SEL195 of
         * tests/headless/test_results_select.tcl pin the difference. */
        if(ret && xctx->raw && xctx->raw->rawfile && xctx->raw->allpoints == 1 &&
           xctx->raw->sim_type &&
           (!strcmp(xctx->raw->sim_type, "op") || !strcmp(xctx->raw->sim_type, "dc"))) {
          update_op();
        }
        Tcl_SetResult(interp, my_itoa(ret), TCL_VOLATILE);
      } else if(argc ==9 && !strcmp(argv[2], "new")) {
        ret = new_rawfile(argv[3], argv[4], argv[5], atof(argv[6]), atof(argv[7]),atof(argv[8]));
        Tcl_SetResult(interp, my_itoa(ret), TCL_VOLATILE);
      } else if(argc > 2 && !strcmp(argv[2], "info")) {
        ret = extra_rawfile(4, NULL, NULL, -1.0, -1.0);
      } else if(argc > 4 && !strcmp(argv[2], "rekey")) {
        /* xschem raw rekey n name: the registry is keyed on raw->rawfile and
         * raw->sim_type (extra_rawfile()), so the new name must not be one a
         * slot of the same type already answers to. The base raw that was never
         * put in the array (extra_raw_n == 0) is slot 0, as `raw info` lists it. */
        int i, n = -1;
        Raw *r = NULL;
        ret = 0;
        if(isonlydigit(argv[3])) n = atoi(argv[3]);
        if(n >= 0 && n < xctx->extra_raw_n) r = xctx->extra_raw_arr[n];
        else if(n == 0 && xctx->extra_raw_n == 0) r = xctx->raw;
        if(r && argv[4][0]) {
          ret = 1;
          for(i = 0; i < xctx->extra_raw_n; i++) {
            Raw *o = xctx->extra_raw_arr[i];
            if(o == r || !o->rawfile || strcmp(o->rawfile, argv[4])) continue;
            if((!o->sim_type && !r->sim_type) ||
               (o->sim_type && r->sim_type && !strcmp(o->sim_type, r->sim_type))) {
              ret = 0;
              break;
            }
          }
          if(ret) my_strdup2(_ALLOC_ID_, &r->rawfile, argv[4]);
        }
        Tcl_SetResult(interp, my_itoa(ret), TCL_VOLATILE);
      } else if(argc > 2 && !strcmp(argv[2], "switch_back")) {
        ret = extra_rawfile(5, NULL, NULL, -1.0, -1.0);
        /* only update_op() if switching INTO a 1-point OP or DC -- the same
         * outgoing/incoming straddle the `switch` arm above carried, and the
         * same fix (issue 0513). `switch_back` reaches it identically: the
         * database being returned TO is the one whose point count decides. */
        if(ret && xctx->raw && xctx->raw->rawfile && xctx->raw->allpoints == 1 &&
           xctx->raw->sim_type &&
           (!strcmp(xctx->raw->sim_type, "op") || !strcmp(xctx->raw->sim_type, "dc"))) {
          update_op();
        }
        Tcl_SetResult(interp, my_itoa(ret), TCL_VOLATILE);
      } else if(argc > 2 && !strcmp(argv[2], "clear")) {
        if(argc > 4)  {
          ret = extra_rawfile(3, argv[3], argv[4], -1.0, -1.0);
        } else if(argc > 3)  {
          ret = extra_rawfile(3, argv[3], NULL, -1.0, -1.0);
        } else {
          ret = extra_rawfile(3, NULL, NULL, -1.0, -1.0);
        }
        Tcl_SetResult(interp, my_itoa(ret), TCL_VOLATILE);
      } else if(argc > 2 && !strcmp(argv[2], "loaded")) {
        Tcl_SetResult(interp, my_itoa(sch_waves_loaded()), TCL_VOLATILE);
      } else if(argc > 2 && !strcmp(argv[2], "totals_as_op")) {
        /* xschem raw totals_as_op [<slot>]
         *   read-only: 1 if the table holds the noise totals of a results file
         *   under the type `op` because a read that named no type took them
         *   (Raw.totals_as_op, issue 1657), else 0 -- also 0 with nothing
         *   loaded and for a slot that does not exist. With no argument it
         *   asks the CURRENT table; with one, the registry slot of that index
         *   as `xschem raw info` numbers them. A request that names `op` reads
         *   such a table again; a reader that never reads (the annotate chord
         *   of utils/annot_mode.tcl, calc::aq_run) asks here first.
         *   Outside the `raw && raw->values` gate below, like `loaded`. */
        int marked = 0;
        if(argc > 3) {
          int n = atoi(argv[3]);
          if(isonlydigit(argv[3]) && n >= 0 && n < xctx->extra_raw_n && xctx->extra_raw_arr[n]) {
            marked = xctx->extra_raw_arr[n]->totals_as_op;
          } else if(isonlydigit(argv[3]) && n == 0 && xctx->extra_raw_n == 0 && xctx->raw) {
            marked = xctx->raw->totals_as_op; /* a base table the registry has not adopted yet */
          }
        } else if(xctx->raw) {
          marked = xctx->raw->totals_as_op;
        }
        Tcl_SetResult(interp, marked ? "1" : "0", TCL_STATIC);
      } else if(argc > 2 && !strcmp(argv[2], "is_digital")) {
        /* xschem raw is_digital [<sim_type>]
         *   read-only: 1 if the database is logic levels rather than analog
         *   values (spec D5). With no argument, asks it of the CURRENT
         *   database; with one, of that sim_type token. This is the SAME
         *   answer every backannotation enforcement point uses -- one reader
         *   table, one column (RULING D5-2) -- so Tcl and a check can ask the
         *   engine instead of growing a second list of type tokens.
         *   Deliberately outside the `raw && raw->values` gate below: "is this
         *   type digital?" is answerable with nothing loaded at all. */
        if(argc > 3) Tcl_SetResult(interp, my_itoa(raw_type_is_digital(argv[3])), TCL_VOLATILE);
        else Tcl_SetResult(interp, my_itoa(raw_is_digital(raw)), TCL_VOLATILE);
      } else if(argc > 2 && !strcmp(argv[2], "non_spice")) {
        /* xschem raw non_spice [<sim_type>]
         *   read-only: 1 if this type selects one of the NON-SPICE readers --
         *   table_read() or vcd_read() -- and 0 for a spice raw (and for a
         *   NULL/empty type, which means "first analysis found in the file").
         *   With no argument, asks it of the CURRENT database.
         *
         *   THE OTHER COLUMN OF THE SAME ROW as `raw is_digital`, and the two
         *   are not interchangeable: `is_digital table` is 0 ON PURPOSE (a
         *   table is columns of real numbers, analog data by another reader --
         *   RULING D5-2, pinned by test_backannotate_digital BA12), while
         *   `non_spice table` is 1. R102 ("a result is not a VCD or a table
         *   database") needs the second question, and until this verb existed
         *   src/results.tcl could only ask the first and had to write the token
         *   `table` down beside it in Tcl -- a second type table in the making
         *   (R305b, results batch item 2, offered to item 3 and taken).
         *   Deliberately outside the `raw && raw->values` gate below, like
         *   is_digital: "is this type non-spice?" is answerable with nothing
         *   loaded at all. */
        if(argc > 3) Tcl_SetResult(interp, my_itoa(raw_type_is_non_spice(argv[3])), TCL_VOLATILE);
        else Tcl_SetResult(interp,
               my_itoa(raw_type_is_non_spice(raw ? raw->sim_type : NULL)), TCL_VOLATILE);
      } else if(argc > 2 && !strcmp(argv[2], "casemode")) {
        /* xschem raw casemode [<mode> | -<what>]     (casemode batch item 3)
         *
         *   no argument   the mode of the CURRENT database, resolved from four
         *                 sources in order -- explicit user setting, the
         *                 `Option: casemode=` header, the schematic-name
         *                 comparison, the capital sniff (off by default).
         *                 One of: unknown | fold | preserve | distinguish |
         *                 upper. UNKNOWN IS A REAL ANSWER and it is not `fold`:
         *                 DECISIONS.md B2b, permanently, because the upstream
         *                 patch that would make the header appear by default is
         *                 written and has not been sent.
         *   <mode>        set the EXPLICIT source: fold | preserve |
         *                 distinguish, or `unknown` to clear it. Returns 1.
         *   -source       which source answered: none | explicit | header |
         *                 schematic | sniff. A UI must say this rather than
         *                 assert a bare mode -- that is B2b's whole point.
         *   -all          "<mode> <source>", the two in one call.
         *   -explicit     the explicit setting alone, `unknown` if unset.
         *   -header       what THIS FILE's header records, alone.
         *   -schematic    the schematic comparison's verdict, alone.
         *   -sniff        the capital sniff's verdict, alone -- computed
         *                 whatever `raw_case_sniff` says, because "what would
         *                 it have answered?" is a fair question to ask of a
         *                 source that is off.
         *   -floor        the GLOBAL requested-mode floor (Tcl `sim_case_mode`,
         *                 validated, default fold). Not about this file at all:
         *                 it is what we ask a simulator for when no profile
         *                 names a mode (item 6 layers profiles above it), and
         *                 it answers with nothing loaded.
         *
         * REPORTING ONLY. Nothing here touches Raw.case_sensitive: that is
         * `xschem raw case`, it is a boolean about the LOOKUP, and its setter
         * re-reads the file (spec section 3). Coupling the two would mean a
         * mode the user merely *recorded* silently re-reading their database.
         * doc/claude/specs/raw_case_mode.md section 10. */
        int src = RAW_CASE_SRC_NONE, m;
        if(argc > 3 && !strcmp(argv[3], "-floor")) {
          Tcl_SetResult(interp, (char *)raw_case_mode_word(sim_case_mode_floor()), TCL_VOLATILE);
        } else if(!raw) {
          Tcl_SetResult(interp, "xschem raw casemode: no raw file loaded", TCL_STATIC);
          return TCL_ERROR;
        } else if(argc > 3 && argv[3][0] == '-') {
          if(!strcmp(argv[3], "-source")) {
            raw_resolve_case_mode(raw, &src);
            Tcl_SetResult(interp, (char *)raw_case_source_word(src), TCL_VOLATILE);
          } else if(!strcmp(argv[3], "-all")) {
            m = raw_resolve_case_mode(raw, &src);
            Tcl_ResetResult(interp);
            Tcl_AppendResult(interp, raw_case_mode_word(m), " ", raw_case_source_word(src), NULL);
          } else if(!strcmp(argv[3], "-explicit")) {
            Tcl_SetResult(interp, (char *)raw_case_mode_word(raw->explicit_case_mode), TCL_VOLATILE);
          } else if(!strcmp(argv[3], "-header")) {
            Tcl_SetResult(interp, (char *)raw_case_mode_word(raw->hdr_case_mode), TCL_VOLATILE);
          } else if(!strcmp(argv[3], "-schematic")) {
            Tcl_SetResult(interp, (char *)raw_case_mode_word(raw_case_mode_schematic(raw)), TCL_VOLATILE);
          } else if(!strcmp(argv[3], "-sniff")) {
            Tcl_SetResult(interp, (char *)raw_case_mode_word(raw_case_mode_sniff(raw)), TCL_VOLATILE);
          } else {
            Tcl_SetResult(interp, "xschem raw casemode: unknown option; use -source, -all, "
              "-explicit, -header, -schematic, -sniff or -floor", TCL_STATIC);
            return TCL_ERROR;
          }
        } else if(argc > 3) {
          /* set the explicit source. `upper` is refused on purpose: it is a
           * verdict the schematic comparison can reach, not a mode anybody runs
           * a simulator in. */
          m = raw_case_word_parse(argv[3]);
          if(m < 0) {
            Tcl_SetResult(interp,
              "xschem raw casemode: mode must be fold, preserve, distinguish or unknown",
              TCL_STATIC);
            return TCL_ERROR;
          }
          raw->explicit_case_mode = m;
          Tcl_SetResult(interp, "1", TCL_VOLATILE);
        } else {
          Tcl_SetResult(interp, (char *)raw_case_mode_word(raw_resolve_case_mode(raw, &src)),
                        TCL_VOLATILE);
        }
      } else if(argc > 2 && !strcmp(argv[2], "view_keys")) {
        /* xschem raw view_keys -- how many elements the lazy ngspice::ngspice_data
         * view has MATERIALISED. INTROSPECTION FOR A TEST, and outside the
         * `raw && raw->values` arm below on purpose: it must also answer in a window
         * with no database at all. It is the only Tcl-visible signature of the
         * item-5b fix round's growth defect -- a Tcl read trace fires for an element
         * that ALREADY EXISTS, so recording a key on every read appended one strdup
         * per read (measured: ~40 bytes a read on the schematic redraw path). RSS is
         * the harm, but RSS reuses freed heap and cannot be asserted on inside a long
         * suite; this count is exact. See ngspice_data_nkeys(), src/save.c. */
        Tcl_SetResult(interp, my_itoa(ngspice_data_nkeys()), TCL_VOLATILE);
      } else if(argc > 2 && !strcmp(argv[2], "view_armed")) {
        /* xschem raw view_armed -- 1 while an indexed read of ngspice::ngspice_data is
         * a call into the one lookup authority for THIS window. `ngspice::lookup` asks
         * before it falls back; outside the `raw && raw->values` arm because "no
         * database here" is one of the answers it has to be able to give. */
        Tcl_SetResult(interp, my_itoa(ngspice_data_armed()), TCL_VOLATILE);
      } else if(raw && raw->values) {
        /* xschem raw annot
         *   read-only: the CURRENT database's cursor-B annotation state, as
         *   "<annot_p> <annot_x> <annot_sweep_idx>". Those three fields are
         *   per-Raw (xschem.h) and spec D4 makes a cursor resolve in every
         *   database contributing a trace, so a check has to be able to ask
         *   each database separately whether it followed the cursor or is
         *   holding a stale index. -1 in annot_p means "no cursor here". */
        if(argc > 2 && !strcmp(argv[2], "annot")) {
          char s[200];
          my_snprintf(s, S(s), "%d %s %d", raw->annot_p, dtoa(raw->annot_x),
                      raw->annot_sweep_idx);
          Tcl_SetResult(interp, s, TCL_VOLATILE);
        }
        /* xschem raw value v(ldcp) 123
         *   With a point number in range this is DATA INSPECTION: it reads that
         *   point straight out of the database and is answerable whether or not
         *   an annotation was ever published. With a negative point it is the
         *   ANNOTATION read -- "what does this node say where the cursor is" --
         *   and falls through to the cursor values below.
         *
         * ISSUE 0861 -- THE FALL-THROUGH IS THE SAME UNGUARDED READ AS
         * token.c's spice_get_node(), one accessor over, and this is the face
         * op_annot::raw_or_blank answers through. cursor_b_val is my_calloc'd
         * and update_op() returns before filling it whenever it declines to
         * publish, so without an annot_p term this verb reported a confident 0
         * for a node whose value nothing had measured. RULING D5-4 says the
         * rendered schematic text and this verb are one sentence with one
         * answer, so the two guards are deliberately identical.
         *
         * ⚠ THE TERM BELONGS ON THIS ARM ALONE, NOT ON THE ENCLOSING
         * `if(idx >= 0)`. Lifting it one level would also refuse the in-range
         * numbered-point read above, which is data inspection and must stay
         * live while an annotation is refused -- test_raw_read_dispatch,
         * test_vcd_read, test_del_negative_arg and test_cosim_golden_e2e all
         * read it that way, and rows SGN13, SGN14 and SGN22 of
         * test_spice_get_node_0861.tcl fence it. That row also greps this arm
         * (C comments stripped) for an annot_p term and exactly ONE
         * cursor_b_val subscript, so the shape here is pinned by a check.
         *
         * An OUT-OF-RANGE explicit point also lands on this arm and is
         * answered with the cursor's value wearing the label of a point that
         * does not exist. The guard blanks it wherever nothing was published;
         * that it still answers where something was is its own defect, filed
         * and left open as issue 0920.
         *
         * ⚠ THE SECOND TERM, raw_vector_absent(), IS ISSUE 1259 AND IT IS THE SAME
         * SENTENCE ONE STEP FURTHER. annot_p answers "was anything published at
         * all"; this answers "did the simulator actually compute THIS column".
         * ngspice writes a `.save` card the model cannot satisfy as a `dims=0`
         * column of 0.0 and says nothing on stderr, so without it the verb -- and
         * therefore ::op_annot::raw_or_blank, and therefore the schematic --
         * reported a confident 0 for a number nothing measured, and the D-6
         * declutter then traded the user's own W/L and pin labels for it. A
         * genuinely computed 0.0 is NOT absent and still answers 0: a transistor
         * that is off has id = 0 and that is a measurement. The predicate lives at
         * the raw reader (src/save.c), where the distinction is written, and this
         * is its ONE consumer. ⚠ It belongs on THIS arm for the same reason the
         * annot_p term does -- the numbered-point read above is data inspection
         * and must keep answering 0 for a dims=0 column. */
        /* ⚠ `xschem raw value node point dataset full` (FAQ Q92, the export
         * for an optimizer): the SAME read, printed as the shortest of %.15g /
         * %.16g / %.17g that reads back as the identical double, instead of
         * dtoa()'s %.8g. Without it a Calculator postfix answer carries 8
         * significant digits and the Outputs pane's %.6e is a rounding of a
         * rounding. The default stays %.8g: every existing reader is unmoved. */
        else if(argc > 4 && !strcmp(argv[2], "value")) {
          int dataset = -1;
          int point = argv[4][0] ? atoi(argv[4]) : -1;
          const char *node = argv[3];
          int idx = -1;
          int full = (argc > 6 && !strcmp(argv[6], "full"));
          if(argc > 5) dataset = atoi(argv[5]);
          idx = get_raw_index(node, NULL);
          if(idx >= 0) {
            double val;
            int have = 0;
            /* issue 1719: the dataset is bounded from above BEFORE npoints[] is read
             * with it, as the `raw set` and `raw points` arms do. A dataset the file
             * does not hold falls to the arm below, like a point it does not hold.
             * Band R of tests/headless/test_obj_pos_bounds_1719.tcl. */
            if( (dataset >=0 && dataset < raw->datasets &&
                 point >= 0 && point < raw->npoints[dataset]) ||
                (dataset == -1 && point >= 0 && point < raw->allpoints)
              ) {
              val = get_raw_value(dataset, idx, point);
              have = 1;
            } else if(raw->cursor_b_val && raw->annot_p >= 0 &&
                      !raw_vector_absent(raw, idx)) {
              val = raw->cursor_b_val[idx];
              have = 1;
            }
            if(have && !full) {
              Tcl_SetResult(interp, dtoa(val), TCL_VOLATILE);
            } else if(have) {
              char fs[40];
              my_snprintf(fs, S(fs), "%.15g", val);
              if(strtod(fs, NULL) != val) my_snprintf(fs, S(fs), "%.16g", val);
              if(strtod(fs, NULL) != val) my_snprintf(fs, S(fs), "%.17g", val);
              Tcl_SetResult(interp, fs, TCL_VOLATILE);
            }
          }
        } else if(argc > 3 && !strcmp(argv[2], "del")) {
          ret = raw_deletevar(argv[3]);
          Tcl_SetResult(interp, my_itoa(ret), TCL_VOLATILE);
        } else if(argc > 4 && !strcmp(argv[2], "rename")) {
          ret = raw_renamevar(argv[3], argv[4]);
          Tcl_SetResult(interp, my_itoa(ret), TCL_VOLATILE);
        } else if(argc > 3 && !strcmp(argv[2], "index")) {
          /* xschem raw index v(ldcp) */
          int idx;
          idx = get_raw_index(argv[3], NULL);
          Tcl_SetResult(interp, my_itoa(idx), TCL_VOLATILE);
        } else if(argc > 3 && !strcmp(argv[2], "values")) {
          /* xschem raw values ldcp [dataset] */
          int idx;
          char n[70];
          int p, dataset = 0;
          idx = get_raw_index(argv[3], NULL);
          if(argc > 4) dataset = atoi(argv[4]);
          if(idx >= 0) {
            int np;
            /* issue 1719: npoints[] is read only for a dataset the file holds. One it
             * does not hold has no points, so the answer is empty every time (it used
             * to be as long as whatever number lay behind the array), which is what
             * calc::overshoot (src/calculator.tcl) measured once and builds on. Band R
             * of tests/headless/test_obj_pos_bounds_1719.tcl. */
            if(dataset < 0 )
              np = raw->allpoints;
            else if(dataset < raw->datasets)
              np = raw->npoints[dataset];
            else
              np = 0;
            Tcl_ResetResult(interp);
            for(p = 0; p < np; p++) {
              sprintf(n, "%.16g", get_raw_value(dataset, idx, p));
              Tcl_AppendResult(interp, n, " ", NULL);
            }
          }
        } else if(argc > 4 && !strcmp(argv[2], "pos_at")) {
          /* xschem raw pos_at node value [dset] [from_start] [to_end] */
          int dset = 0;
          int from_start = -1;
          int to_end = -1;
          int pos = -1;
          double value = 0.0;
          if(argc > 5) {
            dset = atoi(argv[5]);
          }
          if(argc > 6) {
            from_start = atoi(argv[6]);
          }
          if(argc > 7) {
            to_end = atoi(argv[7]);
          }
          value = atof_spice(argv[4]);
          pos = raw_get_pos(argv[3], value, dset, from_start, to_end);
          Tcl_SetResult(interp, my_itoa(pos), TCL_VOLATILE);
        } else if(argc > 3 && !strcmp(argv[2], "add")) {
          int res = 0;
          int sweep_idx = 0;
          if(argc > 5) { /* provided sweep variable */
            sweep_idx =  get_raw_index(argv[5], NULL);
            if(sweep_idx <= 0) sweep_idx = 0;
          }
          if(argc > 4) {
            /* ISSUE 1650.  Two `#if 0` blocks, the first carrying the comment
             * "seems not necessary...", used to bracket this call, transforming
             * a multi-dataset single-point Operating Point database into one
             * sweep and back.
             * They were dead because raw_add_vector() evaluated the whole file
             * as one sweep anyway; now that it evaluates each dataset
             * separately the transform IS necessary, so it lives there, next
             * to the per-dataset loop it protects, where every caller of
             * raw_add_vector() gets it rather than only this arm.  See the
             * comment in raw_add_vector() (src/save.c) for why the dead
             * blocks' `sch_waves_loaded() != -1` term was not carried over. */
            res = raw_add_vector(argv[3], argv[4], sweep_idx);
          } else {
            res = raw_add_vector(argv[3], NULL, 0);
          }
          Tcl_SetResult(interp, my_itoa(res), TCL_VOLATILE);
        } else if(argc > 2 && !strcmp(argv[2], "datasets")) {
          Tcl_SetResult(interp, my_itoa(raw->datasets), TCL_VOLATILE);
        } else if(argc > 2 && !strcmp(argv[2], "points")) {
          int dset = -1;
          if(argc > 3) dset = atoi(argv[3]);
          if(dset == -1) Tcl_SetResult(interp, my_itoa(raw->allpoints), TCL_VOLATILE);
          else {
            if(dset >= 0 && dset <  raw->datasets)
                Tcl_SetResult(interp, my_itoa(raw->npoints[dset]), TCL_VOLATILE);
          }
        } else if(argc > 2 && !strcmp(argv[2], "rawfile")) {
          Tcl_SetResult(interp, raw->rawfile, TCL_VOLATILE);
        } else if(argc > 2 && !strcmp(argv[2], "sim_type")) {
          Tcl_SetResult(interp, raw->sim_type, TCL_VOLATILE);
        /* xschem raw schname
         *   read-only: the SCHEMATIC THIS DATABASE WAS READ AGAINST, i.e. what
         *   every reader in save.c stamped into Raw.schname (raw_read(),
         *   table_read(), new_rawfile(), re-stamped by raw_restamp_design()).
         *   Issue 0514.
         *
         * ⚠ THERE IS NO SUBSTITUTE FOR THIS, AND THE OBVIOUS ONE IS A LIAR.
         * `xschem get raw_level` answers raw->level and `xschem get schname n`
         * answers xctx->sch[n] -- the CURRENT stack -- so in exactly the state
         * the caller needs the answer in (sch_waves_loaded() < 0, because the
         * user walked to another cell) the pair composes into the cell the user
         * is STANDING IN, with total confidence. Measured: read against cellA,
         * then `load -inplace cellB` gives `raw loaded` -1, `get raw_level` 0
         * and `get schname 0` == cellB. This token answers cellA.
         * Fenced by tests/headless/test_raw_schname_0514.tcl group C, which
         * asserts the two DISAGREE in one tuple.
         *
         * ⚠ THE NULL IS REACHABLE AND THE NEIGHBOUR ABOVE IS NOT A PRECEDENT.
         * my_strdup2() with a NULL src leaves the destination NULL (util.c), so
         * a stamp taken while xctx->sch[currsch] was NULL leaves this NULL, and
         * free_rawfile() (save.c) nulls it too -- which is why
         * sch_waves_loaded() (draw.c) and raw_case_mode_schematic() (save.c)
         * both test `!raw->schname` explicitly. `rawfile` one line up does not
         * guard its pointer; that is its own reachability argument, not one
         * made here.
         *
         * READ-ONLY on purpose: the stamp is owned by the readers and by
         * raw_restamp_design(), whose firing condition is itself a ruling
         * (results_selection.md R110a -- a re-stamp happens only when the
         * current stamp does NOT already resolve against the stack). A token
         * that took a value would be a second, unaudited way to move it,
         * outside that condition. Extra arguments are ignored. */
        } else if(argc > 2 && !strcmp(argv[2], "schname")) {
          Tcl_SetResult(interp, raw->schname ? raw->schname : "", TCL_VOLATILE);
        } else if(argc > 2 && !strcmp(argv[2], "vars")) {
          Tcl_SetResult(interp, my_itoa(raw->nvars), TCL_VOLATILE);
        } else if(argc > 2 && !strcmp(argv[2], "list")) {
          for(i = 0 ; i < raw->nvars; ++i) {
            if(i > 0) Tcl_AppendResult(interp, "\n", NULL);
            Tcl_AppendResult(interp, raw->names[i], NULL);
          }
        /* xschem raw case [<mode>]
         *   get: 1 if name lookup in the CURRENT database is case-sensitive,
         *        else 0. Deliberately a boolean and not a mode word: the Raw
         *        records what the LOOKUP does, not what the simulator did, and
         *        answering "fold" would assert a fact nobody established
         *        (DECISIONS.md B2b -- absence is "unknown", never "fold").
         *   set: <mode> is fold | preserve | distinguish | 0 | 1, and the file
         *        is RE-READ, not flagged. Folding is destructive: once v(EN)
         *        has been lowercased the capitals are gone from memory, so a
         *        control that only flipped a flag would be lying about every
         *        database read before the flip. Under this design nothing folds
         *        on read, so the re-read costs a file read and changes no name
         *        -- but the contract is the re-read, and a flag flip that
         *        happens to look right on a file that was never folded is not
         *        the same guarantee. doc/claude/specs/raw_case_mode.md */
        } else if(argc > 2 && !strcmp(argv[2], "case")) {
          if(argc > 3) {
            int cs = raw_case_mode_parse(argv[3]);
            if(cs < 0) {
              Tcl_SetResult(interp,
                "xschem raw case: mode must be fold, preserve, distinguish, 0 or 1",
                TCL_STATIC);
              return TCL_ERROR;
            }
            /* raw_case_reread() probes before it destroys and reports its own
             * reason; a failure here leaves the database exactly as it was */
            ret = raw_case_reread(interp, NULL);
            if(!ret) return TCL_ERROR;
            /* `raw` is dangling from here on -- the re-read freed it */
            if(xctx->raw) xctx->raw->case_sensitive = cs;
            Tcl_SetResult(interp, my_itoa(ret), TCL_VOLATILE);
          } else {
            Tcl_SetResult(interp, my_itoa(raw->case_sensitive), TCL_VOLATILE);
          }
        /*    0      1        2   3   4   5       6
         *  xschem raw set node n value [dataset] */
        } else if(argc > 5 && !strcmp(argv[2], "set")) {
          int dataset = -1, ofs = 0;
          int point = atoi(argv[4]);
          const char *node = argv[3];
          int idx = -1;
          if(argc > 6) dataset = atoi(argv[6]);
          idx = get_raw_index(node, NULL);
          if(idx >= 0) {
            if( dataset < xctx->raw->datasets &&
                ( (dataset >=0 && point >= 0 && point < raw->npoints[dataset]) ||
                  (dataset == -1 && point >= 0 && point < raw->allpoints) )
              ) {
              if(dataset != -1) {
                for(i = 0; i < dataset; ++i) {
                  ofs += xctx->raw->npoints[i];
                }
                if(ofs + point < xctx->raw->allpoints) {
                  point += ofs;
                }
              }
              xctx->raw->values[idx][point] = (SPICE_DATA) atof(argv[5]);
              /* S9 HOOK D (decision D5): an in-place value write moves no field
               * of the overlay's epoch -- same Raw pointer, same nvars, same
               * level, same annot_p. See raw_renamevar() (save.c). */
              annot_data_changed();
              Tcl_SetResult(interp, dtoa(xctx->raw->values[idx][point]), TCL_VOLATILE);
            }
          }
        } else {
          err = 1;
        }
      } else {
        Tcl_SetResult(interp, "No raw file loaded", TCL_STATIC); return TCL_ERROR;
      }
      if(err) {Tcl_SetResult(interp, "Wrong command", TCL_STATIC); return TCL_ERROR;}
    }

    /* raw_clear
     *   Unload all simulation raw files
     *   You can use xschem raw clear as well.
     */
    else if(!strcmp(argv[1], "raw_clear"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      extra_rawfile(3, NULL, NULL, -1.0, -1.0); /* unload additional raw files */
      /* free_rawfile(&xctx->raw, 1, 0); */ /* unload base (current) raw file */
      draw();
      Tcl_ResetResult(interp);
    }

    /* raw_read [file] [sim] [sweep1 sweep2]
     *   If a raw file is already loaded delete from memory
     *   then load specified file and analysis 'sim' (dc, ac, tran, op, ...)
     *   If 'sim' not specified load first section found in raw file.
     *   if sweep1, sweep2 interval is given load only the interval
     *   sweep1 <= sweep_var < sweep2 */
    else if(!strcmp(argv[1], "raw_read"))
    {
      char f[PATH_MAX + 100];
      int res = 0;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /*
      * if(sch_waves_loaded() >= 0) {
      *   tcleval("array unset ngspice::ngspice_data");
      *   extra_rawfile(3, NULL, NULL, -1.0, -1.0);
      *   free_rawfile(&xctx->raw, 1, 0);
      * } else
      */
      if(argc > 2) {
        double sweep1 = -1.0, sweep2 = -1.0;
        tcleval("array unset ngspice::ngspice_data");
        extra_rawfile(3, NULL, NULL, -1.0, -1.0);
        /* free_rawfile(&xctx->raw, 0, 0); */
        /* issue 0812: `~/` is expanded in C. This used to be
         * `regsub {^~/} {<path>} {<home>/}` handed to tcleval(), which SPLICES
         * the path into a Tcl script inside a brace group -- a filename containing
         * `}` closed the group and the rest of the name EXECUTED (measured).
         * expand_tilde() (util.c) is the same transformation with nothing to
         * escape from, and it is tilde-ONLY, exactly as the regsub was: a
         * brace-quoted word never did variable substitution either. */
        expand_tilde(argv[2], f, (int)S(f));
        if(argc > 5) {
          sweep1 = atof_spice(argv[4]);
          sweep2 = atof_spice(argv[5]);
        }
        /* `raw_read` BYPASSES extra_rawfile(), so the type-is-the-reader dispatch must
         * still happen or a .vcd / a table file is fed to the spice parser and read as
         * an empty file -- after the extra_rawfile(3, ...) above already cleared the
         * whole registry, so the database is simply gone. This is a live path, not a
         * hypothetical: open_sub_schematic() and hi_descend()'s new-window arm in
         * src/xschem.tcl both carry the current database across with
         * `xschem raw_read $rawfile [xschem raw_query sim_type]`.
         * This used to be a private copy of the chain that knew "vcd" and not "table"
         * (issue 0290); it now calls the one dispatch in save.c, which also stamps
         * sim_type for readers that do not stamp it themselves. */
        res = read_rawfile_by_type(f, &xctx->raw, argc > 3 ? argv[3] : NULL, 0, sweep1, sweep2);
        /* ISSUE 1657 -- REMEMBER THE TYPE THIS DOOR WAS ASKED FOR. It bypasses
         * extra_rawfile(), whose read arms record it, so Raw.req_sim_type stayed
         * NULL here and `xschem raw case <mode>`, which reads the file again
         * with that field (raw_case_reread()), read it again with NO type.
         * MEASURED before this line: `raw_read <f> op` of a file whose first
         * plot is the noise totals showed the operating point, and after `raw
         * case preserve` showed the totals. Row M-case of
         * tests/headless/test_raw_ascii_point_bounds.tcl.
         *
         * IT RECORDS THE TYPE FOR EVERY FILE, so this is the one answer of
         * issue 1657's second pass that moved for a file WITHOUT noise totals:
         * a case-mode change after `raw_read <f> <type>` reads the file as it
         * was asked instead of taking its first plot. MEASURED both ways: a
         * file holding an operating point and then a transient, asked `tran`,
         * came back from `raw case preserve` as the operating point and now
         * stays the transient; a VCD asked `vcd` was refused by that re-read,
         * which left nothing loaded, and now stays loaded. Rows M-case-plain. */
        if(res && xctx->raw && argc > 3 && argv[3][0]) {
          my_strdup(_ALLOC_ID_, &xctx->raw->req_sim_type, argv[3]);
        }
        if(sch_waves_loaded() >= 0) {
          draw();
        }
      }
      Tcl_SetResult(interp, my_itoa(res), TCL_VOLATILE);
    }

    /* raw_read_from_attr [sim]
     *   If a simulation raw file is already loaded delete from memory
     *   else read section 'sim' (tran, dc, ac, op, ...)
     *   of base64 encoded data from a 'spice_data'
     *   attribute of selected instance
     *   If sim not given read first section found */
    else if(!strcmp(argv[1], "raw_read_from_attr"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(sch_waves_loaded() >= 0) {
        extra_rawfile(3, NULL, NULL, -1.0, -1.0);
        /* free_rawfile(&xctx->raw, 1, 0); */
        draw();
      } else {
        extra_rawfile(3, NULL, NULL, -1.0, -1.0);
        /* free_rawfile(&xctx->raw, 0, 0); */
        if(argc > 2) raw_read_from_attr(&xctx->raw, argv[2], -1.0, -1.0);
        else  raw_read_from_attr(&xctx->raw, NULL, -1.0, -1.0);
        if(sch_waves_loaded() >= 0) {
          draw();
        }
      }
      Tcl_ResetResult(interp);
    }

    /* rebuild_connectivity
     *   Rebuild logical connectivity abstraction of schematic */
    else if(!strcmp(argv[1], "rebuild_connectivity"))
    {
      int err = 0;
      int n = 1;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) n = atoi(argv[2]);
      xctx->prep_hash_inst=0;
      xctx->prep_hash_wires=0;
      xctx->prep_net_structs=0;
      xctx->prep_hi_structs=0;
      err |= prepare_netlist_structs(n);
      Tcl_SetResult(interp, my_itoa(err), TCL_VOLATILE);
    }

    /* rebuild_selection
         Rebuild selection list*/
    else if(!strcmp(argv[1], "rebuild_selection"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      rebuild_selected_array();
    }

    /* record_global_node n node
         call the record_global_node function (list of netlist global nodes) */
    else if(!strcmp(argv[1], "record_global_node"))
    {
      int ret = 0;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        int n = atoi(argv[2]);
        if(n == 4 && argc > 3) ret = record_global_node(4,NULL, argv[3]); /* insert node */
        else if(n == 1 && argc > 3) ret = record_global_node(1,NULL, argv[3]); /* insert node */
        else if(n == 0) ret = record_global_node(0, stdout, NULL);
        else if(n == 2) ret = record_global_node(2, NULL, NULL);
        else if(n == 3 && argc > 3) ret = record_global_node(3, NULL, argv[3]); /* look up node */
      }
      Tcl_SetResult(interp, my_itoa(ret), TCL_VOLATILE);
    }

    /* rect ...
     *   rect [x1 y1 x2 y2] [pos] [propstring] [draw]
     *     if 'x1 y1 x2 y2'is given place recangle on current
     *     layer (rectcolor) at indicated coordinates.
     *     if 'pos' is given insert at given position in rectangle array.
     *     if 'pos' set to -1 append rectangle to last element in rectangle array.
     *     'pos' must be -1 or 0 ... number of rectangles on the layer; any other
     *     position is refused with an error and nothing is stored.
     *     'propstring' is the attribute string. Set to empty if not given.
     *     if 'draw' is set to 1 (default) draw the new object, else don't
     *   rect
     *     If no coordinates are given start a GUI operation of rectangle placement
     *   rect gui
     *     if `gui` argument is given start a GUI placement of a rectangle with 1st
     *     point starting from current mouse coordinates */
    /* rect_id layer index
     *   return the session-stable id of the rect at (layer, index), or -1 if
     *   out of range. Graphical ids are stamped at creation (store.c
     *   gfx_register), one shared id space across rect/line/poly/arc, never
     *   reused within a window/tab session and not persisted in .sch files.
     *   Resolve back with `xschem rect_index id` */
    else if(!strcmp(argv[1], "rect_id"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 3) {
        int c = atoi(argv[2]), n = atoi(argv[3]);
        if(c >= 0 && c < cadlayers && n >= 0 && n < xctx->rects[c]) {
          char s[30];
          my_snprintf(s, S(s), "%u", xctx->rect[c][n].id);
          Tcl_SetResult(interp, s, TCL_VOLATILE);
        } else {
          Tcl_SetResult(interp, "-1", TCL_STATIC);
        }
      }
    }
    /* rect_index id
     *   return the current location "{layer index}" of the rect whose
     *   session-stable id (see `xschem rect_id`) is given, or -1 if no live
     *   rect carries that id (deleted, layer-changed -> reconstructed with a
     *   new id, or invalidated by a disk-undo restore) */
    else if(!strcmp(argv[1], "rect_index"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        unsigned int id = (unsigned int)strtoul(argv[2], NULL, 10);
        int layer, idx = gfx_index_from_id(xRECT, id, &layer);
        if(idx < 0) {
          Tcl_SetResult(interp, "-1", TCL_STATIC);
        } else {
          char s[40];
          my_snprintf(s, S(s), "%d %d", layer, idx);
          Tcl_SetResult(interp, s, TCL_VOLATILE);
        }
      }
    }
    else if(!strcmp(argv[1], "rect"))
    {
      double x1,y1,x2,y2;
      int pos, save;
      int draw = 1;
      const char *prop_str = NULL;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(scheduler_readonly_reject(interp, "rect")) return TCL_ERROR;
      if(argc > 5) {
        x1=atof(argv[2]);
        y1=atof(argv[3]);
        x2=atof(argv[4]);
        y2=atof(argv[5]);
        RECTORDER(x1,y1,x2,y2);
        pos=-1;
        if(argc > 6) {
          /* issue 1719: a position outside -1, 0 .. count is refused, see scheduler_insert_pos() */
          char what[60];
          my_snprintf(what, S(what), "rectangles on layer %d", xctx->rectcolor);
          if(!scheduler_insert_pos(interp, "rect", argv[6], xctx->rects[xctx->rectcolor], what,
               "rect x1 y1 x2 y2 [pos] [propstring] [draw] "
               "(the layer is the current one: xschem set rectcolor <layer>)", &pos)) return TCL_ERROR;
        }
        if(argc > 7) prop_str = argv[7];
        if(argc > 8) draw = atoi(argv[8]);
        xctx->push_undo(); /* issue 0127: checkpoint like interactive new_rect + the wire coord arm */
        storeobject(pos, x1,y1,x2,y2,xRECT,xctx->rectcolor,0,prop_str);
        if(draw) {
          int c = xctx->rectcolor;
          int n = xctx->rects[c] - 1;
          int e_a = xctx->rect[c][n].ellipse_a;
          int e_b = xctx->rect[c][n].ellipse_b;
          save = xctx->draw_window; xctx->draw_window = 1;
          drawrect(xctx->rectcolor,NOW, x1,y1,x2,y2, 0.0, 0, e_a, e_b);
          filledrect(xctx->rectcolor, NOW, x1, y1, x2, y2, 1, -1, -1);
          xctx->draw_window = save;
        }
        set_modify(1);
      } else if(argc > 2 && !strcmp(argv[2], "gui")) {
        int infix_interface = tclgetboolvar("infix_interface");
        /* phase 1 -- see leave_wire_draw_for(). BOTH branches: with infix_interface 0 (what
         * cadence_style_rc sets) the rectangle only arms MENUSTART and the FIRST CLICK starts it,
         * and that click is exactly what the live wire draw would keep stealing. */
        leave_wire_draw_for("Rectangle");
        leave_shape_draw_for("Rectangle");   /* issue 0269 -- phase 3, all four gates at every shape arm: see the ctx-menu Rectangle pick (callback.c) */
        leave_placement_for("Rectangle");
        leave_merge_for("Rectangle");
        if(infix_interface) {
          xctx->mx_double_save=xctx->mousex_snap;
          xctx->my_double_save=xctx->mousey_snap;
          xctx->last_command = 0;
          new_rect(PLACE,xctx->mousex_snap, xctx->mousey_snap);
        } else {
          xctx->ui_state |= MENUSTART;
          xctx->ui_state2 = MENUSTARTRECT;
        }
      } else {
        /* argc <= 5 and not "gui": a TRUNCATED coordinate form (`xschem rect 10 20`) lands here,
         * in the ARM branch, not in the commit branch above -- gate by branch, not by verb name */
        leave_wire_draw_for("Rectangle");
        leave_shape_draw_for("Rectangle");   /* issue 0269 -- phase 3, all four gates at every shape arm: see the ctx-menu Rectangle pick (callback.c) */
        leave_placement_for("Rectangle");
        leave_merge_for("Rectangle");
        xctx->ui_state |= MENUSTART;
        xctx->ui_state2 = MENUSTARTRECT;
      }
    }

    /* redo
     *   Redo last undone action.
     *   Refactor B atom 28 (audit §48): routes through the perform_action boundary. The ONE
     *   readonly gate (same scheduler_readonly_reject + "redo" verb string = byte-identical
     *   message), the pop_undo_keep_selection(1,1) effect and the ONE bare `xschem redo` log
     *   site (core_log_action's DEFAULT %s arm) all live in perform_action/run_core. Every
     *   entry funnels here: the Shift+U key is a Tcl-funneled binding (edit.redo ->
     *   `xschem redo; xschem redraw`, legacy case 'U' deleted), deduped via
     *   actionlog_cmd_logged; menu/toolbar run the same compound; scripts call the verb.
     *   Tolerant argc PRESERVED (extra args execute + log bare, as before -- no arity gate). */
    else if(!strcmp(argv[1], "redo"))
    {
      return perform_action("redo", argc, argv);
    }

    /* redraw
     *   redraw window */
    else if(!strcmp(argv[1], "redraw"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      draw();
      Tcl_ResetResult(interp);
    }

    /* redraw_hilight_region
     *   One net-highlight animation frame (Pass 2a): regional-redraw the union bbox of the
     *   animating (blinking) highlighted nets to restore underlying pixels for the new blink
     *   phase. Driven by the Tcl tick (net_hilight_anim_tick); no-op when nothing animates or
     *   no blink edge occurred since the last frame. Returns 1 if it redrew, else 0.
     *   Optional <win> arg (multi-window anim, Phase C): regional-redraw THAT window, not the
     *   front. Borrow <win>'s context (Phase A), run draw_hilight_region() against it -- which
     *   draws into that window's own save_pixmap + canvas via bbox()/draw() -- then restore.
     *   The borrow wraps a COMPLETE, synchronous draw_hilight_region() (no vwait/update inside,
     *   non-reentrant), which is the condition the A3 audit requires for the file-scope draw
     *   batch buffers (draw.c) to stay safe under a context swap. */
    else if(!strcmp(argv[1], "redraw_hilight_region"))
    {
      int r;
      double next = NET_HILIGHT_TICK_BUSY; /* default retry cadence (overwritten by draw_hilight_region) */
      char buf[64];
      Xschem_ctx *borrowed = NULL;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /* explicit <win> that names no open window -> nothing to redraw, stop the tick (0).
       * net_hilight_win_known() (not the borrow's NULL, which also means "already current")
       * is the unknown test, so a transiently-NULL current_win_path during window
       * alloc/teardown can't make an unknown win fall through to redraw the FRONT. A known
       * <win> that IS the current window borrows to NULL and correctly redraws the front. */
      if(argc > 2 && !net_hilight_win_known(argv[2])) {
        r = 0;
      } else if(net_hilight_ctx_gesturing()) {
        /* E1: the focused (global) window is mid-GESTURE (drag / wire / move / select). Never
         * animate ANY window's frame now -- a borrow would swap xctx out from under the in-flight
         * rubber-band draw and the shared draw batch buffers. Checked BEFORE the borrow: a gesture
         * lives in the focused window. (Gesturing, NOT net_hilight_ctx_busy: the semaphore is also
         * held by passive ops like a modal dialog, which must not freeze OTHER windows' animation.
         * If a gesture were ever left in a now-background window -- switch_window only blocks on the
         * semaphore, not ui_state -- the post-borrow per-context check in draw_hilight_region still
         * catches it.) Return 2 (busy, keep ticking; next stays at the NET_HILIGHT_TICK_BUSY
         * default); resume promptly once the gesture ends. */
        r = 2;
      } else {
        if(argc > 2) borrowed = net_hilight_borrow_ctx(argv[2]);
        /* Background-TAB guard: a real borrow (borrowed != NULL) onto a context with an empty
         * top_path is a non-front tab -- it shares the single visible .drw canvas with the
         * ACTUAL front tab, so drawing it would scribble the wrong nets onto the shown tab.
         * Stop the tick (0). This restores the pre-Phase-C "non-front window doesn't draw" bail,
         * but narrowed to TABS: a detached window (non-empty top_path) owns its own canvas and
         * DOES draw, which is the whole multi-window feature. (.drw's path is always
         * `winfo viewable`, so the Tcl-side visibility gate cannot catch this.) */
        if(borrowed && (!xctx->top_path || !xctx->top_path[0]) && strcmp(argv[2], get_drw_front_win()))
          r = 0; /* a HIDDEN background tab (empty top_path, and not the tab currently shown on .drw).
                  * The main window / front tab (== get_drw_front_win()) IS visible on .drw even when a
                  * DETACHED window has focus, so it must keep animating -- issue 0073 animated-highlight. */
        else
          r = draw_hilight_region(&next); /* guards save_pixmap==0 (unexposed bg window) internally */
        net_hilight_restore_ctx(borrowed);
      }
      /* Return "tristate next_ms": 0 = stop the tick, 1 = redrew (edge), 2 = keep ticking
       * (busy/no edge); next_ms = ms the tick should sleep before the next call. */
      my_snprintf(buf, S(buf), "%d %d", r, (int)next);
      Tcl_SetResult(interp, buf, TCL_VOLATILE);
    }

    /* reload
     *   Forced (be careful!) Reload current schematic from disk */
    else if(!strcmp(argv[1], "reload"))
    {
      int typed_yes = 0; /* issue 2029: a person typed it and answered Yes */
      int was_readonly; /* issue 2033 */
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /* issue 1995: a sheet whose file is gone, cannot be read or was never saved is not
       * reloaded: the reload emptied the window. Refused for a script too: nothing is
       * logged, and a note of the user's Yes (issue 1980) removes nothing */
      if(load_refused_unreadable("reload", xctx->sch[xctx->currsch])) {
        Tcl_ResetResult(interp);
        return TCL_OK;
      }
      /* issue 2029: `xschem reload` that a person typed (the Command window, the Execute TCL
       * dialog: typed_load_asks(), actions.c) over a sheet with unsaved edits is asked File >
       * Reload's question first (typed_reload_ask, xschem.tcl); it dropped the edits with
       * nothing asked. Anything but Yes reloads nothing. Not asked: a script's, a sheet with
       * no edit, a session with no display, and a reload whose door has asked already (File >
       * Reload's own, typed by name: its note of the answer stands). The file is looked at
       * once more after the answer: it may have gone while the box was up. */
      if(has_x && xctx->modified && !discard_backup_noted() && typed_load_asks()) {
        Xschem_ctx *asked_in = xctx;
        if(strcmp(tcleval("typed_reload_ask"), "yes") || xctx != asked_in ||
           load_refused_unreadable("reload", xctx->sch[xctx->currsch])) {
          Tcl_ResetResult(interp);
          return TCL_OK;
        }
        typed_yes = 1;
      }
      /* issue 2029: the Yes threw the edits away: their autosave file goes by issue 1980's
       * rule once the reload has given the sheet, as after File > Reload's Yes */
      if(typed_yes) discard_backup_note();
      give_up_in_hand(); /* issue 1996: what was begun on the sheet that is read again */
      unselect_all(1);
      remove_symbols();
      text_unworked_hand(1); /* issue 1972: a hand loads this sheet */
      was_readonly = xctx->readonly; /* issue 2033 */
      /* issue 1980: the load's answer, for a door that noted the user's Yes before this reload */
      discard_backup_loaded(load_schematic(1, xctx->sch[xctx->currsch], 1, 1));
      reload_keeps_readonly(was_readonly); /* issue 2033: a read-only sheet stays read-only */
      if(typed_yes) discard_backup_done(); /* issue 2029 */
      text_unworked_hand(0);
      if(argc > 2 && !strcmp(argv[2], "zoom_full") ) {
        zoom_full(1, 0, 1 + 2 * tclgetboolvar("zoom_full_center"), 0.97);
      } else {
        draw();
      }
      /* self-log at core (0062): covers the toolbar FileReload confirmed arm (was the
       * silent gap), File>Reload (action_reload -- its own log line removed, this is
       * now the single site) and CIW/script (dedup). Both confirm dialogs sit in the
       * callers, so a Cancel never reaches this branch -> no line. The Alt-S key
       * reloads inline in callback.c and logs at its own site. */
      log_action("xschem reload%s",
                 (argc > 2 && !strcmp(argv[2], "zoom_full")) ? " zoom_full" : "");
      Tcl_ResetResult(interp);
    }

    /* reload_symbols
     *   Reload all used symbols from disk */
    else if(!strcmp(argv[1], "reload_symbols"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      remove_symbols();
      link_symbols_to_instances(-1);
      xctx->prep_hi_structs=0;
      xctx->prep_net_structs=0;
      Tcl_ResetResult(interp);
    }

    /* remove_symbols
     *   Internal command: remove all symbol definitions */
    else if(!strcmp(argv[1], "remove_symbols"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      remove_symbols();
      Tcl_ResetResult(interp);
    }

    /* replace_symbol inst new_symbol [fast]
     *   Replace 'inst' symbol with 'new_symbol'
     *   If doing multiple substitutions set 'fast' to {}
     *    on first call and 'fast' on next calls
     *   for faster operation.
     *   do a 'xschem redraw' at end to update screen
     *   Example: xschem replace_symbol R3 capa.sym
     * Routes through the single mutation boundary (Refactor B atom 14): the readonly
     * gate, the fast-flag parse + the argc!=4 / "instance not found" validation, the
     * (non-fast) push_undo + the symbol swap, and the ONE `xschem replace_symbol <inst>
     * <sym>` log site (via core_log_action, LOGGED ONLY ON SUCCESS and ONLY when NOT
     * fast) all live in perform_action/run_core. This is the SECOND VALIDATING verb on
     * the boundary and the FIRST per-verb migration to carry a FAST-FLAG log gate: the
     * fast form is a multi-substitution machinery/replay sub-mode that skips BOTH the
     * undo and the log. No scattered readonly/log/push_undo here; the old success-path
     * instname interp result is dropped (the boundary clears the interp on success; no
     * caller consumed it). */
    else if(!strcmp(argv[1], "replace_symbol"))
      return perform_action("replace_symbol", argc, argv);

    /* reset_caches
     *   Reset cached instance and symbol cached flags (inst->flags, sym->flags) */
    else if(!strcmp(argv[1], "reset_caches"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      reset_caches();
      Tcl_ResetResult(interp);
    }

    /* reset_inst_prop inst
     *   Reset instance attribute string taking it from symbol template string.
     * Routes through the single mutation boundary (Refactor B atom 13): the readonly
     * gate, the argc<3 / "instance not found" validation, the single push_undo + the
     * reset effect, and the ONE `xschem reset_inst_prop <ref>` log site (via
     * core_log_action, LOGGED ONLY ON SUCCESS) all live in perform_action/run_core.
     * This is the FIRST VALIDATING verb on the boundary -- the atom-13 log-on-success
     * change is what lets its early-TCL_ERROR paths cross without being phantom-logged.
     * No scattered readonly/log/push_undo here; the old success-path instname result is
     * dropped (the boundary clears the interp on success; no caller consumed it). */
    else if(!strcmp(argv[1], "reset_inst_prop"))
      return perform_action("reset_inst_prop", argc, argv);

    /* reset_symbol inst symref
     *   Low-level command: it merely swaps the xctx->inst[...].name field. It is the CALLER's
     *   responsibility to delete all symbols before and do a reload_symbols afterward
     *   (fix_symbols, xschem.tcl, does exactly this -- bracketing its remap loop in ONE
     *   push_undo).
     * Routes through the single mutation boundary (Refactor B atom 22 -- the direct INLINE twin
     * of reset_inst_prop (atom 13); an ADDITIVE-LOG+GATE migration: the branch had NEITHER a
     * self-log NOR a readonly gate, so the boundary ADDS both -- a replay line AND the read-only
     * gate that closes a latent mutate-on-read-only bug). The readonly gate + the argc!=4 /
     * "instance not found" validation + the my_strdup effect + the ONE `xschem reset_symbol
     * <inst> <symref>` log site (via core_log_action, LOGGED ONLY ON SUCCESS) all live in
     * perform_action/run_core. NOTE this verb owns NO push_undo/set_modify -- fix_symbols
     * brackets the batch with a single undo, so a per-call push here would shatter it. No
     * scattered readonly/log/push_undo here; the old success-path Tcl_ResetResult is the
     * boundary's job now. */
    else if(!strcmp(argv[1], "reset_symbol"))
      return perform_action("reset_symbol", argc, argv);

    /* resetwin create_pixmap clear_pixmap force w h   (full internal form)
     * resetwin w h                                     (fit form, issue 0035/0037)
     *   Recreate the backing pixmap from the window geometry and redraw -- like the
     *   ConfigureNotify handler. The 2-arg form forces a refit to an explicit w/h (e.g. Tk's
     *   `winfo width/height`), bypassing XGetWindowAttributes -- which on some WMs (WSLg) still
     *   reports a transient 1x1 for a just-mapped window even though Tk knows the real size.
     *   If a deferred full-zoom is armed (pending_fullzoom) resetwin() performs it against that
     *   geometry, so a freshly-opened new window whose WM never delivered a settling Configure
     *   still gets fit. */
    else if(!strcmp(argv[1], "resetwin"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 6) {
        resetwin(atoi(argv[2]), atoi(argv[3]), atoi(argv[4]), atoi(argv[5]), atoi(argv[6]));
      } else if(argc > 3) {
        resetwin(1, 1, 1, atoi(argv[2]), atoi(argv[3])); /* create, clear, force, w, h */
        draw();
      }
      Tcl_ResetResult(interp);
    }

    /* resolved_net [net [level]]
     *   if 'net' is given  return its topmost full hierarchy name
     *   else returns the topmost full hierarchy name of selected net/pin/label.
     *   Nets connected to I/O ports are mapped to upper level recursively.
     *   'level' (issue 0168) names the hierarchy level the returned path is
     *   measured FROM (0 = the window's top). Omitted / negative keeps the
     *   shipped behavior: measure from the level the loaded raw belongs to
     *   (sch_waves_loaded()), else from the top. ASE-L passes the level of the
     *   design its session simulates, so a pick made while descended is named
     *   the way THAT deck names it. */
    else if(!strcmp(argv[1], "resolved_net"))
    {
      const char *net = NULL;
      char  *rn = NULL;
      int from_level = -1;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      Tcl_ResetResult(interp);
      prepare_netlist_structs(0);
      if(argc > 3) from_level = atoi(argv[3]);
      if(argc > 2) {
        net = argv[2];
      } else if(xctx->lastsel == 1) {
        if(xctx->sel_array[0].type == ELEMENT) {
          int n=xctx->sel_array[0].n;
          if(xctx->inst[n].ptr >= 0) {
           const  char *type = xctx->sym[xctx->inst[n].ptr].type;
            if(IS_LABEL_SH_OR_PIN(type) && xctx->inst[n].node && xctx->inst[n].node[0]) {
              net = xctx->inst[n].node[0];
            }
          }
        } else if(xctx->sel_array[0].type == WIRE) {
          int n=xctx->sel_array[0].n;
          if(xctx->wire[n].node) {
            net = xctx->wire[n].node;
          }
        }
      }
      rn = resolved_net_from(net, from_level);
      Tcl_AppendResult(interp, rn, NULL);
      my_free(_ALLOC_ID_, &rn);
    }

    /* rotate [x0 y0]
     *   Rotate selection around point x0 y0.
     *   if x0, y0 not given use mouse coordinates */
    else if(!strcmp(argv[1], "rotate"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /* rotate-during-move/copy: rotate the whole in-flight selection about the shared gesture
       * pivot. These two mid-gesture arms stay RAW -- they are sub-steps of a move/copy logged
       * at that gesture's END (issue 0069), NOT the standalone verb, so they must NOT cross the
       * perform_action boundary (routing them would spuriously emit `xschem rotate x y` mid-drag
       * and double-count the move-END line). They need no readonly gate: being in STARTMOVE/
       * STARTCOPY means an edit is already in progress, impossible on a read-only schematic, and
       * the only commit path `xschem move_objects end` is itself readonly-refused at the
       * move_objects command gate (covering start/step/end/abort). */
      if(xctx->ui_state & STARTMOVE) move_objects(ROTATE,0,0,0);
      else if(xctx->ui_state & STARTCOPY) copy_objects(ROTATE);
      /* standalone verb: the single mutation boundary (Refactor B atom 6, run_core above) owns the
       * readonly gate + the ONE `xschem rotate x0 y0` log site (core_log_action formats the pivot)
       * + the rebuild+seed-pivot+START+ROTATE+END effect. run_core resolves the pivot from
       * argv[2]/argv[3] (else the mouse coords) exactly as this branch used to, so passing the
       * branch's own argc/argv straight through is byte-identical -- and it fixes a latent order
       * bug: the pivot is now read AFTER perform_action's !xctx guard, not before it. The Edit menu
       * (bare `xschem rotate`), the context menu and the command palette reach here; the Shift-R
       * key, the Alt-R group transform and the verb-noun apply reach the same boundary from
       * callback.c, each carrying its own pivot. rotate is the FIRST arg-carrying verb on the
       * boundary (issue 0068's "Shift-R logs nothing" note is now stale -- Shift-R logs here too). */
      else return perform_action("rotate", argc, argv);
      Tcl_ResetResult(interp);   /* only the mid-gesture arms fall through to here */
    }

    /* rotate_in_place
     *   Rotate selected objects around their 0,0 coordinate point */
    else if(!strcmp(argv[1], "rotate_in_place"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /* rotate-during-move/copy: rotate each object about its own center. These two
       * mid-gesture arms stay RAW -- they are sub-steps of a move/copy logged at that
       * gesture's END (issue 0069), NOT the standalone verb, so they must NOT cross the
       * perform_action boundary (routing them would spuriously emit `xschem rotate_in_place`
       * mid-drag and double-count the move-END line). They need no readonly gate: being in
       * STARTMOVE/STARTCOPY means an edit is already in progress, which a read-only schematic
       * never permits. (ROTATE|ROTATELOCAL matters -- an earlier bug had FLIP here by
       * copy-paste from flip_in_place, mirror-flipping instead of rotating.) */
      if(xctx->ui_state & STARTMOVE) move_objects(ROTATE|ROTATELOCAL,0,0,0);
      else if(xctx->ui_state & STARTCOPY) copy_objects(ROTATE|ROTATELOCAL);
      /* standalone verb: the single mutation boundary (Refactor B atom 3, run_core above)
       * owns the readonly gate + the ONE `xschem rotate_in_place` log site + the rebuild+
       * START+ROTATE|ROTATELOCAL+END effect. The Edit menu / context menu / command palette
       * reach here via `xschem rotate_in_place`; the Alt-R key + verb-noun apply reach the
       * same boundary from callback.c. */
      else return perform_action("rotate_in_place", argc, argv);
      Tcl_ResetResult(interp);   /* only the mid-gesture arms fall through to here */
    }

    /* round_to_n_digits i n
     *   round number 'i' to 'n' digits */
    else if(!strcmp(argv[1], "round_to_n_digits"))
    {
      double r;
      if(argc > 3) {
        r = round_to_n_digits(atof(argv[2]), atoi(argv[3]));
        Tcl_SetResult(interp, dtoa(r), TCL_VOLATILE);
      }
    }

    else { *cmd_found = 0;}
  return TCL_OK;
}

/* `xschem s...` commands, moved verbatim from the xschem() dispatcher
 * (dispatcher decomposition batch 3). Sets *cmd_found = 0 when argv[1]
 * matches no command in this group; early returns propagate unchanged. */
static int xschem_cmds_s(Tcl_Interp *interp, int argc, const char *argv[], int *cmd_found)
{
  int i;
    /* save [fast] [asked]
     *   Save schematic if modified. Does not ask confirmation!
     *   if 'fast' is given it is passed to save_schematic() to avoid
     *   updating window/tab/sim button states
     *   'asked' is the save a hand asks for at a door of the window (a question
     *   answered Yes, File > Save, the toolbar's Save): with a display, a sheet that
     *   was never saved (untitled, no file under that name) gets the Save as form
     *   first (issue 2032)
     *   Returns 1 when the file holds the sheet after the command (it was written, or
     *   there was nothing to write), 0 when the save did not happen (issue 1993).
     *   A read-only sheet raises an error, as before. */
    if(!strcmp(argv[1], "save"))
    {
      int fast = 0;
      int asked = 0; /* issue 2032: the save of a `Yes` */
      int saved; /* issue 1993: what the script is answered */
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(xctx->readonly) {
        /* issue 1950: for a read-only sheet WITH UNSAVED EDITS (made editable, edited, made
         * read-only again) a sentence that names the cure (Edit > Make Editable, then File >
         * Save), in place of "schematic is read-only (use 'saveas' to write a copy)". ONE
         * author, save_readonly_sentence (src/xschem.tcl): the doors of the window (save_door,
         * Ctrl-S in callback.c) say the same words through save_readonly_say and do not raise;
         * the command itself still raises, so a script cannot take a sheet that was not saved
         * for one that was. A read-only sheet with NO unsaved edit (every block a user descends
         * into in browse mode) answers what it always did, below. */
        if(xctx->modified) {
          if(Tcl_Eval(interp, "save_readonly_sentence {xschem save: }") != TCL_OK ||
             !Tcl_GetStringResult(interp)[0]) {
            Tcl_SetResult(interp, "xschem save: this sheet is read-only, so it was not saved. "
              "Make it editable first (Edit > Make Editable), then save it (File > Save).", TCL_STATIC);
          }
          return TCL_ERROR;
        }
        Tcl_SetResult(interp, "xschem save: schematic is read-only (use 'saveas' to write a copy)", TCL_STATIC);
        return TCL_ERROR;
      }
      dbg(1, "scheduler(): saving: current schematic\n");
      for(i = 2; i < argc; i++) {
        if(!strcmp(argv[i], "fast")) fast |= 1;
        else if(!strcmp(argv[i], "asked")) asked = 1; /* issue 2032 */
      }

      if(!strcmp(xctx->sch[xctx->currsch], "")) {   /* check if unnamed schematic, use saveas in this case... */
        /* not logged here: saveas() records the resolved `xschem saveas {f} schematic`
         * at its dialog arm; a bare `xschem save` line would re-open the dialog on replay */
        saved = saveas(NULL, SCHEMATIC);
      } else if(asked && has_x && sheet_never_saved()) {
        /* ISSUE 2032: `xschem save asked` IS THE SAVE OF A `Yes` (the close's, Quit's and the
         * walk's questions: hierarchy_ask, hierarchy_carry_saves, hierarchy_carry_drops in
         * xschem.tcl) AND OF THE WINDOW'S OWN SAVE DOORS (File > Save, the toolbar's and the
         * tab menu's Save: save_never_saved_door in xschem.tcl), which wrote untitled.sch into
         * the startup folder where the key opens the form. A sheet that was never saved gets
         * the Save as form first, as at the
         * `Yes` of `save file?` (save(), actions.c); the form given up leaves the sheet
         * modified, which those callers read as a save that did not happen. A plain
         * `xschem save` (typed, or a script's) writes under the name the sheet has, as
         * before. Logged by saveas(), as above. */
        saved = never_saved_form();
      } else {
        save_schematic_declined(1); /* issue 2096: asked afresh by this save */
        saved = (save(0, fast) == 1);
        /* issue 1950: a save that worked takes down the status line of an earlier refusal
         * of this window's Save (save_readonly_clear, xschem.tcl) */
        if(has_x && !fast && !xctx->modified) {
          tcleval("catch {save_readonly_clear}");
        }
        /* self-log at the BRANCH, not inside save() (0062): save() is a shared
         * confirm-wrapper also entered from go_back/descend/window-close flows, where a
         * log would emit phantom saves inside already-logged composite verbs (the
         * delete()-class hazard, atom 2). Covers toolbar FileSave, File>Save
         * (menu_action_logged dedups), tab-menu Save, mouse binds, CIW/script. Ctrl-S
         * saves inline in callback.c and logs at its own site. Policy: an unmodified
         * no-op save still logs (slice-1 norm -- and save() force-writes when the
         * on-disk mtime changed, so gating on `modified` would drop real writes);
         * `save fast` stays SILENT: fast is passed only by internal cellview/attr
         * machinery that saves a temporarily-loaded file between unlogged `load
         * -keep_symbols` calls -- a logged line would replay against the wrong file
         * (same machinery axis as the setprop -fast gate, slice 5).
         * Issue 2096: a save that was answered No (the question about another tab's save, or
         * `Save anyway?`) wrote nothing: it is a comment, so that a replay of the log does not
         * write the file the session left as it was. */
        if(save_schematic_declined(1)) { if(!fast) log_action("# not saved, answered No: xschem save"); }
        else
        if(!fast) log_action("xschem save");
      }
      /* ISSUE 1993: THE COMMAND ANSWERS A SCRIPT. It answered nothing, also when the file could
       * not be written (the sentence went to the alert or to the terminal, and only the `*`
       * that stayed told): a script that went on after the save could not know. 1: the file
       * holds the sheet. 0: the save did not happen (a file that cannot be written, a write
       * that failed, a question answered No, the Save as form given up). A script that does
       * not read the answer goes on as before. */
      Tcl_SetResult(interp, saved ? "1" : "0", TCL_STATIC);
    }

    /* saveas [file] [type]
     *   save current schematic as 'file'
     *   if file is empty ({}) use current schematic name
     *   as defalt and prompt user with file selector
     *   'type' is used used to set/change file extension:
     *     schematic: save as schematic (*.sch)
     *     symbol: save as symbol (*.sym)
     *     If not specified default to schematic (*.sch)
     *   Does not ask confirmation if file name given
     *   Returns 1 when the file was written, 0 when it was not (issue 1993)
     */
    else if(!strcmp(argv[1], "saveas"))
    {
      const char *fptr;
      char f[PATH_MAX + 100];
      int saved; /* issue 1993 */
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}

      if(argc > 2) {
        /* issue 0816: `~/` is expanded in C. This used to be
         * `regsub {^~/} {<path>} {<home>/}` handed to tcleval(), which SPLICES
         * the path into a Tcl script inside a brace group -- a path containing
         * `}` closed the group and the rest of it EXECUTED (measured on this
         * verb). expand_tilde() (util.c) is the same transformation with nothing
         * to escape from, and it is tilde-ONLY, exactly as the regsub was: a
         * brace-quoted word never did variable substitution either. */
        expand_tilde(argv[2], f, (int)S(f));
      }
      if(argc > 3) {
        fptr = !strcmp(f, "") ? NULL : f;
        if(!strcmp(argv[3], "schematic")) saved = saveas(fptr, SCHEMATIC);
        else if(!strcmp(argv[3], "symbol")) saved = saveas(fptr, SYMBOL);
        else saved = saveas(fptr, SCHEMATIC);
      }
      else if(argc > 2) {
        fptr = !strcmp(f, "") ? NULL : f;
        saved = saveas(fptr, SCHEMATIC);
      }
      else saved = saveas(NULL, SCHEMATIC);
      /* after Save As the current file has changed: re-derive read-only from the new
       * file's writability.
       * ISSUE 2033: ONLY AFTER A SAVE AS THAT WROTE. It was done after every one, also when
       * the form was given up or the write did not happen: an untitled sheet (no file under
       * its name, so "not writable") then read `(read-only)` with nothing saved and nothing
       * opened read-only, a sheet the user had made read-only came back editable, and one
       * made editable over a file that cannot be written came back read-only. A Save as that
       * did not write leaves the mode and the title as they were. */
      if(xctx && saved) {
        xctx->readonly = !file_writable(xctx->sch[xctx->currsch]);
        set_modify(-1); /* refresh title marker */
      }
      /* issue 1993: the same answer as `xschem save` gives */
      Tcl_SetResult(interp, saved ? "1" : "0", TCL_STATIC);
    }

    /* sch_pinlist
     *   List a 2-item list of all pins  and directions of current schematic
     *   Example: xschem sch_pinlist
     *   -->  {PLUS} {in} {OUT} {out} {MINUS} {in} {VCC} {inout} {VSS} {inout}
     */
    else if(!strcmp(argv[1], "sch_pinlist"))
    {
      int i, first = 1;
      char *dir = NULL;
      const char *lab;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      for(i = 0; i < xctx->instances; ++i) {
        /* issue 1603: xSymbol.type is OPTIONAL and its absence is a NULL pointer, not "".
         * A symbol whose global-attribute record is empty or absent (`K {}`, or a .sym
         * with no G/K record at all) never reaches set_sym_flags() -- load_sym_def()
         * in save.c breaks out on a NULL prop_ptr first -- so type stays NULL and the
         * three strcmp() arms below were a segfault. `xschem sch_pinlist` on such a
         * schematic died truly headless, two lines of Tcl, no other state.
         * ONE test covers all three arms on purpose: they read the same pointer, so
         * guarding only the first would move the fault to the second immediately.
         * MEANING: a typeless symbol is not an ipin/opin/iopin, so it contributes no pin
         * direction. dir stays NULL and the instance is skipped -- exactly what the `else`
         * arm already does for every other non-pin instance, and not a new behaviour. */
        const char *type = (xctx->inst[i].ptr + xctx->sym)->type;
        dir = NULL;
        if(type) {
          if( !strcmp(type, "ipin") ) dir="in";
          else if( !strcmp(type, "opin") ) dir="out";
          else if( !strcmp(type, "iopin") ) dir="inout";
        }
        if(dir) {
          lab = xctx->inst[i].lab;
          if(first == 0) Tcl_AppendResult(interp, " ", NULL);
          Tcl_AppendResult(interp, "{", lab, "} {", dir, "}", NULL);
          first = 0;

        }
      }
    }

    /* schematic_in_new_window [new_process] [nodraw] [force] [window]
     *   When a symbol is selected edit corresponding schematic
     *   in a new tab/window if not already open.
     *   If nothing selected open another window of the second
     *   schematic (issues a warning).
     *   if 'new_process' is given start a new xschem process
     *   if 'nodraw' is given do not draw loaded schematic
     *   if 'window' is given force a real top-level window even in tabbed mode
     *     (doc/claude/specs/multi_window_detach.md)
     *   returns '1' if a new schematic was opened, 0 otherwise */
    else if(!strcmp(argv[1], "schematic_in_new_window"))
    {
      int res = 0;
      int new_process = 0;
      int nodraw = 0;
      int force = 0;
      int win = 0;
      int i;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      for(i = 2; i < argc; i++) {
        if(!strcmp(argv[i], "new_process")) new_process = 1;
        if(!strcmp(argv[i], "nodraw")) nodraw = 1;
        if(!strcmp(argv[i], "force")) force = 1;
        if(!strcmp(argv[i], "window")) win = 1;
      }
      res = schematic_in_new_window(new_process, !nodraw, force, win);
      Tcl_SetResult(interp, my_itoa(res), TCL_VOLATILE);
    }

    /* search regex|exact select tok val [no_match_case] [nodraw]
     *   Search instances / wires / rects / texts with attribute string containing 'tok'
     *   and value 'val'
     *   search can be exact ('exact') or as a regular expression ('regex')
     *   select:
     *      0 : highlight matching instances
     *      1 : select matching instances
     *     -1 : unselect matching instances
     *   'tok' set as:
     *       propstring : will search for 'val' in the entire
     *       *instance* attribute string.
     *       cell::propstring : will search for 'val' in the entire
     *       *symbol* attribute string.
     *       cell::name : will search for 'val' in the symbol name
     *       cell::<attr> will search for 'val' in symbol attribute 'attr'
     *         example: xschem search regex 0 cell::template GAIN=100
     *    if 'no_match_case' is specified do not consider case sensitivity in search
     *    if 'nodraw' is specified do not draw search result
     */
    else if(!strcmp(argv[1], "search") || !strcmp(argv[1], "searchmenu"))
    {
      /*   0      1         2        3       4   5        6      */
      /*                           select                        */
      /* xschem search regex|exact 0|1|-1   tok val [match_case] */
      int select, r;
      int match_case = 1;
      int draw = 1;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 6) {
        int i;
        for(i = 0; i < argc; i++) {
          if(!strcmp(argv[i], "no_match_case")) match_case = 0;
          if(!strcmp(argv[i], "nodraw")) draw = 0;
        }
      }
      if(argc < 6) {
        Tcl_SetResult(interp, "xschem search requires 4 or 5 additional fields.", TCL_STATIC);
        return TCL_ERROR;
      }
      if(argc > 5) {
        select = atoi(argv[3]);
        if(!strcmp(argv[2], "regex") )  r = search(argv[4],argv[5],0,select, match_case, draw);
        else  r = search(argv[4],argv[5],1,select, match_case, draw);
        if(r == 0) {
          if(has_x && !strcmp(argv[1], "searchmenu"))
            tcleval("tk_messageBox -type ok -parent [xschem get topwindow] -message {Not found.}");
          Tcl_SetResult(interp, "0", TCL_STATIC);
        } else {
          Tcl_SetResult(interp, "1", TCL_STATIC);
        }
        return TCL_OK;
      }
    }

    /* select instance|wire|text id [clear] [fast] [nodraw]
     * select rect|line|poly|arc layer id [clear] [fast]
     * Select indicated instance or wire or text, or
     * Select indicated (layer, number) rectangle, line, polygon, arc.
     * For 'instance' 'id' can be the instance name or number
     * for all other objects 'id' is the position in the respective arrays
     * if 'clear' is specified does an unselect operation
     * if 'fast' is specified avoid sending information to infowindow and status bar
     * if 'nodraw' is given do not draw selection
     * returns 1 if something selected, 0 otherwise */
    else if(!strcmp(argv[1], "select"))
    {
      short unsigned int  sel = SELECTED;
      int fast = 0;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 3) {
        Tcl_SetResult(interp, "xschem select: missing arguments.", TCL_STATIC);
        return TCL_ERROR;
      } else if(argc < 5 && (!strcmp(argv[2], "rect") || !strcmp(argv[2], "line") ||
                     !strcmp(argv[2], "poly") || !strcmp(argv[2], "arc") ||
                     !strcmp(argv[2], "pin"))) {
        Tcl_SetResult(interp, "xschem select: missing arguments.", TCL_STATIC);
        return TCL_ERROR;
      } else if(argc < 4) {
        Tcl_SetResult(interp, "xschem select: missing arguments.", TCL_STATIC);
        return TCL_ERROR;
      }
      if(argc > 4) {
       int i;
       for(i = 4; i < argc; i++) {
         if(!strcmp(argv[i], "clear")) sel = 0;
         if(!strcmp(argv[i], "fast")) fast |= 1;
         if(!strcmp(argv[i], "nodraw")) fast |= 2;
       }
      }
      if(!strcmp(argv[2], "instance") && argc > 3) {
        int n;
        /* find by instance name  or number*/
        n = get_instance(argv[3]);
        if(n >= 0) {
           select_element(n, sel, fast, 1);
           xctx->ui_state |= SELECTION;
        }
        Tcl_SetResult(interp, (n >= 0) ? "1" : "0" , TCL_STATIC);
      }
      /* xschem select pin <inst> <pinidx> [clear|nodraw] : select/deselect one pin of
       * an instance. <inst> is a name or index (get_instance), <pinidx> indexes the
       * symbol's PINLAYER pins. Primarily a headless hook for tests + future pin ops.
       * See doc/claude/specs/pin_selection.md */
      else if(!strcmp(argv[2], "pin") && argc > 4) {
        int n = get_instance(argv[3]);
        int p = atoi(argv[4]);
        int rects = (n >= 0 && xctx->inst[n].ptr >= 0) ?
                    (xctx->inst[n].ptr + xctx->sym)->rects[PINLAYER] : 0;
        int valid = (n >= 0 && p >= 0 && p < rects);
        if(valid) {
          select_pin(n, p, sel, fast);
          if(sel) xctx->ui_state |= SELECTION;
          rebuild_selected_array();
        }
        Tcl_SetResult(interp, valid ? "1" : "0" , TCL_STATIC);
      }
      else if(!strcmp(argv[2], "wire") && argc > 3) {
        int n=atoi(argv[3]);
        int valid = n < xctx->wires && n >= 0;
        if(valid) {
          select_wire(n, sel, fast, 1);
          xctx->ui_state |= SELECTION;
        }
        Tcl_SetResult(interp, valid ? "1" : "0" , TCL_STATIC);
      }
      else if(!strcmp(argv[2], "line") && argc > 4) {
        int c=atoi(argv[3]);
        int n=atoi(argv[4]);
        /* issue 1719: the layer is checked BEFORE it indexes the count of that layer */
        int valid = c >= 0 && c < cadlayers && n >= 0 && n < xctx->lines[c];
        if(valid) {
          select_line(c, n, sel, fast, 0);
          xctx->ui_state |= SELECTION;
        }
        Tcl_SetResult(interp, valid ? "1" : "0" , TCL_STATIC);
      }
      else if(!strcmp(argv[2], "rect") && argc > 4) {
        int c=atoi(argv[3]);
        int n=atoi(argv[4]);
        /* issue 1719: the layer is checked BEFORE it indexes the count of that layer */
        int valid = c >= 0 && c < cadlayers && n >= 0 && n < xctx->rects[c];
        if(valid) {
          select_box(c, n, sel, fast, 0);
          xctx->ui_state |= SELECTION;
        }
        Tcl_SetResult(interp, valid ? "1" : "0" , TCL_STATIC);
      }
      else if(!strcmp(argv[2], "arc") && argc > 4) {
        int c=atoi(argv[3]);
        int n=atoi(argv[4]);
        /* issue 1719: the layer is checked BEFORE it indexes the count of that layer */
        int valid = c >= 0 && c < cadlayers && n >= 0 && n < xctx->arcs[c];
        if(valid) {
          select_arc(c, n, sel, fast, 0);
          xctx->ui_state |= SELECTION;
        }
        Tcl_SetResult(interp, valid ? "1" : "0" , TCL_STATIC);
      }
      else if(!strcmp(argv[2], "poly") && argc > 4) {
        int c=atoi(argv[3]);
        int n=atoi(argv[4]);
        /* issue 1719: the layer is checked BEFORE it indexes the count of that layer */
        int valid = c >= 0 && c < cadlayers && n >= 0 && n < xctx->polygons[c];
        if(valid) {
          select_polygon(c, n, sel, fast, 0);
          xctx->ui_state |= SELECTION;
        }
        Tcl_SetResult(interp, valid ? "1" : "0" , TCL_STATIC);
      }
      else if(!strcmp(argv[2], "text") && argc > 3) {
        int n=atoi(argv[3]);
        int valid = n < xctx->texts && n >= 0;
        if(valid) {
          select_text(n, sel, fast, 0);
          xctx->ui_state |= SELECTION;
        }
        Tcl_SetResult(interp, valid ? "1" : "0" , TCL_STATIC);
      }
      drawtemparc(xctx->gc[SELLAYER], END, 0.0, 0.0, 0.0, 0.0, 0.0);
      drawtemprect(xctx->gc[SELLAYER], END, 0.0, 0.0, 0.0, 0.0);
      drawtempline(xctx->gc[SELLAYER], END, 0.0, 0.0, 0.0, 0.0);
    }

    /* select_at <x> <y> [add] [nodraw]
     *   Select the closest object at SCHEMATIC coordinate (x,y) -- the replayable
     *   form of a mouse click (doc/claude/specs/select_at.md). Default replaces the
     *   current selection (plain click); `add` augments it (shift-click); `nodraw`
     *   skips the redraw. Returns the hit object as one `{type index col id}` row
     *   (== an `xschem selection` row), or "" on a miss. Logs `xschem select_at
     *   x y [add]` via the holding area (like the interactive click): deferred one
     *   action, and a following `descend` absorbs it into a single coordinate-free
     *   line. doc/claude/specs/action_log_absorb.md */
    else if(!strcmp(argv[1], "select_at"))
    {
      double x, y;
      int add = 0, draw = 1, i;
      Selected s;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 4) {
        Tcl_SetResult(interp, "xschem select_at: need <x> <y>.", TCL_STATIC);
        return TCL_ERROR;
      }
      x = atof(argv[2]);
      y = atof(argv[3]);
      for(i = 4; i < argc; i++) {
        if(!strcmp(argv[i], "add")) add = 1;
        else if(!strcmp(argv[i], "nodraw")) draw = 0;
      }
      if(!add) unselect_all(1);
      select_at_suppress_log = 1;        /* the command logs its own line (with `add`) below */
      s = select_object(x, y, SELECTED, 0, NULL);
      select_at_suppress_log = 0;
      rebuild_selected_array();
      if(draw && has_x) draw_selection(xctx->gc[SELLAYER], 0);
      if(s.type) {
        const char *tname;
        int id = -1, n = s.n, c = s.col, k;
        char row[100];
        /* take col from sel_array so the returned row is byte-identical to an
         * `xschem selection` row: find_closest_obj returns col=0 for the flat
         * types (wire/instance/text) whereas the selection enumerator reports the
         * stored col. Match by (type,n); for the per-layer types also match col. */
        for(k = 0; k < xctx->lastsel; k++) {
          if(xctx->sel_array[k].type == s.type && xctx->sel_array[k].n == n &&
             (s.type == WIRE || s.type == ELEMENT || s.type == xTEXT ||
              xctx->sel_array[k].col == s.col)) {
            c = xctx->sel_array[k].col;
            break;
          }
        }
        switch(s.type) {
          case WIRE:    tname = "wire";     id = (int)xctx->wire[n].id; break;
          case xRECT:   tname = "rect";     id = (int)xctx->rect[c][n].id; break;
          case LINE:    tname = "line";     id = (int)xctx->line[c][n].id; break;
          case ELEMENT: tname = "instance"; id = (int)xctx->inst[n].id; break;
          case xTEXT:   tname = "text";     id = (int)xctx->text[n].id; break;
          case POLYGON: tname = "poly";     id = (int)xctx->poly[c][n].id; break;
          case ARC:     tname = "arc";      id = (int)xctx->arc[c][n].id; break;
          default:      tname = "unknown";  break;
        }
        /* Stash (not write): identical to the interactive funnel, so a following
         * `descend` absorbs this into one stable line; else the next action flushes
         * it verbatim. Deferred by one action. doc/claude/specs/action_log_absorb.md */
        log_action_stash_select_at(x, y, add, s.type == ELEMENT ? s.n : -1);
        /* one object -> a BARE `type index col id` row (mirrors `xschem object`'s
         * bare single vs `xschem objects`'/`selection`'s brace-wrapped list rows) */
        my_snprintf(row, S(row), "%s %d %d %d", tname, n, c, id);
        Tcl_SetResult(interp, row, TCL_VOLATILE);
      } else {
        Tcl_ResetResult(interp);
      }
    }

    /* select_all
     *   Selects all objects in schematic */
    else if(!strcmp(argv[1], "select_all"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      select_all();
      Tcl_ResetResult(interp);
    }

    /* select_dangling_nets
     *   Select all nets/labels that are dangling, ie not attached to any non pin/port/probe components
     *   Returns number of selected items (wires,labels) if danglings found, 0 otherwise */
    else if(!strcmp(argv[1], "select_dangling_nets"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      select_dangling_nets();
      Tcl_SetResult(interp, my_itoa(xctx->lastsel), TCL_VOLATILE);
    }

    /* select_grow_connected [x y]
     *   Cadence double-click incremental connected-select
     *   (doc/claude/specs/dblclick_connected_select.md). One escalation step per
     *   call, keyed on a seed:
     *     1st call on a seed -> ring1 (seed + directly-touching wire segments)
     *     2nd  -> ring2 (one more ring of touching segments)
     *     3rd  -> whole net (geometric flood)
     *     4th+ -> no-op (already whole)
     *   A ring adds wire segments. Every step then also selects the net-name labels
     *   whose pin touches a wire it selected (symbols of type `label` whose `global`
     *   attribute is neither `ground` nor a true boolean: lab_pin, lab_wire, ...; not
     *   vdd/gnd, ports, probes or devices).
     *   The seed object (of any type) stays selected. With [x y] the object under
     *   that schematic coord becomes/refreshes the seed and the selection is
     *   REPLACED by the seed and its rings; without coords the step grows the
     *   current selection by one ring. Returns the new level (1, 2 or 3). */
    else if(!strcmp(argv[1], "select_grow_connected"))
    {
      int level;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /* No log_action here: select_grow_connected_step() self-logs at its core so the
       * double-click gesture (which calls the core directly) is covered too. See select.c
       * and doc/claude/code_analysis/action_log_coverage_audit_and_core_selflog_refactor.md. */
      if(argc >= 4) {
        level = select_grow_connected_step(atof(argv[2]), atof(argv[3]), 1);
      } else {
        level = select_grow_connected_step(0.0, 0.0, 0);
      }
      Tcl_SetResult(interp, my_itoa(level), TCL_VOLATILE);
    }

    /* select_hilight_net
     *   Select all highlight objects (wires, labels, pins, instances) */
    else if(!strcmp(argv[1], "select_hilight_net"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      select_hilight_net();
      Tcl_ResetResult(interp);
    }

    /* select_inside x1 y1 x2 y2 [sel]
     *   Select all objects inside the indicated area
         if [sel] is set to '0' do an unselect operation */
    else if(!strcmp(argv[1], "select_inside"))
    {
      int sel = SELECTED;
      double x1, y1, x2, y2;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /* issue 0075: guard argc BEFORE the atof(argv[2..5]) reads. Without this a short
       * command (e.g. the `xschem select_inside x1` typo for `select instance x1`) reaches
       * atof(argv[3]) == atof(NULL) -> SIGSEGV -> emergency-save -> whole editor dies. */
      if(argc < 6) {
        Tcl_SetResult(interp,
          "xschem select_inside: usage: select_inside x1 y1 x2 y2 [0]", TCL_STATIC);
        return TCL_ERROR;
      }
      if(argc > 6 && argv[6][0] == '0') sel = 0;
      x1 = atof(argv[2]);
      y1 = atof(argv[3]);
      x2 = atof(argv[4]);
      y2 = atof(argv[5]);
      select_inside(tclgetboolvar("enable_stretch"), x1, y1, x2, y2, sel);
      Tcl_ResetResult(interp);
    }

    /* select_same_net [x y] [add]
     *   Select the whole LOGICAL net -- every wire segment carrying the same net
     *   name, INCLUDING segments that touch nothing but share a wire-label (and are
     *   therefore one node in the netlist), plus the net-labels / ports / probes that
     *   name it. The geometric counterpart is select_grow_connected above, which
     *   stops where the copper stops.
     *   With [x y] the object under that schematic coord is the seed (a wire, a
     *   net-label, or an instance pin under the pin pick radius). Without coords every
     *   wire / net-label in the CURRENT selection seeds a net and all of them are
     *   selected in full. 'add' keeps the existing selection instead of replacing it.
     *   Matching is on the whole node name: bus notation is NOT expanded (A[3:0] and
     *   A[1] are different names). See doc/claude/specs/select_same_net_by_label.md.
     *   Returns the number of objects selected. */
    else if(!strcmp(argv[1], "select_same_net"))
    {
      int add = 0, nsel, argi = 2;
      double x = 0.0, y = 0.0;
      int pick_seed = 0;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc >= 4 && argv[2][0] && strcmp(argv[2], "add")) { /* coords given */
        x = atof(argv[2]);
        y = atof(argv[3]);
        pick_seed = 1;
        argi = 4;
      }
      if(argc > argi) {
        if(!strcmp(argv[argi], "add")) add = 1;
        else {
          Tcl_SetResult(interp, "xschem select_same_net: usage: select_same_net [x y] [add]", TCL_STATIC);
          return TCL_ERROR;
        }
      }
      /* No log_action here: select_same_net_by_name() self-logs at its CORE so the
       * bound Ctrl+Alt+Shift+Button1 gesture (which calls the core directly from
       * callback.c) is covered too -- same rule as select_grow_connected above. */
      nsel = select_same_net_by_name(x, y, pick_seed, add);
      Tcl_SetResult(interp, my_itoa(nsel), TCL_VOLATILE);
    }

    /* selected_set [what]
     *   Return a list of selected instance names
     *   If what is not given or set to 'inst' return list of selected instance names
     *   If what set to 'rect' return list of selected rectangles with their coordinates
     *   If what set to 'text' return list of selected texts with their coordinates */
    else if(!strcmp(argv[1], "selected_set"))
    {
      int n, i, first = 1;
      int what = ELEMENT;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}

      if(argc > 2) {
        if(!strcmp(argv[2], "rect")) what = xRECT;
        else if(!strcmp(argv[2], "text")) what = xTEXT;
      }
      rebuild_selected_array();
      for(n=0; n < xctx->lastsel; ++n) {
        if(what == xRECT &&  xctx->sel_array[n].type == xRECT) {
          char col[30], num[30], coord[200];
          int c = xctx->sel_array[n].col;
          i = xctx->sel_array[n].n;
          my_strncpy(col, my_itoa(c), S(col));
          my_strncpy(num, my_itoa(i), S(num));
          my_snprintf(coord, S(coord), "%g %g %g %g",
            xctx->rect[c][i].x1, xctx->rect[c][i].y1, xctx->rect[c][i].x2, xctx->rect[c][i].y2);
          if(first == 0) Tcl_AppendResult(interp, "\n", NULL);
          first = 0;
          Tcl_AppendResult(interp,col, " ", num, " ", coord , NULL);
        } else if(what == xTEXT &&  xctx->sel_array[n].type == xTEXT) {
          char num[30], coord[200];
          i = xctx->sel_array[n].n;
          my_strncpy(num, my_itoa(i), S(num));
          my_snprintf(coord, S(coord), "%g %g %d %d",
          xctx->text[i].x0, xctx->text[i].y0, xctx->text[i].rot, xctx->text[i].flip);
          if(first == 0) Tcl_AppendResult(interp, "\n", NULL);
          first = 0;
          Tcl_AppendResult(interp, num, " ", coord , " {", xctx->text[i].txt_ptr, "}", NULL);
        } else if(what == ELEMENT && xctx->sel_array[n].type == ELEMENT) {
          i = xctx->sel_array[n].n;
          if(first == 0)  Tcl_AppendResult(interp, " ", NULL);
          Tcl_AppendResult(interp, "{", xctx->inst[i].instname, "}", NULL);
          first = 0;
        }
      }
    }

    /* selected_wire
     *  Return list of selected nets */
    else if(!strcmp(argv[1], "selected_wire"))
    {
      int n, i, first = 1;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      rebuild_selected_array();
      for(n=0; n < xctx->lastsel; ++n) {
        if(xctx->sel_array[n].type == WIRE) {
          i = xctx->sel_array[n].n;
          if(first == 0)  Tcl_AppendResult(interp, " ", NULL);
          Tcl_AppendResult(interp, "{", get_tok_value(xctx->wire[i].prop_ptr, "lab",0), "}", NULL);
          first = 0;
        }
      }
    }

    /* selection
     *   Return the WHOLE current selection as a Tcl list, one
     *   '{type index col id}' element per selected object, across all seven
     *   object types (unlike 'selected_set', which reports only
     *   instances/rect/text and is blind to wires/lines/polygons/arcs).
     *     type  : wire|instance|rect|line|poly|arc|text
     *     index : the object's array index in its xctx array
     *     col   : its layer (WIRELAYER/TEXTLAYER for the flat-array types)
     *     id    : the session-stable wire id (see 'wire_id') for wire rows,
     *             -1 for the other types (which have no stable id yet)
     *   The full selection lives in xctx->sel_array (rebuilt here); this is
     *   the generic enumerator that makes the selection scriptable. */
    else if(!strcmp(argv[1], "selection"))
    {
      int n, i, c, first = 1;
      char row[100];
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      rebuild_selected_array();
      for(n = 0; n < xctx->lastsel; ++n) {
        const char *tname;
        /* id is the session-stable wire id for wires, -1 otherwise. Held in an
         * int (not the wire's unsigned id) and printed with %d: ids are small
         * and -1 must render as "-1" — my_snprintf's minimal formatter does not
         * handle %ld and would print an unsigned -1 as 4294967295. */
        int id = -1;
        i = xctx->sel_array[n].n;
        c = xctx->sel_array[n].col;
        switch(xctx->sel_array[n].type) {
          case WIRE:    tname = "wire";     id = (int)xctx->wire[i].id; break;
          case xRECT:   tname = "rect";     id = (int)xctx->rect[c][i].id; break;
          case LINE:    tname = "line";     id = (int)xctx->line[c][i].id; break;
          case ELEMENT: tname = "instance"; id = (int)xctx->inst[i].id; break;
          case xTEXT:   tname = "text";     id = (int)xctx->text[i].id; break;
          case POLYGON: tname = "poly";     id = (int)xctx->poly[c][i].id; break;
          case ARC:     tname = "arc";      id = (int)xctx->arc[c][i].id; break;
          case INST_PIN: tname = "pin";     id = (int)xctx->inst[i].id; break; /* i=inst, c=pin */
          default:      tname = "unknown";  break;
        }
        my_snprintf(row, S(row), "{%s %d %d %d}", tname, i, c, id);
        if(first == 0) Tcl_AppendResult(interp, " ", NULL);
        Tcl_AppendResult(interp, row, NULL);
        first = 0;
      }
    }

    /* selection_park
     *   Take the selection off the sheet and return it as a value that
     *   `xschem selection_unpark` puts back: the selected objects of every kind, the
     *   selected pins of instances, the selected points of a polygon and which object
     *   was selected first. Nothing is
     *   drawn and the selection file other windows paste from is left alone, which
     *   `xschem unselect_all` does not do. For a caller that must run a command that
     *   unselects (a netlist) and leave the window as it was.
     *   Example: set s [xschem selection_park] ; ... ; xschem selection_unpark $s */
    else if(!strcmp(argv[1], "selection_park"))
    {
      Tcl_DString ds;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      Tcl_ResetResult(interp);
      Tcl_DStringInit(&ds);
      selection_park(&ds);
      Tcl_DStringResult(interp, &ds);
    }

    /* selection_unpark value
     *   Put the selection `xschem selection_park` returned back on the sheet shown.
     *   Returns 1 when it is back. Returns 0, with nothing selected, when the sheet no
     *   longer holds the objects the value was taken from (their numbers differ).
     *   A value that does not read as a parked selection is an error and changes
     *   nothing. Nothing is drawn: redraw when the window must show it. */
    else if(!strcmp(argv[1], "selection_unpark"))
    {
      int r;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc != 3) {
        Tcl_SetResult(interp, "usage: xschem selection_unpark <value>", TCL_STATIC);
        return TCL_ERROR;
      }
      r = selection_unpark(interp, argv[2]);
      if(r < 0) return TCL_ERROR;
      Tcl_SetResult(interp, r ? "1" : "0", TCL_STATIC);
    }

    /* send_to_viewer
     *   Send selected wires/net labels/pins/voltage source or ammeter currents to current
     *   open viewer (gaw or bespice) */
    else if(!strcmp(argv[1], "send_to_viewer"))
    {
      int viewer = 0;
      int exists = 0;
      char *viewer_name = NULL;
      char tcl_str[200];
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      tcleval("info exists sim");
      if(tclresult()[0] == '1') exists = 1;
      xctx->enable_drill = 0;
      if(exists) {
        viewer = atoi(tclgetvar("sim(spicewave,default)"));
        my_snprintf(tcl_str, S(tcl_str), "sim(spicewave,%d,name)", viewer);
        my_strdup(_ALLOC_ID_, &viewer_name, tclgetvar(tcl_str));
        dbg(1, "send_to_viewer: viewer_name=%s\n", viewer_name);
        if(strstr(viewer_name, "Gaw")) viewer=GAW;
        else if(strstr(viewer_name, "Bespice")) viewer=BESPICE;
        if(viewer) {
          hilight_net(viewer);
          redraw_hilights(0);
          net_hilight_anim_update(); /* Pass 2a: waveform-viewer highlight may add a blink style */
          net_hilight_sync_descend_windows(); /* issue 0073: push into linked descend children */
        }
        my_free(_ALLOC_ID_, &viewer_name);
      }
      Tcl_ResetResult(interp);
    }

    /* set var value
     *   Set C variable 'var' to 'value' */
    else if(!strcmp(argv[1], "set"))
    {
      /* Action-log policy (issue 0066): only three kinds of `set` self-log here --
       * (a) saved-content mutations (header_text below; rectcolor+selection ->
       * change_layer) log a replayable command + read-only-guard; (b) edit-geometry
       * state the log must reproduce (cadsnap/cadgrid) logs its resolved value. Every
       * other `set <var>` is pure session-config/display preference and stays UNLOGGED
       * by design -- that is full-session config replay, explicitly out of v1 (action
       * logging spec §6). Do not add blanket logging here; re-flagging them is expected. */
      if(argc > 3) {
        if(argv[2][0] < 'n') {
          if(!strcmp(argv[2], "actionlog_suppress")) {
            /* Absolute set of the replay/composite log-suppress depth counter
             * (issue 0071 Refactor A step 2). A HARD set: 0 clears ANY nesting,
             * unlike the balanced `xschem log_action -suppress push|pop`. Provided
             * for scripts/tests that want a flat on/off; the seams use push/pop.
             * NOT self-logged (a control command; and once >0 the log_action that
             * would record it is already a no-op). Not a saved-content edit -> no
             * read-only guard. C int, not tcl-mirrored (globals.c). */
            actionlog_suppress = atoi(argv[3]);
            if(actionlog_suppress < 0) actionlog_suppress = 0;
          }
          /* set annot_show <mask>: annotation-class visibility (bit0 device OP info --
           * hide=op plus content-classified branch currents, issue 0678; bit1 node
           * voltages -- hide=voltage plus content-classified node voltages). Writes
           * BOTH the C field and the Tcl
           * mirror (decision D4) -- show_hidden_texts' setter writes only C and the next
           * pull silently discards it, which is why the GUI never calls that one. */
          else if(!strcmp(argv[2], "annot_show")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            /* 0688: THE one C writer (actions.c). It writes the C field, the Tcl
             * mirror and the xctx->annot_root stamp -- "the mask is on" and "this
             * is the sheet it was armed for" are one fact, written in one place,
             * so a later File > Open can tell the mask no longer belongs here.
             * Writing the two fields inline again would be the second builder
             * invariant I1 forbids. */
            annot_show_set(atoi(argv[3]));
          }
          /* set annot_voltage_layer <n> (issue 0615): the layer a CONTENT-classified
           * node voltage renders in. Writes BOTH the C field and the Tcl mirror, for
           * the same reason annot_show does -- and note the pull in
           * annot_show_sync_cache() would otherwise undo a C-only write at the next
           * export. The value is stored AS GIVEN; the shared colour helper in
           * actions.c is what treats anything outside [1, cadlayers) as "no
           * override" (decision D7), so a `get` reads back exactly what was `set`. */
          else if(!strcmp(argv[2], "annot_voltage_layer")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            xctx->annot_voltage_layer = atoi(argv[3]);
            tclsetintvar("annot_voltage_layer", xctx->annot_voltage_layer);
          }
          else if(!strcmp(argv[2], "graph_snap_cursor")) { /* item 9: per-window snap arming */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            xctx->graph_snap = atoi(argv[3]) ? 1 : 0;
            /* disarming must also take the painted glyph down, or it would sit
             * frozen on the canvas with no pump left to erase it */
            if(!xctx->graph_snap) graph_snap_clear();
          }
          /* xschem set graph_preview <gi> <wave> <scale> [<gi> <ni> ...]
           * xschem set graph_preview 0            -> disarm
           * Viewer plan item 6: draw NODE <wave> of graph <gi> vertically
           * shrunk by <scale> about the plot box centre, on screen only. Purely
           * transient: no prop token, no model write, no undo point, and
           * draw_graph applies it only for flags & 16 so no export sees it.
           * A scale of 0 (or a short argument list) disarms, which is also the
           * calloc default -- there is no sentinel to maintain.
           * Caller redraws; this does not, so a motion event can arm and repaint
           * in one place.
           * Issue 0192: the three-argument form is unchanged and is the
           * single-trace arm; TRAILING <gi> <ni> PAIRS extend it to the whole
           * set a multi-trace drag carries. The head is element 0 either way, so
           * `xschem get graph_preview` answers exactly what it always did and
           * the whole set is read through `xschem get graph_preview_set`.
           * A trailing odd argument (a gi with no ni) is ignored rather than
           * refused -- this is chrome, and half a pair is not worth a Tcl error. */
          else if(!strcmp(argv[2], "graph_preview")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(argc > 5) {
              int pgi[GRAPH_MAX_PREVIEW_WAVES], pwv[GRAPH_MAX_PREVIEW_WAVES];
              int pn = 0, a;
              pgi[0] = atoi(argv[3]);
              pwv[0] = atoi(argv[4]);
              pn = 1;
              for(a = 6; a + 1 < argc && pn < GRAPH_MAX_PREVIEW_WAVES; a += 2) {
                pgi[pn] = atoi(argv[a]);
                pwv[pn] = atoi(argv[a + 1]);
                pn++;
              }
              graph_preview_arm(pgi, pwv, pn, atof(argv[5]));
            } else {
              graph_preview_arm(NULL, NULL, 0, 0.0);
            }
          }
          else if(!strcmp(argv[2], "cadgrid")) { /* set cad grid (default: 20) */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            set_grid( atof(argv[3]) );
            /* self-log the RESOLVED grid (0066): set_grid maps 0 -> the default, so
             * log cadgrid read back, not argv[3] -- one replayable line for every
             * entry point (View-menu dialog / statusbar entry / script). Edit-geometry
             * state, not saved content -> no read-only guard. */
            log_action("xschem set cadgrid %.10g", tclgetdoublevar("cadgrid"));
          }
          else if(!strcmp(argv[2], "cadsnap")) { /* set mouse snap (default: 10) */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            set_snap( atof(argv[3]) );
            change_linewidth(-1.);
            draw();
            /* self-log the RESOLVED snap (0066): see cadgrid above. The bindable
             * view.set_snap_value dialog action is nolog'd (callback.c) so the async
             * input_line prompt does not also log -- the value logs here at the core. */
            log_action("xschem set cadsnap %.10g", tclgetcadsnap());
          }
          else if(!strcmp(argv[2], "change_lw")) { /* allow change line width when zooming */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            xctx->change_lw = atoi(argv[3]);
            dbg(1, "xschem change_lw: change_lw = %d\n", xctx->change_lw);
            tclsetboolvar("change_lw", xctx->change_lw);
          }
          /* whether the auto line width / junction-dot radius scale with the LIVE snap
           * (1) or with the startup snap (0, default: snap stays orthogonal to how the
           * drawing renders -- linewidth_ref_snap, actions.c). Pure display preference,
           * so unlogged by 0066 policy c; recompute + redraw so the toggle is live. */
          else if(!strcmp(argv[2], "linewidth_follows_snap")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            tclsetboolvar("linewidth_follows_snap", atoi(argv[3]) ? 1 : 0);
            change_linewidth(-1.);
            draw();
          }
          else if(!strcmp(argv[2], "color_ps")) { /* set color psoscript (1 or 0) */
            color_ps=atoi(argv[3]);
          }
          else if(!strcmp(argv[2], "crosshair_layer")) { /* set layer for mouse crosshair */
             int c = atoi(argv[3]);
             tclsetintvar("crosshair_layer", c);
             xctx->crosshair_layer = c;
             if(xctx->crosshair_layer < 0 ) xctx->crosshair_layer = 2;
             if(xctx->crosshair_layer >= cadlayers ) xctx->crosshair_layer = 2;
          }
          else if(!strcmp(argv[2], "constr_mv")) { /* set constrained move (1=horiz, 2=vert, 0=none) */
            xctx->constr_mv = atoi(argv[3]);
            if(xctx->constr_mv < 0 || xctx->constr_mv > 2) xctx->constr_mv = 0;
          }
          else if(!strcmp(argv[2], "cursor1_x")) { /* set graph cursor1 position */
            xctx->graph_cursor1_x = atof_spice(argv[3]);

            #if 0
            if(xctx->rects[GRIDLAYER] > 0) {
              Graph_ctx *gr = &xctx->graph_struct;
              xRect *r = &xctx->rect[GRIDLAYER][0];
              if(r->flags & 1) {
                backannotate_at_cursor_b_pos(r, gr);
              }
            }
            #endif
          }
          else if(!strcmp(argv[2], "cursor2_x")) { /* set graph cursor2 position */
            int floaters = there_are_floaters();
            int i, has_graph = 0;
            xctx->graph_cursor2_x = atof_spice(argv[3]);

            /* S11 (doc/claude/specs/op_annotation.md) -- THE TRIGGER IS A SCAN FOR A
             * GRAPH OBJECT, NOT A RECT COUNT. GRIDLAYER is an ordinary drawing layer
             * too, so `rects[GRIDLAYER] > 0` is true for a schematic carrying a plain
             * rectangle and nothing plotted -- which is exactly the situation the
             * direct arm below exists for. Only `flags & 1` means "this is a graph".
             * Decision D1: this changes NO graph-present behaviour. Where any graph
             * rect exists the shipped block runs byte-identically, including its two
             * known defects, which are FILED rather than repaired here because the
             * step's acceptance requires graph-present behaviour to be unchanged:
             * issue 0477 (rect ZERO is hard-coded, so a plain rect at index 0 hides a
             * real graph at index 1) and issue 0478 (`graph_flags & 4` is a DRAWING
             * flag, and its only setter `xschem cursor 2 1` resets this very
             * position). Rows T12-T15 and T21 of tests/headless/test_op_annot.tcl pin
             * all of it. */
            for(i = 0; i < xctx->rects[GRIDLAYER]; ++i) {
              if(xctx->rect[GRIDLAYER][i].flags & 1) { has_graph = 1; break; }
            }
            if(has_graph) {
              Graph_ctx *gr = &xctx->graph_struct;
              xRect *r = &xctx->rect[GRIDLAYER][0];
              if(r->flags & 1) {
                if(xctx->graph_flags & 4) {
                  backannotate_at_cursor_b_pos(r, gr);
                  if(floaters) set_modify(-2); /* update floater caches to reflect actual backannotation */
                }
              }
            }
            /* S11: no graph anywhere -- resolve the cursor straight against
             * xctx->raw. The helper self-gates on sch_waves_loaded() and answers 0
             * when there is nothing to annotate, so a sheet with no data stays a
             * byte-exact no-op down to the user's $cursor_2_hook (rows T19/T20).
             * Decision D5: this arm neither requires nor sets `graph_flags & 4` --
             * bit 4 draws a cursor for a graph that does not exist here. */
            else if(backannotate_at_cursor_b_nograph()) {
              if(floaters) set_modify(-2); /* update floater caches to reflect actual backannotation */
            }
          }
          else if(!strcmp(argv[2], "draw_window")) { /* set drawing to window (1 or 0) */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            xctx->draw_window=atoi(argv[3]);
          }
          else if(!strcmp(argv[2], "fix_broken_tiled_fill")) { /* alternate drawing method for broken GPUs */
            fix_broken_tiled_fill = atoi(argv[3]);
          }
          else if(!strcmp(argv[2], "fix_mouse_coord")) { /* fix for wrong mouse coords in RDP software */
            fix_mouse_coord = atoi(argv[3]);
          }
          else if(!strcmp(argv[2], "format")) { /* set name of custom format attribute used for netlisting */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            my_strdup(_ALLOC_ID_, &xctx->custom_format, argv[3]);
          }
          else if(!strcmp(argv[2], "header_text")) { /* set header metadata (used for license info) */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(!xctx->header_text || strcmp(xctx->header_text, argv[3])) {
              /* header/license text is saved schematic metadata -> a content edit
               * (0066). Refuse on a read-only view like the sibling set rectcolor
               * (0041) -- return TCL_ERROR so a caller/replay `catch`es it -- then
               * self-log the replayable command. Gated inside the "value changed"
               * guard so a no-op set logs nothing and pushes no undo. log_action_argv
               * (Tcl_Merge) keeps arbitrary/multi-line license text source-able. */
              if(scheduler_readonly_reject(interp, "set header_text")) return TCL_ERROR;
              set_modify(1); xctx->push_undo();
              my_strdup2(_ALLOC_ID_, &xctx->header_text, argv[3]);
              log_action_argv(argc, (const char *const *)argv);
            }
          }
          else if(!strcmp(argv[2], "en_pin_select")) { /* enable selecting individual instance pins */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            xctx->en_pin_select = atoi(argv[3]);
            /* keep the mirrored Tcl var in sync so a CIW 'xschem set en_pin_select 1'
             * is not later clobbered by housekeeping_ctx pushing the (stale) Tcl var
             * back to C on a window/tab focus change (pin_selection.md). */
            tclsetboolvar("en_pin_select", xctx->en_pin_select);
          }
          else if(!strcmp(argv[2], "enable_stretch")) { /* attached-wire stretch on move (edit-mode) */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            /* absolute-set / replay arm for toggle_stretch_cmd's self-log (0062 tail /
             * atom 16): the toggle records `xschem set enable_stretch <resolved>`, this
             * applies it. The effect is only the mirrored tcl var (toggle_stretch_cmd sets
             * just that). NO self-log here -- this IS the replay form (coordinate/
             * replay-form-bypass): a log would double every replay. Edit-mode session
             * config, not saved content -> no read-only guard (0066 policy b, like cadsnap). */
            tclsetboolvar("enable_stretch", atoi(argv[3]) ? 1 : 0);
          }
          else if(!strcmp(argv[2], "exit_kill_pids")) { /* issue 1964: process ids that end with xschem */
            /* the simulator of a campaign's point under way; {} when it has ended. Read by the
             * signal handler only (exit_kill_set(), main.c). Not a setting of a window. */
            exit_kill_set(argv[3]);
          }
          else if(!strcmp(argv[2], "hide_symbols")) { /* set to 0,1,2 for various hiding level of symbols */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            xctx->hide_symbols=atoi(argv[3]);
          }
          else if(!strcmp(argv[2], "hilight_color")) { /* set hilight color for next hilight */
            int c = atoi(argv[3]);
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(c >= cadlayers) c = 4;
            xctx->hilight_color= c;
          }

          else if(!strcmp(argv[2], "infowindow_text")) { /* ERC messages */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            my_strdup(_ALLOC_ID_, &xctx->infowindow_text, argv[3]);
          }
          else if(!strcmp(argv[2], "intuitive_interface")) { /* set intuitive interface */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            xctx->intuitive_interface = atoi(argv[3]);
          }
          else if(!strcmp(argv[2], "line_width")) /* set line width */
          {
            double w;
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            w = atof(argv[3]);
            change_linewidth(w);
            tclsetdoublevar("line_width", w);
            Tcl_ResetResult(interp);
          }
        } else { /* argv[2][0] >= 'n' */
          if(!strcmp(argv[2], "netlist_name")) { /* set custom netlist name */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            my_strncpy(xctx->netlist_name, argv[3], S(xctx->netlist_name));
          }
          else if(!strcmp(argv[2], "netlist_type")) /* set netlisting mode (spice, verilog, vhdl, tedax, symbol) */
          {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(!strcmp(argv[3], "spice")){
              xctx->netlist_type=CAD_SPICE_NETLIST;
            }
            else if(!strcmp(argv[3], "vhdl")) {
              xctx->netlist_type=CAD_VHDL_NETLIST;
            }
            else if(!strcmp(argv[3], "spectre")) {
              xctx->netlist_type=CAD_SPECTRE_NETLIST;
            }
            else if(!strcmp(argv[3], "verilog")) {
              xctx->netlist_type=CAD_VERILOG_NETLIST;
            }
            else if(!strcmp(argv[3], "tedax")) {
              xctx->netlist_type=CAD_TEDAX_NETLIST;
            }
            else if(!strcmp(argv[3], "symbol")) {
              xctx->netlist_type=CAD_SYMBOL_ATTRS;
            }
            else {
              dbg(0, "Warning: undefined netlist format: %s\n", argv[3]);
            }
            set_tcl_netlist_type();
          }
          else if(!strcmp(argv[2], "no_draw")) { /* set no drawing flag (0 or 1) */
            int s = atoi(argv[3]);
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            xctx->no_draw=s;
          }
          else if(!strcmp(argv[2], "no_grid")) { /* per-window grid/origin suppression (item 18) */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            xctx->no_grid = atoi(argv[3]) ? 1 : 0;
          }
          /* xschem set no_snap 0|1
           * "this canvas has no schematic snap grid" (issue 0177). PER CONTEXT, like
           * no_grid above -- `cadsnap` is a global the waveform viewer has no business
           * sharing. Consulted at the SOURCE in callback() (where mousex_snap is born)
           * and by the two schematic pointer glyphs, so setting it once covers every
           * downstream reader instead of one override per handler. */
          else if(!strcmp(argv[2], "no_snap")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            xctx->no_snap = atoi(argv[3]) ? 1 : 0;
          }
          /* xschem set wave_viewer 0|1
           * "this context is a waveform viewer, not a schematic" (issue 0172). PER
           * CONTEXT, like no_grid / no_snap above, and stamped by wviewer::open in the
           * same block. Read by is_pristine_untitled(), which refuses to hand a viewer
           * to an open as a reuse target. Settable from Tcl both because that is where
           * the viewer is built and because it is what lets a regression test brand a
           * buffer as a viewer HEADLESSLY, with no Tk and no DISPLAY. */
          else if(!strcmp(argv[2], "wave_viewer")) {
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            xctx->wave_viewer = atoi(argv[3]) ? 1 : 0;
          }
          else if(!strcmp(argv[2], "readonly")) { /* set window read-only (0 or 1); refresh title */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            xctx->readonly = atoi(argv[3]) ? 1 : 0;
            set_modify(-1); /* force window-title refresh to show/clear the marker */
          }
          else if(!strcmp(argv[2], "no_undo")) { /* set to 1 to disable undo */
            int s = atoi(argv[3]);
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            xctx->no_undo=s;
          }
          else if(!strcmp(argv[2], "orthogonal_wiring")) { /* orthogonal (manhattan) wire drawing (edit-mode) */
            int v = atoi(argv[3]) ? 1 : 0;
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            /* absolute-set / replay arm for toggle_orthogonal_wiring_cmd's self-log (0062
             * tail / atom 16). Reproduces the cmd's FULL effect, not just the tcl var:
             * turning it OFF also zeroes manhattan_lines, and either way redraws the rubber
             * layers -- exactly toggle_orthogonal_wiring_cmd (callback.c). NO self-log here
             * (this IS the replay form -> no double-log on replay); edit-mode config, no
             * read-only guard (0066 policy b). */
            tclsetboolvar("orthogonal_wiring", v);
            if(!v) xctx->manhattan_lines = 0;
            redraw_w_a_l_r_p_z_rubbers(1);
          }
          else if(!strcmp(argv[2], "pending_fullzoom")) {
            /* arm a deferred full-zoom: the next ConfigureNotify with valid (mapped,
             * >1x1) geometry performs zoom_full() in resetwin(). Used by the new-window
             * descend paths, whose zoom_full() runs before the just-created window has
             * settled to its real size, so the immediate view is computed for the wrong
             * geometry (blank / off-screen until a manual F). See issue 0035/0037. */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            xctx->pending_fullzoom = atoi(argv[3]);
          }
          else if(!strcmp(argv[2], "raw_level")) { /* set hierarchy level loaded raw file refers to */
            int n = atoi(argv[3]);
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            /* The xctx->raw test is a crash fix (issue 0306 part 2), not a tidy-up.
             * The range check is on n; nothing tested whether there was a database to
             * write into. Both shipped callers -- open_sub_schematic and hi_descend's
             * new-window arm, src/xschem.tcl -- emit this on the line IMMEDIATELY
             * after `xschem raw_read`, without testing its result, and that arm
             * CLEARS the whole registry (extra_rawfile(3, ...) sets xctx->raw = NULL)
             * BEFORE it reads. So ANY failed read -- file moved, truncated, wrong
             * declared type, permissions -- hands this line a NULL xctx->raw, as does
             * the fresh context of a brand-new window. The matching getter
             * (`xschem get raw_level`) has always answered -1 with nothing loaded;
             * the setter segfaulted on the write to raw->level. -1 is already this
             * arm's "did not take" answer, so no caller learns a new convention.
             * Checks C10-C16 in tests/headless/test_raw_read_failure_0306.tcl. */
            if(xctx->raw && n >= 0 && n <= xctx->currsch) {
              xctx->raw->level = n;
              my_strdup2(_ALLOC_ID_, &xctx->raw->schname, xctx->sch[xctx->raw->level]);
              Tcl_SetResult(interp, my_itoa(n), TCL_VOLATILE);
            } else {
              Tcl_SetResult(interp, "-1", TCL_VOLATILE);
            }
          }
          else if(!strcmp(argv[2], "rectcolor")) { /* set current layer (0, 1, .... , cadlayers-1) */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            xctx->rectcolor=atoi(argv[3]);
            if(xctx->rectcolor < 0 ) xctx->rectcolor = 0;
            if(xctx->rectcolor >= cadlayers ) xctx->rectcolor = cadlayers - 1;
            rebuild_selected_array();
            /* A bare layer-cursor pick (no selection) is pure display state and stays
             * unlogged (issue 0066: pure-display sets are nolog). Only when there is a
             * selection does this become a content edit -- change_layer() recolors the
             * selected objects -- so log THAT, and refuse it on a read-only view. */
            if(xctx->lastsel) {
              /* Reject on a read-only view like the other mutators -- and return
               * TCL_ERROR (not a silent TCL_OK) so a caller/replay `catch`es it. */
              if(scheduler_readonly_reject(interp, "set rectcolor")) return TCL_ERROR;
              change_layer();
              log_action("xschem set rectcolor %d", xctx->rectcolor);
            }
          }
          else if(!strcmp(argv[2], "sch_to_compare")) { /* set name of schematic to compare current window with */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            my_strncpy(xctx->sch_to_compare, abs_sym_path(argv[3], ""), S(xctx->sch_to_compare));
          }
          else if(!strcmp(argv[2], "schsymbolprop")) { /* set global symbol attribute string */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            my_strdup(_ALLOC_ID_, &xctx->schsymbolprop, argv[3]);
          }
          else if(!strcmp(argv[2], "schprop")) { /* set schematic global spice attribute string */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            my_strdup(_ALLOC_ID_, &xctx->schprop, argv[3]);
          }
          else if(!strcmp(argv[2], "schverilogprop")) { /* set schematic global verilog attribute string */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            my_strdup(_ALLOC_ID_, &xctx->schverilogprop, argv[3]);
          }
          else if(!strcmp(argv[2], "schspectreprop")) { /* set schematic global spectre attribute string */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            my_strdup(_ALLOC_ID_, &xctx->schspectreprop, argv[3]);
          }
          else if(!strcmp(argv[2], "schvhdlprop")) { /* set schematic global vhdl attribute string */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            my_strdup(_ALLOC_ID_, &xctx->schvhdlprop, argv[3]);
          }
          else if(!strcmp(argv[2], "schtedaxprop")) { /* set schematic global tedax attribute string */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            my_strdup(_ALLOC_ID_, &xctx->schtedaxprop, argv[3]);
          }
          else if(!strcmp(argv[2], "text_svg")) { /* set to 1 to use svg <text> elements */
            text_svg=atoi(argv[3]);
          }
          else if(!strcmp(argv[2], "selection_dim")) { /* dim everything that is not selected */
            /* the absolute form of `xschem toggle_selection_dim`, and what that command writes
             * to the action log (sel_dim_toggle(), xinit.c). Only the Tcl variable is set: the
             * frame follows when this command returns (sel_dim_sync()). A view setting, so no
             * read-only guard and no log line of its own, as `set enable_stretch` above. */
            tclsetboolvar("selection_dim", atoi(argv[3]) ? 1 : 0);
          }
          else if(!strcmp(argv[2], "semaphore")) { /* debug */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            dbg(1, "scheduler(): set semaphore to %s\n", argv[3]);
            xctx->semaphore=atoi(argv[3]);
          }
          else if(!strcmp(argv[2], "show_hidden_texts")) { /* set to 1 to enable showing texts with attr hide=true */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            dbg(1, "scheduler(): set show_hidden_texts to %s\n", argv[3]);
            xctx->show_hidden_texts=atoi(argv[3]);
          }
          else if(!strcmp(argv[2], "sym_txt")) { /* set to 0 to hide symbol texts */
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            xctx->sym_txt=atoi(argv[3]);
          }
          else if(!strcmp(argv[2], "view")) { /* origin and zoom as 'xschem get view' returned them; nothing is drawn */
            /* the exact way back to a view: `xschem origin` takes rounded numbers and leaves the
             * line width of the zoom it came from. Here the line width follows the zoom, as
             * after every zoom command (change_linewidth(-1.)). */
            double vxo, vyo, vz;
            if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
            if(sscanf(argv[3], "%lf %lf %lf", &vxo, &vyo, &vz) != 3 || !(vz > 0.0)) {
              Tcl_SetResult(interp, "xschem set view: the value is not one `xschem get view` gave", TCL_STATIC);
              return TCL_ERROR;
            }
            xctx->xorigin = vxo;
            xctx->yorigin = vyo;
            xctx->zoom = vz;
            xctx->mooz = 1 / vz;
            change_linewidth(-1.);
          }
          else {
            *cmd_found = 0;
          }
        } /* argv[2][0] >= 'n' */
      } /* if(argc > 3 */
    }
    /************ end xschem set subcommands *************/
    /* set_different_tok str new_str old_str
     *   Return string 'str' replacing/adding/removing tokens that are
     *   different between 'new_str' and 'old_str' */
    else if(!strcmp(argv[1], "set_different_tok") )
    {
      char *s = NULL;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 5) {Tcl_SetResult(interp, "Missing arguments", TCL_STATIC);return TCL_ERROR;}
      my_strdup(_ALLOC_ID_, &s, argv[2]);
      set_different_token(&s, argv[3], argv[4]);
      Tcl_SetResult(interp, s, TCL_VOLATILE);
      my_free(_ALLOC_ID_, &s);
    }

    /* set_modify [n]
     *   Force modify status on current schematic
     *   integer 'n':
     *   0 : clear modified flag, update title and tab names, upd. simulation button colors.
     *   1 : set modified flag, update title and tab names, upd. simulation button colors, rst floater caches.
     *   2 : clear modified flag, do nothing else.
     *   3 : set modified flag, do nothing else.
     *  -1 : set title, rst floater caches.
     *  -2 : rst floater caches, update simulation button colors (Simulate, Waves, Netlist).
     */
    /* set_action_log_cmd action_id tcl_cmd
     *   Action-log Layer A: register the canonical replayable command recorded
     *   when the C-backed action <action_id> dispatches. Pushed from
     *   actions.csv by xschem.tcl at startup (single source of commands).
     *   Returns 1 if the id exists in the C action registry, 0 otherwise. */
    else if(!strcmp(argv[1], "set_action_log_cmd"))
    {
      return action_cmd_set_log_cmd(argc, argv);
    }
    /* set_action_nolog action_id
     *   Action-log Phase 3: suppress Layer A logging for this action id
     *   (csv 'nolog' column; gesture-start commands whose effect is logged
     *   at the gesture END). Returns 1 if the id exists, 0 otherwise. */
    else if(!strcmp(argv[1], "set_action_nolog"))
    {
      return action_cmd_set_nolog(argc, argv);
    }
    else if(!strcmp(argv[1], "set_modify"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        set_modify(atoi(argv[2]));
      }
      Tcl_ResetResult(interp);
    }
    /* set_pin_type in|out|inout|-cycle [inst]
     *   Cadence-parity pin-type editing (doc/claude/specs/pin_type_editing.md).
     *   Schematic view: swaps devices/ipin|opin|iopin.sym on the named port instance
     *   (or every SELECTED one), via `replace_symbol ... fast` so this branch owns ONE
     *   undo slot for the whole call; lab/position/rotation are preserved.
     *   Symbol view: rewrites dir= on every SELECTED PINLAYER pin rect (name view
     *   geometry untouched). -cycle advances each target in->out->inout->in.
     *   Returns the number of pins changed; a fully no-op call pushes no undo.
     *   Logged raw on success; the inner fast replace_symbol calls self-suppress. */
    else if(!strcmp(argv[1], "set_pin_type"))
    {
      int i, changed = 0, cycle, undo_done = 0, named = 0;
      const char *want = NULL;
      char nres[30];
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(scheduler_readonly_reject(interp, "set_pin_type")) return TCL_ERROR;
      if(argc < 3) {
        Tcl_SetResult(interp, "xschem set_pin_type needs in|out|inout|-cycle", TCL_STATIC);
        return TCL_ERROR;
      }
      cycle = !strcmp(argv[2], "-cycle");
      if(!cycle) {
        if(!strcmp(argv[2], "in") || !strcmp(argv[2], "out") || !strcmp(argv[2], "inout")) {
          want = argv[2];
        } else {
          Tcl_SetResult(interp, "xschem set_pin_type: bad type (in|out|inout|-cycle)", TCL_STATIC);
          return TCL_ERROR;
        }
      }
      if(!editing_symbol_view()) {
        int first = 0, last = xctx->instances;
        if(argc > 3) {
          if((first = get_instance(argv[3])) < 0) {
            Tcl_SetResult(interp, "xschem set_pin_type: instance not found", TCL_STATIC);
            return TCL_ERROR;
          }
          if(!pin_sym_dir(xctx->inst[first].name)) {
            Tcl_SetResult(interp, "xschem set_pin_type: not a port (ipin/opin/iopin) instance", TCL_STATIC);
            return TCL_ERROR;
          }
          last = first + 1;
          named = 1;
        }
        for(i = first; i < last; ++i) {
          const char *cur, *tgt;
          char num[30];
          cur = pin_sym_dir(xctx->inst[i].name);
          if(!cur) continue;
          if(!named && xctx->inst[i].sel != SELECTED) continue;
          if(cycle) tgt = !strcmp(cur, "in") ? "out" : !strcmp(cur, "out") ? "inout" : "in";
          else tgt = want;
          if(!strcmp(tgt, cur)) continue;
          if(!undo_done) { xctx->push_undo(); undo_done = 1; }
          my_snprintf(num, S(num), "%d", i);
          /* issue 0831 -- HYGIENE, not a live vector: `num` is %d of a loop index and
           * dir_pin_sym() returns one of three compile-time literals (paste.c). Converted
           * so the FN07 source scan can cover the spelling uniformly. */
          tcl_call("xschem replace_symbol", num, dir_pin_sym(tgt), "fast");
          ++changed;
        }
      } else {
        if(argc > 3) {
          Tcl_SetResult(interp, "xschem set_pin_type: named target only in schematic view", TCL_STATIC);
          return TCL_ERROR;
        }
        for(i = 0; i < xctx->rects[PINLAYER]; ++i) {
          xRect *r = &xctx->rect[PINLAYER][i];
          const char *cur, *tgt;
          if(r->sel != SELECTED) continue;
          if(!get_tok_value(r->prop_ptr, "name", 0)[0]) continue;
          if(!get_tok_value(r->prop_ptr, "dir", 0)[0]) continue;
          cur = dir_literal(get_tok_value(r->prop_ptr, "dir", 0));
          if(cycle) tgt = !strcmp(cur, "in") ? "out" : !strcmp(cur, "out") ? "inout" : "in";
          else tgt = want;
          if(!strcmp(tgt, cur)) continue;
          if(!undo_done) { xctx->push_undo(); undo_done = 1; }
          my_strdup(_ALLOC_ID_, &r->prop_ptr, subst_token(r->prop_ptr, "dir", tgt));
          set_rect_flags(r);
          ++changed;
        }
      }
      if(changed) {
        set_modify(1);
        xctx->prep_hash_inst = 0;
        xctx->prep_net_structs = 0;
        xctx->prep_hi_structs = 0;
        draw();
        if(argc > 3) log_action("xschem set_pin_type %s {%s}", argv[2], argv[3]);
        else log_action("xschem set_pin_type %s", argv[2]);
      }
      my_snprintf(nres, S(nres), "%d", changed);
      Tcl_SetResult(interp, nres, TCL_VOLATILE);
    }
    /* setprop [-fast|-fastundo] instance|symbol|text|rect|wire ref tok [val]
     *
     * setprop [-fast] instance inst [tok] [val]
     *   set attribute 'tok' of instance (name or number) 'inst' to value 'val'
     *   If 'tok' set to 'allprops' replace whole instance prop_str with 'val'
     *   If 'val' not given (no attribute value) delete attribute from instance
     *   If 'tok' not given clear completely instance attribute string
     *   If '-fast' argument if given does not redraw and is not undoable
     *   A device W/L set past its PDK limit is corrected to the limit, with a
     *   CIW warning, as in the property form (devlim_clamp)
     *   A value that is no number, given for an attribute the PDK keeps a count
     *   (a resistor's segments), is not taken: the command raises an error that
     *   says so, and nothing is changed (devlim_not_taken)
     *
     * setprop symbol name tok [val]
     *   Set attribute 'tok' of symbol name 'name' to 'val'
     *   If 'val' not given (no attribute value) delete attribute from symbol
     *   This command is not very useful since changes are not saved into symbol
     *   and netlisters reload symbols, so changes are lost anyway.
     *
     * setprop rect [-fast|-fastundo] lay n tok [val]
     *   Set attribute 'tok' of rectangle number'n' on layer 'lay'
     *   If 'val' not given (no attribute value) delete attribute from rect
     *   If '-fast' argument is given does not redraw and is not undoable
     *   If '-fastundo' s given same as above but action is undoable.
     *    
     * setprop rect 2 n fullxzoom
     * setprop rect 2 n fullyzoom
     *   These commands do full x/y zoom of graph 'n' (on layer 2, this is hardcoded).
     *
     * setprop wire [-fast|-fastundo] n tok [val]
     *   Set attribute 'tok' of wire number'n'
     *   If 'val' not given (no attribute value) delete attribute from wire
     *   If '-fast' argument is given does not redraw and is not undoable
     *   If '-fastundo' s given same as above but action is undoable.
     *
     * setprop [-fast|-fastundo] text n [tok] [val]
     *   Set attribute 'tok' of text number 'n'
     *   If 'tok' not specified set text string (txt_ptr) to value
     *   If "txt_ptr" is given as token replace the text txt_ptr ("the text")
     *   If 'val' not given (no attribute value) delete attribute from text
     *   If '-fast' argument is given does not redraw and is not undoable
     *   If '-fastundo' is given same as above but action is undoable.
     */
    else if(!strcmp(argv[1], "setprop"))
    {
      int i, fast = 0, shift = 0;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(scheduler_readonly_reject(interp, "setprop")) return TCL_ERROR;

      for(i = 2; i < argc; i++) {
        if(argv[i][0] == '-') {
          if(!strcmp(argv[i], "-fast")) {
            fast = 1; shift++;
          } else if(!strcmp(argv[i], "-fastundo")) {
            fast = 3; shift++;
          }
        } else {
          break;
        }
      }
      /* remove option (-xxx) arguments and shift remaining */
      if(shift) for(; i < argc; i++) {
        argv[i - shift] = argv[i];
      }
      argc -= shift;


    /*   0       1       2     3    4     5
     * xschem setprop instance R4 value [30k]  */
      if(argc > 2 && !strcmp(argv[2], "instance")) {
        int inst;

        if(argc < 4) {
          Tcl_SetResult(interp, "xschem setprop instance needs 1 or more additional arguments", TCL_STATIC);
          return TCL_ERROR;
        }
        if((inst = get_instance(argv[3])) < 0 ) {
          Tcl_SetResult(interp, "xschem setprop: instance not found", TCL_STATIC);
          return TCL_ERROR;
        } else {
          char *translated_sym = NULL;
          int sym_number = -1;
          char *subst = NULL, *old_name = NULL;;
          char *old_lab = NULL; /* pin name before the edit (pin-rename propagation) */
          char *old_prop = NULL, *new_prop = NULL; /* before/after, for devlim_clamp */
          char *why = NULL;

          /* issue 2062: a value the limits would not take (a count typed with a stray brace
           * or as a word: they put it back to what the token held) is not taken, and the
           * command says so by raising the sentence: it answered the instance's name as if it
           * had set it. Asked before the undo step and the write, so the sheet, its modified
           * mark and the undo list are as they were. A value that is taken, or a number that
           * is corrected, is answered with the instance's name as before. */
          if(argc > 5 && strcmp(argv[4], "allprops") &&
             devlim_not_taken(inst, argv[4], argv[5], &why)) {
            Tcl_SetResult(interp, why, TCL_VOLATILE);
            my_free(_ALLOC_ID_, &why);
            return TCL_ERROR;
          }
          /* copied before the property write: get_tok_value's buffer is rotating
           * (doc/claude/specs/pin_rename_propagation.md) */
          my_strdup2(_ALLOC_ID_, &old_lab, get_tok_value(xctx->inst[inst].prop_ptr, "lab", 0));
          my_strdup2(_ALLOC_ID_, &old_prop, xctx->inst[inst].prop_ptr);

          if(!fast) {
            symbol_bbox(inst, &xctx->inst[inst].x1, &xctx->inst[inst].y1, &xctx->inst[inst].x2, &xctx->inst[inst].y2);
            xctx->push_undo();
          }
          xctx->prep_hash_inst=0;
          xctx->prep_net_structs=0;
          xctx->prep_hi_structs=0;
          if(argc > 4 && !strcmp(argv[4], "name")) {
            if(fast == 0) {
              hash_names(-1, XINSERT);
            }
            my_strdup2(_ALLOC_ID_, &old_name, xctx->inst[inst].instname);
          }
          if(argc > 5) {
            if(!strcmp(argv[4], "allprops")) {
              hash_names(-1, XINSERT);
              my_strdup2(_ALLOC_ID_, &subst, argv[5]);
            } else {
              my_strdup2(_ALLOC_ID_, &subst, subst_token(xctx->inst[inst].prop_ptr, argv[4], argv[5]));
            }
          } else if(argc > 4) {/* assume argc == 5 , delete attribute */
            my_strdup2(_ALLOC_ID_, &subst, subst_token(xctx->inst[inst].prop_ptr, argv[4], NULL));
          } else if(argc > 3) {
            /* clear all instance prop_str */
            my_free(_ALLOC_ID_, &subst);

          }
          hash_names(inst, XDELETE);
          new_prop_string(inst, subst, tclgetboolvar("disable_unique_names"));
          /* Device geometry limits: a W/L this edit took past the PDK's limit is
           * corrected with a CIW warning, as an edit in the property form is
           * (devlim_clamp, editprop.c), and in the same undo step as the edit. */
          my_strdup2(_ALLOC_ID_, &new_prop, xctx->inst[inst].prop_ptr);
          devlim_clamp(inst, new_prop, old_prop);
          my_free(_ALLOC_ID_, &new_prop);
          my_free(_ALLOC_ID_, &old_prop);
          if(old_name) {
            update_attached_floaters(old_name, inst, 0);
          }
          my_strdup2(_ALLOC_ID_, &translated_sym, translate(inst, xctx->inst[inst].name));
          sym_number=match_symbol(translated_sym);

          if(sym_number > 0) {
            delete_inst_node(inst);
            xctx->inst[inst].ptr=sym_number;
          }
          if(subst) my_free(_ALLOC_ID_, &subst);
          if(old_name) my_free(_ALLOC_ID_, &old_name);
          set_inst_flags(&xctx->inst[inst]);
          hash_names(inst, XINSERT);
          /* Renaming an interface pin drags its net labels along, in the undo slot
           * pushed above (doc/claude/specs/pin_rename_propagation.md).
           *
           * Not under -fast (fast==1): that form pushes no undo and skips draw(),
           * and its callers loop over a whole selection themselves --
           * utils/bus_resize.tcl issues one -fast setprop per selected pin AND
           * label under a single outer undo, so propagating would double-edit
           * exactly the objects the loop is about to edit. -fastundo (fast==3)
           * and the plain form both push undo and both propagate. */
          if(fast != 1) propagate_pin_rename(inst, old_lab);
          my_free(_ALLOC_ID_, &old_lab);
          set_modify(1); /* set modified state */
          if(!fast) {
            /* new symbol bbox after prop changes (may change due to text length) */
            symbol_bbox(inst, &xctx->inst[inst].x1, &xctx->inst[inst].y1, &xctx->inst[inst].x2, &xctx->inst[inst].y2);
            draw();
          }
          my_free(_ALLOC_ID_, &translated_sym);
          Tcl_SetResult(interp, xctx->inst[inst].instname , TCL_VOLATILE);
        }
      } else if(argc > 2 && !strcmp(argv[2], "symbol")) {
      /*  0       1       2      3    4     5
       * xschem setprop symbol name token [value] */

        int i;
        xSymbol *sym;
        if(argc < 4) {
          Tcl_SetResult(interp, "xschem setprop symbol needs 1 or 2 or 3 additional arguments", TCL_STATIC);
          return TCL_ERROR;
        }
        i = get_symbol(argv[3]);
        if(i == -1) {
          Tcl_SetResult(interp, "Symbol not found", TCL_STATIC);
          return TCL_ERROR;
        }
        sym = &xctx->sym[i];
        if(argc > 5)
          my_strdup2(_ALLOC_ID_, &sym->prop_ptr, subst_token(sym->prop_ptr, argv[4], argv[5]));
        else
          my_strdup2(_ALLOC_ID_, &sym->prop_ptr, subst_token(sym->prop_ptr, argv[4], NULL)); /* delete attr */

      } else if(argc > 5 && !strcmp(argv[2], "rect")) {
      /*  0       1      2   3 4   5    6
       * xschem setprop rect c n token [value] */
        int change_done = 0;
        xRect *r;
        int c = atoi(argv[3]);
        int n = atoi(argv[4]);
        if(!(c>=0 && c < cadlayers && n >=0 && n < xctx->rects[c]) ) {
          Tcl_SetResult(interp, "xschem setprop rect: wrong layer or rect number", TCL_STATIC);
          return TCL_ERROR;
        }
        r = &xctx->rect[c][n];
        if(!fast) {
          bbox(START,0.0,0.0,0.0,0.0);
        }
        if(argc > 5 && c == 2 && !strcmp(argv[5], "fullxzoom")) {
          Graph_ctx *gr = &xctx->graph_struct;
          int dataset;
          setup_graph_data(n, 0, gr);
          if(xctx->raw && gr->dataset >= 0 && gr->dataset < xctx->raw->datasets) dataset = gr->dataset;
          else dataset = -1;
          graph_fullxzoom(n, gr, dataset);
        }
        if(argc > 5 && c == 2 && !strcmp(argv[5], "fullyzoom")) {
          xRect *r = &xctx->rect[c][n];
          Graph_ctx *gr = &xctx->graph_struct;
          int dataset;
          setup_graph_data(n, 0, gr);
          if(xctx->raw && gr->dataset >= 0 && gr->dataset < xctx->raw->datasets) dataset = gr->dataset;
          else dataset = -1;
          graph_fullyzoom(r, gr, dataset);
        }
        else if(argc > 6 && !strcmp(argv[5], "allprops")) {
          /* 0063 atom 10: replace the WHOLE prop string (property-dialog replay form).
           * Recompute the cached derived fields (dash/ellipse/fill/bus) from the new
           * prop exactly as edit_rect_property() does -- the shared tail below only
           * recomputes .fill when the edited token WAS "fill", which allprops is not,
           * so a whole-prop replace would otherwise leave them stale for rendering. */
          if(strcmp(argv[6], r->prop_ptr ? r->prop_ptr : "")) {
            const char *a;
            change_done = 1;
            if(fast == 3 || fast == 0) xctx->push_undo();
            my_strdup2(_ALLOC_ID_, &r->prop_ptr, argv[6]);
            a = get_tok_value(r->prop_ptr, "dash", 0);
            r->dash = strcmp(a, "") ? (short)(atoi(a) >= 0 ? atoi(a) : 0) : 0;
            a = get_tok_value(r->prop_ptr, "ellipse", 0);
            if(strcmp(a, "")) {
              int ea, eb;
              if(sscanf(a, "%d%*[ ,]%d", &ea, &eb) != 2) { ea = 0; eb = 360; }
              r->ellipse_a = ea; r->ellipse_b = eb;
            } else { r->ellipse_a = -1; r->ellipse_b = -1; }
            a = get_tok_value(r->prop_ptr, "fill", 0);
            if(!strcmp(a, "full")) r->fill = 2;
            else if(!strboolcmp(a, "false")) r->fill = 0;
            else r->fill = 1;
            r->bus = get_attr_val(get_tok_value(r->prop_ptr, "bus", 0));
          }
        }
        else if(argc > 6) {
          /* verify if there is some difference */
          if(strcmp(argv[6], get_tok_value(r->prop_ptr, argv[5], 0))) {
            change_done = 1;
            if(fast == 3 || fast == 0) xctx->push_undo();
            my_strdup2(_ALLOC_ID_, &r->prop_ptr, subst_token(r->prop_ptr, argv[5], argv[6]));
          }
        } else {
          get_tok_value(r->prop_ptr, argv[5], 0);
          if(xctx->tok_size) {
            change_done = 1;
            if(fast == 3 || fast == 0) xctx->push_undo();
            my_strdup2(_ALLOC_ID_, &r->prop_ptr, subst_token(r->prop_ptr, argv[5], NULL)); /* delete attr */
          }
        }
        if(change_done) set_modify(1);
        set_rect_flags(r); /* set cached .flags bitmask from attributes */
        if(argc > 5 && !strcmp(argv[5], "fill")) {
          const char *attr = get_tok_value(r->prop_ptr,"fill", 0);
          if(!strcmp(attr, "full")) xctx->rect[c][n].fill = 2;
          else if(!strboolcmp(attr, "false")) xctx->rect[c][n].fill = 0;
          else xctx->rect[c][n].fill = 1;
        }
        set_rect_extraptr(0, &xctx->rect[c][n]);
        if(!fast) {
          bbox(ADD, r->x1, r->y1, r->x2, r->y2);
          /* redraw rect with new props */
          bbox(SET,0.0,0.0,0.0,0.0);
          draw();
          bbox(END,0.0,0.0,0.0,0.0);
        }
        Tcl_ResetResult(interp);
      } else if(argc > 4 && !strcmp(argv[2], "wire")) {
      /*  0       1      2   3   4     5
       * xschem setprop wire n token [value] */
        double bus, oldbus, width, ov, y1, y2;
        int change_done = 0;
        xWire *w;
        int n = atoi(argv[3]);
        if(!(n >=0 && n < xctx->wires) ) {
          Tcl_SetResult(interp, "xschem setprop wire: wrong wire number", TCL_STATIC);
          return TCL_ERROR;
        }
        w = &xctx->wire[n];
        oldbus = w->bus;
        if(!fast) {
          bbox(START,0.0,0.0,0.0,0.0);
        }
        if(argc > 5) {
          if(!strcmp(argv[4], "allprops")) {
            /* 0063 atom 10: replace the WHOLE prop string (the property-dialog
             * replay form). The wire-property dialog commits a full prop string
             * per selected wire, so editprop.c logs `setprop wire n allprops {..}`. */
            if(strcmp(argv[5], w->prop_ptr ? w->prop_ptr : "")) {
              change_done = 1;
              if(fast == 3 || fast == 0) xctx->push_undo();
              my_strdup2(_ALLOC_ID_, &w->prop_ptr, argv[5]);
            }
          } else
          /* verify if there is some difference */
          if(strcmp(argv[5], get_tok_value(w->prop_ptr, argv[4], 0))) {
            change_done = 1;
            if(fast == 3 || fast == 0) xctx->push_undo();
            my_strdup2(_ALLOC_ID_, &w->prop_ptr, subst_token(w->prop_ptr, argv[4], argv[5]));
          }
        } else {
          get_tok_value(w->prop_ptr, argv[4], 0);
          if(xctx->tok_size) {
            change_done = 1;
            if(fast == 3 || fast == 0) xctx->push_undo();
            my_strdup2(_ALLOC_ID_, &w->prop_ptr, subst_token(w->prop_ptr, argv[4], NULL)); /* delete attr */
          }
        }
        if(change_done) set_modify(1);
        w->bus = bus = get_attr_val(get_tok_value(w->prop_ptr,"bus", 0));
        set_wire_flags(w); /* set cached .flags bitmask from attributes */


        if(!fast) {
          if(bus > 0.0) width = XLINEWIDTH(bus) / 2.0;
          else width = INT_BUS_WIDTH(xctx->lw) / 2.0;
          if(oldbus / 2.0 > width) width = XLINEWIDTH(oldbus) / 2.0;
    
          ov = width > xctx->cadhalfdotsize ? width : xctx->cadhalfdotsize;
          if(w->y1 < w->y2) { y1 = w->y1 - ov; y2 = w->y2 + ov; }
          else { y1 = w->y1 + ov; y2 = w->y2 - ov; }
          bbox(ADD, w->x1 - ov, y1 , w->x2 + ov , y2 );
          /* redraw rect with new props */
          bbox(SET,0.0,0.0,0.0,0.0);
          draw();
          bbox(END,0.0,0.0,0.0,0.0);
        }
        Tcl_ResetResult(interp);
      } else if(argc > 3 && !strcmp(argv[2], "text")) {
      /*  0       1      2   3   4      5      6
       * xschem setprop text n [token] value [fast|fastundo]
       * if "txt_ptr" is given as token replace the text txt_ptr ("the text") */
        int change_done = 0;
        int tmp;
        double xx1, xx2, yy1, yy2, dtmp;
        xText *t;
        int n = atoi(argv[3]);
        if(!(n >=0 && n < xctx->texts) ) {
          Tcl_SetResult(interp, "xschem setprop text: wrong text number", TCL_STATIC);
          return TCL_ERROR;
        }
        t = &xctx->text[n];

        if(!fast) {
          bbox(START,0.0,0.0,0.0,0.0);
          /* A selected text under the styled overlay (selection_style not classic, move.c) is
           * painted past the text_bbox() this redraw is limited to: the own style's band reaches
           * outside it. Record its footprint as it is now as overlay damage, so the repair at the
           * end of draw() also wipes the old look outside that rect; the new footprint is marked
           * the same way once the change is made (below), since brightbox's box and halo's band
           * reach past the new text_bbox() too (tests/headless/test_selection_look_pixels.tcl,
           * rows r24/r25 at box width 9). */
          if(t->sel == SELECTED && sel_style_eff() != SEL_STYLE_CLASSIC) sel_mark_object(xTEXT, n, TEXTLAYER);
        }
        if(argc > 5) {
         char *estr = NULL;
         if(!fast) {
            estr = my_expand(get_text_floater(n), tclgetintvar("tabstop"));
            text_bbox(estr, t->xscale,
                  t->yscale, t->rot, t->flip, t->hcenter,
                  t->vcenter, t->x0, t->y0,
                  &xx1,&yy1,&xx2,&yy2, &tmp, &dtmp);
            my_free(_ALLOC_ID_, &estr);
            bbox(ADD, xx1, yy1, xx2, yy2);
          }
          /* verify if there is some difference */
          if(!strcmp(argv[4], "txt_ptr")) {
            if(strcmp(argv[5], t->txt_ptr)) {
              change_done = 1;
              if(fast == 3 || fast == 0) xctx->push_undo();
              my_strdup2(_ALLOC_ID_, &t->txt_ptr, argv[5]);
            }
          } else if(!strcmp(argv[4], "size")) {
            /* pseudo-token: set display size. One value -> xscale=yscale (legacy);
             * an optional second value (0063 atom 10) sets vscale independently, so
             * the text-property dialog's independent hsize/vsize round-trips. */
            double vh = atof(argv[5]);
            double vv = (argc > 6) ? atof(argv[6]) : vh;
            if(vh != t->xscale || vv != t->yscale) {
              change_done = 1;
              if(fast == 3 || fast == 0) xctx->push_undo();
              t->xscale = vh; t->yscale = vv;
            }
          } else if(!strcmp(argv[4], "allprops")) {
            /* 0063 atom 10: replace the WHOLE attribute prop string (text's txt_ptr
             * and size are separate facets, logged as their own setprop lines). */
            if(strcmp(argv[5], t->prop_ptr ? t->prop_ptr : "")) {
              change_done = 1;
              if(fast == 3 || fast == 0) xctx->push_undo();
              my_strdup2(_ALLOC_ID_, &t->prop_ptr, argv[5]);
            }
          } else if(strcmp(argv[5], get_tok_value(t->prop_ptr, argv[4], 0))) {
            change_done = 1;
            if(fast == 3 || fast == 0) xctx->push_undo();
            my_strdup2(_ALLOC_ID_, &t->prop_ptr, subst_token(t->prop_ptr, argv[4], argv[5]));
          }
        } else if(argc > 4) {
          get_tok_value(t->prop_ptr, argv[4], 0);
          if(xctx->tok_size) {
            change_done = 1;
            if(fast == 3 || fast == 0) xctx->push_undo();
            my_strdup2(_ALLOC_ID_, &t->prop_ptr, subst_token(t->prop_ptr, argv[4], NULL)); /* delete attr */
          }
        }
        if(change_done) {
          char *estr = NULL;
          set_modify(1);
          set_text_flags(t);
          estr = my_expand(get_text_floater(n), tclgetintvar("tabstop"));
          text_bbox(estr, t->xscale,
                  t->yscale, t->rot, t->flip, t->hcenter,
                  t->vcenter, t->x0, t->y0,
                  &xx1,&yy1,&xx2,&yy2, &tmp, &dtmp);
          my_free(_ALLOC_ID_, &estr);
          if(!fast) bbox(ADD, xx1, yy1, xx2, yy2);
          if(!fast && t->sel == SELECTED && sel_style_eff() != SEL_STYLE_CLASSIC)
            sel_mark_object(xTEXT, n, TEXTLAYER);
        }
        if(!fast) {
          /* redraw rect with new props */
          bbox(SET,0.0,0.0,0.0,0.0);
          if(change_done) draw();
          bbox(END,0.0,0.0,0.0,0.0);
        }
        Tcl_ResetResult(interp);
      }
      /* line / arc / polygon: these had NO setprop case at all (audit 0063 gap),
       * so the property-edit dialogs could not be replayed. Add token + `allprops`
       * (whole-prop) forms mirroring the rect/wire arms, then recompute the cached
       * derived fields (bus/dash/fill) from the attributes exactly as the
       * edit_{line,arc,polygon}_property() commit paths do, so a replayed edit
       * renders identically. A full draw() (not a partial bbox) keeps these arms
       * simple and always correct.  0063 atom 10.
       *  0       1      2    3 4   5      6
       * xschem setprop line c n token|allprops [value] */
      else if(argc > 5 && !strcmp(argv[2], "line")) {
        int change_done = 0;
        xLine *l;
        const char *dash;
        int c = atoi(argv[3]);
        int n = atoi(argv[4]);
        if(!(c >= 0 && c < cadlayers && n >= 0 && n < xctx->lines[c])) {
          Tcl_SetResult(interp, "xschem setprop line: wrong layer or line number", TCL_STATIC);
          return TCL_ERROR;
        }
        l = &xctx->line[c][n];
        if(argc > 6 && !strcmp(argv[5], "allprops")) {
          if(strcmp(argv[6], l->prop_ptr ? l->prop_ptr : "")) {
            change_done = 1;
            if(fast == 3 || fast == 0) xctx->push_undo();
            my_strdup2(_ALLOC_ID_, &l->prop_ptr, argv[6]);
          }
        } else if(argc > 6) {
          if(strcmp(argv[6], get_tok_value(l->prop_ptr, argv[5], 0))) {
            change_done = 1;
            if(fast == 3 || fast == 0) xctx->push_undo();
            my_strdup2(_ALLOC_ID_, &l->prop_ptr, subst_token(l->prop_ptr, argv[5], argv[6]));
          }
        } else {
          get_tok_value(l->prop_ptr, argv[5], 0);
          if(xctx->tok_size) {
            change_done = 1;
            if(fast == 3 || fast == 0) xctx->push_undo();
            my_strdup2(_ALLOC_ID_, &l->prop_ptr, subst_token(l->prop_ptr, argv[5], NULL)); /* delete attr */
          }
        }
        if(change_done) set_modify(1);
        l->bus = get_attr_val(get_tok_value(l->prop_ptr, "bus", 0));
        dash = get_tok_value(l->prop_ptr, "dash", 0);
        l->dash = strcmp(dash, "") ? (short)(atoi(dash) >= 0 ? atoi(dash) : 0) : 0;
        if(!fast && change_done) draw();
        Tcl_ResetResult(interp);
      }
      /*  0       1      2    3 4   5      6
       * xschem setprop arc c n token|allprops [value] */
      else if(argc > 5 && !strcmp(argv[2], "arc")) {
        int change_done = 0;
        xArc *a;
        const char *attr;
        int c = atoi(argv[3]);
        int n = atoi(argv[4]);
        if(!(c >= 0 && c < cadlayers && n >= 0 && n < xctx->arcs[c])) {
          Tcl_SetResult(interp, "xschem setprop arc: wrong layer or arc number", TCL_STATIC);
          return TCL_ERROR;
        }
        a = &xctx->arc[c][n];
        if(argc > 6 && !strcmp(argv[5], "allprops")) {
          if(strcmp(argv[6], a->prop_ptr ? a->prop_ptr : "")) {
            change_done = 1;
            if(fast == 3 || fast == 0) xctx->push_undo();
            my_strdup2(_ALLOC_ID_, &a->prop_ptr, argv[6]);
          }
        } else if(argc > 6) {
          if(strcmp(argv[6], get_tok_value(a->prop_ptr, argv[5], 0))) {
            change_done = 1;
            if(fast == 3 || fast == 0) xctx->push_undo();
            my_strdup2(_ALLOC_ID_, &a->prop_ptr, subst_token(a->prop_ptr, argv[5], argv[6]));
          }
        } else {
          get_tok_value(a->prop_ptr, argv[5], 0);
          if(xctx->tok_size) {
            change_done = 1;
            if(fast == 3 || fast == 0) xctx->push_undo();
            my_strdup2(_ALLOC_ID_, &a->prop_ptr, subst_token(a->prop_ptr, argv[5], NULL)); /* delete attr */
          }
        }
        if(change_done) set_modify(1);
        attr = get_tok_value(a->prop_ptr, "fill", 0);
        if(!strcmp(attr, "full")) a->fill = 2;
        else if(!strboolcmp(attr, "true")) a->fill = 1;
        else a->fill = 0;
        attr = get_tok_value(a->prop_ptr, "dash", 0);
        a->dash = strcmp(attr, "") ? (short)(atoi(attr) >= 0 ? atoi(attr) : 0) : 0;
        a->bus = get_attr_val(get_tok_value(a->prop_ptr, "bus", 0));
        if(!fast && change_done) draw();
        Tcl_ResetResult(interp);
      }
      /*  0       1      2       3 4   5      6
       * xschem setprop poly c n token|allprops [value] */
      else if(argc > 5 && !strcmp(argv[2], "poly")) {
        int change_done = 0;
        xPoly *p;
        const char *attr;
        int c = atoi(argv[3]);
        int n = atoi(argv[4]);
        if(!(c >= 0 && c < cadlayers && n >= 0 && n < xctx->polygons[c])) {
          Tcl_SetResult(interp, "xschem setprop poly: wrong layer or polygon number", TCL_STATIC);
          return TCL_ERROR;
        }
        p = &xctx->poly[c][n];
        if(argc > 6 && !strcmp(argv[5], "allprops")) {
          if(strcmp(argv[6], p->prop_ptr ? p->prop_ptr : "")) {
            change_done = 1;
            if(fast == 3 || fast == 0) xctx->push_undo();
            my_strdup2(_ALLOC_ID_, &p->prop_ptr, argv[6]);
          }
        } else if(argc > 6) {
          if(strcmp(argv[6], get_tok_value(p->prop_ptr, argv[5], 0))) {
            change_done = 1;
            if(fast == 3 || fast == 0) xctx->push_undo();
            my_strdup2(_ALLOC_ID_, &p->prop_ptr, subst_token(p->prop_ptr, argv[5], argv[6]));
          }
        } else {
          get_tok_value(p->prop_ptr, argv[5], 0);
          if(xctx->tok_size) {
            change_done = 1;
            if(fast == 3 || fast == 0) xctx->push_undo();
            my_strdup2(_ALLOC_ID_, &p->prop_ptr, subst_token(p->prop_ptr, argv[5], NULL)); /* delete attr */
          }
        }
        if(change_done) set_modify(1);
        attr = get_tok_value(p->prop_ptr, "fill", 0);
        if(!strcmp(attr, "full")) p->fill = 2;
        else if(!strboolcmp(attr, "true")) p->fill = 1;
        else p->fill = 0;
        attr = get_tok_value(p->prop_ptr, "dash", 0);
        p->dash = strcmp(attr, "") ? (short)(atoi(attr) >= 0 ? atoi(attr) : 0) : 0;
        p->bus = get_attr_val(get_tok_value(p->prop_ptr, "bus", 0));
        if(!fast && change_done) draw();
        Tcl_ResetResult(interp);
      }
      /* self-log at core, narrowly: only an *instance* property edit that pushed
       * undo. Two axes, both needed:
       *   - subtype == "instance": `setprop rect ...` is graph machinery
       *     (create_graph.tcl, the graph-properties dialog) issued with layer/rect
       *     indices that would not match on replay -- logging it both floods the
       *     transcript and produces non-replayable lines; text/wire props reach the
       *     log via their own dialogs. So only instance edits are recorded here.
       *   - fast != 1: `-fast` (fast==1) skips push_undo -- it is pure machinery
       *     (op-point backannotation) -- so it is excluded; `-fastundo` (fast==3)
       *     and the plain form (fast==0) DO push_undo and ARE logged.
       * Property-*dialog* edits take a different path (apply_instance_properties),
       * so this does not double-log them. Tcl_Merge keeps braces/spaces faithful.
       *
       * 0063 atom 10: the wire/rect/text/line/arc/polygon `allprops` arms above
       * are the REPLAY form of a property-dialog commit -- editprop.c emits the
       * `setprop <shape> ... allprops {..}` line itself, so these arms must NOT
       * self-log (the gate below already excludes every non-instance subtype; a
       * log here would re-log each replayed shape edit -- the coordinate-form-
       * bypass invariant). Keep the gate instance-only. */
      if(fast != 1 && argc > 2 && !strcmp(argv[2], "instance"))
        log_action_argv(argc, (const char *const *)argv);
    }
    /* show_unconnected_pins
     *   Add a "lab_show.sym" to all instance pins that are not connected to anything.
     *   Refactor B atom 15: routes through the perform_action boundary. The readonly
     *   gate (NEW -- the branch never had one, a correctness fix; the old branch let
     *   show_unconnected_pins place labels on a read-only cell) + the effect
     *   (show_unconnected_pins, run_core) + the ONE `xschem show_unconnected_pins`
     *   log site (core_log_action's DEFAULT bare `xschem %s` form) all live in
     *   perform_action. The hilight menu / command palette invoke `xschem
     *   show_unconnected_pins` verbatim -> this branch -> the boundary, with no
     *   separate routing. The `!xctx` guard + the Tcl_ResetResult are DROPPED (the
     *   boundary owns both -- Tcl_ResetResult on the success path only, atom 13). */
    else if(!strcmp(argv[1], "show_unconnected_pins") )
      return perform_action("show_unconnected_pins", argc, argv);
    /* simulate [callback]
     *   Run a simulation (start simulator configured as default in
     *   Tools -> Configure simulators and tools)
     *   If 'callback' procedure name is given execute the procedure when simulation
     *   is finished. all execute(..., id) data is available (id = execute(id) )
     *   A callback prodedure is useful if simulation is launched in background mode
     *   ( set sim(spice,1,fg) 0 ) */
    else if(!strcmp(argv[1], "simulate") )
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(set_netlist_dir(0, NULL) ) {
        if(argc > 2) tclvareval("simulate ", argv[2], NULL);
        else tcleval("simulate");
      }
      Tcl_ResetResult(interp);
    }

    /* scroll up|down|left|right
     *   Scroll the viewport one full step in the given direction (the
     *   arrow-key action; half-step wheel panning is `xschem pan`). */
    else if(!strcmp(argv[1], "scroll"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 3 || !view_scroll_dir(argv[2])) {
        Tcl_SetResult(interp, "xschem scroll: expected up|down|left|right", TCL_STATIC);
        return TCL_ERROR;
      }
      Tcl_ResetResult(interp);
    }

    /* snap half|double
     *   Halve or double the mouse snap factor (relative, like the bound keys;
     *   absolute setting stays `xschem set cadsnap <value>`). */
    else if(!strcmp(argv[1], "snap"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2 && !strcmp(argv[2], "half"))        view_snap_change(0);
      else if(argc > 2 && !strcmp(argv[2], "double")) view_snap_change(1);
      else {
        Tcl_SetResult(interp, "xschem snap: expected half|double", TCL_STATIC);
        return TCL_ERROR;
      }
      Tcl_ResetResult(interp);
    }

    /* snap_wire
     *   Start a GUI start snapped wire placement (click to start a
     *   wire to closest pin/net endpoint) */
    else if(!strcmp(argv[1], "snap_wire"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      leave_shape_draw_for("Snap wire");   /* issue 0269 -- phase 3, the SHAPE twin: see leave_shape_draw_for() (callback.c) */
      leave_other_draw_for("Snap wire", 1);   /* issue 2115: a line begun is given up */
      if(!leave_placement_for("Snap wire")) return TCL_OK;  /* issue 0243 F2 */
      if(!leave_merge_for("Snap wire")) return TCL_OK;      /* issue 0265 -- phase 4 */
      xctx->ui_state |= MENUSTART;
      xctx->ui_state2 = MENUSTARTSNAPWIRE;
    }

    /* statusmsg [-hold [-polite] [-win win_path]] [text]
     *   Write 'text' (default: a blank) to the wide status bar field, exactly as an internal
     *   command message does. A script asking for the field is deliberate news, so this RELEASES
     *   any hold a gate/prompt message has on it (issue 0248) instead of being dropped by it --
     *   which is also what makes the hold testable: it is how a test resets the field between
     *   checks (tests/headless/test_placement_wire_gate.tcl section H). No-op on the screen when
     *   !has_x; the hold flag is maintained either way.
     *   -hold: write it as a line the user must be able to READ (statusmsg_hold()), so the
     *   next selection/coordinate readout cannot eat it. Tcl-side refusals that mirror a C-side
     *   one need the same discipline -- open_sub_schematic's descend refusals (issue 0256) are
     *   the first caller. */
    else if(!strcmp(argv[1], "statusmsg"))
    {
      int hold = 0, ti = 2;
      /* issue 2011: statusmsg -hold [-polite] [-win <win_path>] text
       *   -win: the line goes to the status line of THAT window or tab (a path of `xschem
       *   windows`), whichever window the editor is on: its own record (`xschem get
       *   statusmsg` there), its own hold, and its label when the window shows it. The end
       *   of a simulation says its line in the design's window, and the editor is on the
       *   Waveforms window then. A TAB THAT IS NOT IN VIEW gets the record and the hold
       *   alone: the main window's one label belongs to the tab in view and is not touched;
       *   the line is painted when that tab comes in front (statusmsg_owed_show()).
       *   -polite: a line this window still holds (said in the last seconds, not released)
       *   that reads otherwise is left standing, and nothing is written; nor is anything
       *   written while something is in hand in that window (a move, a copy, a wire or a
       *   shape being drawn, a symbol or a text being placed, a selection box, a verb that
       *   waits for its object): the status line is that gesture's readout and prompt.
       *   With either, the answer is 1 when the line was written, 0 when not (no such window,
       *   or a held line of other words); without them the answer is empty, as before. */
      int polite = 0, said = 1, asked = 0, inview = 1, slot = -1;
      Xschem_ctx *here = xctx;
      const char *text;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2 && !strcmp(argv[2], "-hold")) { hold = 1; ti = 3; }
      if(hold && argc > ti && !strcmp(argv[ti], "-polite")) { polite = 1; asked = 1; ++ti; }
      if(hold && argc > ti + 1 && !strcmp(argv[ti], "-win")) {
        int i;
        Xschem_ctx *there = NULL;
        for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
          const char *wp = NULL;
          Xschem_ctx *ctx = get_window_ctx(i, &wp);
          if(ctx && wp && !strcmp(wp, argv[ti + 1])) { there = ctx; break; }
        }
        asked = 1;
        if(there) {
          xctx = there; /* statusmsg() and the hold read and write xctx alone */
          slot = i;
          inview = statusmsg_in_view(there, argv[ti + 1]);
        } else said = 0;
        ti += 2;
      }
      text = argc > ti ? argv[ti] : " ";
      if(said && polite && statusmsg_held() &&
         strncmp(xctx->statusmsg_text, text, S(xctx->statusmsg_text) - 1)) said = 0;
      if(said && polite && (xctx->ui_state & ~SELECTION)) said = 0; /* something in hand */
      if(said && !inview) {
        /* a tab that is not in view: its record and its hold, owed to it; no label */
        my_strncpy(xctx->statusmsg_text, text, S(xctx->statusmsg_text));
        xctx->statusmsg_hold_ms = net_hilight_now_ms() + STATUSMSG_HOLD_MS;
        statusmsg_owe(slot, xctx, text);
      } else if(said && hold) {
        statusmsg_hold((char *)text, 1);
      } else if(said) {
        statusmsg_hold_clear();
        statusmsg((char *)text, 1);
      }
      xctx = here;
      if(asked) Tcl_SetResult(interp, said ? "1" : "0", TCL_STATIC);
      else Tcl_ResetResult(interp);
    }

    /* str_replace str rep with [escape] [count]
     *   replace 'rep' with 'with' in string 'str'
     *   if rep not preceeded by an 'escape' character */
    else if(!strcmp(argv[1], "str_replace"))
    {
      int escape = 0, count = -1;
      if(argc > 5) escape = argv[5][0];
      if(argc > 6) count = atoi(argv[6]);
      if(argc > 4) {
        Tcl_AppendResult(interp, str_replace(argv[2], argv[3], argv[4], escape, count), NULL);
      } else {
        Tcl_SetResult(interp, "Missing arguments", TCL_STATIC);
        return TCL_ERROR;
      }
    }

    /* subst_tok str tok newval
     *   Return string 'str' with 'tok' attribute value replaced with 'newval' */
    else if(!strcmp(argv[1], "subst_tok"))
    {
      char *s=NULL;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 5) {Tcl_SetResult(interp, "Missing arguments", TCL_STATIC);return TCL_ERROR;}
      my_strdup(_ALLOC_ID_, &s, subst_token(argv[2], argv[3], strcmp(argv[4], "<NULL>") ? argv[4] : NULL));
      Tcl_SetResult(interp, s, TCL_VOLATILE);
      my_free(_ALLOC_ID_, &s);
    }
    /* symbol_base_name n
     *   Return the base_name field of a symbol with name or number `n`
     *   Normally this is empty. It is set for overloaded symbols, that is symbols
     *   derived from the base symbol due to instance based implementation selection
     *   (the instance `schematic` attribute) */
    else if(!strcmp(argv[1], "symbol_base_name"))
    {
      int i = -1, found = 0;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2 && argv[2][0]) {
        i = get_symbol(argv[2]);
        if(i >=0) {
          found = 1;
        }
      }
      if(found) {
        Tcl_AppendResult(interp, xctx->sym[i].base_name, NULL);
      } else {
        Tcl_SetResult(interp, "Missing arguments or symbol not found", TCL_STATIC);
        return TCL_ERROR;
      }
    }


    /* symbol_in_new_window [new_process]
     *   When a symbol is selected edit it in a new tab/window if not already open.
     *   If nothing selected open another window of the second schematic (issues a warning).
     *   if 'new_process' is given start a new xschem process
     *   Returns what happened (issue 0258): 0 nothing done, 1 opened, 2 switched to the
     *   tab/window that already holds it, 3 refused and said why (new_process on an
     *   already-open symbol; every place for a window or tab taken: issue 2000).
     *   It used to be Tcl_ResetResult() over a void function, so a caller could not tell a
     *   switch from a silent no-op. */
    else if(!strcmp(argv[1], "symbol_in_new_window"))
    {
      int new_process = 0;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2 && !strcmp(argv[2], "new_process")) new_process = 1;
      Tcl_SetResult(interp, my_itoa(symbol_in_new_window(new_process)), TCL_VOLATILE);
    }

    /* swap_cursors
     *   swap cursor A (1)  and cursor B (2) positions.
     */
    else if(!strcmp(argv[1], "swap_cursors"))
    {
      xRect *r;
      Graph_ctx *gr;
      double tmp;
      int floaters = there_are_floaters();
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(xctx->rects[GRIDLAYER] > 0) {
        r =  &xctx->rect[GRIDLAYER][0];
        gr = &xctx->graph_struct;
        setup_graph_data(0, 0, gr);
        tmp = xctx->graph_cursor2_x;
        xctx->graph_cursor2_x = xctx->graph_cursor1_x;
        xctx->graph_cursor1_x = tmp;
        if(tclgetboolvar("live_cursor2_backannotate")) {
          if(xctx->graph_flags & 4) {
            backannotate_at_cursor_b_pos(r, gr);
            if(floaters) set_modify(-2); /* update floater caches to reflect actual backannotation */
          }
        }
      }
    }

    /* swap_windows
     *   swap first and second window in window interface (internal command)
     */
    else if(!strcmp(argv[1], "swap_windows"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(!tclgetboolvar("tabbed_interface") && get_window_count()) {
        swap_windows(1);
      }
    }

    /* switch [window_path |schematic_name]
     *   Switch context to indicated window path or schematic name
     *   returns 0 if switch was successfull or 1 in case of errors
     *   if "previous" given as window path switch to previously active tab
     *   (only for tabbed interface)
     *   (no tabs/windows present or no matching win_path / schematic name
     *   found).
     */
    else if(!strcmp(argv[1], "switch"))
    {
      int r = 1; /* error: no switch was done */
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) r = new_schematic("switch", argv[2], NULL, 1);
      Tcl_SetResult(interp, my_itoa(r), TCL_VOLATILE);
    }

    /* symbols [n | 'derived_symbols']
     *   if 'n' given list symbol with name or number 'n', else list all
     *   if 'derived_symbols' is given list also symbols derived from base symbol
     *   due to instance based implementation selection. This option must be used
     *   after a netlist operation with 'keep_symbols' TCL variable set to 1 */
    else if(!strcmp(argv[1], "symbols"))
    {
      int i;
      int derived_symbols = 0;
      int one_symbol = 0;
      char n[100];
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2 && !strcmp(argv[2], "derived_symbols")) derived_symbols = 1;
      else if(argc > 2 && argv[2][0] && isonlydigit(argv[2])) {
        one_symbol = 1;
        i = get_symbol(argv[2]);
        if(i >=0) Tcl_AppendResult(interp,  my_itoa(i), " {", xctx->sym[i].name, "}", NULL);
        else Tcl_SetResult(interp, "", TCL_STATIC);
      }
      if(!one_symbol) {
        for(i=0; i<xctx->symbols; ++i) {
          const char *base_name = xctx->sym[i].base_name;
          if(base_name && !derived_symbols) continue;
          my_snprintf(n , S(n), "%d", i);
          Tcl_AppendResult(interp, "  {", n, " ", "{", xctx->sym[i].name, "}", "}\n", NULL);
        }
      }
    }
    else { *cmd_found = 0;}
  return TCL_OK;
}

/* `xschem t...` commands, moved verbatim from the xschem() dispatcher
 * (dispatcher decomposition batch 3). Sets *cmd_found = 0 when argv[1]
 * matches no command in this group; early returns propagate unchanged. */
static int xschem_cmds_t(Tcl_Interp *interp, int argc, const char *argv[], int *cmd_found)
{
    /* tab_list
     *   list all windows / tabs with window pathname and associated filename */
    if(!strcmp(argv[1], "tab_list"))
    {
      int i;
      Xschem_ctx *ctx;
      const char *wp;
      int found = 0;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
        ctx = get_window_ctx(i, &wp);
        if(ctx) {
          /* guard a NULL schematic name: it would terminate Tcl_AppendResult's variadic list early,
           * dropping the trailing " {...}\n" and corrupting the row (matches the 'windows' branch). */
          const char *nm = ctx->sch[ctx->currsch] ? ctx->sch[ctx->currsch] : "";
          Tcl_AppendResult(interp, wp, " {", nm, "}\n", NULL);
        }
      }
      dbg(1, "tab_list: return %d\n", found);
      return found;
    }

    /* table_read [table_file]
     *   If a simulation raw file is lodaded unload from memory.
     *   else read a tabular file 'table_file'
     *   First line is the header line containing variable names.
     *   data is presented in column format after the header line
     *   First column is sweep (x-axis) variable
     *   Double empty lines start a new dataset
     *   Single empty lines are ignored
     *   Datasets can have different # of lines.
     *   new dataset do not start with a header row.
     *   Lines beginning with '#' are comments and ignored
     *
     *      time    var_a   var_b   var_c
     *   # this is a comment, ignored
     *       0.0     0.0     1.8    0.3
     *     <single empty line: ignored>
     *       0.1     0.0     1.5    0.6
     *       ...     ...     ...    ...
     *     <empty line>
     *     <Second empty line: start new dataset>
     *       0.0     0.0     1.8    0.3
     *       0.1     0.0     1.5    0.6
     *       ...     ...     ...    ...
     */
    else if(!strcmp(argv[1], "table_read"))
    {
      char f[PATH_MAX + 100];
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(sch_waves_loaded() >= 0) {
        extra_rawfile(3, NULL, NULL, -1.0, -1.0);
        /* free_rawfile(&xctx->raw, 1, 0); */
        draw();
      } else if(argc > 2) {
        /* issue 0812: `~/` is expanded in C. This used to be
         * `regsub {^~/} {<path>} {<home>/}` handed to tcleval(), which SPLICES
         * the path into a Tcl script inside a brace group -- a filename containing
         * `}` closed the group and the rest of the name EXECUTED (measured).
         * expand_tilde() (util.c) is the same transformation with nothing to
         * escape from, and it is tilde-ONLY, exactly as the regsub was: a
         * brace-quoted word never did variable substitution either. */
        expand_tilde(argv[2], f, (int)S(f));
        extra_rawfile(3, NULL, NULL, -1.0, -1.0);
        /* free_rawfile(&xctx->raw, 0, 0); */
        /* through the one dispatch (issue 0290): it stamps sim_type "table" on success.
         * The stamp used to hang off the sch_waves_loaded() test below, which is a
         * different question -- it also demands raw->values and a raw->schname matching
         * the current hierarchy. A comments-only table makes table_read() return 1 with
         * values still NULL, so the stamp was skipped and the database entered the
         * registry with a NULL sim_type: listed as <NULL> by `raw info` and skipped by
         * both of extra_rawfile()'s lookup loops, i.e. unreachable by `raw switch`
         * forever. Checks R9/R10 in tests/headless/test_raw_read_dispatch.tcl. */
        read_rawfile_by_type(f, &xctx->raw, "table", 0, -1.0, -1.0);
        if(sch_waves_loaded() >= 0) {
          draw();
        }
      }
      Tcl_ResetResult(interp);
    }

    /* test
     *   Testmode ... */
    else if(1 && !strcmp(argv[1], "test") )
    {
      Iterator_ctx ctx;
      Objectentry *objectptr;
      int type, n, c;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}

      if(argc > 2 && atoi(argv[2]) == 1) {
        hash_objects();
        dbg(0, "n_hash_objects=%d\n", xctx->n_hash_objects);

        for(init_object_iterator(&ctx, -420., -970., 1300., -250.); (objectptr = object_iterator_next(&ctx)) ;) {
          type = objectptr->type;
          n = objectptr->n;
          c = objectptr->c;
          dbg(0, "type=%d, n=%d c=%d\n", type, n, c);
          switch(type) {
            case ELEMENT:
              select_element(n, SELECTED, 1, 1);
              break;
            case WIRE:
              select_wire(n, SELECTED, 1, 1);
              break;
            case xTEXT:
              select_text(n, SELECTED, 1, 1);
              break;
            case xRECT:
              select_box(c, n, SELECTED, 1, 1);
              break;
            case LINE:
              select_line(c, n, SELECTED, 1, 1);
              break;
            case POLYGON:
              select_polygon(c, n, SELECTED, 1, 1);
              break;
            case ARC:
              select_arc(c, n, SELECTED, 1, 1);
              break;
          }
        }
        rebuild_selected_array();
        draw();

        del_object_table();
        Tcl_ResetResult(interp);
      }
      else if(argc > 2 && atoi(argv[2]) == 5) {
        xctx->prep_hash_inst=0;
        hash_instances();
      }
      else if(argc > 2 && atoi(argv[2]) == 4) {
        xctx->prep_hash_object=0;
        hash_objects();
      }
      else if(argc > 2 && atoi(argv[2]) == 6) {
        xctx->prep_hash_wires=0;
        hash_wires();
      }
      else if(argc > 2 && atoi(argv[2]) == 7) {
        auto_set_wire_bus(0, xctx->wires);
      }
      else if(argc > 5 && atoi(argv[2]) == 2) {
        /* example: xschem test 2 .xctrl. LDCP_REF 8 */
        prepare_netlist_structs(0);
        hier_hilight_hash_lookup(argv[4], atoi(argv[5]), argv[3], XINSERT);
        propagate_hilights(1, 0, XINSERT_NOREPLACE);
        Tcl_ResetResult(interp);
      }
      else if(argc > 2 && atoi(argv[2]) == 3) {

        char *s = "aa	bb	cc	dd\n"
                  "eee	fff	ggg	hhh";

        char *t = my_expand(s, 8);

        dbg(0, "%s\n----\n", s);
        Tcl_SetResult(interp, t, TCL_VOLATILE);
        my_free(_ALLOC_ID_, &t);
      }
    }

    /* test_gate_bypass [0|1]
     *   TEST-ONLY seam (issue 0247, phases 1-2 of plan_modal_gesture_exclusion.md). Returns the
     *   current setting; with an argument, sets it. 1 disables ALL FOUR modal-gesture gates
     *   (leave_wire_draw_for / leave_placement_for / leave_merge_for / leave_shape_draw_for) for
     *   this context.
     *   Why it has to exist: those gates now cover EVERY verb that can arm a second modal gesture,
     *   which is the point -- but it also means the CO-ARMED state (a live wire draw plus a
     *   placement or shape draw) can no longer be built from any verb, and abort_operation()'s
     *   co-armed teardown is precisely what tests/headless/test_add_wire_label.tcl G2 and
     *   test_placement_wire_gate.tcl D3 exist to pin. Their constructors have already been rebuilt
     *   twice on doors that were later closed (`add_wire_label -place` + `wire gui`, then
     *   `add_graph`, then `net_label 0`); this seam ends that cycle. A test brackets ONLY its
     *   constructor with it -- every check of a gate itself runs with the gate live, and section H
     *   pins that the default is 0 and that flipping it really does disable a gate, so a suite
     *   that forgot to switch it back cannot pass silently.
     *   Not bound to any key, menu or toolbar item, not logged, and reset by nothing else. */
    else if(!strcmp(argv[1], "test_gate_bypass"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) xctx->gate_bypass = atoi(argv[2]) ? 1 : 0;
      Tcl_SetResult(interp, my_itoa(xctx->gate_bypass), TCL_VOLATILE);
    }

    /* test_shape_click
     *   TEST-ONLY seam (issue 0269, phase 3 of plan_modal_gesture_exclusion.md). Performs, for a
     *   MENU-ARMED shape, exactly what the FIRST CANVAS CLICK does: the matching arm of
     *   check_menu_start_commands() (callback.c) followed by the release-side `ui_state &=
     *   ~MENUSTART` (callback.c). Returns 1 if a menu-armed shape was advanced, 0 otherwise.
     *   Why it has to exist: `xschem arc|circle|zoom_box` only ever arm MENUSTART plus a ui_state2
     *   discriminator -- STARTARC and STARTZOOM are set by the click, and `xschem callback ...`
     *   SEGFAULTS under --nogui, so the post-click half of three of the five shape gestures had no
     *   headless state at all. Without it, abort_shape_draw()'s STARTARC / STARTZOOM paths would be
     *   shipped with no oracle, which is the issue 0246 residue class.
     *   It is a stand-in for the click, NOT a bypass: it runs the same primitives in the same order
     *   and does not touch any gate. Not bound to any key, menu or toolbar item, and not logged. */
    else if(!strcmp(argv[1], "test_shape_click"))
    {
      int done = 0;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(xctx->ui_state & MENUSTART) {
        if(xctx->ui_state2 & MENUSTARTRECT) {
          new_rect(PLACE, xctx->mousex_snap, xctx->mousey_snap); done = 1;
        } else if(xctx->ui_state2 & MENUSTARTPOLYGON) {
          new_polygon(PLACE, xctx->mousex_snap, xctx->mousey_snap); done = 1;
        } else if(xctx->ui_state2 & MENUSTARTARC) {
          new_arc(PLACE, 180., xctx->mousex_snap, xctx->mousey_snap); done = 1;
        } else if(xctx->ui_state2 & MENUSTARTCIRCLE) {
          new_arc(PLACE, 360., xctx->mousex_snap, xctx->mousey_snap); done = 1;
        } else if(xctx->ui_state2 & MENUSTARTZOOM) {
          zoom_rectangle(START); done = 1;
        }
        if(done) xctx->ui_state &= ~MENUSTART;   /* the release, callback.c */
      }
      Tcl_SetResult(interp, my_itoa(done), TCL_VOLATILE);
    }

    /* test_store_pos rect|line|wire|arc|polygon|instance pos at [symbol]
     *   TEST-ONLY seam (issue 1719). Hands 'pos' AS GIVEN, with no check of its own, to the store
     *   factory of that object type: storeobject() for rect, line and wire, store_arc(),
     *   store_poly() (store.c) and place_symbol() (actions.c, which needs the 'symbol' name). The
     *   object is put at coordinate 'at' (x and y alike) so a row can tell which one landed where.
     *   Returns the object count of that array afterwards.
     *   Why it has to exist: `xschem rect|line|wire` now refuse a position outside -1, 0 .. count
     *   before the store is reached (scheduler_insert_pos()), and every other caller in the tree
     *   passes -1, so the store factories' own bound (store_insert_pos(), store.c) could not be
     *   driven from any verb and would ship with no row. A row that wants the DOOR's refusal
     *   calls the door; a row that wants the factory's bound calls this.
     *   No undo is pushed and the sheet is not marked modified. Not bound to any key, menu or
     *   toolbar item, and not logged. */
    else if(!strcmp(argv[1], "test_store_pos"))
    {
      int pos, cnt = -1, c;
      double at;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(scheduler_readonly_reject(interp, "test_store_pos")) return TCL_ERROR;
      if(argc < 5) {
        Tcl_SetResult(interp, "xschem test_store_pos rect|line|wire|arc|polygon|instance pos at "
                              "[symbol]: give the object type, the position and a coordinate",
                      TCL_STATIC);
        return TCL_ERROR;
      }
      pos = atoi(argv[3]);
      at = atof(argv[4]);
      c = xctx->rectcolor;
      if(!strcmp(argv[2], "rect")) {
        storeobject(pos, at, at, at + 10, at + 10, xRECT, c, 0, NULL);
        cnt = xctx->rects[c];
      } else if(!strcmp(argv[2], "line")) {
        storeobject(pos, at, at, at + 10, at + 10, LINE, c, 0, NULL);
        cnt = xctx->lines[c];
      } else if(!strcmp(argv[2], "wire")) {
        storeobject(pos, at, at, at + 10, at, WIRE, 0, 0, NULL);
        xctx->prep_hi_structs = 0;
        xctx->prep_net_structs = 0;
        xctx->prep_hash_wires = 0;
        cnt = xctx->wires;
      } else if(!strcmp(argv[2], "arc")) {
        store_arc(pos, at, at, 10.0, 0.0, 360.0, c, 0, NULL);
        cnt = xctx->arcs[c];
      } else if(!strcmp(argv[2], "polygon")) {
        double px[3], py[3];
        px[0] = at; px[1] = at + 10; px[2] = at;
        py[0] = at; py[1] = at; py[2] = at + 10;
        store_poly(pos, px, py, 3, c, 0, NULL);
        cnt = xctx->polygons[c];
      } else if(!strcmp(argv[2], "instance") && argc > 5) {
        place_symbol(pos, argv[5], at, at, 0, 0, NULL, 0, 1, 0);
        cnt = xctx->instances;
      } else {
        Tcl_SetResult(interp, "xschem test_store_pos: the type is one of rect line wire arc "
                              "polygon instance (instance needs a symbol name after 'at')",
                      TCL_STATIC);
        return TCL_ERROR;
      }
      Tcl_SetResult(interp, my_itoa(cnt), TCL_VOLATILE);
    }

    /* text x y rot flip text props size draw
     *   Create a text object
     *     x, y, rot, flip specify the position and orientation
     *     text is the text string
     *     props is the attribute string
     *     size sets the size
     *     draw is a flag. If set to 1 will draw the created text */
    /* text_id index
     *   return the session-stable id of text[index], or -1 if out of range.
     *   text is a flat array, so this mirrors `xschem wire_id`. Ids are stamped
     *   at text creation (store.c text_register), never reused within a session
     *   and not persisted. Resolve back with `xschem text_index id` */
    else if(!strcmp(argv[1], "text_id"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        int n = atoi(argv[2]);
        if(n >= 0 && n < xctx->texts) {
          char s[30];
          my_snprintf(s, S(s), "%u", xctx->text[n].id);
          Tcl_SetResult(interp, s, TCL_VOLATILE);
        } else {
          Tcl_SetResult(interp, "-1", TCL_STATIC);
        }
      }
    }
    /* text_index id
     *   return the current array index of the text whose session-stable id is
     *   given, or -1 if no live text carries that id (deleted, or invalidated
     *   by a disk-undo restore) */
    else if(!strcmp(argv[1], "text_index"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        unsigned int id = (unsigned int)strtoul(argv[2], NULL, 10);
        Tcl_SetResult(interp, my_itoa(text_index_from_id(id)), TCL_VOLATILE);
      }
    }
    else if(!strcmp(argv[1], "text") )
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(scheduler_readonly_reject(interp, "text")) return TCL_ERROR;
      if(argc < 10) {Tcl_SetResult(interp,
          "xschem text requires 8 additional arguments", TCL_STATIC); return TCL_ERROR;}

      xctx->push_undo(); /* issue 0127 residual: checkpoint like interactive place_text + the rect/line/arc coord arms */
      create_text(atoi(argv[9]), atof(argv[2]), atof(argv[3]), atoi(argv[4]), atoi(argv[5]),
                    argv[6], argv[7], atof(argv[8]), atof(argv[8]));
      set_modify(1); /* issue 0127 residual: mark modified like the rect/line/arc coord arms */
      Tcl_ResetResult(interp);
    }


    /* text_string n
     *   get text string of text object 'n' */
    else if(!strcmp(argv[1], "text_string") )
    {
      int n;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 3) {Tcl_SetResult(interp,
          "xschem text_string requires 1 additional argument", TCL_STATIC); return TCL_ERROR;}
      n = atoi(argv[2]);
      if(n >= 0 && n < xctx->texts) {
        Tcl_SetResult(interp, xctx->text[n].txt_ptr, TCL_VOLATILE);
      } else {
        Tcl_ResetResult(interp);
      }
    }

    /* toggle_colorscheme
     *   Toggle dark/light colorscheme */
    else if(!strcmp(argv[1], "toggle_colorscheme"))
    {
      int d_c;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      d_c = tclgetboolvar("dark_colorscheme");
      d_c = !d_c;
      tclsetboolvar("dark_colorscheme", d_c);
      tclsetdoublevar("dim_value", 0.0);
      tclsetdoublevar("dim_bg", 0.0);
      build_colors(0.0, 0.0);
      draw();
      Tcl_ResetResult(interp);
    }

    /* toggle_draw_pixmap
     *   Toggle off-screen pixmap (double buffered) drawing */
    else if(!strcmp(argv[1], "toggle_draw_pixmap"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      toggle_draw_pixmap_cmd();
      Tcl_ResetResult(interp);
    }

    /* toggle_selection_dim
     *   Toggle the dimming of everything that is not selected (the selection_dim
     *   setting; doc/claude/specs/selection_dim.md). Default key Ctrl-Alt-Shift-D. */
    else if(!strcmp(argv[1], "toggle_selection_dim"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      sel_dim_toggle();
      Tcl_ResetResult(interp);
    }

    /* toggle_show_netlist
     *   Toggle showing the netlist window when netlisting */
    else if(!strcmp(argv[1], "toggle_show_netlist"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      toggle_show_netlist_cmd();
      Tcl_ResetResult(interp);
    }

    /* toggle_stretch
     *   Toggle stretching of wires attached to moved objects */
    else if(!strcmp(argv[1], "toggle_stretch"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      toggle_stretch_cmd();
      Tcl_ResetResult(interp);
    }

    /* toggle_orthogonal_wiring
     *   Toggle orthogonal (manhattan) wire drawing */
    else if(!strcmp(argv[1], "toggle_orthogonal_wiring"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      toggle_orthogonal_wiring_cmd();
      Tcl_ResetResult(interp);
    }

    /* toggle_ignore
     *   toggle *_ignore={true,short} attribute on selected instances AND wires
     *   * = {spice,verilog,vhdl,tedax,spectre} depending on current netlist mode.
     * Refactor B atom 12: routes through the perform_action boundary -- the ONE
     * readonly gate (this branch NEVER HAD one: a scattered 0041/0051 mutation-on-a-
     * read-only-cell gap the boundary now CLOSES) + the ONE effect (run_core arm) + the
     * ONE log site (core_log_action's DEFAULT `xschem %s` bare form -- this branch
     * logged NOTHING before, so the boundary is a pure COVERAGE ADD) all live in
     * perform_action. No scattered readonly/log/push_undo here. The equivalent Shift+T
     * key (act_toggle_ignore, callback.c) routes through the SAME boundary. */
    else if(!strcmp(argv[1], "toggle_ignore"))
    {
      return perform_action("toggle_ignore", argc, argv);
    }

    /* touch x1 y1 x2 y2 x0 y0
     *   returns 1 if line {x1 y1 x2 y2} touches point {x0 y0}, 0 otherwise */
    else if(!strcmp(argv[1], "touch") )
    {
      if(argc>7) {
        double x1, y1, x2, y2, x0, y0;
        int r;
        x0 = atof(argv[6]);
        y0 = atof(argv[7]);
        x1 = atof(argv[2]);
        y1 = atof(argv[3]);
        x2 = atof(argv[4]);
        y2 = atof(argv[5]);
        r = touch(x1, y1, x2, y2, x0, y0);
        Tcl_SetResult(interp, my_itoa(r), TCL_VOLATILE);
      }
    }

    /* translate n str
     *   Translate string 'str' replacing @xxx tokens with values in instance 'n' attributes
     *     Example: xschem translate vref {the voltage is @value}
     *     the voltage is 1.8
     *   If -1 is given as the instance number try to translate the string without using any
     *   instance specific data */
    else if(!strcmp(argv[1], "translate") )
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc>3) {
        int i;
        char *s = NULL;
        if(!strcmp(argv[2], "-1")) i = -1;
        else if((i = get_instance(argv[2])) < 0 ) {
          Tcl_SetResult(interp, "xschem translate: instance not found", TCL_STATIC);
          return TCL_ERROR;
        }
        my_strdup2(_ALLOC_ID_, &s, translate(i, argv[3]));
        Tcl_ResetResult(interp);
        Tcl_SetResult(interp, s, TCL_VOLATILE);
        my_free(_ALLOC_ID_, &s);
      }
    }

    /* translate3 str eat_escapes s1 [s2] [s3]
     *   Translate string 'str' replacing @xxx tokens with values in string s1 or if
     *     not found in string s2 or if not found in string s3
     *     eat_escapes should be either 1 (remove backslashes) or 0 (keep them)
     *     Example: xschem translate3 {the voltage is @value} {name=x12} {name=x1 value=1.8}
     *     the voltage is 1.8 */
    else if(!strcmp(argv[1], "translate3") )
    {
      char *s = NULL;
      int eat_escapes = 0;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 3) eat_escapes = atoi(argv[3]);
      if(argc > 6) my_strdup2(_ALLOC_ID_, &s, translate3(argv[2], eat_escapes, argv[4], argv[5], argv[6], NULL));
      else if(argc > 5) my_strdup2(_ALLOC_ID_, &s, translate3(argv[2], eat_escapes, argv[4], argv[5], NULL, NULL));
      else if(argc > 4) my_strdup2(_ALLOC_ID_, &s, translate3(argv[2], eat_escapes, argv[4], NULL, NULL, NULL));
      else {
        Tcl_SetResult(interp, "xschem translate3: missing arguments", TCL_STATIC);
        return TCL_ERROR;
      }
      Tcl_ResetResult(interp);
      Tcl_SetResult(interp, s, TCL_VOLATILE);
      my_free(_ALLOC_ID_, &s);
    }

    /* trim_chars str sep
     *   Remove leading and trailing chars matching any character in 'sep' from str */
    else if(!strcmp(argv[1], "trim_chars"))
    {
      if(argc > 3) {
        char *s = trim_chars(argv[2], argv[3]);
        Tcl_SetResult(interp, s, TCL_VOLATILE);
      }
    }

    /* trim_wires
     *   Remove operlapping wires, join lines, trim wires at intersections.
     *   Migrated onto the perform_action() boundary (Refactor B, first per-verb
     *   migration): the ONE readonly gate + ONE effect + ONE log site now live in
     *   perform_action, so this branch AND the inline '&' key (callback.c) funnel
     *   through the same choke point -- no scattered readonly_reject/log_action here.
     *   Menu (Tools) + toolbar + the auto-trim checkbutton reach this branch via
     *   `xschem trim_wires`. */
    else if(!strcmp(argv[1], "trim_wires"))
    {
      return perform_action("trim_wires", argc, argv);
    }
    else { *cmd_found = 0;}
  return TCL_OK;
}

/* `xschem u...` commands, moved verbatim from the xschem() dispatcher
 * (dispatcher decomposition batch 3). Sets *cmd_found = 0 when argv[1]
 * matches no command in this group; early returns propagate unchanged. */
static int xschem_cmds_u(Tcl_Interp *interp, int argc, const char *argv[], int *cmd_found)
{
    /* unbind <device> <code> <mods> <ctx>
     *   Remove an input binding (result = number removed). Pairs with `bind`
     *   under case 'b'. See doc/claude/suggestions/refactor_plan_action_registry_phase3.md */
    if(!strcmp(argv[1], "unbind"))
    {
      return action_cmd_unbind(argc, argv);
    }

    /* undo  [redo [set_modify]]
     *   Undo last action. Optional integers redo and set_modify are passed to pop_undo()
     *   (redo: 0/4 = undo, 1 = redo, 2 = peek -- so `xschem undo 1 1` performs a redo with its
     *   own log line, distinct from the `redo` verb's).
     *   Refactor B atom 29 (audit §49): routes through the perform_action boundary. The ONE
     *   readonly gate (same scheduler_readonly_reject + "undo" verb string = byte-identical
     *   message), the argv-parsed pop_undo_keep_selection effect and the ONE NORMALIZED log site
     *   (core_log_action's undo arm: bare at argc==2, `xschem undo %d %d` else -- atoi-canonical,
     *   default-filled, tail-dropped, exactly the old branch's forms) all live in
     *   perform_action/run_core. Every entry funnels here: the `u` key is a Tcl-funneled binding
     *   (edit.undo -> `xschem undo; xschem redraw`, legacy case 'u' deleted), deduped via
     *   actionlog_cmd_logged; menu/toolbar run the same compound; scripts call the verb.
     *   Tolerant argc PRESERVED (no arity gate -- every argc executes + logs, as before). */
    else if(!strcmp(argv[1], "undo"))
    {
      return perform_action("undo", argc, argv);
    }

    /* undo_trip park|back|drop
     *   For ASE-L's trip from inside a block to the bench and back (ase::with_design_current,
     *   issue 2118). park: put the undo list of the sheet shown aside; back: give it back if
     *   the window shows that sheet again as it was left; drop: give it up.
     *   Returns 1 when the list went aside (park) or is the window's again (back), else 0 */
    else if(!strcmp(argv[1], "undo_trip"))
    {
      int r = 0;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2 && !strcmp(argv[2], "park")) r = undo_trip_park();
      else if(argc > 2 && !strcmp(argv[2], "back")) r = undo_trip_back();
      else undo_trip_drop();
      Tcl_SetResult(interp, r ? "1" : "0", TCL_STATIC);
    }

    /* undo_type disk|memory
     *   Use disk file ('disk') or RAM ('memory') for undo bufer
     */
    else if(!strcmp(argv[1], "undo_type"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        dbg(1, "xschem undo_type %s\n", argv[2]);
        if(!strcmp(argv[2], "disk")) {
          if(xctx->undo_type == 1) {
            mem_delete_undo(); /*reset memory undo */
          }
          /* redefine undo function pointers */
          xctx->push_undo = push_undo;
          xctx->pop_undo = pop_undo;
          xctx->delete_undo = delete_undo;
          xctx->clear_undo = clear_undo;
          xctx->undo_type = 0; /* disk */
        } else { /* "memory" */
          if(xctx->undo_type == 0) {
            delete_undo(); /*reset disk undo */
          }
          /* redefine undo function pointers */
          xctx->push_undo = mem_push_undo;
          xctx->pop_undo = mem_pop_undo;
          xctx->delete_undo = mem_delete_undo;
          xctx->clear_undo = mem_clear_undo;
          xctx->undo_type = 1; /* memory */
        }
      }
    }

    /* unhilight_all [fast]
     *   if 'fast' is given do not redraw
     *   Clear all highlights, and the pin markers of the current window and
     *   of the windows linked to it by a descend (see pin_marker) */
    else if(!strcmp(argv[1], "unhilight_all"))
    {
      int fast = 0;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2 && !strcmp(argv[2], "fast")) fast = 1;
      /* the net and instance colours, the pin markers (issue 1724) and both of the
       * windows linked by a descend (issue 0073): unhilight_all_linked(), hilight.c */
      unhilight_all_linked(fast);
      /* self-log at core (0067): deterministic + replayable. Covers the raw Cadence-rc
       * `bind .drw <Key-0>` and the mouse binding (both call `xschem unhilight_all`
       * directly, bypassing dispatch). The registered Shift+K action carries the same
       * csv command -> its Layer A copy is deduped here via actionlog_cmd_logged. */
      log_action("xschem unhilight_all");
      Tcl_ResetResult(interp);
    }

    /* unhilight
     *   Unhighlight selected nets/pins */
    else if(!strcmp(argv[1], "unhilight"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      unhilight_net(0);
    }

    /* unhilight_netname [-fast] [-path <p>] net
     *   Remove the highlight of net 'net', the reverse of hilight_netname (issue 1903).
     *   'net' is the net's token on its sheet, with its '#' when the net is unnamed; a
     *   bus token takes all its bits.
     *   -path <p>  the net of the sheet at hierarchy path p (as `xschem get sch_path`
     *              gives it) instead of the sheet shown. Nothing is drawn for a sheet
     *              that is not shown; it reads the table when it is shown again.
     *   -fast      do not redraw, and do not tell the windows linked by a descend: the
     *              caller follows with a highlight command that does both.
     *   It takes ONE sheet's entry, as the editor's own unhighlight does: a net that
     *   reaches other sheets through ports keeps the colour it has there.
     *   The net is the last word; anything else is answered with the usage.
     *   Returns 1 if a highlight was removed, else 0. Not written to the action log:
     *   like the -layer form of hilight_netname it is a cue derived from a pick. */
    else if(!strcmp(argv[1], "unhilight_netname"))
    {
      int i, fast = 0, ret = 0;
      const char *net = NULL, *path = NULL;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /* the net is the last word; `-path` wants a word after it that is not the last */
      for(i = 2; i < argc - 1; i++) {
        if(!strcmp(argv[i], "-fast")) fast = 1;
        else if(!strcmp(argv[i], "-path") && i + 1 < argc - 1) path = argv[++i];
        else break;
      }
      if(i == argc - 1 && strcmp(argv[i], "-path") && strcmp(argv[i], "-fast")) net = argv[i];
      if(!net) {
        Tcl_SetResult(interp, "usage: xschem unhilight_netname [-fast] [-path p] net", TCL_STATIC);
        return TCL_ERROR;
      }
      ret = unhilight_netname(net, path, fast);
      Tcl_SetResult(interp, ret ? "1" : "0", TCL_STATIC);
    }

    /* unhilight_instname [-fast] inst
     *   Remove the highlight of instance 'inst' (a name or a number), the reverse of
     *   hilight_instname (issue 1903). For a net label or a schematic pin it is the
     *   highlight of its net that goes.
     *   -fast      do not redraw, and do not tell the windows linked by a descend.
     *   Returns 1 if a highlight was removed, else 0 (also for an instance whose symbol
     *   is not loaded). An unknown instance is an error. Not written to the action log. */
    else if(!strcmp(argv[1], "unhilight_instname"))
    {
      int i, fast = 0, inst, ret;
      const char *instname = NULL;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      for(i = 2; i < argc; i++) {
        if(!instname && !strcmp(argv[i], "-fast")) fast = 1;
        else { instname = argv[i]; break; }
      }
      if(!instname) {
        Tcl_SetResult(interp, "usage: xschem unhilight_instname [-fast] inst", TCL_STATIC);
        return TCL_ERROR;
      }
      prepare_netlist_structs(0);
      if((inst = get_instance(instname)) < 0) {
        Tcl_SetResult(interp, "xschem unhilight_instname: instance not found", TCL_STATIC);
        return TCL_ERROR;
      }
      ret = unhilight_instname(inst, fast);
      Tcl_SetResult(interp, ret ? "1" : "0", TCL_STATIC);
    }

    /* unhilight_net_interactive
     *   Cadence-style key '8': noun-verb if a net/label/pin is selected (remove its
     *   highlight); else verb-noun (enter interactive unhighlight mode: each click
     *   removes the highlight on the net under the cursor, until ESC). */
    else if(!strcmp(argv[1], "unhilight_net_interactive"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      net_hilight_interactive(0);
      Tcl_ResetResult(interp);
    }

    /* unselect_all [draw]
     *   Unselect everything. If draw is given and set to '0' no drawing is done */
    /* THE LOG LIVES HERE, IN THE BRANCH, AND DELIBERATELY NOT IN THE CORE (issue
     * 1620, doc/claude/specs/action_logging.md §2b). unselect_all() (select.c) has ~87
     * C call sites -- save_schematic(), the netlister, paste, the font change,
     * both undo backends, abort_operation() -- and none of those is a user asking
     * to deselect; a self-log at the core would append a line to Xschem.log after
     * every save, every netlist and every ESC. This branch is the ONLY deliberate
     * "deselect everything" spelling: the CIW, a script, a custom rc binding (the
     * `escape_deselects` note in src/xschem.tcl tells users to bind ESC to exactly
     * this command). So it is the mirror image of select_all(), which DOES self-log
     * at its core because both of its callers are a user asking. Rows G2/G4 of
     * tests/headless/test_select_log_1620.tcl pin the pair, and unselect_all is
     * therefore kept OUT of S3 in tests/headless/test_selflog_grep_guard.tcl.
     * THE `dr` ARGUMENT IS PRESERVED IN CANONICAL FORM so a replay is
     * byte-identical instead of converging after one round -- the same
     * normalisation the `xschem undo` arm does. Row W5.
     * NO PHANTOM LINE when nothing was selected: the predicate is the core's own
     * work gate, plus pin_sel_active for a transient pin-only selection the core
     * clears outside that gate. Rows W3/W4. */
    else if(!strcmp(argv[1], "unselect_all"))
    {
      int had_sel;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      had_sel = ((xctx->ui_state & SELECTION) || xctx->lastsel || xctx->pin_sel_active) ? 1 : 0;
      if(argc > 2) {
        int dr = atoi(argv[2]);
        unselect_all(dr);
        if(had_sel) log_action("xschem unselect_all %d", dr);
      } else {
        unselect_all(1);
        if(had_sel) log_action("xschem unselect_all");
      }
      Tcl_ResetResult(interp);
    }

    /* unselect_attached_floaters
     *   Unselect objects (not symbol instances) attached to some instance with a
     *   non empty name=... attribute */
    else if(!strcmp(argv[1], "unselect_attached_floaters"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      unselect_attached_floaters();
    }
    /* update_net_hilight_style
     *   Recompile the net highlight style table from the 'net_hilight_style' Tcl
     *   variable (after editing it) and redraw. Required: changing the variable
     *   alone has no effect, since styles are compiled into the C table.
     *   Out-of-range stripe angles are clamped to [-45,45] with a warning.
     *   An empty variable resets to the layer-derived default (re-materialized into
     *   the variable). */
    else if(!strcmp(argv[1], "update_net_hilight_style"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      build_net_hilight_styles();
      /* the edited net_hilight_style var is global but the compiled table is per-window; rebuilding
       * only the current xctx leaves other windows stale (issue 0031) -- invalidate theirs so each
       * rebuilds lazily from the new var on its next use/draw. */
      net_hilight_invalidate_other_styles();
      draw();                            /* repaint the current window's highlights with the new style */
      net_hilight_redraw_other_windows(); /* and every other detached window's, so static ones aren't
                                           * left showing the old style until they happen to repaint */
      net_hilight_anim_update(); /* Pass 2a: an edit may add/remove blink on highlighted nets */
    }
    /* update_all_sym_bboxes
     *   Update all symbol bounding boxes */
    else if(!strcmp(argv[1], "update_all_sym_bboxes"))
    {
      int i;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      /* S7: symbol_bbox() consults the annotation-class mask through the shared text
       * visibility predicate and does not refresh it, so ONE `update_all_sym_bboxes`
       * must pick up a Tcl-side change (the shipped idiom is
       * `update_all_sym_bboxes; redraw`).
       * 1244 (item A3): and the OVERLAY epoch beside it, for the same reason one
       * layer down. symbol_bbox() now also consults the declutter's per-instance gate
       * (ruling D-6), which reads the overlay cache -- and that cache was synced at
       * only THREE places, all of them draw or export entry points. Without this line
       * the shipped `annotate_op; update_all_sym_bboxes; redraw` computes every
       * bounding box, and therefore the CLICK TARGET, from the pre-annotate cache: the
       * pick would disagree with the screen for one pass. Row A15 drives exactly that
       * sequence with no redraw and no export between the sync and the read. A sync
       * only flushes when the epoch actually moved, so this costs a struct compare on
       * every other call. */
      annot_show_sync_cache();
      annot_overlay_sync();
      for(i = 0; i < xctx->texts; i++)
      if(xctx->text[i].flags & TEXT_FLOATER) {
        my_free(_ALLOC_ID_, &xctx->text[i].floater_ptr); /* clear floater cached value */
      }
      for(i = 0; i < xctx->instances; ++i) {
        symbol_bbox(i, &xctx->inst[i].x1, &xctx->inst[i].y1, &xctx->inst[i].x2, &xctx->inst[i].y2);
      }
      Tcl_ResetResult(interp);
    }

    /* update_op
     *   update tcl ngspice::ngspice array data from raw file point 0 */
    else if(!strcmp(argv[1], "update_op"))
    {
      int ret;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      ret = update_op();
      Tcl_SetResult(interp, my_itoa(ret), TCL_VOLATILE);
    }

    else { *cmd_found = 0;}
  return TCL_OK;
}

/* `xschem v...` commands, moved verbatim from the xschem() dispatcher
 * (dispatcher decomposition batch 3). Sets *cmd_found = 0 when argv[1]
 * matches no command in this group; early returns propagate unchanged. */
static int xschem_cmds_v(Tcl_Interp *interp, int argc, const char *argv[], int *cmd_found)
{
    /* vcd_read [vcd_file]
     *   If a simulation raw file is loaded unload it from memory,
     *   else read a Verilog VCD file 'vcd_file' as the current database.
     *   Mirrors the top-level `table_read` command (xschem_cmds_t). The registry form
     *   `xschem raw vcd_read <f>` (xschem_cmds_r) is the one that ADDS a database
     *   without dropping the analog one, and is what the mixed-signal flow uses.
     *   See src/vcd_read.c and doc/claude/specs/mixed_signal_signal_browser.md. */
    if(!strcmp(argv[1], "vcd_read"))
    {
      char f[PATH_MAX + 100];
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(sch_waves_loaded() >= 0) {
        extra_rawfile(3, NULL, NULL, -1.0, -1.0);
        draw();
      } else if(argc > 2) {
        /* issue 0812: `~/` is expanded in C. This used to be
         * `regsub {^~/} {<path>} {<home>/}` handed to tcleval(), which SPLICES
         * the path into a Tcl script inside a brace group -- a filename containing
         * `}` closed the group and the rest of the name EXECUTED (measured).
         * expand_tilde() (util.c) is the same transformation with nothing to
         * escape from, and it is tilde-ONLY, exactly as the regsub was: a
         * brace-quoted word never did variable substitution either. */
        expand_tilde(argv[2], f, (int)S(f));
        extra_rawfile(3, NULL, NULL, -1.0, -1.0);
        /* through the one dispatch (issue 0290), same reasoning as the `table_read`
         * verb: the sim_type stamp must not hang off sch_waves_loaded() */
        read_rawfile_by_type(f, &xctx->raw, "vcd", 0, -1.0, -1.0);
        if(sch_waves_loaded() >= 0) {
          draw();
        }
      }
      Tcl_ResetResult(interp);
    }
    /* view_prop
     *   View attributes of selected element (read only)
     *   if multiple selection show the first element (in xschem  array order) */
    else if(!strcmp(argv[1], "view_prop"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      edit_property(2);
      Tcl_ResetResult(interp);
    }
    else { *cmd_found = 0;}
  return TCL_OK;
}

/* Captures for the `xschem window_snapshot` test hook (in xschem_cmds_w() below): XGetImage
 * copies of a window's drawing area, one per slot. */
#define WIN_SNAP_SLOTS 8
#if defined(__unix__)
static XImage *win_snap_img[WIN_SNAP_SLOTS];

static void win_snap_free(int i)
{
  if(win_snap_img[i]) XDestroyImage(win_snap_img[i]);
  win_snap_img[i] = NULL;
}

/* one 8-bit channel of a TrueColor pixel, from the visual's mask for it */
static unsigned int win_snap_chan(unsigned long p, unsigned long mask)
{
  int shift = 0, bits = 0;
  unsigned long v;
  if(!mask) return 0;
  while(!(mask & 1UL)) { mask >>= 1; ++shift; }
  while(mask & 1UL) { mask >>= 1; ++bits; }
  v = (p >> shift) & ((1UL << bits) - 1UL);
  if(bits >= 8) return (unsigned int)(v >> (bits - 8));
  return (unsigned int)(v * 255UL / ((1UL << bits) - 1UL));
}

static void win_snap_rgb(unsigned long p, char *buf, size_t n)
{
  my_snprintf(buf, n, "#%02x%02x%02x", win_snap_chan(p, visual->red_mask),
    win_snap_chan(p, visual->green_mask), win_snap_chan(p, visual->blue_mask));
}

static int win_snap_cmp_ul(const void *a, const void *b)
{
  unsigned long x = *(const unsigned long *)a, y = *(const unsigned long *)b;
  return x < y ? -1 : (x > y ? 1 : 0);
}

/* a pixel value and how often it occurs; sorted most frequent first */
typedef struct { unsigned long pix; long n; } Win_snap_count;
static int win_snap_cmp_count(const void *a, const void *b)
{
  const Win_snap_count *x = (const Win_snap_count *)a, *y = (const Win_snap_count *)b;
  if(x->n != y->n) return x->n > y->n ? -1 : 1;
  return x->pix < y->pix ? -1 : (x->pix > y->pix ? 1 : 0);
}

/* the slot named by s, or -1 with the interp error set */
static int win_snap_slot(Tcl_Interp *interp, const char *s, int need_image)
{
  char *end = NULL;
  long i = strtol(s, &end, 10);
  if(end == s || *end || i < 0 || i >= WIN_SNAP_SLOTS) {
    Tcl_SetResult(interp, "xschem window_snapshot: a slot is an integer 0-7", TCL_STATIC);
    return -1;
  }
  if(need_image && !win_snap_img[i]) {
    Tcl_SetResult(interp, "xschem window_snapshot: that slot holds no capture", TCL_STATIC);
    return -1;
  }
  return (int)i;
}

/* `pixels` region arguments: each an integer in int range, and x + w, y + h in int range too,
 * or -1 with the interp error set. The sums were plain int additions, which overflow (undefined
 * behaviour) once x + w passes INT_MAX (receipts/C-verify.md in
 * doc/claude/selection_look_batch/, LOW). Clipping to the capture is the caller's. */
static int win_snap_region(Tcl_Interp *interp, const char *argv[], int *x0, int *y0, int *x1, int *y1)
{
  long v[4];
  int k;
  for(k = 0; k < 4; ++k) {
    char *end = NULL;
    errno = 0;
    v[k] = strtol(argv[k], &end, 10);
    if(end == argv[k] || *end || errno == ERANGE || v[k] < INT_MIN || v[k] > INT_MAX) {
      Tcl_SetResult(interp, "xschem window_snapshot pixels: x y w h are integers", TCL_STATIC);
      return -1;
    }
  }
  if((v[2] > 0 && v[0] > INT_MAX - v[2]) || (v[2] < 0 && v[0] < INT_MIN - v[2]) ||
     (v[3] > 0 && v[1] > INT_MAX - v[3]) || (v[3] < 0 && v[1] < INT_MIN - v[3])) {
    Tcl_SetResult(interp, "xschem window_snapshot pixels: x + w and y + h must be integers too",
                  TCL_STATIC);
    return -1;
  }
  *x0 = (int)v[0]; *y0 = (int)v[1];
  *x1 = (int)(v[0] + v[2]); *y1 = (int)(v[1] + v[3]);
  return 0;
}
#endif

/* `xschem w...` commands, moved verbatim from the xschem() dispatcher
 * (dispatcher decomposition batch 3). Sets *cmd_found = 0 when argv[1]
 * matches no command in this group; early returns propagate unchanged. */
static int xschem_cmds_w(Tcl_Interp *interp, int argc, const char *argv[], int *cmd_found)
{
    /* warning_overlapped_symbols [sel]
         Highlight or select (if 'sel' set to 1) perfectly overlapped instances
         this is usually an error and difficult to grasp visually */
    if(!strcmp(argv[1], "warning_overlapped_symbols"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        warning_overlapped_symbols(atoi(argv[2]));
      } else {
        warning_overlapped_symbols(0);
      }
    }
    /* wait_mark
     *   Mark the current window busy for a wait that keeps the event loop open (issue 1963):
     *   its count (`xschem get semaphore`) goes up by one. Returns a token for
     *   `xschem wait_unmark`, 0 when nothing was raised. */
    else if(!strcmp(argv[1], "wait_mark"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      Tcl_SetResult(interp, my_itoa(window_wait_mark()), TCL_VOLATILE);
    }
    /* wait_unmark token
     *   The wait of `xschem wait_mark` has ended: the count is lowered on the window the
     *   token was given for, whatever window is current now. Returns 1; 0 when that window
     *   was closed meanwhile or the token is not one that is out (nothing is written). */
    else if(!strcmp(argv[1], "wait_unmark"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 3) {
        Tcl_SetResult(interp, "xschem wait_unmark: usage: <token>", TCL_STATIC);
        return TCL_ERROR;
      }
      Tcl_SetResult(interp, my_itoa(window_wait_unmark(atoi(argv[2]))), TCL_VOLATILE);
    }
    /* xschem wave_hilight <gi> <ni> <style>
     * xschem wave_hilight -clear [<gi>]
     *
     * NET-HIGHLIGHT STYLES ON WAVEFORM TRACES
     * (doc/claude/specs/wave_trace_hilight.md §7.1). THE mutation, and the
     * replay form of the viewer's `9`/`8`/`0` keys.
     *   <gi> <ni> <style>  1 when the set changed, 0 when it did not (that
     *                      trace already carried exactly this style, an unknown
     *                      trace was asked to be un-highlighted, or the
     *                      GRAPH_MAX_HILIGHT_WAVES cap is full). `style` -1
     *                      CLEARS that trace.
     *   -clear [<gi>]      drop every highlight of strip <gi>, or of the whole
     *                      window when <gi> is omitted; returns the count.
     * Fails LOUD on a usage error (the graph_marker / graph_axis_zoom
     * convention: a script wants a catchable error, a gesture must not raise a
     * modal).
     *
     * ⚠ Deliberately NOT scheduler_readonly_reject()ed, and for exactly the
     * reason graph_axis_zoom is not (landmine 17 names the box zoom): this is
     * session-only VIEW state -- no prop token, no undo point, no dirty flag --
     * the engine has always been allowed to write into a read-only rect, the
     * ASE viewer is read-only for its whole life, and rejecting would abort
     * every replay of the line the viewer logs. A marker is durable CONTENT and
     * is gated; a highlight is not.
     *
     * It does NOT redraw: the caller owns that (wviewer::set_wave_hilights does
     * one `xschem redraw` for the whole batch, the delete_all_markers shape).
     * It DOES re-arm the animation tick, because a style that blinks or marches
     * must start moving the moment it is applied and must stop the moment the
     * last animating highlight goes. */
    else if(!strcmp(argv[1], "wave_hilight"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 3) {
        Tcl_SetResult(interp, "xschem wave_hilight: usage: <gi> <ni> <style> | -clear [<gi>]",
                      TCL_STATIC);
        return TCL_ERROR;
      }
      {
        int n;
        if(!strcmp(argv[2], "-clear")) {
          n = wave_hilight_clear((argc > 3) ? atoi(argv[3]) : -1);
        } else if(argc > 4) {
          n = wave_hilight_set(atoi(argv[2]), atoi(argv[3]), atoi(argv[4]));
        } else {
          Tcl_SetResult(interp, "xschem wave_hilight: usage: <gi> <ni> <style> | -clear [<gi>]",
                        TCL_STATIC);
          return TCL_ERROR;
        }
        /* ⚠ ORDER. net_hilight_anim_update() runs `tclvareval("net_hilight_anim_update
         * {<win>}")` per open window, and a Tcl eval OVERWRITES the interp result --
         * the landmine-24 class, measured here: with the result set first, this verb
         * returned the tick proc's empty answer instead of its own count, and it did so
         * ONLY under a real DISPLAY (the fan-out opens with `if(!has_x) return;`, so the
         * headless arm could not see it). Re-arm first, answer second. */
        net_hilight_anim_update(); /* a blinking/marching style must start (or stop) now */
        Tcl_SetResult(interp, my_itoa(n), TCL_VOLATILE);
      }
    }
    /* windowid topwin_path
     *   Used by xschem.tcl for configure events (set icon) */
    else if(!strcmp(argv[1], "windowid"))
    {
      /* ISSUE 1492's family, and the blind spot that hid it (fix round). windowid()
       * (xinit.c) does `mainwindow = Tk_MainWindow(interp); display = Tk_Display(mainwindow);`
       * into a LOCAL named `display` that SHADOWS the global -- so the item-A map's
       * enumeration method (an `__attribute__((deprecated))` on the global, one warning
       * per use) emitted nothing for this function, exactly as A-map.md §6(b) warned. With
       * has_x 0 Tk was never initialised, Tk_MainWindow() returns NULL and Tk_Display()
       * dereferences it: `xschem windowid .drw` KILLED THE PROCESS on both has_x == 0
       * arms (measured). The sibling site in Tcl_AppInit() has guarded this all along.
       * The verb IS its X effect (it sets the window manager icon on a toplevel), so it
       * refuses rather than no-ops; windowid() carries its own entry guard too, for any
       * future caller. See doc/claude/issues/1492-*.md and receipts/A-verify.md */
      if(scheduler_needs_x_reject(interp, "windowid")) return TCL_ERROR;
      if(argc > 2) {
        windowid(argv[2]);
      }
    }
    /* window_selection win_path
     *   What is selected in the window (or tab) 'win_path', read without making
     *   that window the current one: {count names}, where 'count' is the number
     *   of selected objects of every kind and 'names' are the names of the
     *   selected instances. An unknown 'win_path' is an error.
     *   Example: xschem window_selection .drw  -->  1 M3 */
    else if(!strcmp(argv[1], "window_selection"))
    {
      int i, k, c, n = 0, found = 0;
      Xschem_ctx *ctx;
      Tcl_Obj *res, *names;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc < 3) {
        Tcl_SetResult(interp, "xschem window_selection: window path required", TCL_STATIC);
        return TCL_ERROR;
      }
      names = Tcl_NewListObj(0, NULL);
      for(i = 0; i < MAX_NEW_WINDOWS && !found; ++i) {
        const char *wp;
        ctx = get_window_ctx(i, &wp);
        if(!ctx || strcmp(wp, argv[2])) continue;
        found = 1;
        for(k = 0; k < ctx->wires; ++k) if(ctx->wire[k].sel) ++n;
        for(k = 0; k < ctx->texts; ++k) if(ctx->text[k].sel) ++n;
        for(k = 0; k < ctx->instances; ++k) if(ctx->inst[k].sel) {
          ++n;
          Tcl_ListObjAppendElement(interp, names,
            Tcl_NewStringObj(ctx->inst[k].instname ? ctx->inst[k].instname : "", -1));
        }
        for(c = 0; c < cadlayers; ++c) {
          for(k = 0; k < ctx->rects[c]; ++k) if(ctx->rect[c][k].sel) ++n;
          for(k = 0; k < ctx->lines[c]; ++k) if(ctx->line[c][k].sel) ++n;
          for(k = 0; k < ctx->polygons[c]; ++k) if(ctx->poly[c][k].sel) ++n;
          for(k = 0; k < ctx->arcs[c]; ++k) if(ctx->arc[c][k].sel) ++n;
        }
      }
      if(!found) {
        Tcl_DecrRefCount(names);
        Tcl_SetResult(interp, "xschem window_selection: no such window", TCL_STATIC);
        return TCL_ERROR;
      }
      res = Tcl_NewListObj(0, NULL);
      Tcl_ListObjAppendElement(interp, res, Tcl_NewIntObj(n));
      Tcl_ListObjAppendElement(interp, res, names);
      Tcl_SetObjResult(interp, res);
    }
    /* window_snapshot take <slot> | diff <a> <b> | colors <a> <b> | pixels <slot> <x> <y> <w> <h>
     *                 | free
     *   TEST HOOK: read back the pixels the current window's drawing area shows. The selection
     *   overlay is painted on the window only, so neither the backing pixmap
     *   (net_hilight_dump_pixmap) nor `xschem print` holds it; this lets a display suite compare
     *   the screen with a fresh redraw in process, with no capture tool
     *   (tests/headless/test_selection_look_pixels.tcl). Slots are 0-7.
     *     take <slot>      capture xctx->window into the slot (replacing it) after a cairo flush
     *                      and an XSync, so every request already issued is in; returns "w h"
     *     diff <a> <b>     the pixels that differ between two captures of one size and their
     *                      bounding box, "n x1 y1 x2 y2" (all four -1 when n is 0)
     *     colors <a> <b>   the colours capture b holds where it differs from capture a, as
     *                      #rrggbb count pairs, most frequent first (TrueColor visuals only)
     *     pixels <slot> <x> <y> <w> <h>  the colours of a rectangle of one capture, row by
     *                      row, as #rrggbb, clipped to the capture (TrueColor visuals only)
     *     free             release every capture
     *   Never used in production. */
    else if(!strcmp(argv[1], "window_snapshot"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(scheduler_needs_x_reject(interp, "window_snapshot")) return TCL_ERROR;
      if(argc < 3) {
        Tcl_SetResult(interp, "xschem window_snapshot: take|diff|colors|pixels|free", TCL_STATIC);
        return TCL_ERROR;
      }
#if defined(__unix__)
      if(!strcmp(argv[2], "free")) {
        int i;
        for(i = 0; i < WIN_SNAP_SLOTS; ++i) win_snap_free(i);
        Tcl_ResetResult(interp);
      }
      else if(!strcmp(argv[2], "take") && argc > 3) {
        int i;
        char s[64];
        XWindowAttributes wa;
        if((i = win_snap_slot(interp, argv[3], 0)) < 0) return TCL_ERROR;
        win_snap_free(i);
        #if HAS_CAIRO==1
        if(xctx->cairo_sfc) cairo_surface_flush(xctx->cairo_sfc);
        if(xctx->cairo_save_sfc) cairo_surface_flush(xctx->cairo_save_sfc);
        #endif
        XSync(display, False);
        if(!xctx->window || !XGetWindowAttributes(display, xctx->window, &wa) ||
           wa.width <= 0 || wa.height <= 0 || wa.map_state != IsViewable) {
          Tcl_SetResult(interp, "xschem window_snapshot: the window is not viewable", TCL_STATIC);
          return TCL_ERROR;
        }
        win_snap_img[i] = XGetImage(display, xctx->window, 0, 0, (unsigned int)wa.width,
                                    (unsigned int)wa.height, AllPlanes, ZPixmap);
        if(!win_snap_img[i]) {
          Tcl_SetResult(interp, "xschem window_snapshot: XGetImage failed", TCL_STATIC);
          return TCL_ERROR;
        }
        my_snprintf(s, S(s), "%d %d", wa.width, wa.height);
        Tcl_SetResult(interp, s, TCL_VOLATILE);
      }
      else if((!strcmp(argv[2], "diff") || !strcmp(argv[2], "colors")) && argc > 4) {
        int a, b, x, y, w, h, colors = !strcmp(argv[2], "colors");
        int bx1 = -1, by1 = -1, bx2 = -1, by2 = -1;
        long n = 0, k, m;
        unsigned long *pv = NULL;
        Win_snap_count *cnt = NULL;
        char s[128];
        if((a = win_snap_slot(interp, argv[3], 1)) < 0) return TCL_ERROR;
        if((b = win_snap_slot(interp, argv[4], 1)) < 0) return TCL_ERROR;
        w = win_snap_img[a]->width; h = win_snap_img[a]->height;
        if(w != win_snap_img[b]->width || h != win_snap_img[b]->height) {
          Tcl_SetResult(interp, "xschem window_snapshot: the two captures differ in size", TCL_STATIC);
          return TCL_ERROR;
        }
        if(colors && visual->class != TrueColor) {
          Tcl_SetResult(interp, "xschem window_snapshot: colours need a TrueColor visual", TCL_STATIC);
          return TCL_ERROR;
        }
        if(colors) pv = my_malloc(_ALLOC_ID_, sizeof(unsigned long) * (size_t)w * (size_t)h);
        for(y = 0; y < h; ++y) for(x = 0; x < w; ++x) {
          unsigned long pb = XGetPixel(win_snap_img[b], x, y);
          if(XGetPixel(win_snap_img[a], x, y) == pb) continue;
          if(colors) pv[n] = pb;
          ++n;
          if(bx1 < 0 || x < bx1) bx1 = x;
          if(by1 < 0) by1 = y;
          if(x > bx2) bx2 = x;
          by2 = y;
        }
        if(!colors) {
          my_snprintf(s, S(s), "%ld %d %d %d %d", n, bx1, by1, bx2, by2);
          Tcl_SetResult(interp, s, TCL_VOLATILE);
        } else {
          Tcl_Obj *res = Tcl_NewListObj(0, NULL);
          qsort(pv, (size_t)n, sizeof(unsigned long), win_snap_cmp_ul);
          if(n > 0) cnt = my_malloc(_ALLOC_ID_, sizeof(Win_snap_count) * (size_t)n);
          for(m = 0, k = 0; k < n; ++k) {
            if(m > 0 && cnt[m - 1].pix == pv[k]) { cnt[m - 1].n++; continue; }
            cnt[m].pix = pv[k]; cnt[m].n = 1; ++m;
          }
          if(m > 0) qsort(cnt, (size_t)m, sizeof(Win_snap_count), win_snap_cmp_count);
          for(k = 0; k < m; ++k) {
            win_snap_rgb(cnt[k].pix, s, S(s));
            Tcl_ListObjAppendElement(interp, res, Tcl_NewStringObj(s, -1));
            Tcl_ListObjAppendElement(interp, res, Tcl_NewLongObj(cnt[k].n));
          }
          my_free(_ALLOC_ID_, &pv);
          if(cnt) my_free(_ALLOC_ID_, &cnt);
          Tcl_SetObjResult(interp, res);
        }
      }
      else if(!strcmp(argv[2], "pixels") && argc > 7) {
        int i, x, y, x0, y0, x1, y1;
        char s[16];
        Tcl_Obj *res;
        if((i = win_snap_slot(interp, argv[3], 1)) < 0) return TCL_ERROR;
        if(visual->class != TrueColor) {
          Tcl_SetResult(interp, "xschem window_snapshot: colours need a TrueColor visual", TCL_STATIC);
          return TCL_ERROR;
        }
        if(win_snap_region(interp, argv + 4, &x0, &y0, &x1, &y1) < 0) return TCL_ERROR;
        if(x0 < 0) x0 = 0;
        if(y0 < 0) y0 = 0;
        if(x1 > win_snap_img[i]->width) x1 = win_snap_img[i]->width;
        if(y1 > win_snap_img[i]->height) y1 = win_snap_img[i]->height;
        res = Tcl_NewListObj(0, NULL);
        for(y = y0; y < y1; ++y) for(x = x0; x < x1; ++x) {
          win_snap_rgb(XGetPixel(win_snap_img[i], x, y), s, S(s));
          Tcl_ListObjAppendElement(interp, res, Tcl_NewStringObj(s, -1));
        }
        Tcl_SetObjResult(interp, res);
      }
      else {
        Tcl_SetResult(interp, "xschem window_snapshot: take <slot> | diff <a> <b> | "
                      "colors <a> <b> | pixels <slot> <x> <y> <w> <h> | free", TCL_STATIC);
        return TCL_ERROR;
      }
#else
      Tcl_SetResult(interp, "xschem window_snapshot: needs a unix build", TCL_STATIC);
      return TCL_ERROR;
#endif
    }
    /* windows
     *   List open schematic contexts, one Tcl sublist each:
     *     {win_path top_path group xwindow current_name number}
     *   'group' is the owning top-level ("." for the main window). 'number' is the
     *   Cadence-style stable window number (doc/claude/specs/window_numbering.md). Read-only
     *   introspection seam for multi-window / detach
     *   (doc/claude/specs/multi_window_detach.md). In Phase 0 group == top_path (the owning
     *   toplevel); per-window tab grouping (Phase 1) refines it. */
    else if(!strcmp(argv[1], "windows"))
    {
      int i;
      Xschem_ctx *ctx;
      /* build the result as a proper Tcl list of 5-element sublists so a schematic
       * name containing braces/spaces can't break the list structure (issue 0022) */
      Tcl_Obj *result = Tcl_NewListObj(0, NULL);
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
        const char *wp, *tp, *nm;
        char xwin[32], wnum[16];
        int lvl;
        Tcl_Obj *entry, *hier;
        ctx = get_window_ctx(i, &wp);
        if(!ctx) continue;
        tp = (ctx->top_path && ctx->top_path[0]) ? ctx->top_path : ".";
        nm = ctx->sch[ctx->currsch] ? ctx->sch[ctx->currsch] : "";
        my_snprintf(xwin, S(xwin), "%lu", (unsigned long)ctx->window);
        my_snprintf(wnum, S(wnum), "%d", ctx->window_number);
        /* the window's whole hierarchy STACK, sch[0] (the top) .. sch[currsch] (what
         * is on screen). 'current_name' above is only the last element, so a window
         * DESCENDED into a design was invisible to every "which window holds X?"
         * scan -- issue 0168, where ASE-L's Results > Direct Plot re-opened the top
         * elsewhere instead of picking in the window the user had navigated. */
        hier = Tcl_NewListObj(0, NULL);
        for(lvl = 0; lvl <= ctx->currsch && lvl < CADMAXHIER; ++lvl) {
          Tcl_ListObjAppendElement(interp, hier,
            Tcl_NewStringObj(ctx->sch[lvl] ? ctx->sch[lvl] : "", -1));
        }
        /* {win_path top_path group xwindow current_name number hier}; group == tp for
         * now (Phase 0). 'number' is the Cadence-style stable window number
         * (doc/claude/specs/window_numbering.md) appended as a 6th trailing field,
         * 'hier' the stack above as a 7th. Both are APPENDED, so every existing
         * `lindex $e 0..5` consumer is unaffected. */
        entry = Tcl_NewListObj(0, NULL);
        Tcl_ListObjAppendElement(interp, entry, Tcl_NewStringObj(wp, -1));
        Tcl_ListObjAppendElement(interp, entry, Tcl_NewStringObj(tp, -1));
        Tcl_ListObjAppendElement(interp, entry, Tcl_NewStringObj(tp, -1));
        Tcl_ListObjAppendElement(interp, entry, Tcl_NewStringObj(xwin, -1));
        Tcl_ListObjAppendElement(interp, entry, Tcl_NewStringObj(nm, -1));
        Tcl_ListObjAppendElement(interp, entry, Tcl_NewStringObj(wnum, -1));
        Tcl_ListObjAppendElement(interp, entry, hier);
        Tcl_ListObjAppendElement(interp, result, entry);
      }
      Tcl_SetObjResult(interp, result);
    }
    /* wire_coord n
     *   return 4 coordinates of wire[n] */
    else if(!strcmp(argv[1], "wire_coord"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        char *r = NULL;
        int n = atoi(argv[2]);
        if(n >= 0 && n < xctx->wires) {  /* was n > 0: wire index 0 was unqueryable */
          xWire * const wire = xctx->wire;
          my_mstrcat(_ALLOC_ID_, &r, dtoa(wire[n].x1), " ", NULL);
          my_mstrcat(_ALLOC_ID_, &r, dtoa(wire[n].y1), " ", NULL);
          my_mstrcat(_ALLOC_ID_, &r, dtoa(wire[n].x2), " ", NULL);
          my_mstrcat(_ALLOC_ID_, &r, dtoa(wire[n].y2), NULL);
          Tcl_SetResult(interp, r, TCL_VOLATILE);
        }
      }
    }
    /* wire_id n
     *   return the session-stable id of wire[n], or -1 if n is out of range.
     *   Ids are stamped at wire creation (store.c), never reused within a
     *   window/tab session and not persisted in .sch files. Resolve back
     *   with `xschem wire_index id` */
    else if(!strcmp(argv[1], "wire_id"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        int n = atoi(argv[2]);
        if(n >= 0 && n < xctx->wires) {
          char s[30];
          my_snprintf(s, S(s), "%u", xctx->wire[n].id);
          Tcl_SetResult(interp, s, TCL_VOLATILE);
        } else {
          Tcl_SetResult(interp, "-1", TCL_STATIC);
        }
      }
    }
    /* wire_index id
     *   return the current array index of the wire whose session-stable id
     *   (see `xschem wire_id`) is given, or -1 if no live wire carries that
     *   id (deleted, or invalidated by a disk-undo restore) */
    else if(!strcmp(argv[1], "wire_index"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 2) {
        unsigned int id = (unsigned int)strtoul(argv[2], NULL, 10);
        Tcl_SetResult(interp, my_itoa(wire_index_from_id(id)), TCL_VOLATILE);
      }
    }
    /* wire [x1 y1 x2 y2] [pos] [prop] [sel]
     *   wire
     *   wire gui
     *   Place a new wire
     *   if 'pos' is given insert at given position in wire array, -1 (default)
     *   appends. 'pos' must be -1 or 0 ... number of wires; any other position
     *   is refused with an error and nothing is stored.
     *   if no coordinates are given start a GUI wire placement
     *   if `gui` argument is given start a GUI placement of a wire with 1st point
     *   starting from current mouse coordinates */
    else if(!strcmp(argv[1], "wire"))
    {
      double x1,y1,x2,y2;
      int pos = -1, save, sel = 0;
      const char *prop=NULL;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(scheduler_readonly_reject(interp, "wire")) return TCL_ERROR;
      if(argc > 5) {
        x1=atof(argv[2]);
        y1=atof(argv[3]);
        x2=atof(argv[4]);
        y2=atof(argv[5]);
        ORDER(x1,y1,x2,y2);
        /* issue 1719: a position outside -1, 0 .. count is refused, see scheduler_insert_pos() */
        if(argc > 6 && !scheduler_insert_pos(interp, "wire", argv[6], xctx->wires, "wires",
             "wire x1 y1 x2 y2 [pos] [prop] [sel]", &pos)) return TCL_ERROR;
        if(argc > 7) prop = argv[7];
        if(argc > 8) sel = atoi(argv[8]);
        xctx->push_undo();
        storeobject(pos, x1,y1,x2,y2,WIRE,0,(short)sel,prop);
        if(sel) xctx->need_reb_sel_arr=1;
        xctx->prep_hi_structs=0;
        xctx->prep_net_structs=0;
        xctx->prep_hash_wires=0;
        save = xctx->draw_window; xctx->draw_window = 1;
        drawline(WIRELAYER,NOW, x1,y1,x2,y2, 0.0, 0, NULL);
        xctx->draw_window = save;
        /* W3: a scripted wire may pass under existing pins/net-labels -> split it into
         * inter-attachment segments (maintain = split + pin-aware merge). Gated on
         * autotrim_wires; undo pushed by the wire command above. See wire_segment_splitting.md. */
        if(tclgetboolvar("autotrim_wires")) maintain_wire_segments();
        set_modify(1);
      }
      else if(argc > 2 && !strcmp(argv[2], "gui")) {
        int prev_state;
        int infix_interface = tclgetboolvar("infix_interface");
        /* issue 0243 F2 -- see leave_placement_for() (callback.c). Only the ARM forms below gate:
         * the `argc > 5` coordinate form above commits a wire outright and is the replay seam. */
        leave_shape_draw_for("Wire");   /* issue 0269 -- phase 3, the SHAPE twin: see leave_shape_draw_for() (callback.c) */
        leave_other_draw_for("Wire", 1);   /* issue 2115: a line begun is given up */
        if(!leave_placement_for("Wire")) return TCL_OK;
        if(!leave_merge_for("Wire")) return TCL_OK;   /* issue 0265 -- phase 4, see the `line gui`
                                                       * arm above for the branch discipline */
        prev_state = xctx->ui_state;
        if(infix_interface) {
          start_wire(xctx->mousex_snap, xctx->mousey_snap);
          if(prev_state == STARTWIRE) {
            tcleval("set constr_mv 0" );
            xctx->constr_mv=0;
          }
        } else {
          xctx->last_command = 0;
          xctx->ui_state |= MENUSTART;
          xctx->ui_state2 = MENUSTARTWIRE;
        }
      } else {
        leave_shape_draw_for("Wire");   /* issue 0269 -- phase 3, the SHAPE twin: see leave_shape_draw_for() (callback.c) */
        leave_other_draw_for("Wire", 1);   /* issue 2115: a line begun is given up */
        if(!leave_placement_for("Wire")) return TCL_OK;  /* issue 0243 F2 */
        if(!leave_merge_for("Wire")) return TCL_OK;      /* issue 0265 -- phase 4 */
        xctx->last_command = 0;
        xctx->ui_state |= MENUSTART;
        xctx->ui_state2 = MENUSTARTWIRE;
      }
    }
    /* wire_cut [x y] [noalign]
     *   start a wire cut operation. Point the mouse in the middle of a wire and
     *   Alt-click right button.
     *   if x and y are given cut wire at given point
     *   if noalign is given and is set to 'noalign' do not align the cut point to closest snap point */
    else if(!strcmp(argv[1], "wire_cut"))
    {
      /* Refactor B atom 17: SPLIT on the coord form. Only the SCRIPTED/replay coord form
       * (argc>3 -- `xschem wire_cut x y [noalign]`) is a mutation and crosses the boundary;
       * the no-coord GESTURE-START form (`xschem wire_cut [noalign]`, the two Alt-Right menu
       * items) ARMS ui_state and mutates NOTHING, so it stays RAW here and logs NOTHING --
       * exactly the rotate/flip STARTMOVE-stays-raw split (the during-gesture arm is silent,
       * the standalone/scripted form crosses). The !xctx guard covers the gesture-START path
       * (it dereferences xctx->ui_state); the coord form re-checks it inside perform_action
       * (harmless redundancy). The interactive Alt-Right cut COMPLETION lives in callback.c
       * (break_wires_at_point at mousex/y_snap) and stays RAW+silent under option (A) -- a
       * pre-existing 0069-class gesture-drop gap, deferred to a follow-up (audit §37). */
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      if(argc > 3) {
        return perform_action("wire_cut", argc, argv);   /* the scripted/replay coord MUTATION */
      } else {                                            /* gesture START: arms ui_state, no mutation, no log */
        int i, align = 1;
        for(i = 2; i < argc; i++) {
          if(!strcmp(argv[i], "noalign")) align = 0;
        }
        xctx->ui_state |= MENUSTART;
        xctx->ui_state2 = align ? MENUSTARTWIRECUT : MENUSTARTWIRECUT2;
        Tcl_ResetResult(interp);
      }
    }

    else { *cmd_found = 0;}
  return TCL_OK;
}

/* `xschem x...` commands, moved verbatim from the xschem() dispatcher
 * (dispatcher decomposition batch 3). Sets *cmd_found = 0 when argv[1]
 * matches no command in this group; early returns propagate unchanged. */
static int xschem_cmds_x(Tcl_Interp *interp, int argc, const char *argv[], int *cmd_found)
{
    #ifdef HAS_XCB
    /* xcb_info
     *   For debug */
    if(!strcmp(argv[1], "xcb_info"))
    {
      dbg(0, "maximum xcb req length=%u\n", xcb_get_maximum_request_length(xcb_conn));
    }
    else { *cmd_found = 0;}
    #endif
  return TCL_OK;
}

/* `xschem z...` commands, moved verbatim from the xschem() dispatcher
 * (dispatcher decomposition batch 3). Sets *cmd_found = 0 when argv[1]
 * matches no command in this group; early returns propagate unchanged. */
static int xschem_cmds_z(Tcl_Interp *interp, int argc, const char *argv[], int *cmd_found)
{
    /* zoom_box [x1 y1 x2 y2] [factor]
     *   Zoom to specified coordinates, if 'factor' is given reduce view (factor < 1.0)
     *   or add border (factor > 1.0)
     *   If no coordinates are given start GUI zoom box operation */
    if(!strcmp(argv[1], "zoom_box"))
    {
      double x1, y1, x2, y2, factor;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      dbg(1, "scheduler(): xschem zoom_box: argc=%d, argv[2]=%s\n", argc, argv[2]);
      if(argc==6 || argc == 7) {
        x1 = atof(argv[2]);
        y1 = atof(argv[3]);
        x2 = atof(argv[4]);
        y2 = atof(argv[5]);
        if(argc == 7) factor = atof(argv[6]);
        else          factor = 1.;
        if(factor == 0.) factor = 1.;
        zoom_box(x1, y1, x2, y2, factor);
        change_linewidth(-1.);
        draw();
      }
      else {
        /* ISSUE 0272 -- the ARM branch, which carried no gate of any kind until phase 3 (the
         * coordinate form above is a pure commit and stays ungated). Measured: `xschem wire gui`
         * + `xschem zoom_box` -> ui_state 65537. A zoom box owns the next click exactly as an
         * edit shape does, so leaving one armed under a fresh gesture steals that click --
         * which is why the zoom box is inside abort_shape_draw() at all (ratified 2026-08-09). */
        leave_shape_draw_for("Zoom box");
        leave_wire_draw_for("Zoom box");
        leave_placement_for("Zoom box");
        leave_merge_for("Zoom box");
        xctx->ui_state |= MENUSTART;
        xctx->ui_state2 = MENUSTARTZOOM;
      }
      Tcl_ResetResult(interp);
    }

    /* zoom_full [center|nodraw|nolinewidth]
     *   Set full view.
     *   If 'center' is given center vire instead of lower-left align
     *   If 'nodraw' is given don't redraw
     *   If 'nolinewidth]' is given don't reset line widths. */
    else if(!strcmp(argv[1], "zoom_full"))
    {
      int i, flags = 1;
      int draw = 1;
      double shrink = 0.97;
      char * endptr;
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      for(i = 2; i < argc; ++i) {
        if(!strcmp(argv[i], "center")) flags  |= 2;
        else if(!strcmp(argv[i], "nodraw")) draw = 0;
        else if(!strcmp(argv[i], "nolinewidth")) flags &= ~1;
        else {
          shrink = strtod(argv[i], &endptr);
          if(endptr == argv[i]) shrink = 1.0;
        }
      }
      if(tclgetboolvar("zoom_full_center")) flags |= 2;
      zoom_full(draw, 0, flags, shrink);
      Tcl_ResetResult(interp);
    }

    /* zoom_hilighted
     *   Zoom to highlighted objects */
    else if(!strcmp(argv[1], "zoom_hilighted"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      zoom_full(1, 2, 1 + 2 * tclgetboolvar("zoom_full_center"), 0.97);
      Tcl_ResetResult(interp);
    }

    /* zoom_in
     *   Zoom in drawing */
    else if(!strcmp(argv[1], "zoom_in"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      view_zoom(0.0);
      Tcl_ResetResult(interp);
    }

    /* zoom_out
     *   Zoom out drawing */
    else if(!strcmp(argv[1], "zoom_out"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      view_unzoom(0.0);
      Tcl_ResetResult(interp);
    }

    /* zoom_selected
     *   Zoom to selection */
    else if(!strcmp(argv[1], "zoom_selected"))
    {
      if(!xctx) {Tcl_SetResult(interp, not_avail, TCL_STATIC); return TCL_ERROR;}
      zoom_full(1, 1, 1 + 2 * tclgetboolvar("zoom_full_center"), 0.97);
      Tcl_ResetResult(interp);
    }
    else { *cmd_found = 0;}
  return TCL_OK;
}

/* ---------------------------------------------------------------------------
 * tclgetcadsnap(): exactly what tclgetdoublevar("cadsnap") returns, without paying a
 * Tcl_GetVar hash lookup plus an atof_spice() sscanf on every call.
 *
 * WHY: the fluid-wiring predicates (point_near_pin, fluid_pin_on_seg, ... in move.c) read
 * the snap inside instance-pin x wire-segment loops, so every drag frame re-read and
 * re-parsed one constant a number of times that grows with pins times wire segments. That
 * was most of a drag frame's cost on ordinary pages; the measurement is
 * doc/claude/drag_perf_batch/receipts/A-fix.md, and the fence that would catch a
 * per-iteration Tcl read coming back, at the sites its live drag steps reach, is
 * tests/headless/test_drag_tclvar_reads.tcl.
 *
 * HOW IT IS KEPT FRESH -- four invalidations, each covering what the others cannot (the two
 * shapes none of them covers are listed at the end):
 *  1. A Tcl trace on ::cadsnap for WRITES and UNSETS drops the cache the moment the
 *     variable changes, whoever changes it: `set cadsnap`, `xschem set cadsnap`, the snap
 *     dialog and statusbar entry, an rc file, restore_ctx's per-tab/per-window `set`, an
 *     upvar alias, a Tcl script run by a tcleval() in the middle of a drag. Tcl itself
 *     enumerates the writers, so there is no list here to fall out of date. An unset takes
 *     every trace on the variable with it (TCL_TRACE_DESTROYED); the next read that finds
 *     the variable re-installs ours before it caches anything.
 *  2. Every entry into the `xschem` command (the one Tcl -> C door, xinit.c) drops it too.
 *     Tcl runs a variable's write traces most-recent-first, so a write trace somebody
 *     added AFTER ours would run before ours has dropped the cache; if that trace body
 *     called back into C it could only do so through `xschem`, which re-reads. The cost
 *     is one real read per xschem command at most, never one per loop iteration. Between
 *     commands, 4 below has already emptied the cache, so this one matters for an `xschem`
 *     command run from Tcl in the middle of another C command (row S2b of the fence).
 *  3. C writes ::cadsnap through tclsetcadsnap(), below, which drops it after the write
 *     returns (the one other C-initiated write, Tcl_AppInit's startup `set_ne`, runs before
 *     any trace can exist). Tcl runs a trace with every trace on that variable disabled, so
 *     a write made INSIDE some other write trace on ::cadsnap fires none, ours included;
 *     when the outer writer was C, that writer re-reads because of this one.
 *  4. Every EXIT from the `xschem` command drops it as well (after the dispatch switch in
 *     xschem(); the one earlier return, for a missing subcommand, reads nothing). This is
 *     for the case 3 leaves open: an OLDER write trace runs after ours has dropped the
 *     cache, so if its body runs an `xschem` command that reads the snap (refilling the
 *     cache) and THEN rewrites ::cadsnap, that rewrite fires nothing. When the outer writer
 *     was Tcl running inside a C command (a read trace on another variable, mid-drag), no
 *     `xschem` entry and no C writer come next; dropping the cache on the nested command's
 *     way out is what makes the outer command's next read fresh. Row S7 of the fence.
 * THE ORDER INSIDE tclgetcadsnap(), and why: read the variable FIRST; if there is none,
 * take the uncached path and arm nothing; only then arm the trace if it is not armed; then
 * cache. (a) Arming after the read re-arms a trace the read itself destroyed: a READ trace
 * on ::cadsnap that unsets and recreates it runs inside our Tcl_GetVar, and armed before
 * the read we would cache the new value with no trace left on it (row S8). (b) Never
 * arming on a missing variable leaves no undefined-but-traced ::cadsnap behind; Tcl
 * refuses to make a traced name an upvar alias, so `upvar #0 other cadsnap` after an
 * `unset ::cadsnap` would fail where it succeeds without the cache (row S9). The value is
 * parsed before the trace call, so nothing runs between Tcl_GetVar and atof_spice().
 * A read that finds no variable is never cached: it goes through tclgetdoublevar() so
 * the dbg() message, the interp error result and the 0.0 are exactly as before.
 * What this does NOT see, both needing Tcl run from inside a C command (a trace, or a
 * tcleval) that does something nothing in the tree does; in each the rest of THAT C command
 * keeps the old value and the next `xschem` command reads the new one (2 and 4):
 *  - a write made by the body of a READ trace on ::cadsnap runs with our trace disabled.
 *    Fired by our own Tcl_GetVar it is simply the value we read; fired by a Tcl read of
 *    ::cadsnap in the middle of a C command, nothing drops the cache;
 *  - re-pointing an upvar alias: if ::cadsnap has been made an alias (`upvar #0 x cadsnap`),
 *    our trace sits on the variable it named when we armed it, so `upvar #0 y cadsnap`
 *    fires nothing, and a later write through the alias in the middle of a C command lands
 *    on y, where we have no trace.
 * Nothing in the tree puts a trace on ::cadsnap, unsets it or aliases it. The measurement
 * of both is doc/claude/drag_perf_batch/receipts/A2-fix.md. */
static double cadsnap_cache = 0.0;  /* atof_spice() of ::cadsnap at the last real read */
static int cadsnap_cache_ok = 0;    /* 1: cadsnap_cache is current; 0: next read goes to Tcl */
static int cadsnap_traced = 0;      /* 1: cadsnap_trace() is installed on ::cadsnap */

static char *cadsnap_trace(ClientData cd, Tcl_Interp *ip, const char *n1, const char *n2, int flags)
{
  (void)cd; (void)ip; (void)n1; (void)n2;
  cadsnap_cache_ok = 0;
  if(flags & (TCL_TRACE_DESTROYED | TCL_INTERP_DESTROYED)) cadsnap_traced = 0;
  return NULL;
}

double tclgetcadsnap(void)
{
  const char *p;
  double v;
  if(cadsnap_cache_ok) return cadsnap_cache;
  p = Tcl_GetVar(interp, "cadsnap", TCL_GLOBAL_ONLY); /* read FIRST: see THE ORDER, above */
  if(!p) return tclgetdoublevar("cadsnap"); /* no variable: the uncached path, no trace (b) */
  v = atof_spice(p);                        /* tclgetdoublevar()'s own conversion */
  if(!cadsnap_traced) {                     /* after the read: re-arms one the read destroyed (a) */
    if(Tcl_TraceVar2(interp, "cadsnap", NULL, TCL_GLOBAL_ONLY | TCL_TRACE_WRITES | TCL_TRACE_UNSETS,
                     cadsnap_trace, NULL) != TCL_OK) {
      return v;                             /* untraceable (not reachable for a global scalar): never cache */
    }
    cadsnap_traced = 1;
  }
  cadsnap_cache = v;
  cadsnap_cache_ok = 1;
  return cadsnap_cache;
}

/* the only way C writes ::cadsnap: tclsetdoublevar() then invalidation 3 of tclgetcadsnap() */
void tclsetcadsnap(double value)
{
  tclsetdoublevar("cadsnap", value);
  cadsnap_cache_ok = 0;
}

/* nesting depth of xschem() (a C verb can run Tcl that calls xschem again): 0 while the OUTERMOST
 * command is returning, which is where fluid_reroute_orphan_check() (move.c, issue 1716) runs */
static int xschem_depth = 0;

int xschem(ClientData clientdata, Tcl_Interp *interp, int argc, const char * argv[])
{
 int cmd_found = 1;
 int retcode = TCL_OK;

 cadsnap_cache_ok = 0; /* invalidation 2 of tclgetcadsnap(), above */
 Tcl_ResetResult(interp);
 if(argc < 2) {
   Tcl_SetResult(interp, "Missing arguments.", TCL_STATIC);
   return TCL_ERROR;
 }
 ++xschem_depth;
 if(debug_var>=2) {
   int i;
   fprintf(errfp, "xschem():");
   for(i=0; i<argc; ++i) {
     fprintf(errfp, "%s ", argv[i]);
   }
   fprintf(errfp, "\n");
 }
 /* issue 0242 tripwire -- see check_placement_preview_invariant() (callback.c). The scripted
  * twin of the callback() call site: every Tcl-driven actor (tests, menus, the modeless form
  * procs, a user's rc) enters here, so a door opened from Tcl is caught even with no GUI. */
 check_placement_preview_invariant("xschem()");
 /*
  * ********** xschem commands  IN SORTED ORDER !!! *********
  */
  switch(argv[1][0]) {
    case 'a': /*----------------------------------------------*/
    retcode = xschem_cmds_a(interp, argc, argv, &cmd_found);
    break;
    case 'b': /*----------------------------------------------*/
    retcode = xschem_cmds_b(interp, argc, argv, &cmd_found);
    break;
    case 'c': /*----------------------------------------------*/
    retcode = xschem_cmds_c(interp, argc, argv, &cmd_found);
    break;
    case 'd': /*----------------------------------------------*/
    retcode = xschem_cmds_d(interp, argc, argv, &cmd_found);
    break;
    case 'e': /*----------------------------------------------*/
    retcode = xschem_cmds_e(interp, argc, argv, &cmd_found);
    break;
    case 'f': /*----------------------------------------------*/
    retcode = xschem_cmds_f(interp, argc, argv, &cmd_found);
    break;
    case 'g': /*----------------------------------------------*/
    retcode = xschem_cmds_g(interp, argc, argv, &cmd_found);
    break;
    case 'h': /*----------------------------------------------*/
    retcode = xschem_cmds_h(interp, argc, argv, &cmd_found);
    break;
    case 'i': /*----------------------------------------------*/
    retcode = xschem_cmds_i(interp, argc, argv, &cmd_found);
    break;
    case 'l': /*----------------------------------------------*/
    retcode = xschem_cmds_l(interp, argc, argv, &cmd_found);
    break;
    case 'm': /*----------------------------------------------*/
    retcode = xschem_cmds_m(interp, argc, argv, &cmd_found);
    break;
    case 'n': /*----------------------------------------------*/
    retcode = xschem_cmds_n(interp, argc, argv, &cmd_found);
    break;
    case 'o': /*----------------------------------------------*/
    retcode = xschem_cmds_o(interp, argc, argv, &cmd_found);
    break;
    case 'p': /*----------------------------------------------*/
    retcode = xschem_cmds_p(interp, argc, argv, &cmd_found);
    break;
    case 'r': /*----------------------------------------------*/
    retcode = xschem_cmds_r(interp, argc, argv, &cmd_found);
    break;
    case 's': /*----------------------------------------------*/
    retcode = xschem_cmds_s(interp, argc, argv, &cmd_found);
    break;
    case 't': /*----------------------------------------------*/
    retcode = xschem_cmds_t(interp, argc, argv, &cmd_found);
    break;
    case 'u': /*----------------------------------------------*/
    retcode = xschem_cmds_u(interp, argc, argv, &cmd_found);
    break;
    case 'v': /*----------------------------------------------*/
    retcode = xschem_cmds_v(interp, argc, argv, &cmd_found);
    break;
    case 'w': /*----------------------------------------------*/
    retcode = xschem_cmds_w(interp, argc, argv, &cmd_found);
    break;
    case 'x': /*----------------------------------------------*/
    retcode = xschem_cmds_x(interp, argc, argv, &cmd_found);
    break;
    case 'z': /*----------------------------------------------*/
    retcode = xschem_cmds_z(interp, argc, argv, &cmd_found);
    break;
    default:
    cmd_found = 0;
    break;
  } /* switch */
  /* issue 1716: the verb is done -- did it orphan a live fluid drag and leave its document in place?
   * Before the cache drop below, so any read the declaration makes cannot outlive this command. */
  /* selection dim (doc/claude/specs/selection_dim.md): the outermost verb is done; if it emptied
   * the selection, made one, or changed the setting, the frame in the window is repainted to
   * match. Three tests and out while the feature is not in use (sel_dim_sync(), xinit.c).
   * BEFORE the depth goes to 0: the repaint evaluates Tcl (a symbol's tcleval() text), that Tcl
   * runs xschem commands, and each of them must come back to a depth of 1 and not to this line. */
  if(xschem_depth == 1) sel_dim_sync();
  if(--xschem_depth == 0) fluid_reroute_orphan_check();
  cadsnap_cache_ok = 0; /* invalidation 4 of tclgetcadsnap(), above: on the way out as well */
  if(retcode != TCL_OK) return retcode;
  if(!cmd_found) {
    Tcl_AppendResult(interp, "xschem ", argv[1], ": invalid command.", NULL);
    return TCL_ERROR;
  }
  return TCL_OK;
}

double tclgetdoublevar(const char *s)
{
  const char *p;
  p = Tcl_GetVar(interp, s, TCL_GLOBAL_ONLY | TCL_LEAVE_ERR_MSG);
  if(!p) {
    dbg(0, "%s\n", tclresult());
    return 0.0;
  }
  return atof_spice(p);
}

int tclgetintvar(const char *s)
{
  const char *p;
  p = Tcl_GetVar(interp, s, TCL_GLOBAL_ONLY | TCL_LEAVE_ERR_MSG);
  if(!p) {
    dbg(0, "%s\n", tclresult());
    return 0;
  }
  return atoi(p);
}

int tclgetboolvar(const char *s)
{
  int res;
  const char *p;
  p = Tcl_GetVar(interp, s, TCL_GLOBAL_ONLY | TCL_LEAVE_ERR_MSG);
  if(!p) {
    dbg(0, "%s\n", tclresult());
    return 0;
  }
  if(Tcl_GetBoolean(interp, p, &res) == TCL_ERROR) {
    dbg(0, "%s\n", tclresult());
    return 0;
  }
  return res;
}

const char *tclgetvar(const char *s)
{
  const char *p;
  p = Tcl_GetVar(interp, s, TCL_GLOBAL_ONLY | TCL_LEAVE_ERR_MSG);
  if(!p) {
    dbg(1, "%s\n", tclresult());
    return NULL;
  }
  return p;
}

const char *tcleval(const char str[])
{
  if(Tcl_GlobalEval(interp, str) != TCL_OK) {
    fprintf(errfp, "tcleval(): evaluation of script: %s failed\n", str);
    fprintf(errfp, "         : %s\n", Tcl_GetStringResult(interp));
    Tcl_ResetResult(interp);
  }
  return Tcl_GetStringResult(interp);
}
const char *tclresult(void)
{
  return Tcl_GetStringResult(interp);
}

void tclsetvar(const char *s, const char *value)
{
  if(!Tcl_SetVar(interp, s, value, TCL_GLOBAL_ONLY)) {
    fprintf(errfp, "tclsetvar(): error setting variable %s to %s\n", s, value);
  }
}

void tclsetdoublevar(const char *s, const double value)
{
  char str[80];
  sprintf(str, "%.16g", value);
  if(!Tcl_SetVar(interp, s, str, TCL_GLOBAL_ONLY)) {
    fprintf(errfp, "tclsetdoublevar(): error setting variable %s to %g\n", s, value);
  }
}

void tclsetintvar(const char *s, const int value)
{
  char str[80];
  sprintf(str, "%d", value);
  if(!Tcl_SetVar(interp, s, str, TCL_GLOBAL_ONLY)) {
    fprintf(errfp, "tclsetintvar(): error setting variable %s to %d\n", s, value);
  }
}

void tclsetboolvar(const char *s, const int value)
{
  if(!Tcl_SetVar(interp, s, (value ? "1" : "0"), TCL_GLOBAL_ONLY)) {
    fprintf(errfp, "tclsetboolvar(): error setting variable %s to %d\n", s, value);
  }
}

/* Replacement for Tcl_VarEval, which despite being very useful is deprecated */
int tclvareval(const char *script, ...)
{
  char *str = NULL;
  int return_code;
  size_t size;
  const char *p;
  va_list args;

  va_start(args, script);
  size = my_strcat(_ALLOC_ID_, &str, script);
  while( (p = va_arg(args, const char *)) ) {
    size = my_strcat(_ALLOC_ID_, &str, p);
    dbg(2, "tclvareval(): p=%s, str=%s, size=%d\n", p, str, size);
  }
  dbg(2, "tclvareval(): script=%s, str=%s, size=%d\n", script, str ? str : "<NULL>", size);
  return_code = Tcl_EvalEx(interp, str, (Tcl_Size)size, TCL_EVAL_GLOBAL); /* Tcl_Size: no-op on 8.6 (=int), avoids >2GB truncation on Tcl 9 */
  va_end(args);
  if(return_code != TCL_OK) {
    dbg(0, "tclvareval(): error executing %s: %s\n", str, tclresult());
    Tcl_ResetResult(interp);
  }
  my_free(_ALLOC_ID_, &str);
  return return_code;
}
