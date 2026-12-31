/* File: actions.c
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
#include <errno.h> /* load_refused_there() */
#ifdef __unix__
#include <sys/wait.h>  /* waitpid */
#endif

void here(double i)
{
  dbg(0, "here %g\n", i);
}

/* super simple 32 bit hashing function for files
 * It is suppoded to be used on text files.
 * Calculates the same hash on windows (crlf) and unix (lf) text files.
 * If you want high collision resistance and
 * avoid 'birthday problem' collisions use a better hash function, like md5sum
 * or sha256sum
 */
unsigned int hash_file(const char *f, int skip_path_lines)
{
  FILE *fd;
  int i;
  size_t n;
  int cr = 0;
  unsigned int h=5381;
  char *line = NULL;
  fd = my_fopen(f, "r"); /* windows won't return \r in the lines and we chop them out anyway in the code */
  if(fd) {
    while((line = my_fgets(fd, &n))) {
      /* skip lines of type: '** sch_path: ...' or '-- sch_path: ...' or '// sym_path: ...'
       * skip also .include /path/to/some/file */
      if(skip_path_lines && n > 14) {
        if(!strncmp(line+2, " sch_path: ", 11) || !strncmp(line+2, " sym_path: ", 11) ) {
          my_free(_ALLOC_ID_, &line);
          continue;
        }
        if(!strncmp(line, ".include ", 9) || !strncmp(line, ".INCLUDE ", 9) ) {
          my_free(_ALLOC_ID_, &line);
          continue;
        }
      }
      for(i = 0; i < n; ++i) {
        /* skip CRs so hashes will match on unix / windows */
        if(line[i] == '\r') {
          cr = 1;
          continue;
        } else if(line[i] == '\n' && cr) {
          cr = 0;
        } else if(cr) { /* no skip \r if not followed by \n */
          cr = 0;
          h += (h << 5) + '\r';
        }
        h += (h << 5) + (unsigned char)line[i];
      }
      my_free(_ALLOC_ID_, &line);
    } /* while(line ....) */
    if(cr) h += (h << 5) + '\r'; /* file ends with \r not followed by \n: keep it */
    fclose(fd);
    return h;
  } else {
    dbg(0, "Can not open file %s\n", f);
  }
  return 0;
}

int there_are_floaters(void)
{
  int floaters = 0, k;
  for(k = 0; k < xctx->texts; k++) {
    if(xctx->text[k].flags & TEXT_FLOATER) {
      floaters = 1;
      dbg(1, "text %d is a floater\n", k);
      break;
    }
  }
  return floaters;
}

const char *get_text_floater(int i)
{
  const char *txt_ptr =  xctx->text[i].txt_ptr;
  if(xctx->text[i].flags & TEXT_FLOATER) {
    int inst = -1;
    const char *instname;

    if(!xctx->floater_inst_table.table) {
      floater_hash_all_names();
    }

    if(xctx->text[i].floater_instname)
      instname = xctx->text[i].floater_instname;
    else {
      instname = get_tok_value(xctx->text[i].prop_ptr, "name", 0);
      if(!xctx->tok_size) {
        instname = get_tok_value(xctx->text[i].prop_ptr, "floater", 0);
        if(xctx->tok_size && !strboolcmp(instname, "true")) instname = "true";
      }
    }
    inst = get_instance(instname);
    if(inst >= 0) {
      if(xctx->text[i].floater_ptr) {
        txt_ptr = xctx->text[i].floater_ptr;
      } else {
        /* cache floater translated text to avoid re-evaluating every time schematic is drawn */
        my_strdup2(_ALLOC_ID_, &xctx->text[i].floater_ptr, translate(inst, xctx->text[i].txt_ptr));
        txt_ptr = xctx->text[i].floater_ptr;
      }
      dbg(1, "floater: %s\n",txt_ptr);
    } else {
      /* do just a tcl substitution if floater does not reference an existing instance
       * (but name=something or floater=something attribute must be present) and text
       * matches tcleval(...) or contains '@' */
      if(strstr(txt_ptr, "tcleval(") == txt_ptr || strchr(txt_ptr, '@')) {
        /* my_strdup2(_ALLOC_ID_, &xctx->text[i].floater_ptr, tcl_hook2(xctx->text[i].txt_ptr)); */
        my_strdup2(_ALLOC_ID_, &xctx->text[i].floater_ptr, translate(-1, xctx->text[i].txt_ptr));
        txt_ptr = xctx->text[i].floater_ptr;
      }
    }
  }
  return txt_ptr;
}

/* Canonical read-only edit gate (issue 0041). Returns 1 -- refusing the edit, with a
 * single dbg/CIW notice -- when the current buffer is read-only, else 0. Woven into the
 * genuine-edit CORES (delete(), move_objects()/copy_objects() START) as a backstop BELOW
 * the scattered entry-point guards (readonly_block() for keyboard/menu, the 29
 * scheduler_readonly_reject() subcommand guards, the action-registry `mutates` flag), so
 * a mutation reaching a guarded core is refused by construction on ANY path -- the entry
 * guards become the fast-path UX, not the sole defense. Deliberately NOT applied at the
 * store/push_undo funnels: those also run during load / undo-restore / netlist-flatten,
 * which must not be blocked (there is no reliable "internal vs user edit" flag at that
 * level -- see doc/claude/issues/0041). `op` names the operation for the notice. */
int begin_edit(const char *op)
{
  if(!xctx || !xctx->readonly) return 0;
  dbg(1, "begin_edit(): read-only buffer, refused: %s\n", op ? op : "edit");
  if(has_x) tclvareval("if {[info procs ciw_echo] ne {}} {ciw_echo {read-only: ",
                       op ? op : "edit", " ignored}}", NULL);
  return 1;
}


/* issue 2308: IS THE RUN `id` LISTED AS A RUN UNDER WAY, by simulate_runs_under_way's own test
 * (xschem.tcl, issue 1998), read here from the variables that proc reads: the id is a whole
 * number, its pipe is open (execute(pipe,<id>)), and the first word of its command
 * (execute(cmd,<id>)) is not the first word of the `terminal` setting. A simulator in a
 * terminal window is listed nowhere and no door asks about it. A few variable reads and no
 * script, and only for a window that holds an id: set_modify() comes here at every edit. */
static int simulate_run_listed(const char *id)
{
  char key[64];
  const char *cmd, *term;
  const char **cv = NULL, **tv = NULL;
  Tcl_Size cn = 0, tn = 0; /* Tcl_Size, not int: see parse_net_hilight_styles(), hilight.c */
  int n, listed = 1;

  if(strlen(id) > 40 || Tcl_GetInt(NULL, id, &n) != TCL_OK) return 0;
  my_snprintf(key, S(key), "pipe,%s", id);
  if(!Tcl_GetVar2(interp, "execute", key, TCL_GLOBAL_ONLY)) return 0;
  my_snprintf(key, S(key), "cmd,%s", id);
  cmd = Tcl_GetVar2(interp, "execute", key, TCL_GLOBAL_ONLY);
  term = Tcl_GetVar(interp, "terminal", TCL_GLOBAL_ONLY);
  if(cmd && term && Tcl_SplitList(NULL, term, &tn, &tv) == TCL_OK && tn > 0 && tv[0][0] &&
     Tcl_SplitList(NULL, cmd, &cn, &cv) == TCL_OK && cn > 0 && !strcmp(cv[0], tv[0])) listed = 0;
  if(cv) Tcl_Free((char *)cv);
  if(tv) Tcl_Free((char *)tv);
  return listed;
}

/* issue 2308: IS A RUN OF THIS WINDOW'S Simulate BUTTON UNDER WAY THAT THE DOORS ASK ABOUT
 * (Ctrl-w by tab_runs_under_way, Quit by simulate_runs_under_way, xschem.tcl). Three things:
 * - the window holds the id `simulate` gave the run (tctx::<window>_simulate_id; the run's
 *   end takes it away);
 * - the run is listed as a run under way (simulate_run_listed() above): a simulator in the
 *   background. For an entry that opens a TERMINAL the answer is 0: an edit takes the mark
 *   off and a save forgets the id, as they always did, so the next press of Simulate opens a
 *   new terminal and the open one, with the session in it, stays;
 * - the window still shows, at its top level, the sheet it showed at the press
 *   (tctx::<window>_simulate_sheet, noted beside the id; a window that holds an id and no
 *   such note is told by the id alone). This is for a place that was given again: a tab or
 *   window that took a closed one's place finds that one's id under its own path, and is a
 *   window with no run (simulate_run_here, xschem.tcl, asks the same of a listed run's
 *   window by its path).
 * The note is written at every press and stays after the run's end and after its window was
 * closed: it is read only beside an id, and the id is what the run's end takes away. */
int simulate_run_here(void)
{
  char s[256];
  const char *v;

  my_snprintf(s, S(s), "tctx::%s_simulate_id", xctx->current_win_path);
  if(!(v = tclgetvar(s))) return 0;
  if(!simulate_run_listed(v)) return 0;
  my_snprintf(s, S(s), "tctx::%s_simulate_sheet", xctx->current_win_path);
  v = Tcl_GetVar(interp, s, TCL_GLOBAL_ONLY);
  return !v || !strcmp(v, xctx->sch[0] ? xctx->sch[0] : "");
}

/* mod:
 *   0 : clear modified flag, update title and tab names, upd. simulation button colors.
 *   1 : set modified flag, update title and tab names, upd. simulation button colors, rst floater caches.
 *   2 : clear modified flag, do nothing else.
 *   3 : set modified flag, do nothing else.
 *  -1 : set title, rst floater caches.
 *  -2 : rst floater caches, update simulation button colors (Simulate, Waves, Netlist).
 * If floaters are present set_modify(1) (after a modify operation) must be done before draw()
 * to invalidate cached floater string values  before redrawing
 * return 1 if floaters are found (mod==-2 or mod == 1 or mod == -1) */
int set_modify(int mod)
{
  int i, floaters = 0;
  int ro_suppress;
  int held;

  dbg(1, "set_modify(): %d, prev_set_modify=%d\n", mod, xctx->prev_set_modify);
  /* ISSUE 1716: a declaration of dirtiness made while xctx->modify_hold is set (a live fluid drag
   * step, or a refusable move END before its verdict -- see move_objects(), move.c) is NOT a user
   * edit yet: the gesture may still be cancelled or refused, and then the buffer must be exactly as
   * it was, flag and cellName~ file included. So a held mod 1/3 leaves the flag, modify_seq, the
   * autosave, the button colours and the title alone, and keeps only the floater/annotation cache
   * flush below (invalidating a cache is never wrong, and the live redraw relies on it). The gesture's
   * own END declares the edit, unheld, once it is accepted. */
  held = (xctx->modify_hold > 0 && (mod == 1 || mod == 3));

  /* A read-only buffer cannot hold unsaved edits, so never flag it modified: the '*'
   * title marker and the save-on-close prompt would be bogus (issue 0035 -- e.g. a
   * read-only browse window whose child auto-normalizes on load, or an on-disk mtime
   * change). Suppress only the modified flag (and the autosave backup), while keeping the
   * rest of a mod==1 call's side effects (Netlist/Simulate/Waves button refresh, floater
   * cache flush, title refresh) so a read-only window's UI does not go stale. External
   * on-disk changes are surfaced by the reload mechanism, not by faking modified. Genuine
   * edits can't reach here while read-only (blocked upstream); a pre-existing modified
   * flag from before the buffer was made read-only is left as-is. */
  ro_suppress = ((mod == 1 || mod == 3) && xctx->readonly);

  /* set modify state */
  if(!held && (mod == 0 || mod == 1 || mod == 2 || mod == 3)) {
    xctx->modified = ro_suppress ? 0 : (mod & 1);
  }
  /* ISSUE 0267 -- see xctx->modify_seq (xschem.h). Bumped on every DECLARATION of dirtiness, not
   * on the 0 -> 1 transition: the point is to let a latched "the flag before X" notice a later,
   * unrelated edit, and after a paste the flag is already 1, so a transition counter would see
   * nothing. Suppressed reads follow xctx->modified: a read-only buffer never becomes dirty, so
   * nothing claimed a modification here either. */
  if((mod == 1 || mod == 3) && !ro_suppress && !held) ++xctx->modify_seq;
  /* Autosave: a genuine edit (mod 1/3 -> modified) immediately persists the buffer
   * to its cellName~.sch backup, so descend never has to save and edits survive a
   * crash. write_backup() no-ops during load (xctx->no_autosave), when autosave_backup is off,
   * or on an empty buffer name -- but an untitled buffer IS backed up (issue 0060, save.c).
   * Highlight/select/pan/zoom and net-resolution never call set_modify(1), so they do not write.
   * Removal of the ~ is handled by save_schematic on a real save, not here (clearing
   * modified on load must not delete a recovery backup). */
  if((mod == 1 || mod == 3) && !ro_suppress && !held) {
    /* issue 1952: an edit the file does not hold (the autosave off, a load under way, a write that
     * failed) is remembered: the sheet is ahead of its file (xctx->backup_ahead, xschem.h) */
    int ahead_before = xctx->backup_ahead;
    if(!write_backup()) xctx->backup_ahead = 1;
    /* ISSUE 1974: ONE SENTENCE AT THE FIRST EDIT WHOSE AUTOSAVE FAILED. A write that was tried
     * and failed (a full disk, a folder that takes no file) said nothing: the edit was in the
     * window only, and the user learned it at the way down or after a crash. Said once, when
     * the sheet first gets ahead of its file; not again until a write or a save has caught up
     * (xctx->backup_ahead). The words are autosave_failed_say's (xschem.tcl). */
    /* issue 1992: not again for a cause that was said for this file and still holds (a folder
     * or a link under the autosave file's name, which a save cannot always take away) */
    if(!ahead_before && xctx->backup_ahead && backup_last_write_failed() && !backup_last_write_repeat()) {
      Tcl_Obj *saved = Tcl_GetObjResult(interp); /* an edit's answer must not become the sentence */
      Tcl_IncrRefCount(saved);
      tclsetvar("save_unwritable_file", xctx->sch[xctx->currsch] ? xctx->sch[xctx->currsch] : "");
      /* issue 1992: the cause as write_backup() measured it, for the words (two variables, so
       * that the proc keeps its one argument) */
      tclsetvar("autosave_failed_why", backup_last_write_why());
      tclsetvar("autosave_failed_sys", backup_last_write_sys());
      /* issue 2099: ...and whether the file holds the edits of another tab of this xschem: the
       * sentence then names the two ways the way down names there, not File > Save */
      tclsetvar("autosave_failed_tab", my_itoa(autosave_file_is_another_tabs())); /* 0, 1; 2 that tab is below */
      tcleval("if {[info procs autosave_failed_say] ne {}} {catch {autosave_failed_say $save_unwritable_file}}");
      Tcl_SetObjResult(interp, saved);
      Tcl_DecrRefCount(saved);
    }
  }
  if(!held && (mod == 0 || mod == 2)) {
    xctx->backup_ahead = 0; /* nothing unsaved: nothing to hold */
    /* issue 2174: nor a refusal's line about the unsaved edits (the autosave file that was not
     * written, the way down that was not made for them): it comes down, if the status line
     * still holds it (statusmsg_refusal_down(), scheduler.c) */
    statusmsg_refusal_down(STATUSMSG_REFUSAL_AUTOSAVE | STATUSMSG_REFUSAL_DOWN);
    /* issue 2005: nor a copy that a deselect left on the sheet (a save unselects, writes the
     * sheet with that copy and then comes here): it is saved, so there is nothing left to
     * declare (declare_paste_left_in_place(), callback.c). A copy still in hand keeps its note. */
    if(!(xctx->ui_state & STARTMERGE)) xctx->merge_undeclared = 0;
  }
  if(!held && (mod == 1 || (mod == 0  && xctx->prev_set_modify) || mod == -2)) {
    /*                Do not configure buttons if displaying in preview window */
    if(has_x && (xctx->top_path[0] == '\0' || strstr(xctx->top_path, ".x") == xctx->top_path)) {
      tclvareval("catch {", xctx->top_path, ".menubar entryconfigure Netlist -background $simulate_bg}", NULL);
      tclvareval("set tctx::", xctx->current_win_path, "_netlist $simulate_bg", NULL);
      /* issue 2308: WHILE A RUN OF THIS WINDOW'S Simulate BUTTON IS UNDER WAY IN THE BACKGROUND
       * (simulate_run_here(): a run the doors ask about; not a simulator in a terminal window,
       * for which the two lines run as they always did) THE BUTTON'S MARK AND
       * tctx::<window>_simulate KEEP SAYING SO, whatever is edited
       * meanwhile. The two lines that stood here for such a window took their value from the
       * interpreter's last result: for the mark the colour of the plain button (what the `set`
       * of the Netlist variable above had answered), for the variable the 0 of the `catch`
       * round the first. A second press of Simulate stops a run only where that variable
       * reads `orange` (simulate_from_button, xschem.tcl): after a delete, a move or a click
       * that selects a device the next press started a SECOND simulator, and the first was
       * then stopped by no press. A window with no run under way is as it was: the mark of
       * its last run is taken off. Rows S2308-M* of
       * tests/headless/test_ctrl_w_asks_while_simulate_runs_2308.tcl. */
      if(!simulate_run_here()) {
        tclvareval("catch {", xctx->top_path, ".menubar entryconfigure Simulate -background $simulate_bg}", NULL);
        tclvareval("set tctx::", xctx->current_win_path, "_simulate $simulate_bg", NULL);
      }
    }
    if(sch_waves_loaded() >= 0) {
      if(has_x && (xctx->top_path[0] == '\0' || strstr(xctx->top_path, ".x") == xctx->top_path)) {
        tclvareval("set tctx::", xctx->current_win_path, "_waves Green", NULL);
        tclvareval("catch {", xctx->top_path, ".menubar entryconfigure Waves -background Green}", NULL);
      }
    } else {
      if(has_x && (xctx->top_path[0] == '\0' || strstr(xctx->top_path, ".x") == xctx->top_path)) {
        tclvareval("set tctx::", xctx->current_win_path, "_waves $simulate_bg", NULL);
        tclvareval("catch {", xctx->top_path, ".menubar entryconfigure Waves -background $simulate_bg}", NULL);
      }
    }
  }

  /* clear floater caches */
  if(mod == 1 || mod == -2 || mod == -1) {
    for(i = 0; i < xctx->texts; i++)
    if(xctx->text[i].flags & TEXT_FLOATER) {
      floaters++;
      my_free(_ALLOC_ID_, &xctx->text[i].floater_ptr); /* clear floater cached value */
    }
    int_hash_free(&xctx->floater_inst_table);
    /* S9 HOOK B (decision D3, issue 0466). THIS BLOCK is the codebase's own
     * "my per-object rendered caches are stale" channel, and the OP-annotation
     * overlay cache is exactly that object class -- one lazily-built rendered
     * string per object, same as xText.floater_ptr above. The epoch's modify_seq
     * term is NOT enough: it moves only for mod 1|3 and never when ro_suppress
     * is set, so it misses editprop.c apply_symbol_prop()'s `set_modify(-2);
     * draw();` -- which paints a FULL FRAME before its caller's set_modify(1) --
     * and every read-only-buffer path. Inside the `if`, deliberately: outside it
     * this would fire on mod 0/2/3 too, and it must not perturb the function's
     * `return floaters` contract (callback.c and scheduler.c read that value). */
    annot_data_changed();
  }

  /* force title   no mod      mod */
  if(!held && (mod == -1 || mod == 0 || mod == 1)) {
    if(has_x &&
       strcmp(get_cell(xctx->sch[xctx->currsch],1), "systemlib/font") &&
       (xctx->prev_set_modify != xctx->modified || mod == -1)
      ) {
      char *top_path =  xctx->top_path[0] ? xctx->top_path : ".";
      const char *ro = xctx->readonly ? " (read-only)" : "";
      /* Cadence-style window number in the title bar (doc/claude/specs/window_numbering.md):
       * "xschem [3] - cell". Omitted for unnumbered scratch/preview ctxs (window_number 0). */
      /* Backslash-escape the brackets: this string is spliced into a double-quoted Tcl
       * "wm title" argument, where a bare [N] would be command substitution (Tcl would
       * run the command "N"). \[ \] make them literal. */
      char wn[20] = "";
      if(xctx->window_number > 0) my_snprintf(wn, S(wn), " \\[%d\\]", xctx->window_number);
      /* ⚠ issue 0851: A WAVEFORM VIEWER OWNS ITS OWN TITLE. Its buffer is `untitled.sch`
       * by construction, so deriving a title from the schematic name here renames the
       * window from "Waveforms <cell> (<state>)" to "xschem [N] - untitled.sch
       * (read-only)" -- and the user then reasonably reports that there is no waveform
       * window, because the one on screen no longer says it is one. wviewer::retitle
       * (src/wave_viewer.tcl) is the owner; this is the same surface-vs-document
       * distinction the wave_viewer brand was added for in issue 0172.
       *
       * It surfaced with issue 0848. Before that fix the redraw-only restore hit
       * switch_window's "already there" early return and never reached set_modify(-1);
       * once the forward switch really happened, the restore had somewhere to come back
       * FROM, called set_modify(-1) on the viewer context, and clobbered the title. The
       * bug was always here -- 0848 only stopped hiding it. */
      if(xctx->wave_viewer) {
        /* leave the viewer's title to its owner */
      } else if(xctx->modified == 1) {
        tclvareval("wm title ", top_path, " \"xschem", wn, " - [file tail [xschem get schname]]*", ro, "\"", NULL);
        tclvareval("wm iconname ", top_path, " \"xschem", wn, " - [file tail [xschem get schname]]*", ro, "\"", NULL);
      } else {
        tclvareval("wm title ", top_path, " \"xschem", wn, " - [file tail [xschem get schname]]", ro, "\"", NULL);
        tclvareval("wm iconname ", top_path, " \"xschem", wn, " - [file tail [xschem get schname]]", ro, "\"", NULL);
      }
      dbg(1, "modified=%d, schname=%s\n", xctx->modified, xctx->current_name);
      if(xctx->modified) tcleval("set_tab_names *");
      else tcleval("set_tab_names");
      /* ISSUE 2090: THE EDITOR TELLS ASE-L THAT A WINDOW'S TITLE WAS WRITTEN. A session window of
       * ASE-L can say, in front of a reason, on which sheet a trip of its netlist left a schematic
       * window (`the schematic window is left on 'bench.sch', not back in 'x1'.`); the words stood
       * on after that window had left the sheet. Every way a window comes onto another sheet for
       * the user writes its title here: the way down, the way up, the way into a symbol, a sheet
       * loaded into the window, and the tab or window that becomes current when another is closed.
       * ase::ui::home_words_down (src/ase_window.tcl) then asks `xschem windows` on which sheet
       * the window of each mark is now, and takes the words down where it is on another sheet or
       * gone. The guards are this block's own: a display; a title that is written (a walk that
       * goes down quietly, the netlister's walk and a way down that was refused write none for
       * another sheet). The proc is there at every start and returns at its first test while no
       * such words stand; under `catch`, so one that raises breaks nothing; it writes nothing to
       * the session log and changes nothing of a sheet. */
      tcleval("if {[info procs ::ase::ui::home_words_down] ne {}} {catch {ase::ui::home_words_down}}");
    }
  }
  if(!held) xctx->prev_set_modify = xctx->modified;
  return floaters;
}

void print_version()
{
  printf("XSCHEM V%s\n", XSCHEM_VERSION);
  /* issue 2391: the commit recorded at the build, on a line of its own after the version's
   * (the first line stays as it was, for a script that reads it) */
  printf("Built from commit %s\n", xschem_build_commit());
  printf("Copyright (C) 1998-2024 Stefan Schippers\n");
  printf("\n");
  printf("This is free software; see the source for copying conditions.  There is NO\n");
  printf("warranty; not even for MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.\n");
}

char *escape_chars(const char *source, const char *charset)
{
  int s=0;
  int d=0;
  static char *dest = NULL;
  size_t slen, size;

  if(!source) {
    if(dest)  my_free(_ALLOC_ID_, &dest);
    return NULL;
  }
  slen = strlen(source);
  size = slen + 1;
  my_realloc(_ALLOC_ID_, &dest, size);
  while(source && source[s]) {
    if(d >= size - 2) {
      size += 2;
      my_realloc(_ALLOC_ID_, &dest, size);
    }
    if(!strcmp(charset, "")) {
      switch(source[s]) {
        case '\n':
          dest[d++] = '\\';
          dest[d++] = 'n';
          break;
        case '\t':
          dest[d++] = '\\';
          dest[d++] = 't';
          break;
        case '\\':
        case '\'':
        case ' ':
        case ';':
        case '$':
        case '!':
        case '#':
        case '{':
        case '}':
        case '[':
        case ']':
        case '"':
          dest[d++] = '\\';
          dest[d++] = source[s];
          break;
        default:
          dest[d++] = source[s];
      }
    } else {
      if(strchr(charset, source[s])) {
        dest[d++] = '\\';
        dest[d++] = source[s];
      } else {
        dest[d++] = source[s];
      }
    }
    s++;
  }
  dest[d] = '\0';
  return dest;
}

/* the snap in force when the program started (xschemrc `snap`, else CADSNAP).
 * Hoisted out of set_snap() so linewidth_ref_snap() below can read it; still a
 * single program-wide value, safe with multiple schematics/windows. */
static double default_snap = -1.0;

/* The REFERENCE length the automatic line width and the wire-junction / pin dot
 * radius scale with.
 *
 * Stock XSCHEM uses the LIVE cadsnap for both: change_linewidth computes
 * `lw = mooz * 0.09 * cadsnap * k`, which makes every drawn line a fixed fraction
 * (~9%) of the snap pitch as it appears on screen, and cadhalfdotsize scales the
 * same way. That couples a pure CURSOR setting to how the drawing RENDERS -- so
 * doubling the snap (the Alt+Up / Alt+Down bindkeys, the View menu items, the snap
 * dialog, the statusbar entry, `xschem set cadsnap`) also doubles the thickness of
 * every wire, symbol line and pin-rectangle outline and grows the junction dots.
 * That is not what "change the snap spacing" means to the user, and it is the
 * defect this indirection removes.
 *
 * `linewidth_follows_snap` (MIRRORED IN TCL, xschem.tcl) picks the length:
 *   0 = DEFAULT: the startup snap, fixed. Line weight and dot size then track ZOOM
 *       only -- which is what change_linewidth's own comment ("choose line width
 *       automatically based on zoom") describes -- and snap becomes orthogonal to
 *       rendering. At the default snap the result is bit-identical to stock, so a
 *       session that never changes the snap draws exactly as before.
 *   1 = the old stock coupling, for anyone who wants line weight to follow the grid.
 * See doc/claude/specs/snap_spacing_bindkeys.md section 5. */
double linewidth_ref_snap(void)
{
  double cs = tclgetcadsnap();
  if(tclgetboolvar("linewidth_follows_snap")) return cs;
  /* before the first set_snap() (very early startup) there is no recorded default
   * yet -- fall back to the live value, which IS the startup value at that point. */
  if(default_snap <= 0.0) return cs ? cs : CADSNAP;
  return default_snap;
}

/* cadhalfdotsize (junction/pin dot radius) from the reference snap. Four call sites
 * computed this inline from the live cadsnap; they all funnel here so the
 * linewidth_follows_snap decision is made in exactly one place. */
void set_dotsize_from_snap(void)
{
  double cs = linewidth_ref_snap();
  xctx->cadhalfdotsize = CADHALFDOTSIZE * (cs < 20. ? cs : 20.) / 10.;
}

void set_snap(double newsnap) /*  20161212 set new snap factor and just notify new value */
{
    double cs;

    cs = tclgetcadsnap();
    if(default_snap == -1.0) {
      default_snap = cs;
      if(default_snap==0.0) default_snap = CADSNAP;
    }
    cs = newsnap ? newsnap : default_snap;
    if(has_x) {
      if(cs == default_snap) {
        tclvareval(xctx->top_path, ".statusbar.3 configure -background PaleGreen", NULL);
      } else {
        tclvareval(xctx->top_path, ".statusbar.3 configure -background OrangeRed", NULL);
      }
    }
    tclsetcadsnap(cs);   /* set BEFORE the dot size: it reads cadsnap back */
    set_dotsize_from_snap();
}

void set_grid(double newgrid)
{
    static double default_grid = -1.0; /* safe to keep even with multiple schematics, set at program start */
    double cg;

    cg = tclgetdoublevar("cadgrid");
    if(default_grid == -1.0) {
      default_grid = cg;
      if(default_grid==0.0) default_grid = CADGRID;
    }
    cg = newgrid ? newgrid : default_grid;
    dbg(1, "set_grid(): default_grid = %.16g, cadgrid=%.16g\n", default_grid, cg);
    if(has_x) {
      if(cg == default_grid) {
        tclvareval(xctx->top_path, ".statusbar.5 configure -background PaleGreen", NULL);
      } else {
        tclvareval(xctx->top_path, ".statusbar.5 configure -background OrangeRed", NULL);
      }
    }
    tclsetdoublevar("cadgrid", cg);
}


/*
 *
 *
 * what==0: force creation of $netlist_dir (if netlist_dir variable not empty)
 *           and return current setting.
 *
 * what==1: if no dir given prompt user
 *           else set netlist_dir to dir
 *
 * what==2: just set netlist_dir according to local_netlist_dir setting
 */
int set_netlist_dir(int what, const char *dir)
{
  return set_netlist_dir_alert(what, dir, 1);
}

/* The same, for a caller that was asked to raise no modal box (`xschem netlist -noalert`,
 * issue 1916): with `alert` 0 a directory that cannot be made is said on stderr only, and
 * the answer 0 tells the caller. */
int set_netlist_dir_alert(int what, const char *dir, int alert)
{
  char cmd[64];
  /* `what` is a C-formatted decimal (program text); `dir` is a PATH and is
   * DATA -- a `}` in it used to close the brace group (issue 0817 Z.2). */
  my_snprintf(cmd, S(cmd), "set_netlist_dir %d", what);
  if(dir) tcl_call(cmd, dir, NULL, alert ? NULL : "1");
  else {
    if(!alert) my_snprintf(cmd, S(cmd), "set_netlist_dir %d {} 1", what);
    tcleval(cmd);
  }
  if(!strcmp("", tclresult()) ) {
    return 0;
  }
  return 1;
}

/* ⚠ THE THREE WRAPPERS BELOW TAKE A SYMBOL NAME READ STRAIGHT OUT OF A `.sch`
 * FILE, so none of them may build its script by CONCATENATION -- issue 0825.
 *
 * They used to spell it
 *     my_snprintf(c, S(c), "abs_sym_path {%s} {%s}", s, ext); tcleval(c);
 * which puts the name inside a brace group of a script that is then evaluated.
 * `\}` is the `.sch` format's OWN escape for a literal brace, so an ordinary,
 * well-formed schematic can carry a name containing `}`: it closed the group
 * and everything after it RAN AS TCL. Measured on an unmodified tree --
 *     C {p\} {\} ; exec touch /tmp/HOST; list {a} 0 0 0 0 {name=x1}
 * created the host file on a plain `xschem load`, --nogui, no dialog and no
 * gesture (via get_sym_type -> abs_sym_path); an ABSOLUTE name did the same
 * through load_inst -> rel_sym_path; and `xschem netlist` fired it three more
 * times through sanitized_abs_sym_path in the netlisters. That trigger is
 * strictly worse than the Graph dialog's (issue 0821), which at least needs
 * the dialog opened.
 *
 * The name is handed over as a GLOBAL VARIABLE instead and referenced with
 * `$::...` in the script. A variable substitution's result is ONE word and is
 * NEVER re-parsed, so no content in it can escape -- the same route
 * backannot_refuse_digital() (src/save.c) takes for a user-supplied path, and
 * one of the two in-tree answers issue 0817 names. Signatures, return storage
 * (the interpreter result, which ~70 call sites hold as a `const char *`) and
 * the Tcl-side procs are all unchanged; the shipped procs already default
 * `ext` and `paths` to `{}`, so an empty ext behaves exactly as the old `{}`
 * group did.
 *
 * The globals are deliberately NOT unset afterwards: Tcl_UnsetVar can reset
 * the interpreter result, which IS the return value here. Rejected:
 * Tcl_Merge / Tcl_EvalObjv (correct, but a rewrite of three two-line
 * functions), and any `subst` flag (issue 0812 §1: `-nocommands` still runs
 * the command substitution inside `$a([...])`). */

/* wrapper to TCL function */
/* remove parameter section of symbol generator before calculating abs path : xxx(a,b) -> xxx
 *
 * ⚠⚠ THE STRIP IS GATED ON is_generator() AND USED NOT TO BE (issue 1605).
 * `regsub {\(.*}` is UNANCHORED, so it ate the FIRST parenthesis and everything
 * after it in ANY name -- which is right for a generator (`xxx(a,b)` -> `xxx`)
 * and wrong for an ordinary file whose name merely contains one. Measured on an
 * unmodified tree: `opamp(rev2).sym` came back as `<cwd>/opamp` -- a plausible
 * ABSOLUTE path with the parenthesis and the extension both gone -- and
 * `dir(x)/thing.sym` as `<cwd>/dir`, naming a DIRECTORY as the source file. A
 * provenance comment exists to be trusted, so a wrong-but-plausible one is the
 * worst of the three outcomes available.
 *
 * ⚠ AND IT IS NOT COSMETIC, WHICH IS WHY THE GATE IS HERE RATHER THAN DECLARED.
 * The five callers are all netlisters writing `sym_path:` / `sch_path:` comments,
 * and op_annot_deck_index (src/op_annot.tcl) READS `** sch_path:` back and
 * compares it with `xschem get schname` after every descend; that file's own
 * comment says a mismatch "SUPPRESSES the subtree and warns". So a schematic
 * whose file name contains a parenthesis silently lost operating-point
 * annotation for its whole subtree.
 *
 * is_generator() is CALLED rather than its ERE re-spelled, because this would
 * have been the third copy of `^[^ \t()]+\([^()]*\)[ \t]*$` in the tree and row
 * S8 of tests/headless/test_generator_paren_1604.tcl already exists to stop the
 * second one drifting. ⚠ `is_generator(NULL)` is its CACHE-FREE call, not a
 * predicate, so the null check has to come first and must not be folded away.
 * Fenced by tests/headless/test_sym_path_paren_1605.tcl. */
const char *sanitized_abs_sym_path(const char *s, const char *ext)
{
  tclsetvar("__san_symp_name", s ? s : "");
  tclsetvar("__san_symp_ext", ext ? ext : "");
  if(s && is_generator(s)) {
    tcleval("abs_sym_path [regsub {\\(.*} $::__san_symp_name {}] $::__san_symp_ext");
  } else {
    tcleval("abs_sym_path $::__san_symp_name $::__san_symp_ext");
  }
  return tclresult();
}

/* wrapper to TCL function */
const char *abs_sym_path(const char *s, const char *ext)
{
  tclsetvar("__abs_symp_name", s ? s : "");
  tclsetvar("__abs_symp_ext", ext ? ext : "");
  tcleval("abs_sym_path $::__abs_symp_name $::__abs_symp_ext");
  return tclresult();
}

/* Wrapper to Tcl function */
const char *rel_sym_path(const char *s)
{
  tclsetvar("__rel_symp_name", s ? s : "");
  tcleval("rel_sym_path $::__rel_symp_name");
  return tclresult();
}

const char *add_ext(const char *f, const char *ext)
{
  static char ff[PATH_MAX]; /* safe to keep even with multiple schematics */
  char *p;
  int i;

  dbg(1, "add_ext(): f=%s ext=%s\n", f, ext);
  if(strchr(f,'(')) my_strncpy(ff, f, S(ff)); /* generator: return as is */
  else {
    if((p=strrchr(f,'.'))) {
      my_strncpy(ff, f, (p-f) + 1);
      p = ff + (p-f);
      dbg(1, "add_ext(): 1: ff=%s\n", ff);
    } else {
      i = my_strncpy(ff, f, S(ff));
      p = ff+i;
      dbg(1, "add_ext(): 2: ff=%s\n", ff);
    }
    my_strncpy(p, ext, S(ff)-(p-ff));
    dbg(1, "add_ext(): 3: ff=%s\n", ff);
  }
  return ff;
}

void toggle_only_probes()
{
  xctx->only_probes =  tclgetboolvar("only_probes");
  draw();
}

#ifdef __unix__
void new_xschem_process(const char *cell, int symbol)
{
  char f[PATH_MAX]; /*  overflow safe 20161122 */
  struct stat buf;
  pid_t pid1;
  pid_t pid2;
  int status;

  dbg(1, "new_xschem_process(): executable: %s, cell=%s, symbol=%d\n", xschem_executable, cell, symbol);
  if(stat(xschem_executable,&buf)) {
    fprintf(errfp, "new_xschem_process(): executable not found\n");
    return;
  }
  fflush(NULL); /* flush all stdio streams before process forking */
  /* double fork method to avoid zombies 20180925*/
  if ( (pid1 = fork()) > 0 ) {
    /* parent process */
    waitpid(pid1, &status, 0);
  } else if (pid1 == 0) {
    /* child process  */
    if ( (pid2 = fork()) > 0 ) {
      _exit(0); /* --> child of child will be reparented to init */
    } else if (pid2 == 0) {
      /* child of child */
      if(!cell || !cell[0]) {
        if(!symbol)
          execl(xschem_executable,xschem_executable, "-b", "-s", "--tcl",
                "set XSCHEM_START_WINDOW {}", NULL);
        else
          execl(xschem_executable,xschem_executable, "-b", "-y", "--tcl",
                "set XSCHEM_START_WINDOW {}", NULL);
      }
      else if(!symbol) {
        my_strncpy(f, cell, S(f));
        execl(xschem_executable,xschem_executable, "-b", "-s", f, NULL);
      }
      else {
        my_strncpy(f, cell, S(f));
        execl(xschem_executable,xschem_executable, "-b", "-y", f, NULL);
      }
    } else {
      /* error */
      fprintf(errfp, "new_xschem_process(): fork error 1\n");
      _exit(1);
    }
  } else {
    /* error */
    fprintf(errfp, "new_xschem_process(): fork error 2\n");
    tcleval("exit 1");
  }
}
#else

void new_xschem_process(const char* cell, int symbol)
{
  char cmd_line[2 * PATH_MAX + 100];
  struct stat buf;
  dbg(1, "new_xschem_process(): executable: %s, cell=%s, symbol=%d\n", xschem_executable, cell, symbol);
  if (stat(xschem_executable, &buf)) {
    fprintf(errfp, "new_xschem_process(): executable not found\n");
    return;
  }
  /* According to Stackoverflow, system should be avoided because it's resource heavy
  *  and not secure.
  *  Furthermore, system doesn't spawn a TCL shell with XSchem
  */
  /* int result = system(xschem_executable); */
  STARTUPINFOA si;
  PROCESS_INFORMATION pi;
  ZeroMemory(&si, sizeof(si));
  si.cb = sizeof(si);
  ZeroMemory(&pi, sizeof(pi));
  /* "detach" (-b) is not processed for Windows, so
     use DETACHED_PROCESS in CreateProcessA to not create
     a TCL shell
  */
  if (!cell || !cell[0]) {
    if (!symbol)
      my_snprintf(cmd_line, S(cmd_line), "%s -b -s --tcl \"set XSCHEM_START_WINDOW {}\"", xschem_executable);
    else
      my_snprintf(cmd_line, S(cmd_line), "%s -b -y --tcl \"set XSCHEM_START_WINDOW {}\"", xschem_executable);
  }
  else if (!symbol) {
    my_snprintf(cmd_line, S(cmd_line), "%s -b -s \"%s\"", xschem_executable, cell);
  }
  else {
    my_snprintf(cmd_line, S(cmd_line), "%s -b -y \"%s\"", xschem_executable, cell);
  }

  CreateProcessA
  (
    NULL,               /* the path */
    cmd_line,           /* Command line */
    NULL,               /* Process handle not inheritable */
    NULL,               /* Thread handle not inheritable */
    FALSE,              /* Set handle inheritance to FALSE */
    DETACHED_PROCESS,   /* Opens file in a separate console */
    NULL,               /* Use parent's environment block */
    NULL,               /* Use parent's starting directory */
    &si,                /* Pointer to STARTUPINFO structure */
    &pi                 /* Pointer to PROCESS_INFORMATION structure */
  );
}
#endif
const char *get_file_path(char *f)
{
  char tmp[2*PATH_MAX+100];
  my_snprintf(tmp, S(tmp),"get_file_path {%s}", f);
  tcleval(tmp);
  return tclresult();
}

/* return value:
 *  1 : file saved or not needed to save since no change
 * -1 : user cancel
 *  0 : file not saved due to errors or per user request
 *  confirm:
 *    0 : do not ask user to save
 *    1 : ask user to save
 *  fast:
 *    passed to save_schematic
 */
/* 1 if 'name' is writable on disk. On non-unix the check is unsupported and we
 * report writable (read-only there is reachable only via explicit toggle). */
int file_writable(const char *name)
{
#ifdef __unix__
  if(!name || !name[0]) return 1;
  return access(name, W_OK) == 0;
#else
  (void)name;
  return 1;
#endif
}

/* issue 1980: DID THE LAST save() END ON THE USER'S `No` AT `save file?`. Read right after
 * save(1, 0) by the doors that then put another sheet in the window's place (ask_new_file()
 * below; the in-place road of the dispatcher's `load` branch): the edits were thrown away by
 * the user's own answer, and those doors then note the sheet's autosave file for removal
 * (discard_backup_note()). 0 for every other way out: Yes, Cancel, a read-only sheet (no
 * question is put), a sheet with no edit. */
static int save_answer_no = 0;
int save_answered_no(void) { return save_answer_no; }

/* ISSUE 1980 -- THE ONE RULE OF THE REMOVAL. The autosave file of a sheet is removed only when
 *   (a) the user answered that its edits may go (the `No` at `save file?` of File > Open, the
 *       toolbar's Open, Ctrl-o and of a load over the window; the `Yes`/`OK` of a reload),
 *   (b) the load that follows has SUCCEEDED (a reload of a sheet whose own file is gone or
 *       cannot be read, an untitled sheet, a mistyped name at File > Open: the window is then
 *       empty and the autosave file is the only copy of the sheet), and
 *   (c) the file is beyond doubt still the one this window wrote (remove_backup_file_if_owned(),
 *       save.c: this window's by its path, relied on by no other tab, and not replaced since).
 * Otherwise it stays, as before the issue. It stayed always, and since issue 1959 the next
 * open of the sheet offered the thrown-away edits back in words about another session.
 * discard_backup_note() is called after the answer and BEFORE the load, while
 * xctx->sch[xctx->currsch] is still the sheet the answer was about; discard_backup_after_load()
 * right after the load, with what load_schematic() answered. A door whose load is another
 * command's (File > Reload and the toolbar's: reload_discard_backup, xschem.tcl) notes through
 * `xschem backup discard_note`, the `reload` branch of the dispatcher hands the load's answer
 * to discard_backup_loaded(), and the door ends with `xschem backup discard_done`. A load with
 * no note before it removes nothing. */
static char discard_bak[PATH_MAX] = "";   /* the file noted at (a) */
static Xschem_ctx *discard_ctx = NULL;     /* the window it was noted for */
static int discard_loaded = 0;             /* (b): the load that followed gave the sheet */

void discard_backup_note(void)
{
  const char *name = xctx->sch[xctx->currsch];
  discard_bak[0] = '\0';
  discard_ctx = NULL;
  discard_loaded = 0;
  save_answer_no = 0;
  if(!xctx->modified || !name || !name[0]) return;
  if(!backup_file_name(discard_bak, S(discard_bak), name)) { discard_bak[0] = '\0'; return; }
  discard_ctx = xctx;
}

/* (b): the load succeeded only when the file that was read IS a sheet. load_schematic()
 * answers 1 for any file it can open: a file of 0 bytes (what a save that failed on a full
 * disk leaves) gives an empty window, and the autosave file is then the only copy of the sheet.
 * The test is the one is_xschem_file (xschem.tcl) makes, asked only while a note stands. */
void discard_backup_loaded(int ok)
{
  if(discard_ctx != xctx || !discard_bak[0]) return;
  if(ok && xctx->sch[xctx->currsch] && xctx->sch[xctx->currsch][0]) {
    tcl_call("is_xschem_file", xctx->sch[xctx->currsch], NULL, NULL);
    if(!strcmp(tclresult(), "0")) ok = 0;
  }
  discard_loaded = ok ? 1 : 0;
}

/* A NOTE CANNOT OUTLIVE THE LOAD IT WAS MADE FOR. A door that loads and makes no note of its
 * own (no question was put, or the answer was not `No`) forgets a note that stands: one made by
 * a lone `xschem backup discard_note` (a typed command, a script that stopped between its two
 * calls) removed the file of an edited sheet at the next File > Open, with no answer given. */
void discard_backup_forget(void)
{
  discard_bak[0] = '\0';
  discard_ctx = NULL;
  discard_loaded = 0;
}

void discard_backup_done(void)
{
  if(discard_ctx == xctx && discard_bak[0] && discard_loaded) remove_backup_file_if_owned(discard_bak);
  discard_bak[0] = '\0';
  discard_ctx = NULL;
  discard_loaded = 0;
}

void discard_backup_after_load(int ok)
{
  discard_backup_loaded(ok);
  discard_backup_done();
}

/* ISSUE 2028 -- A SAVE THE DESIGNER ASKS FOR GIVES UP WHAT IS UNDER WAY FIRST. A move in mid-air
 * was written into the cell's file as the pointer had it, and a symbol, a text or a paste still
 * in hand was written put down (issue 0358): save_schematic()'s own unselect_all(1) ended the
 * gesture with neither its END nor its ABORT run. This is save_schematic() for the doors where
 * it is known that a person asked for the write: save() when it is neither asked a question nor
 * `fast` (Ctrl-s, File > Save, the toolbar, `xschem save`, the Yes of Quit and of the close
 * button), saveas(), the save that `Make symbol` makes first, and the `Yes` of the way up
 * (go_back()). What is under way
 * is given up as Escape gives it up (door_gives_up_in_hand(), callback.c), the file is written
 * from the sheet as drawn, and one sentence says so (door_gave_up_say()): after the write, so
 * that it says what happened to the file.
 * NOT in save_schematic() itself, which the program's own saves share, and not in the autosave
 * write: those leave a thing in hand out, and in hand (issues 1956, 1962, 2005). */
int save_schematic_asked(const char *schname)
{
  int gave_up = door_gives_up_in_hand("Save", 1);
  int wrote = save_schematic(schname, 0);

  door_gave_up_say(gave_up, door_save_tail(gave_up, wrote));
  return wrote;
}

/* issue 2029: does a note stand for this window (a door asked, the user answered, and the
 * load that follows is the door's own: File > Reload's `xschem reload`). The `reload` branch
 * of the dispatcher then does not ask a second time. */
int discard_backup_noted(void)
{
  return discard_ctx == xctx && discard_bak[0];
}

/* ISSUE 2032 -- `Yes` ON A SHEET THAT WAS NEVER SAVED OPENS THE `Save as` FORM FIRST. A sheet
 * that was never saved has a name all the same, the one the tool gave it: untitled.sch (or
 * untitled-<n>.sch, .sym) in the folder xschem was started from. `Yes` at a question that
 * saves wrote it there under that name, with no form and no word of where the design went,
 * and the door went on. The form came only for the empty name.
 * sheet_never_saved(): the sheet on screen has the tool's untitled name and no file stands
 * under it (a file there was written by the user's own File > Save, or is the user's own
 * untitled.sch: that sheet is saved as any other).
 * never_saved_form(): the form of File > Save as (saveas()), for a symbol sheet the symbol's;
 * 1 when the sheet was written under the name the user gave, 0 when the form was given up or
 * the write did not happen: the door that asked then stops, as for any Yes whose save did not
 * happen, and nothing is taken. The form waits with no grab; saveas() marks the window busy
 * for that wait (see there): no switch of tabs puts another sheet under the save or under
 * the door that goes on after it. */
int sheet_never_saved(void)
{
  struct stat sb;
  const char *name;
  if(!xctx) return 0;
  name = xctx->sch[xctx->currsch];
  if(!name || !name[0]) return 0; /* the empty name has the form already */
  if(!is_untitled_basename(name)) return 0; /* the one test of the tool's name (scheduler.c) */
  return stat(name, &sb) != 0;
}

int never_saved_form(void)
{
  const char *name = xctx->sch[xctx->currsch];
  size_t l = name ? strlen(name) : 0;
  int type = (l > 4 && !strcmp(name + l - 4, ".sym")) ? SYMBOL : SCHEMATIC;
  Xschem_ctx *asked_in = xctx; /* the window the door was pressed in (compared, never read) */
  int gave_up, wrote;
  /* THE JOIN OF ISSUES 2028 AND 2032: what is under way is given up BEFORE the form, by the
   * save's own give-up (door_gives_up_in_hand(), callback.c: a move, a copy, a thing being
   * placed, a paste), and its one sentence is said when the form is done. It was issue 1996's
   * give_up_in_hand(), which says nothing and drops a wire being drawn too: File > Save, the
   * toolbar's Save and the `Yes` of the close and of Quit gave a move up with no word on a
   * never-saved sheet, where the same doors say it on a sheet that has a file. The `Yes` of
   * save() has given up already (issue 1996) when it comes here: nothing is left to say there.
   * Before the form and not after it as in saveas(): a `Yes` goes on to another sheet, so the
   * thing in hand goes whatever the form answers; a form that is given up then leaves the
   * sheet as drawn, its `*` and its undo list, and the sentence has no word about a file.
   * saveas() gives up nothing more (nothing is left) and says nothing a second time. Not said
   * when another window came in front while the form waited: saveas() wrote nothing then. */
  gave_up = door_gives_up_in_hand("Save", 1);
  wrote = saveas(NULL, type);
  if(xctx == asked_in) door_gave_up_say(gave_up, door_save_tail(gave_up, wrote));
  return wrote;
}

/* ISSUE 2033 -- A RELOAD KEEPS A READ-ONLY SHEET READ-ONLY. load_schematic() of a sheet that
 * is read anew sets the window editable and then read-only only when the file cannot be
 * written: right for a sheet that is opened, wrong for a reload, which reads THE SAME sheet
 * again. A sheet the user had made read-only (Edit > Make Read Only), one opened read-only
 * (the recent files, a block in browse mode) came back editable, with nothing said. The two
 * reloads (the dispatcher's `reload` branch; the reload key, callback.c) note the mode before
 * the load and hand it here after it: a sheet that was read-only is read-only again and its
 * title says so. A sheet that was editable is as the load left it (read-only when its file
 * cannot be written any more: the protection of any open). */
void reload_keeps_readonly(int was_readonly)
{
  if(!xctx || !was_readonly || xctx->readonly) return;
  xctx->readonly = 1;
  set_modify(-1); /* the title's mark */
}

int save(int confirm, int fast)
{
  struct stat buf;
  char *name = xctx->sch[xctx->currsch];
  int force = 0;
  int asked = confirm; /* issue 1974: the caller's door asks before it replaces the sheet */

  save_answer_no = 0; /* issue 1980 */

  /* read-only window: never write the file (file-protection). Save As clears it. */
  if(xctx->readonly) {
    dbg(1, "save(): schematic is read-only, not saving %s\n", name);
    /* ISSUE 1994: A READ-ONLY SHEET WITH UNSAVED EDITS IS ASKED ABOUT TOO. A sheet edited and
     * then made read-only (View > Toggle Read Only) came here from a door that asks before it
     * puts another sheet in the window (File > Open, Ctrl-o, File > New, a load over the
     * window, the way down into an embedded symbol), was answered 0, the answer of `No`, with
     * no question put, and the edits were gone. `save file?` cannot be the question: Yes
     * cannot write a read-only sheet. The box says so and names File > Save as
     * (readonly_edits_ask, xschem.tcl): OK is the user's own `No` (noted as one: the door then
     * removes the autosave file of the edits by issue 1980's rule), Cancel and the box closed
     * by its corner stop the door. Asked only where `save file?` would be asked: the caller
     * asks (confirm) and there is a display. */
    if(confirm && has_x && xctx->modified) {
      tcl_call("readonly_edits_ask", name, NULL, NULL);
      if(strcmp(tclresult(), "ok")) return -1;
      save_answer_no = 1;
    }
    return 0;
  }

  /* current schematic exists on disk ... */
  if(!stat(name, &buf)) {
    /* ... and it has changed since file loaded (issue 2453: sheet_file_changed(), save.c) ... */
    /* (within one second of the read a door that asks goes its own way: its own question first, and
     * save_schematic() asks about the file; a sheet with no edit has nothing to save) */
    if((!confirm || xctx->time_last_modify != buf.st_mtime) && sheet_file_changed()) {
      /* ... so force a save. save_schematic() will again ask to save if file has been written externally */
      force = 1;
      confirm = 0;
    }
  }

  if(force || xctx->modified)
  {
    dbg(1, "save(): force=%d modified=%d\n", force, xctx->modified);
    if(confirm) {
      tcleval("ask_save");
      if(!strcmp(tclresult(), "") ) return -1; /* user clicks "Cancel" */
      else if(!strcmp(tclresult(), "yes") ) {
        /* ISSUE 1974: Yes WHOSE SAVE DID NOT HAPPEN STOPS THE DOOR, AS Cancel DOES. It answered 0,
         * the answer of "No": File > New then cleared the sheet and removed its autosave file,
         * and File > Open went on to the other file, right after the save's alert had said
         * "the unsaved edits are still in the window". Every caller that asks takes -1 as "do
         * nothing": load_file() and clear_schematic() (this file), the load arms of the
         * scheduler, the way down into an embedded symbol (save.c). */
        /* issue 1996: Yes saves what is PUT DOWN. A symbol, a text or a pin still in hand, a
         * copy or a paste not yet put down sit among the sheet's objects until they are put
         * down or given up, and were written into the file by this save: the design then held
         * a device nobody had placed. The doors that ask go on to another sheet, where what is
         * in hand is given up anyway; it is given up here, before the write. */
        give_up_in_hand();
        /* issue 2032: a sheet that was never saved gets the Save as form first; the form
         * given up, or a write that did not happen, stops the door (never_saved_form()) */
        if(has_x && sheet_never_saved()) {
          if(!never_saved_form()) return -1;
          /* THE DOOR'S OWN LINE OF THE ACTION LOG IS STILL TO COME. The form's save has logged
           * `xschem saveas {<name>} ...` (saveas()). The wrappers that log a menu pick, a key
           * or a typed line write their line only when nothing logged itself meanwhile
           * (actionlog_cmd_logged): they took the form's line for the door's, the log held no
           * `xschem clear schematic`, and replayed it ended on the saved cell with the design
           * on it. The record is taken back here, so the door's line follows the form's and a
           * replay clears a sheet that was just saved, with no question. Only at a door that
           * goes on to something else (this `Yes`); where the save is the whole action (File >
           * Save, the close's and Quit's `Yes`: `xschem save asked`) the form's line stands. */
          actionlog_cmd_logged = 0;
          return 1;
        }
        if(save_schematic(xctx->sch[xctx->currsch], fast)) return 1;
        return save_schematic_failed() ? -1 : 0;
      }
      else { save_answer_no = 1; return 0; } /* user clicks "no" (issue 1980: noted) */
    } else {
      if(asked) give_up_in_hand(); /* issue 1996: as at Yes above, for a door that asks */
      /* issue 2028: Ctrl-s, File > Save, the toolbar, `xschem save` and the Yes of Quit and of
       * the close button come here unasked and not `fast`: what is under way is given up
       * before the write (save_schematic_asked()). Not for `save fast`, the cellview
       * machinery's save of a sheet it loaded itself. Sited where the write is certain to be
       * tried: a sheet with no unsaved edit writes nothing, and what is under way goes on. */
      if(!asked && !fast) { if(save_schematic_asked(xctx->sch[xctx->currsch])) return 1; }
      else if(save_schematic(xctx->sch[xctx->currsch], fast)) return 1;
      /* the same when the caller asked and the file changed on the disk since it was opened
       * (save_schematic() then asks "Save anyway?" itself): a save that FAILED stops the door;
       * a question answered No is 0, as before */
      return (asked && save_schematic_failed()) ? -1 : 0;
    }
  }
  return 1; /* circuit not changed: always succeeed */
}

/* issue 1993: answers 1 when the file was written, 0 when it was not (the form given up, a
 * file that could not be written, a question answered No) */
int saveas(const char *f, int type) /*  changed name from ask_save_file to saveas 20121201 */
{
    char name[PATH_MAX+1000];
    char filename[PATH_MAX];
    char res[PATH_MAX];
    char *p;
    int tok; /* issue 2032: the mark of the form's wait */
    Xschem_ctx *asked_in = xctx; /* issue 2032: the window the form is opened for (compared, never read) */
    char asked_name[PATH_MAX];   /* its sheet, for the sentence */
    if(!f && has_x) {
      my_strncpy(filename , xctx->sch[xctx->currsch], S(filename));
      my_strncpy(asked_name, filename, S(asked_name));
      /* Library/Cell/View Save-As form (doc/claude/specs/save_as_cellview.md): returns
       * the chosen <cell>.<ext> datafile path (dir already created), or "" to abort; its
       * Legacy button falls back to the old save_file_dialog. One hook covers every
       * Save/Save-As chooser -- they all funnel through saveas(NULL, type). save_schematic
       * below then rebinds identity exactly as it did for the old dialog's path. */
      if(type == SYMBOL) {
        if( (p = strrchr(filename, '.')) && !strcmp(p, ".sch") ) {
          my_strncpy(filename, add_ext(filename, ".sym"), S(filename));
        }
        my_snprintf(name, S(name), "save_as_cellview_dialog {%s} symbol", filename);
      } else {
        my_snprintf(name, S(name), "save_as_cellview_dialog {%s} schematic", filename);
      }
      /* ISSUE 2032 -- THE WINDOW IS MARKED BUSY WHILE THE FORM WAITS. The form has no grab and
       * File > Save as did not mark its window: a click on another tab while the form waited
       * was taken, and the form's Save then wrote THAT tab's sheet under the name given (the
       * save below takes whatever window is current) and left the sheet that was meant
       * unsaved, with nothing said. The mark is raised for this one call, at every road to
       * the form (File > Save as and Save as symbol, File > Save and `xschem save` on a sheet
       * with no name, the keys' roads, the `Yes` of a never-saved sheet), and given back on
       * the window it was raised on, whatever is current then (window_wait_mark(),
       * window_wait_unmark(): issue 1963). A key's handler holds the window's count itself;
       * the mark comes on top of it and goes again. `xschem saveas <name>`, typed or
       * replayed, shows no form and marks nothing. */
      tok = window_wait_mark();
      tcleval(name);
      my_strncpy(res, tclresult(), S(res));
      window_wait_unmark(tok);
      /* ISSUE 2032 -- ANOTHER WINDOW CAME IN FRONT WHILE THE FORM WAITED: NOTHING IS WRITTEN. The
       * mark stops a click on a tab and the keys; a pick in the menu bar (File > Create new
       * window/tab, a recent file, the Library Manager's open) still makes another tab
       * current, and the save below would write THAT tab's sheet under the name the form
       * gave; at the form of a `Yes` the door would then go on in that tab. The window is
       * compared with the one the form was opened for (the pointer is compared, never read:
       * that window may be gone): when it is another, the folders the form made go again,
       * one sentence says so (save_other_tab_alert, xschem.tcl) and the answer is that of a
       * form given up, so the door of a `Yes` stops as for Cancel. */
      if(xctx != asked_in) {
        if(res[0]) {
          tcleval("catch {saveform::drop_made_dirs}");
          tcl_call("save_other_tab_alert", asked_name, NULL, NULL);
        }
        return 0;
      }
      /* ISSUE 2192 -- THE SAVE AS FORM GIVEN UP IS A DOOR THAT DID NOTHING. File > Save as and
       * Save as symbol wrote nothing and logged nothing, so the wrapper of the menu's pick
       * wrote the live line `xschem saveas`: a replay of the log waited at the form. The
       * wrapper is told (door_press_declined, xschem.tcl) and leaves `# declined: xschem
       * saveas` (with the entry's own words behind it); a typed `xschem saveas` becomes its
       * comment. Only where the wrapper's own command IS `xschem saveas`: every other door
       * that comes to this form (File > Save on a sheet never saved, the `Yes` of a
       * question) writes what it wrote. */
      if(!res[0]) tcleval("catch {door_press_declined {xschem saveas}}");
    }
    else if(f) {
      my_strncpy(res, f, S(res));
    }
    else res[0]='\0';

    if(!res[0]) return 0;
    dbg(1, "saveas(): res = %s\n", res);
    /* issue 1975: a Save as that did not write leaves the window under its old name
     * (save_schematic()); the name that has no file is not logged and not put on the list of
     * recent files either */
    /* issue 2028: what is under way is given up before the write (save_schematic_asked()),
     * after the form has given a name: a form that is given up leaves it under way */
    if(!save_schematic_asked(res)) {
      /* issue 1975: the folders the Save as form made for a cell that was then not written
       * are taken away again (saveform::drop_made_dirs: only its own, only when empty) */
      if(!f) tcleval("catch {saveform::drop_made_dirs}");
      return 0;
    }
    if(!f) tcleval("catch {set ::saveform::made_dirs {}}");
    /* action-log (file-menu plan): record the RESOLVED save-as, after the
     * save ran. Only the dialog path (!f) logs: a replayed/typed
     * `xschem saveas path` passes f and is already in the log. */
    if(!f && tcl_braceable(res))
      log_action("xschem saveas {%s} %s", res, type == SYMBOL ? "symbol" : "schematic");
    tcl_call("update_recent_file", res, NULL, NULL);
    return 1;
}

/* ISSUE 2096 -- A DOOR THAT WAS STOPPED LEAVES NO LIVE LINE IN THE SESSION LOG. File > Clear
 * Schematic (and Clear Symbol) and File > Open ask through save(1, 0) and do nothing when it
 * answers -1. They logged nothing then, and the wrapper of the menu pick wrote the door's own
 * line (`xschem clear schematic`, `xschem load`) because nothing had logged itself: a replay
 * of that log cleared the sheet the session had kept, or waited at the Load form. Since a No
 * at `Save anyway?` stops these doors too, that line was untrue on one more road. Now the
 * door writes a comment in its place: `# not saved, answered No: <line>` after a No (or
 * Escape, or the corner) at one of the save's two questions, `# failed: <line>` after a Yes
 * whose write failed, `# declined: <line>` after anything else that stopped it (Cancel at
 * `save file?`, the Save as form given up, Cancel at the box of a read-only sheet): the form
 * the Command window writes for a typed line that did not run (issue 2029); for a typed line
 * this comment is the one line (the Command window adds its own only when nothing was
 * written). door_stop_begin() before the save(), so that the two answers read afterwards are
 * this save's. */
static void door_stop_begin(void)
{
  save_schematic_declined(1);
  save_schematic_failed_forget();
}

static void door_stop_log(const char *line)
{
  /* ISSUE 2232 -- A TYPED LINE OF SEVERAL COMMANDS LOSES ONLY THE DOOR THAT WAS STOPPED. The
   * comment below is the one line of the press, so `xschem wire 600 -300 700 -300 ; xschem
   * load` typed and answered Cancel at `save file?` left the comment alone: the wire was on
   * the sheet and in no line, and the log given again drew no wire. Where the press is a line
   * typed in the Command window, of several commands, and the command under way is this
   * door, the commands typed before it are written first, live, one line each
   * (door_typed_first, xschem.tcl: they have run); the comment then stands for the door,
   * and nothing of the line is live from the door onward. Every other press is as it was. */
  /* ISSUE 2296 -- AND THE COMMANDS TYPED AFTER THE DOOR HAVE RUN TOO: `xschem wire ... ; xschem
   * load ; xschem wire ...` answered Cancel left the second wire in no line. The typed line is
   * taken apart at the door (door_typed_given_up, xschem.tcl): the commands before it live,
   * this comment where the door stood, and the commands after it kept for the Command window,
   * which writes each as its own line when the line has run. Where the door's place in the
   * line is not certain the comment is written alone, as before. */
  const char *kind = save_schematic_declined(1) ? "# not saved, answered No:" :
                     save_schematic_failed() == 1 ? "# failed:" : "# declined:";
  tclvareval("set ::door_given_up_ 0 ; catch {set ::door_given_up_ [door_typed_given_up {", line, "} {", kind, " ",
             line, "}]}", NULL);
  if(tclgetvar("door_given_up_") && tclgetvar("door_given_up_")[0] == '1') return;
  log_action("%s %s", kind, line);
}

/* ISSUE 2296 -- `Already open` ANSWERED CANCEL AT THE LOAD FORM, INSIDE A TYPED LINE OF SEVERAL
 * COMMANDS. The comment was written alone: the command typed before the door was on the
 * sheet and in no line, nor were the commands typed after it. The typed line is taken apart
 * at the door as door_stop_log() above takes it apart (door_typed_given_up, xschem.tcl); every
 * other press leaves the comment alone, as before. */
static void door_cancel_log(const char *line)
{
  tclvareval("set ::door_given_up_ 0 ; catch {set ::door_given_up_ [door_typed_given_up {", line,
             "} {# declined: ", line, "}]}", NULL);
  if(tclgetvar("door_given_up_") && tclgetvar("door_given_up_")[0] == '1') return;
  log_action("# declined: %s", line);
}

/* ISSUE 1994 -- IS THIS `xschem load` A LINE A PERSON TYPED. The plain `xschem load <file>`
 * loads over the window and never asked: every script and suite calls it. A person who types
 * it (the Command window, the Execute TCL dialog: issue 1930's mark, typed_load_by_hand in
 * xschem.tcl) is asked `save file?` first, as at File > Open. A file read as a script, a line
 * on the pipe or the port, a session started with --pipe and one with no display are not. */
int typed_load_asks(void)
{
  if(!has_x) return 0;
  return !strcmp(tcleval("typed_load_by_hand"), "1");
}

/* issue 2029: A TYPED LINE WHOSE QUESTION WAS ANSWERED No OR Cancel DID NOT RUN. The Command
 * window writes every typed line into the action log; a line that was declined is noted
 * (typed_line_declined, xschem.tcl) and goes there as a comment (ciw_log_outcome, ciw.tcl): a
 * replay of the log, which is a script and is asked nothing, then leaves the sheet. Called
 * where a typed clear or a typed load stops at a Cancel, where a typed load is refused, and
 * where the walk up of either stops (open_carries_above()); the typed reload notes its own. */
void typed_line_declined(void)
{
  if(has_x) tcleval("catch {typed_line_declined}");
}

/* ISSUE 1994 -- INSIDE A BLOCK, A DOOR THAT PUTS ANOTHER SHEET IN THE WINDOW ASKS ABOUT EVERY
 * EDITED SHEET ABOVE TOO. The open sets the level to 0 and loads there: the bench above, with
 * its unsaved edits in its autosave file, was then in no window, and nothing was asked about
 * it. The questions are the close's own (hierarchy_ask, xschem.tcl, through open_asks_above
 * there), put while the window stands where it is: -1 when one was answered Cancel (the door
 * stops, nothing was moved), 0 when no sheet above holds edits (the door goes on as before),
 * 1 when answers are held. open_carries_above() carries them out with the close's own walk
 * (hierarchy_carry: the saves first, then what was answered No) right before the load, when
 * the file dialog has given a name that can be opened: 1 when the window stands at its top
 * sheet, 0 when the walk stopped (a save that did not happen): then nothing is loaded. */
int open_asks_above(void)
{
  const char *r;
  if(!has_x || !xctx || xctx->currsch <= 0) return 0;
  r = tcleval("open_asks_above");
  if(!strcmp(r, "cancel")) return -1;
  return !strcmp(r, "1") ? 1 : 0;
}

/* THE WALK UNDER THE BUSY MARK. The walk goes up with `xschem go_back`, which does nothing
 * while the window is marked busy, and a key's own handler marks it for its length (Ctrl-n
 * comes here from inside it). The mark STAYS ON: a box of the walk that waits with no grab
 * (the alert of a save that cannot happen) lets a click on another tab in, and with the mark
 * off that click switched the tab; the key's end then lowered the mark on the tab in front
 * and the first tab kept one for good. Instead the walk's own `xschem go_back` is let through
 * by an allowance that only this function sets: the window, and a token that is handed to the
 * Tcl proc as its argument and is therefore in the proc's frame. The dispatcher's `go_back`
 * branch asks go_back_let_through(): the window is this one AND the command that asks is
 * running below that very call of the proc (walk_up_token, xschem.tcl, reads the frames above
 * its caller). A `xschem go_back` typed while a box of the walk waits runs from the event
 * loop, below no such frame, and stays refused; so do a click, a key and a tab switch, as at
 * the top level. Cleared on every way out (tcleval() returns on a Tcl error too); a walk
 * begun inside another one's box gets its own and gives the outer one's back. */
static Xschem_ctx *walk_up_ctx = NULL;
static char walk_up_tok[40] = "";

int open_carries_above(void)
{
  static unsigned int count = 0;
  Xschem_ctx *ctx = xctx, *was_ctx = walk_up_ctx;
  char was_tok[40], cmd[80];
  int ok;
  if(!ctx) return 0;
  my_strncpy(was_tok, walk_up_tok, S(was_tok));
  my_snprintf(walk_up_tok, S(walk_up_tok), "walk%u.%ld", ++count, (long)time(NULL));
  my_snprintf(cmd, S(cmd), "open_carries_above %s", walk_up_tok);
  walk_up_ctx = ctx;
  ok = !strcmp(tcleval(cmd), "1");
  walk_up_ctx = was_ctx;
  my_strncpy(walk_up_tok, was_tok, S(walk_up_tok));
  /* issue 2029: a walk that stopped (a Yes for a sheet above that could not be saved): the
   * typed clear or load that asked for it did not run, and goes into the action log as a
   * comment (typed_line_declined()). Here, for both callers: the line of clear_schematic()
   * that calls this is read word for word by a quiz proof */
  if(!ok && typed_load_asks()) typed_line_declined();
  return ok;
}

int go_back_let_through(void)
{
  if(!walk_up_ctx || walk_up_ctx != xctx || !walk_up_tok[0]) return 0;
  /* in the caller's frame, not at the top (tcleval() evaluates at the top) */
  if(Tcl_EvalEx(interp, "walk_up_token", -1, 0) != TCL_OK) return 0;
  return !strcmp(Tcl_GetStringResult(interp), walk_up_tok);
}

/* issue 1994: THE SAME AT File > `Clear Schematic`, Ctrl-n AND File > `Clear Symbol` INSIDE A
 * BLOCK. The clear sets the window to its top level too, and it removes the autosave file this
 * window wrote last, which below an edited bench is the BENCH's: the bench's edits were then in
 * no window and in no file, with nothing asked. Asked only at a door a hand uses (the menu
 * entry, the key: clear_asks_above in xschem.tcl reads issue 1954's mark of such a door; and
 * since issue 2029 a `xschem clear schematic` that a person typed: issue 1994's mark of a typed
 * load); a script's `xschem clear` asks what it asked, and `xschem clear force` nothing.
 * -1 Cancel, 0 nothing to ask or not such a door, 1 answers are held (open_carries_above()). */
static int clear_asks_above(void)
{
  const char *r;
  if(!has_x || !xctx || xctx->currsch <= 0) return 0;
  r = tcleval("clear_asks_above");
  if(!strcmp(r, "cancel")) return -1;
  return !strcmp(r, "1") ? 1 : 0;
}

/* ISSUE 1995 -- A FILE THAT CANNOT BE READ IS NOT LOADED OVER THE SHEET IN THE WINDOW.
 * load_schematic() of a name that cannot be opened (no such file, no permission to read it,
 * not a regular file) says `Unable to open file` and then EMPTIES the window under that name:
 * File > Open of a mistyped name, File > Reload of a sheet whose file is gone or was never
 * saved. The sheet and its edits were then in no window, and the first device placed in the
 * empty one replaced their autosave file. The doors ask here first, with the test
 * load_schematic() itself makes (my_fopen()): 1 when the file cannot be read; the refusal is
 * then said (load_refused_say, xschem.tcl) and the door loads nothing: the sheet, its edits,
 * its mark, its undo list and its autosave file are as they were. A generator and a sheet
 * from the web are not local files and are not tested. `door` is `open` or `reload`.
 * A RELOAD is refused as well when the file opens and is no sheet (0 bytes, what a save that
 * failed on a full disk leaves: the test is is_xschem_file's, the one discard_backup_loaded()
 * above makes): the window's own sheet would be emptied in the same way. An open of such a
 * file is not tested here. */
int load_refused_unreadable(const char *door, const char *f)
{
  FILE *probe;
  if(!f || !f[0] || is_generator(f) || is_from_web(f)) return 0;
  if(xctx && xctx->current_dirname[0] && is_from_web(xctx->current_dirname)) return 0;
  probe = my_fopen(f, fopen_read_mode);
  if(probe) {
    fclose(probe);
    if(strcmp(door, "reload")) return 0;
    tcl_call("is_xschem_file", f, NULL, NULL);
    if(strcmp(tclresult(), "0")) return 0;
  }
  tcl_call("load_refused_say", door, f, NULL);
  return 1;
}

/* ISSUE 2030 -- A TYPED LOAD OF A FILE THAT IS THERE AND CANNOT BE READ IS REFUSED. The typed
 * doors that take the window (`xschem load -inplace <file>` in the Command window, a plain
 * load in the Execute TCL dialog, a helper typed by name: typed_load_asks()) made an empty
 * sheet under the file's name, with no alert. A file that is there was meant to be opened: the
 * door now says the sentence of File > Open (load_refused_say with the door `load`,
 * xschem.tcl) and loads nothing, before any question is put: 1 then. 0 for a name that is not
 * there (a link that leads nowhere included): it starts a new cell, as before, which is how
 * the helpers of a settings file make one. The test is load_schematic()'s own (my_fopen()),
 * so a folder under the name is refused too (with a sentence of its own), and so is a file
 * in a folder that cannot be searched (stat() fails with EACCES: it is there and cannot be
 * read). A generator and a sheet from the web are not local files and are not tested. */
int load_refused_there(const char *f)
{
  struct stat sb;
  FILE *probe;
  if(!f || !f[0] || is_generator(f) || is_from_web(f)) return 0;
  if(xctx && xctx->current_dirname[0] && is_from_web(xctx->current_dirname)) return 0;
  if(stat(f, &sb)) {
    /* a folder of the path cannot be searched: the file is there and cannot be read. A name
     * that is not there (ENOENT, ENOTDIR) starts a cell */
    if(errno != EACCES) return 0;
  } else {
    probe = my_fopen(f, fopen_read_mode);
    if(probe) {
      fclose(probe);
      return 0;
    }
  }
  tcl_call("load_refused_say", "load", f, NULL);
  return 1;
}

/* ISSUE 2109 -- `Already open` IS ASKED ONCE AT File > Open INTO A NEW TAB. With the setting
 * `open_in_new_window` on, ask_new_file() below asks the box for a sheet another tab or
 * window shows, and the command it then runs (`xschem load_new_window <file>`, scheduler.c)
 * asked the same box again for the same file. While ask_new_file() runs that command after
 * an OK at its own box, this answers 1, once, for that file's name as the command spells it,
 * and the command does not ask a second time. At every other press, for every other file
 * and at a second read it answers 0, and the command asks as it did. */
static char already_open_answered_for[PATH_MAX] = "";
int already_open_answered(const char *f)
{
  int r = already_open_answered_for[0] && f && !strcmp(already_open_answered_for, f);
  already_open_answered_for[0] = '\0'; /* one press, one file: read once */
  return r;
}

void ask_new_file(int in_new_window, char *filename)
{
    char f[PATH_MAX]; /*  overflow safe 20161125 */
    int said_no = 0; /* issue 1980: `No` at `save file?` below */
    int above = 0;   /* issue 1994: answers about the edited sheets above are held */
    int asked_ok = 0; /* issue 2109: `Already open` was asked here and answered OK */
    char tab_st0[PATH_MAX + 200]; /* issue 2252: what stands before the door into a new tab opens */

    if(!has_x) return;
    /* issue 0172: NEVER load in place over a waveform-viewer window. This is the fourth
     * door into the current buffer and the only one that does not go through
     * is_pristine_untitled() at all -- the in-place arm below calls load_schematic()
     * unconditionally, so the predicate's viewer refusal cannot protect it. A viewer is
     * a schematic buffer with the WaveViewer bindtag and menubar on it; a schematic
     * loaded into one is then edited by the viewer's own keys (Ctrl-D wipes it).
     * Reachable from `xschem load` with no filename (the CIW rewrite only adds -gui to
     * a load that HAS an argument) while the viewer holds the context. Not reachable
     * from the viewer's own keyboard -- wviewer::key_filter does not forward Ctrl-O and
     * the viewer's File menu has only Close -- but the fix belongs here rather than in
     * an argument about who can press what. Redirect to the new-window arm, which goes
     * through load_new_window and therefore through the (fixed) predicate. */
    if(xctx && xctx->wave_viewer) in_new_window = 1;
    /* issue 1716 G1: an open IN PLACE (Ctrl-O, File > Open) replaces this buffer, so a live fluid
     * drag is ended first and the save prompt below asks about it -- see end_live_fluid_drag()
     * (callback.c). An open into a new window leaves this buffer, and its drag, alone. */
    /* issue 2113: ... and since that issue a move or a copy under way is GIVEN UP there
     * (door_before_box(), callback.c): the `save file?` below has a Yes that saves */
    if(!(in_new_window || tclgetboolvar("open_in_new_window"))) {
      int with = 0, gave = door_before_box("Open", &with);
      door_before_box_say(gave, with);
    }
    /* issue 1994: inside a block the open leaves every sheet above too: asked here, where the
     * window stands, and carried out below when a file is really loaded. Asked BEFORE `save
     * file?` about the sheet on screen: that question saves at its Yes, and a Cancel at a
     * question that came after it left the sheet on screen saved. Now nothing is saved until
     * the last question is answered, and a Cancel at either leaves all as it was. */
    if(!(in_new_window || tclgetboolvar("open_in_new_window"))) {
      above = open_asks_above();
      /* ISSUE 2192 -- `Cancel` AT THE QUESTION ABOUT THE BENCH ABOVE IS A DOOR THAT DID NOTHING.
       * Nothing was opened, saved or moved, and nothing was logged here, so the wrapper of the
       * press wrote the door's own live line, `xschem load`: given again, the log asked
       * again. The door leaves its comment by the road of the question that comes next,
       * the sheet's own `save file?` (door_stop_log(), above): `# declined: xschem load` at
       * the menu's entry, at the door typed alone, and at the key and the toolbar's button
       * too; of a typed line of several commands the commands before the door stay live and
       * nothing of the line is live from the door onward. What is asked, and what Yes and
       * No do, is as it was. */
      if(above == -1) { door_stop_begin(); door_stop_log("xschem load"); return; }
    }
    if(!(in_new_window || tclgetboolvar("open_in_new_window")) && xctx->modified) {
      int never = sheet_never_saved(); /* its `Yes` saves through the Save as form, which logs itself */
      int wrote;
      door_stop_begin(); /* issue 2096 */
      wrote = save(1, 0);
      if(wrote == -1 ) { door_stop_log("xschem load"); return; } /*  user cancels save, so do nothing. */
      said_no = save_answered_no(); /* issue 1980 */
      /* ISSUE 2192 -- THE SAVE OF THIS DOOR'S `Yes` HAS ITS OWN LINE IN THE SESSION LOG. The
       * `Yes` wrote the sheet's file and logged nothing: the save rode on the door's line. Where
       * the Load form was then left that line is a comment (below), and where a file was chosen
       * it is `xschem load {<file>}`, which asks nothing when the log is given again: either
       * way the log given again ended with the bench's edits unsaved, or gone. So the save is
       * written here, before the form, in the words File > Save and Ctrl-s write (`xschem
       * save`); the comment below is then true (the open did nothing, the save is a line of
       * its own), and a file chosen is saved to first. Only where save() answered that the
       * file was written under the sheet's own name: not after `No`, not for a read-only
       * sheet (neither wrote), and not for a sheet that was never saved (its Save as form
       * wrote `xschem saveas {<name>} ...` itself; a bare `xschem save` there would bring the
       * form up when the log is given again). The test of `filename` is true at every call
       * today (each caller passes NULL: the road of the form, where the open logs itself); it
       * stays for a caller that names the file. And only where the line takes no other line
       * out (door_press_is_own, xschem.tcl): a typed line that did work first stays live.
       * Issue 2232: a typed line of several commands whose LAST command is this door has the
       * commands before it written first, live (door_typed_first, xschem.tcl), and then the
       * save's line: `xschem wire ... ; xschem load` answered `Yes` held neither the wire nor
       * the save where a file was then chosen (the open's own line was the one line of the
       * press), and the log given again drew no wire and wrote no file. */
      if(wrote == 1 && !never && (!filename || !filename[0]) &&
         (!strcmp(tcleval("door_press_is_own {xschem load}"), "1") ||
          !strcmp(tcleval("door_typed_first {xschem load} 2"), "1"))) log_action("xschem save");
    }
    if(!filename || !filename[0]) {
      tcleval("load_file_dialog {Load file} *.\\{sch,sym,tcl\\} INITIALLOADDIR");
      my_snprintf(f, S(f),"%s", tclresult());
      /* ISSUE 2192 -- THE LOAD FORM GIVEN UP IS A DOOR THAT DID NOTHING. The form answered no
       * name, nothing was loaded and nothing was logged here, so the wrapper of the menu's
       * pick wrote the door's own live line, `xschem load`: a replay of the log waited at
       * the Load form. The wrapper is told (door_press_declined, xschem.tcl): File > Open
       * leaves `# declined: xschem load`, a typed `xschem load` becomes its comment, and
       * only where the wrapper's own command IS this door (a typed line that did work
       * first stays live); the key and the toolbar's button write nothing, as before. */
      if(!f[0]) tcleval("catch {door_press_declined {xschem load}}");
    } else {
      my_strncpy(f, filename, S(f));
    }
    if(f[0]) {
      char win_path[WINDOW_PATH_SIZE];
      int skip = 0;
      dbg(1, "ask_new_file(): load: f=%s\n", f);

      /* issue 1995: a name the file dialog gave that cannot be read is refused, in the window
       * and in a new tab alike: nothing is emptied and no empty sheet is made under the name */
      if(!filename && load_refused_unreadable("open", f)) skip = 1;
      /* issue 2075: an open into a new tab asks nothing here when every place is taken
       * (`Already open` came, was answered, and the open was then refused): `xschem
       * load_new_window` below counts for itself, asks where the open takes an untouched
       * untitled tab over, and says the sentence where no tab can be made */
      else if((in_new_window || tclgetboolvar("open_in_new_window")) && no_place_left(0)) { /* nothing is asked */ }
      else if(check_loaded(f, win_path) && !filename &&
          xctx->current_win_path && strcmp(win_path, xctx->current_win_path)) {
        /* issue 1954: asked as before, with the one text. Issue 2109: a Cancel here is a comment
         * in the session log, door_stop_log()'s form: the live `xschem load` that the menu's
         * wrapper wrote for it waited at the Load form when the log was replayed */
        if(!already_open_box(f)) { skip = 1; door_cancel_log("xschem load"); }
        else asked_ok = 1; /* issue 2109 */
      }
      /* issue 1954, the new case at the open OVER this window: another window went down from the
       * sheet (already_open_ask, xinit.c). The file dialog's button is a door a hand uses, so the
       * request is marked here; the case above is as it was. */
      else if(!filename && has_x && !(in_new_window || tclgetboolvar("open_in_new_window"))) {
        int go;
        tcleval("hand_mark_push");
        go = already_open_ask(f, 0);
        tcleval("hand_mark_pop");
        if(!go) { skip = 1; door_cancel_log("xschem load"); } /* issue 2109: as above */
      }
      if(!skip) {
        if(!(in_new_window || tclgetboolvar("open_in_new_window"))) {
          dbg(1, "ask_new_file(): load file: %s\n", f);
          /* issue 1994: the answers about the sheets above are carried out now (the saves,
           * then what was answered No); the window then stands at its top sheet, and what the
           * answers dropped was removed by the close's own rule, so no note is made below */
          if(above == 1) {
            if(!open_carries_above()) return;
            said_no = 0;
          }
          give_up_in_hand(); /* issue 1996: what was begun on the sheet that leaves */
          /* issue 1980: the user answered `No` at `save file?` and the load now replaces the
           * sheet: its autosave file is noted here and goes after the load, if the load gave
           * the sheet (not when the file dialog was cancelled or the `Already open` box
           * answered Cancel: the sheet and its edits are then still in the window, and so is
           * the file; not when the picked name cannot be opened) */
          if(said_no) discard_backup_note();
          else discard_backup_forget(); /* a note that stands is not this load's */
          clear_all_hilights();
          pin_marker_clear(NULL); /* issue 1724: another document fills this context */
          xctx->currsch = 0;
          unselect_all(1);
          remove_symbols();
          xctx->zoom=CADINITIALZOOM;
          xctx->mooz=1/CADINITIALZOOM;
          xctx->xorigin=CADINITIALX;
          xctx->yorigin=CADINITIALY;
          text_unworked_hand(1); /* issue 1972: a hand loads this sheet */
          discard_backup_after_load(load_schematic(1, f, 1, 1)); /* issue 1980: with no note, nothing */
          text_unworked_hand(0);
          /* action-log (file-menu plan): record the RESOLVED open, after the
           * load ran. Only the dialog path comes through here with !filename;
           * a replayed/typed `xschem load f` goes through the scheduler and
           * never re-enters this function -> no double-log. */
          if(!filename && tcl_braceable(f)) log_action("xschem load {%s}", f);
          tcl_call("update_recent_file", f, NULL, NULL);
          if(xctx->portmap[xctx->currsch].table) str_hash_free(&xctx->portmap[xctx->currsch]);
          my_strdup(_ALLOC_ID_, &xctx->sch_path[xctx->currsch],".");
          xctx->sch_path_hash[xctx->currsch] = 0;
          xctx->sch_inst_number[xctx->currsch] = 1;
          zoom_full(1, 0, 1 + 2 * tclgetboolvar("zoom_full_center"), 0.97);
          /* issue 1959 (second pass): THE DOOR OF THE CARD. File > Open, the toolbar's Open and
           * Ctrl-o come here, and with `open_in_new_window` off (the default) they load into the
           * window in front: a newer autosave file of an earlier session beside the sheet was
           * never offered, and the first edit replaced it. Asked only for a name the file dialog
           * gave (a hand's), after the load, as the `load` arm of the scheduler asks it. */
          if(!filename && has_x && xctx->sch[xctx->currsch]) {
            tcl_call("xschem_recover_backup", xctx->sch[xctx->currsch], NULL, NULL);
          }
        } else { /* load in new window/tab */
          tcl_call("update_recent_file", f, NULL, NULL);
          /* issue 1954: a name the file dialog gave is a hand's request; `xschem load_new_window`
           * asks the two new cases itself */
          if(!filename && has_x) tcleval("hand_mark_push");
          /* issue 2109: the box is not asked a second time (the name as the command spells it) */
          if(asked_ok) my_strncpy(already_open_answered_for, abs_sym_path(f, ""), S(already_open_answered_for));
          /* issue 2252: what stands before the door opens (tab_door_state, xschem.tcl) */
          my_strncpy(tab_st0, tcleval("tab_door_state"), S(tab_st0));
          tcl_call("xschem load_new_window", f, NULL, NULL);
          already_open_answered_for[0] = '\0';
          if(!filename && has_x) tcleval("hand_mark_pop");
          /* the with-filename arm of load_new_window does not log (it is the
           * replay form); record this dialog-resolved new-window open here.
           * issue 2252: by what came of the press: `Already open` given up, or a full house,
           * made no tab, and the line is then the comment (tab_door_made, xschem.tcl) */
          if(!filename && tcl_braceable(f)) {
            if(!strcmp(tcl_call("tab_door_made", tab_st0, NULL, NULL), "0")) {
              log_action("# declined: xschem load_new_window {%s}", f);
            } else {
              log_action("xschem load_new_window {%s}", f);
            }
          }
        }
      }
    }
}

/* remove symbol and decrement symbols */
/* Warning: removing a symbol with a loaded schematic will make all symbol references corrupt */
/* you should clear_drawing() first or load_schematic() or link_symbols_to_instances()
   immediately afterwards */
void remove_symbol(int j)
{
  int i,c;
  xSymbol save;

  dbg(1,"clearing symbol %d: %s\n", j, xctx->sym[j].name);
  my_free(_ALLOC_ID_, &xctx->sym[j].prop_ptr);
  my_free(_ALLOC_ID_, &xctx->sym[j].templ);
  my_free(_ALLOC_ID_, &xctx->sym[j].parent_prop_ptr);
  my_free(_ALLOC_ID_, &xctx->sym[j].file_path); /* issue 2151 */
  sym_deps_free(&xctx->sym[j]); /* issue 2176 */
  my_free(_ALLOC_ID_, &xctx->sym[j].type);
  my_free(_ALLOC_ID_, &xctx->sym[j].name);
  /*  /20150409 */
  for(c=0;c<cadlayers; ++c) {
    for(i=0;i<xctx->sym[j].polygons[c]; ++i) {
      if(xctx->sym[j].poly[c][i].prop_ptr != NULL) {
        my_free(_ALLOC_ID_, &xctx->sym[j].poly[c][i].prop_ptr);
      }
      my_free(_ALLOC_ID_, &xctx->sym[j].poly[c][i].x);
      my_free(_ALLOC_ID_, &xctx->sym[j].poly[c][i].y);
      my_free(_ALLOC_ID_, &xctx->sym[j].poly[c][i].selected_point);
    }
    my_free(_ALLOC_ID_, &xctx->sym[j].poly[c]);
    xctx->sym[j].polygons[c] = 0;

    for(i=0;i<xctx->sym[j].lines[c]; ++i) {
      if(xctx->sym[j].line[c][i].prop_ptr != NULL) {
        my_free(_ALLOC_ID_, &xctx->sym[j].line[c][i].prop_ptr);
      }
    }
    my_free(_ALLOC_ID_, &xctx->sym[j].line[c]);
    xctx->sym[j].lines[c] = 0;

    for(i=0;i<xctx->sym[j].arcs[c]; ++i) {
      if(xctx->sym[j].arc[c][i].prop_ptr != NULL) {
        my_free(_ALLOC_ID_, &xctx->sym[j].arc[c][i].prop_ptr);
      }
    }
    my_free(_ALLOC_ID_, &xctx->sym[j].arc[c]);
    xctx->sym[j].arcs[c] = 0;

    for(i=0;i<xctx->sym[j].rects[c]; ++i) {
      if(xctx->sym[j].rect[c][i].prop_ptr != NULL) {
        my_free(_ALLOC_ID_, &xctx->sym[j].rect[c][i].prop_ptr);
      }
      set_rect_extraptr(0, &xctx->sym[j].rect[c][i]);
    }
    my_free(_ALLOC_ID_, &xctx->sym[j].rect[c]);
    xctx->sym[j].rects[c] = 0;
  }
  for(i=0;i<xctx->sym[j].texts; ++i) {
    if(xctx->sym[j].text[i].prop_ptr != NULL) {
      my_free(_ALLOC_ID_, &xctx->sym[j].text[i].prop_ptr);
    }
    if(xctx->sym[j].text[i].txt_ptr != NULL) {
      my_free(_ALLOC_ID_, &xctx->sym[j].text[i].txt_ptr);
      dbg(1, "remove_symbol(): freeing symbol %d text_ptr %d\n", j, i);
    }
    if(xctx->sym[j].text[i].font != NULL) {
      my_free(_ALLOC_ID_, &xctx->sym[j].text[i].font);
    }
    if(xctx->sym[j].text[i].floater_instname != NULL) {
      my_free(_ALLOC_ID_, &xctx->sym[j].text[i].floater_instname);
    }
    if(xctx->sym[j].text[i].floater_ptr != NULL) {
      my_free(_ALLOC_ID_, &xctx->sym[j].text[i].floater_ptr);
    }
  }
  my_free(_ALLOC_ID_, &xctx->sym[j].text);

  my_free(_ALLOC_ID_, &xctx->sym[j].line);
  my_free(_ALLOC_ID_, &xctx->sym[j].rect);
  my_free(_ALLOC_ID_, &xctx->sym[j].arc);
  my_free(_ALLOC_ID_, &xctx->sym[j].poly);
  my_free(_ALLOC_ID_, &xctx->sym[j].lines);
  my_free(_ALLOC_ID_, &xctx->sym[j].polygons);
  my_free(_ALLOC_ID_, &xctx->sym[j].arcs);
  my_free(_ALLOC_ID_, &xctx->sym[j].rects);

  xctx->sym[j].texts = 0;

  save = xctx->sym[j]; /* save cleared symbol slot */
  for(i = j + 1; i < xctx->symbols; ++i) {
    xctx->sym[i-1] = xctx->sym[i];
  }
  xctx->sym[xctx->symbols-1] = save; /* fill end with cleared symbol slot */
  xctx->symbols--;
}

void remove_symbols(void)
{
  int j;

  /* S9 HOOK C (decision D4, issue 0466). The ONE function that sets every
   * inst[].ptr = -1 and tears the symbol table down. `xschem reload_symbols`
   * (scheduler.c) is remove_symbols() + link_symbols_to_instances(-1) and
   * NOTHING else -- no set_modify, no clear_drawing, no load_schematic -- so a
   * .sym whose `type=` changed on disk would otherwise keep rendering the OLD
   * descriptor's block, `type=` being exactly what op_annot::type reads to pick
   * the descriptor. editprop.c's copy_cell path is covered here too. */
  annot_data_changed();
  for(j = 0; j < xctx->instances; ++j) {
    delete_inst_node(j); /* must be deleted before symbols are deleted */
    xctx->inst[j].ptr = -1; /* clear symbol reference on instanecs */
  }
  for(j=xctx->symbols-1;j>=0;j--) {
    dbg(2, "remove_symbols(): removing symbol %d\n",j);
    remove_symbol(j);
  }
  dbg(1, "remove_symbols(): done\n");
}

/* set cached rect .flags bitmask based on attributes, currently:
 * graph                1
 *   unlocked           2
 *   private_cursor     4
 * image             1024
 *   unscaled        2048
 */
int set_rect_flags(xRect *r)
{
  const char *flags;
  unsigned short f = 0;
  if(r->prop_ptr && r->prop_ptr[0]) {
    flags = get_tok_value(r->prop_ptr,"flags",0);
    if(strstr(flags, "graph")) {
      f |= 1;
      if(strstr(flags, "unlocked")) f |= 2;
      if(strstr(flags, "private_cursor")) f |= 4;
    }
    if(strstr(flags, "image")) {
      f |= 1024;
      if(strstr(flags, "unscaled")) f |= 2048;
    }
  }
  r->flags = f;
  dbg(1, "set_rect_flags(): flags=%d\n", f);
  return f;
}

int set_sym_flags(xSymbol *sym)
{
  const char *ptr;
  sym->flags = 0;
  my_strdup2(_ALLOC_ID_, &sym->templ,
             get_tok_value(sym->prop_ptr, "template", 0));

  /* ⚠ issue 1603: THIS my_strdup2 IS LOAD-BEARING FOR THE NETLISTERS. DO NOT make it the
   * my_strdup this tree uses almost everywhere else.
   * xSymbol.type is optional and its absence is a NULL pointer: load_sym_def() (save.c)
   * breaks out before calling this function when the symbol's global-attribute record is
   * empty or absent (`K {}`, or a .sym with no G/K record), so type stays NULL for such a
   * symbol. get_tok_value() never returns NULL -- it returns "" for a missing token -- and
   * my_strdup2 duplicates the empty string, where my_strdup NULLs the destination on an
   * empty source. So this one call is what converts a NULL type into "".
   * reset_caches() runs set_sym_flags() over EVERY symbol, and prepare_netlist_structs()
   * calls reset_caches() first, so every netlister, hilighter and net resolver downstream
   * sees "" rather than NULL. Measured: with my_strdup here instead, an ordinary
   * `xschem netlist` on a schematic instancing such a symbol segfaults at the
   * IS_LABEL_OR_PIN test in set_lab_or_pin_inst_attr() and then at instcheck()'s bus_tap
   * initialiser, both in netlist.c. Those two sites carry their own guards now, so the
   * flip no longer crashes -- but nothing else in the netlisters is fenced by anything
   * except this token. */
  my_strdup2(_ALLOC_ID_, &sym->type,
             get_tok_value(sym->prop_ptr, "type",0));

  if(!strboolcmp(get_tok_value(sym->prop_ptr,"highlight",0), "true"))
    sym->flags |= HILIGHT_CONN;

  if(!strboolcmp(get_tok_value(sym->prop_ptr,"hide",0), "true"))
    sym->flags |= HIDE_INST;

  ptr = get_tok_value(sym->prop_ptr,"spice_ignore",0);
  if(!strcmp(ptr, "short"))
       sym->flags |= SPICE_SHORT;
  else if(!strboolcmp(ptr, "true") || !strcmp(ptr, "open"))
       sym->flags |= SPICE_IGNORE;

  ptr = get_tok_value(sym->prop_ptr,"spectre_ignore",0);
  if(!strcmp(ptr, "short"))
       sym->flags |= SPECTRE_SHORT;
  else if(!strboolcmp(ptr, "true") || !strcmp(ptr, "open"))
       sym->flags |= SPECTRE_IGNORE;

  ptr = get_tok_value(sym->prop_ptr,"verilog_ignore",0);
  if(!strcmp(ptr, "short"))
       sym->flags |= VERILOG_SHORT;
  else if(!strboolcmp(ptr, "true") || !strcmp(ptr, "open"))
       sym->flags |= VERILOG_IGNORE;

  ptr = get_tok_value(sym->prop_ptr,"vhdl_ignore",0);
  if(!strcmp(ptr, "short"))
       sym->flags |= VHDL_SHORT;
  else if(!strboolcmp(ptr, "true") || !strcmp(ptr, "open"))
       sym->flags |= VHDL_IGNORE;

  ptr = get_tok_value(sym->prop_ptr,"tedax_ignore",0);
  if(!strcmp(ptr, "short"))
       sym->flags |= TEDAX_SHORT;
  else if(!strboolcmp(ptr, "true") || !strcmp(ptr, "open"))
       sym->flags |= TEDAX_IGNORE;

  ptr = get_tok_value(sym->prop_ptr,"lvs_ignore",0);
  if(!strcmp(ptr, "short"))
       sym->flags |= LVS_IGNORE_SHORT;
  else if(!strboolcmp(ptr, "true") || !strcmp(ptr, "open"))
       sym->flags |= LVS_IGNORE_OPEN;
  dbg(1, "set_sym_flags: inst %s flags=%d\n", sym->name, sym->flags);
  return 0;
}



int set_wire_flags(xWire *wire)
{
  const char *ptr;
  wire->flags = 0;

  ptr = get_tok_value(wire->prop_ptr,"spice_ignore",0);
  if(!strboolcmp(ptr, "true") || !strcmp(ptr, "open"))
    wire->flags |= SPICE_IGNORE;

  ptr = get_tok_value(wire->prop_ptr,"spectre_ignore",0);
  if(!strboolcmp(ptr, "true") || !strcmp(ptr, "open"))
    wire->flags |= SPECTRE_IGNORE;

  ptr = get_tok_value(wire->prop_ptr,"verilog_ignore",0);
  if(!strboolcmp(ptr, "true") || !strcmp(ptr, "open"))
    wire->flags |= VERILOG_IGNORE;

  ptr = get_tok_value(wire->prop_ptr,"vhdl_ignore",0);
  if(!strboolcmp(ptr, "true") || !strcmp(ptr, "open"))
    wire->flags |= VHDL_IGNORE;

  ptr = get_tok_value(wire->prop_ptr,"tedax_ignore",0);
  if(!strboolcmp(ptr, "true") || !strcmp(ptr, "open"))
    wire->flags |= TEDAX_IGNORE;

  ptr = get_tok_value(wire->prop_ptr,"lvs_ignore",0);
  if(!strboolcmp(ptr, "true") || !strcmp(ptr, "open"))
    wire->flags |= LVS_IGNORE_OPEN;

  dbg(1, "set_wire_flags: wire flags=%d\n", wire->flags);
  return 0;
}


int set_inst_flags(xInstance *inst)
{
  const char *ptr;
  /* do not clear IGNORE_INST bit, used in draw_symbol(), nor INST_BARBOX, which says what
   * the box kept by the last measure holds (symbol_bbox()) */
  inst->flags &= (IGNORE_INST | INST_BARBOX);
  my_strdup2(_ALLOC_ID_, &inst->instname, get_tok_value(inst->prop_ptr, "name", 0));
  dbg(1, "set_inst_flags(): instname=%s\n", inst->instname);
  if(inst->ptr >=0) {
    char *type = xctx->sym[inst->ptr].type;
    int cond= type && IS_LABEL_SH_OR_PIN(type);
    if(cond) {
      inst->flags |= PIN_OR_LABEL;
      my_strdup2(_ALLOC_ID_, &(inst->lab), get_tok_value(inst->prop_ptr,"lab",0));
    }
  }

  /* issue 2284: the WORD is in the text, so the attribute may be there: a first test that costs
   * no token read for the instances without it (this runs at load_inst() before the symbol is
   * bound). Whether the attribute itself is there, on a pin, with a usable value, is asked by
   * inst_pin_scale() with the token reader. */
  if(inst->prop_ptr && strstr(inst->prop_ptr, "pin_scale")) inst->flags |= PIN_SCALED;
  /* issue 2389: the instance's tick. The word is looked for first, as above. What the tick
   * bars, and that it does so on a label or a pin only: sym_text_overbar() (src/draw.c). */
  if(inst->prop_ptr && strstr(inst->prop_ptr, "overbar") &&
     !strboolcmp(get_tok_value(inst->prop_ptr, "overbar", 0), "true")) inst->flags |= INST_OVERBAR;

  if(!strboolcmp(get_tok_value(inst->prop_ptr,"hide",0), "true"))
    inst->flags |= HIDE_INST;
  if(!strboolcmp(get_tok_value(inst->prop_ptr,"hide_texts",0), "true"))
    inst->flags |= HIDE_SYMBOL_TEXTS;

  ptr = get_tok_value(inst->prop_ptr,"spice_ignore",0);
  if(!strcmp(ptr, "short"))
    inst->flags |= SPICE_SHORT;
  else if(!strboolcmp(ptr, "true") || !strcmp(ptr, "open"))
    inst->flags |= SPICE_IGNORE;

  ptr = get_tok_value(inst->prop_ptr,"spectre_ignore",0);
  if(!strcmp(ptr, "short"))
    inst->flags |= SPECTRE_SHORT;
  else if(!strboolcmp(ptr, "true") || !strcmp(ptr, "open"))
    inst->flags |= SPECTRE_IGNORE;

  ptr = get_tok_value(inst->prop_ptr,"verilog_ignore",0);
  if(!strcmp(ptr, "short"))
    inst->flags |= VERILOG_SHORT;
  else if(!strboolcmp(ptr, "true") || !strcmp(ptr, "open"))
    inst->flags |= VERILOG_IGNORE;

  ptr = get_tok_value(inst->prop_ptr,"vhdl_ignore",0);
  if(!strcmp(ptr, "short"))
    inst->flags |= VHDL_SHORT;
  else if(!strboolcmp(ptr, "true") || !strcmp(ptr, "open"))
    inst->flags |= VHDL_IGNORE;

  ptr = get_tok_value(inst->prop_ptr,"tedax_ignore",0);
  if(!strcmp(ptr, "short"))
    inst->flags |= TEDAX_SHORT;
  else if(!strboolcmp(ptr, "true") || !strcmp(ptr, "open"))
    inst->flags |= TEDAX_IGNORE;

  ptr = get_tok_value(inst->prop_ptr,"lvs_ignore",0);
  if(!strcmp(ptr, "short"))
    inst->flags |= LVS_IGNORE_SHORT;
  else if(!strboolcmp(ptr, "true") || !strcmp(ptr, "open"))
    inst->flags |= LVS_IGNORE_OPEN;

  if(!strboolcmp(get_tok_value(inst->prop_ptr,"highlight",0), "true"))
    inst->flags |= HILIGHT_CONN;

  inst->embed = !strboolcmp(get_tok_value(inst->prop_ptr, "embed", 2), "true");

  dbg(1, "set_inst_flags: inst %s flags=%d\n", inst->instname, inst->flags);
  return 0;
}

/* ----------------------------------------------------------------------------
 * 0614 -- THE IMPLICIT ANNOTATION CLASS, DERIVED FROM THE TEXT'S CONTENT
 *
 * The user RULED (issue 0614, superseding 0613): the three OP chords own the node
 * voltages too. `6` |= bit0 (device OP blocks), `Alt-6` |= bit1 (node voltages and
 * branch currents), `Ctrl-6` = 0 -- two additive setters and one clear-all. Before
 * this, bit1 gated `hide=voltage` and NOTHING ELSE: measured, that token appears in
 * zero shipped .sym/.sch files, so masks 1 and 3 rendered byte-identically (the
 * user's own 169897 == 169897 on bandgap_opamp) and `Ctrl-6` still painted every
 * voltage. Node voltages arrive by a different road entirely: a symbol text
 * `T {@spice_get_voltage} ... {layer=15}` expanded by translate() out of
 * xctx->raw->cursor_b_val[], which never consults annot_show.
 *
 * 0614's option B, taken: classify by CONTENT, so the ONE predicate text_hidden()
 * answers for those texts too and no tenth visibility test is added anywhere.
 *
 * IS, NOT CONTAINS -- and that is 158 shipped records. sky130 ships 119 `hide=true`
 * `@spice_get_node` annotations at layers 15/17 and 39
 * `vgs=expr(@#1:spice_get_voltage - @#2:spice_get_voltage)` records, and
 * devices/nmos4.sym:56-57 / pmos4.sym:60-61 carry
 * `tcleval(vgs=[to_eng {@#1:spice_get_voltage ...}])` at layer 15 with NO hide token.
 * Those are DEVICE OP info, not node voltages; a substring match would both re-gate
 * and re-colour every one of them, and would delete the shipped prose floater
 * `Power: @spice_get_voltage(power)\W` (xschem_library/examples/cmos_example.sch:194)
 * that a user typed on purpose.
 *
 * SIX SPELLINGS, NOT THE FIVE 0614 PRINTS (decision D5). ADDED:
 * `@#<pin>:spice_get_voltage` (get_pin_attr, token.c:4315) -- 0615's own example,
 * devices/bus_tap.sym:37, carries exactly that form; and `@spice_get_diff_voltage`
 * (token.c:5094). DROPPED: `@spice_get_current<n>`, which has no branch anywhere in
 * token.c and whose only appearance in the tree is a stale comment at save.c:5743,
 * where 0614's list was copied from. `@spice_get_modelparam*` /
 * `@spice_get_modelvoltage*` are deliberately NOT classified: token.c:5163 matches
 * them and they then silently produce nothing (issue 0418), and they are device OP
 * info, i.e. bit0's business.
 *
 * THE `@#<pin>:` SPLIT MIRRORS get_pin_and_attr() (token.c:412) EXACTLY -- track
 * `[`/`]` and cut at the first UNBRACKETED ':' -- so `@#A[3:0]:spice_get_voltage`
 * classifies. Any stricter pin scan drops it, and the two rules must not drift.
 *
 * AN ARGUMENT LIST IS ACCEPTED ONLY WHEN ')' IS THE LAST CHARACTER, and the match is
 * then made on the text LEFT of the first '('. That is what survives save.c:5722/5744,
 * which rewrite an LCC-embedded `@spice_get_voltage` into
 * `@spice_get_voltage(<parentpath><lab>)` BEFORE set_text_flags runs at save.c:5780 --
 * the path component contains DOTS, so a classifier that validated the argument as an
 * identifier would silently drop every LCC annotation.
 *
 * INVARIANT I7 IS THE WHOLE REASON FOR annot_class_free(). text_hidden() tests the
 * CLASS bits BEFORE show_hidden_texts, so an implicit class set on top of an explicit
 * `hide=` would silently move that text from the View > Show hidden texts switch to
 * the annotation mask. Nine tracked records do carry both -- xschem_library/pcb/
 * pcb_current_protection_embed.sch:174,441,456 and its xschem_libraries_oa/ and
 * xschem_libs_newsym/ mirrors, `hide=true` on a bare @spice_get_voltage /
 * @spice_get_current. The implicit class is therefore added ONLY when the `hide=`
 * chain set no bit at all.
 *
 * THE NAME CLASS (TEXT_ANNOT_NAME, issue 1244, item A2) SITS OUTSIDE THAT GATE ON
 * PURPOSE. It is not a visibility authority: it is absent from the
 * content-class-to-mask helper below, so text_hidden() early-returns on nothing for
 * it and it can move no text between View > Show hidden texts and the annotation
 * mask. The mechanism annot_class_free() protects against therefore does not exist
 * for it, and annot_name_token() below is applied unconditionally. Measured before
 * choosing: ZERO of the 4,823 shipped name records carry a `hide=` token, so gated
 * and ungated are byte-identical on every file in this tree.
 * ------------------------------------------------------------------------- */

#define ANNOT_CONTENT_NONE    0
#define ANNOT_CONTENT_VOLTAGE 1
#define ANNOT_CONTENT_CURRENT 2

/* 1 == the `hide=` token set NO bit, so an implicit class may be added on top. */
static int annot_class_free(int flags)
{
  return !(flags & (HIDE_TEXT | HIDE_TEXT_INSTANTIATED | HIDE_TEXT_OP | HIDE_TEXT_VOLTAGE));
}

static int annot_ident_char(int c)
{
  return (c >= '0' && c <= '9') || (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_';
}

/* ANNOT_CONTENT_NONE / _VOLTAGE / _CURRENT for the WHOLE trimmed string. */
static int annot_content_class(const char *txt)
{
  const char *s, *e, *p, *colon, *op;
  int bracket;
  size_t len;

  if(!txt) return ANNOT_CONTENT_NONE;
  s = txt;
  while(*s == ' ' || *s == '\t' || *s == '\n' || *s == '\r') ++s;
  if(s[0] != '@') return ANNOT_CONTENT_NONE;
  e = s + strlen(s);
  while(e > s && (e[-1] == ' ' || e[-1] == '\t' || e[-1] == '\n' || e[-1] == '\r')) --e;
  if(e > s && e[-1] == ')') {
    op = NULL;
    for(p = s; p < e; ++p) if(*p == '(') { op = p; break; }
    if(!op) return ANNOT_CONTENT_NONE;
    e = op;                     /* the (...) argument is not part of the token itself */
  } else {
    /* a stray parenthesis anywhere means this is not a bare token */
    for(p = s; p < e; ++p) if(*p == '(' || *p == ')') return ANNOT_CONTENT_NONE;
  }
  /* @#<pin>:spice_get_voltage -- the pin-indexed/pin-named form. The scan is
   * get_pin_and_attr()'s (token.c:412): bracketed ':' belongs to a bus range. */
  if(e - s > 2 && s[1] == '#') {
    colon = NULL;
    bracket = 0;
    for(p = s + 2; p < e; ++p) {
      if(*p == '[') { bracket = 1; continue; }
      if(*p == ']') { bracket = 0; continue; }
      if(*p == ':' && !bracket) { colon = p; break; }
    }
    if(!colon || colon == s + 2) return ANNOT_CONTENT_NONE;
    len = (size_t)(e - (colon + 1));
    if(len == 17 && !strncmp(colon + 1, "spice_get_voltage", 17)) return ANNOT_CONTENT_VOLTAGE;
    return ANNOT_CONTENT_NONE;
  }
  len = (size_t)(e - s);
  if(len == 18 && !strncmp(s, "@spice_get_voltage", 18)) return ANNOT_CONTENT_VOLTAGE;
  if(len == 23 && !strncmp(s, "@spice_get_diff_voltage", 23)) return ANNOT_CONTENT_VOLTAGE;
  if(len >= 18 && !strncmp(s, "@spice_get_current", 18)) {
    if(len == 18) return ANNOT_CONTENT_CURRENT;         /* @spice_get_current */
    if(s[18] != '_' || len == 19) return ANNOT_CONTENT_NONE;
    for(p = s + 19; p < e; ++p) {                       /* @spice_get_current_<param> */
      if(!annot_ident_char((unsigned char)*p)) return ANNOT_CONTENT_NONE;
    }
    return ANNOT_CONTENT_CURRENT;
  }
  return ANNOT_CONTENT_NONE;
}

/* 1244 -- 1 when the WHOLE trimmed text is one of the three shipped name spellings,
 * 0 otherwise. A SEPARATE function from annot_content_class(), not a third arm of it,
 * for two reasons that are both structural rather than stylistic:
 *   - annot_content_class carries two rules that exist SOLELY because load_sym_def()
 *     rewrites an LCC-embedded `@spice_get_voltage` into
 *     `@spice_get_voltage(<parentpath><lab>)` BEFORE set_text_flags runs: the
 *     trailing-`)` argument rule and the `@#<pin>:` split. Nothing anywhere rewrites
 *     a name spelling -- `@spiceprefix@name` reaches set_text_flags verbatim -- so
 *     inheriting those rules would classify `@name(anything)` as a name, which is not
 *     a whole-string match;
 *   - this class is UNCONDITIONAL while annot_content_class's result feeds the gated
 *     block, so folding them would force a restructure of the caller.
 * WHAT IS COPIED, DELIBERATELY AND EXACTLY: the two-ended whitespace trim, the
 * `s[0] != '@'` fast reject, and a length + strncmp pairing. The length is not a
 * style choice -- the trim walks two pointers into a const string and cannot
 * NUL-terminate it, so strcmp is unavailable without allocating in a function called
 * per text per load. That pairing IS the whole-string discipline: it is why `@names`,
 * `@name_foo`, `x=@name` and the 42 shipped multi-line `@name\n@value` records are
 * all correctly denied. Measured: all 4,823 shipped name records are already exact
 * without the trim, so the trim is inert on this tree and is kept for the user's own
 * files and for consistency with the classifier above. */
/* ⚠ EXPORTED (item A3, issue 1249). It was static until the three render back ends
 * needed it: draw.c, svgdraw.c and psprint.c each carried a byte-identical
 * `strcmp(txt, "@symname") && strcmp(txt, "@name")` keep-name test for
 * hide_symbols=2, which misses the third spelling -- so at that setting gf180's
 * whole FET family and the generic devices/nmos4.sym lost their names on screen,
 * in SVG and in PDF. Four copies of one predicate are now one builder (invariant
 * I1); row N14 of tests/headless/test_annot_declutter_1244.tcl was flipped from
 * {1 1 1 0 0} to {1 1 1 1 1} deliberately to record the repair. */
int annot_name_token(const char *txt)
{
  const char *s, *e;
  size_t len;

  if(!txt) return 0;
  s = txt;
  while(*s == ' ' || *s == '\t' || *s == '\n' || *s == '\r') ++s;
  if(s[0] != '@') return 0;
  e = s + strlen(s);
  while(e > s && (e[-1] == ' ' || e[-1] == '\t' || e[-1] == '\n' || e[-1] == '\r')) --e;
  len = (size_t)(e - s);
  if(len ==  5 && !strncmp(s, "@name", 5)) return 1;
  if(len ==  8 && !strncmp(s, "@symname", 8)) return 1;
  if(len == 17 && !strncmp(s, "@spiceprefix@name", 17)) return 1;
  return 0;
}

int set_text_flags(xText *t)
{
  const char *str;
  t->flags = 0;
  t->hcenter = 0;
  t->vcenter = 0;
  t->layer = -1; /* -1 means default TEXTLAYER is to be used */
  if(t->prop_ptr) {
    my_strdup(_ALLOC_ID_, &t->font, get_tok_value(t->prop_ptr, "font", 0));
    str = get_tok_value(t->prop_ptr, "hcenter", 0);
    t->hcenter = strboolcmp(str, "true")  ? 0 : 1;
    str = get_tok_value(t->prop_ptr, "vcenter", 0);
    t->vcenter = strboolcmp(str, "true")  ? 0 : 1;
    str = get_tok_value(t->prop_ptr, "layer", 0);
    if(str[0]) t->layer = atoi(str);
    str = get_tok_value(t->prop_ptr, "slant", 0);
    t->flags |= strcmp(str, "oblique")  ? 0 : TEXT_OBLIQUE;
    t->flags |= strcmp(str, "italic")  ? 0 : TEXT_ITALIC;
    str = get_tok_value(t->prop_ptr, "weight", 0);
    t->flags |= strcmp(str, "bold")  ? 0 : TEXT_BOLD;
    /* issue 2389: the text's own tick, see overbar_split() (src/draw.c). The word is looked
     * for first, so a text without it costs no token read. */
    if(strstr(t->prop_ptr, "overbar") && !strboolcmp(get_tok_value(t->prop_ptr, "overbar", 0), "true"))
      t->flags |= TEXT_OVERBAR;
    str = get_tok_value(t->prop_ptr, "hide", 0);
    /* S7: `hide=` now also names an ANNOTATION CLASS. Exact, case-sensitive strcmp,
     * placed before the strboolcmp fallback and mirroring the `instance` branch, so
     * no existing value changes class: the whole tree carries only hide=instance,
     * hide=true and hide=op, and hide=1/on/yes still reach strboolcmp (invariant I7). */
    if(!strcmp(str, "instance")) t->flags |= HIDE_TEXT_INSTANTIATED;
    else if(!strcmp(str, "op")) t->flags |= HIDE_TEXT_OP;
    else if(!strcmp(str, "voltage")) t->flags |= HIDE_TEXT_VOLTAGE;
    else {
      t->flags |= strboolcmp(str, "true")  ? 0 : HIDE_TEXT;
    }
    str = get_tok_value(t->prop_ptr, "name", 0);
    if(!xctx->tok_size) {
      str = get_tok_value(t->prop_ptr, "floater", 0);
      if(xctx->tok_size && !strboolcmp(str, "true")) str = "true";
    }
    t->flags |= xctx->tok_size ? TEXT_FLOATER : 0;
    my_strdup2(_ALLOC_ID_, &t->floater_instname, str);
  }
  /* 1244 -- THE IMPLICIT NAME CLASS (item A2), and it is set UNCONDITIONALLY, which is
   * the one place this class departs from the two below it. The annot_class_free()
   * gate exists for ONE named mechanism: those two bits are a VISIBILITY AUTHORITY
   * that text_hidden() early-returns on BEFORE show_hidden_texts, so an implicit class
   * stacked on an explicit `hide=` would silently move that text from View > Show
   * hidden texts to the annotation mask, and nine tracked records really do carry
   * both. TEXT_ANNOT_NAME is deliberately NOT named by the content-class-to-mask
   * helper further down, so it gates nothing and can move no text between the two
   * switches -- the mechanism the gate protects against does not exist for it, and
   * invariant I7 holds in BOTH directions: a `hide=true` on an @name text keeps
   * answering show_hidden_texts alone, exactly as it does today, and this bit can
   * never make a hidden text appear.
   * MEASURED FIRST, AND IT DOES NOT DISCRIMINATE: ZERO of the 4,823 shipped name
   * records (4,632 .sym + 191 .sch, brace-balanced props scan) carry any `hide=`
   * token, so gated and ungated are byte-identical on every file in this tree, in
   * every PDK, today and after item A3. The choice is therefore about the USER's own
   * future files: gating it would cost a name under the one feature whose promise is
   * "its name and the OP numbers, nothing else". Rows N7/N8 of
   * tests/headless/test_annot_declutter_1244.tcl pin this; the full argument and the
   * rejected alternative are in doc/claude/op_param_batch/receipts/A2.md. */
  if(annot_name_token(t->txt_ptr)) t->flags |= TEXT_ANNOT_NAME;
  /* 0614: the IMPLICIT class, from the content. OUTSIDE the if(t->prop_ptr) block so a
   * text with no property string at all is classified too. `hide=` always wins:
   * annot_class_free() is false the moment the chain above set any bit (invariant I7).
   * Computed HERE, once, rather than inside text_hidden(): the predicate is evaluated
   * per text per instance per frame and has no access to the string, `flags` rides the
   * whole-struct copies in copy_symbol()/in_memory_undo/copy_objects() for free, and the
   * six colour sites get the answer without being handed the string too. */
  if(annot_class_free(t->flags)) {
    int cls = annot_content_class(t->txt_ptr);
    if(cls == ANNOT_CONTENT_VOLTAGE)      t->flags |= TEXT_ANNOT_VOLTAGE;
    else if(cls == ANNOT_CONTENT_CURRENT) t->flags |= TEXT_ANNOT_CURRENT;
  }
  return 0;
}

/* ----------------------------------------------------------------------------
 * TEXT VISIBILITY -- ONE predicate for every render/geometry back end (S7,
 * doc/claude/specs/op_annotation.md). Before this there were TEN copy-pasted
 * `if(!xctx->show_hidden_texts && (flags & ...)) continue;` tests spread over
 * draw.c, svgdraw.c, psprint.c, select.c and actions.c -- and they were not ten
 * copies of one test but two different tests (see TEXT_CTX_* in xschem.h), which
 * is why the predicate takes the context instead of one folded mask.
 *
 * Annotation classes (hide=op / hide=voltage) are tested FIRST and answer only to
 * the annot_show mask: they are deliberately NOT overridable by show_hidden_texts
 * (decision D3). hide=true / hide=instance keep exactly their previous behaviour
 * (invariant I7) -- with neither class bit set this function is provably identical
 * to the ten tests it replaced.
 * ------------------------------------------------------------------------- */

/* Cached mirror of the annot_show Tcl var, shaped after pin_names_sync_cache()
 * above (the P6 precedent): text_hidden() is evaluated per text per instance per
 * frame, so a tclgetvar per call is too costly. Refreshed at each BULK visibility
 * evaluation -- draw(), calc_drawing_bbox(), `xschem print`, `xschem
 * update_all_sym_bboxes`, startup and the CLI batch print -- because svg_draw(),
 * create_ps() and symbol_bbox() do NOT go through draw(). Since item A6-c
 * symbol_bbox() refreshes it ITSELF, through annot_show_pull_cache() below -- the
 * pull WITHOUT this function's 0688 backstop, for the reason written there.
 * NOTE this is why the mirror is a push+pull: `xschem set annot_show` writes the
 * Tcl var too, so a later
 * sync can never undo the setter (decision D4). show_hidden_texts' own pull cache is
 * refreshed at only three sites and is measurably stale in the export paths -- that
 * is issue 0453 and is deliberately NOT fixed here. */
void annot_show_sync_cache(void)
{
  annot_show_pull_cache();
  /* 0688 -- THE BACKSTOP. A root-sheet change that never runs load_schematic()
   * (clear_schematic() composes a fresh untitled name IN PLACE, save.c:4850) is
   * invisible to the deterministic seam in save.c, so the pull above is followed
   * by the same check. Placed AFTER the pull deliberately: the pull is what makes
   * the C field agree with the Tcl var, and clearing before it would be undone by
   * it. */
  annot_show_check_root();
}

/* 1244 (item A6-c, issue 1260 part 3) -- THE PULL ALONE, WITHOUT THE 0688 BACKSTOP.
 * A SPLIT of annot_show_sync_cache() above, not a second pull: that function now IS
 * this one plus the 0688 root check, so there is still exactly one place that
 * makes the C mirror agree with the Tcl var (invariant I1) and the backstop still has
 * exactly the eight bulk entry points it had.
 *
 * ⚠ WHY A READ-ONLY GEOMETRY VERB MAY NOT RUN THE BACKSTOP. That check can
 * annot_show_set(0), i.e. CLEAR the mask -- which is why item A5-c left the mask
 * unsynced at `recompute_inst_bbox` and accepted that the two symbol_bbox() doors then
 * answered opposite picks for a bare `set ::annot_show` (issue 1260 part 3, measured:
 * one door answered M1 and the other answered nothing, on the same instant and the
 * same pick). symbol_bbox() computes a bounding box; it must not be able to disarm the
 * annotation as a side effect. So the geometry path calls THIS, and the eight bulk
 * evaluation entry points keep calling the function above. */
void annot_show_pull_cache(void)
{
  const char *s;
  if(!xctx) return;
  xctx->annot_show = tclgetintvar("annot_show");
  /* 0615: annot_voltage_layer rides the SAME pull, deliberately -- this function is
   * already called at all EIGHT bulk-evaluation entry points (draw.c:10504,
   * svgdraw.c:1098, psprint.c:1370, scheduler.c x2, xinit.c x2, actions.c:4698), which
   * is exactly the staleness trap show_hidden_texts fell into (issue 0453: refreshed at
   * three sites, none of them an export entry, so its FIRST export after a Tcl-side
   * change renders the old value). Item A6-c added a NINTH caller of the pull,
   * symbol_bbox() (src/select.c) -- see the block above this function.
   * NOT tclgetintvar(): on a missing variable it returns 0 AND dbg(0)-logs, and 0 is
   * BACKLAYER -- the annotation would silently paint in the background colour. */
  s = tclgetvar("annot_voltage_layer");
  if(s && s[0]) xctx->annot_voltage_layer = atoi(s);
}

/* 0688 -- THE ONE C WRITER OF THE MASK (invariant I1). Every `xschem set
 * annot_show` lands here, so "the mask is on" and "this is the sheet it was armed
 * for" are ONE fact written in ONE place. Two independent builders of that pair is
 * precisely the silent drift I1 exists to forbid, and it is what let the reverted
 * 0683 attempt clear a mask it had never stamped.
 *
 * The stamp is xctx->sch[0], the window's ROOT sheet -- NOT sch[currsch]. Descend
 * and go_back deliberately KEEP the mask ("this window is in annotate mode",
 * issue 0688 section 1) and sch[0] does not move under either, so keying on the
 * root is descend-safe by construction rather than by a special case.
 *
 * mask 0 FREES the stamp: an unarmed mask has nothing to belong to, and leaving a
 * stale path there would make the next arm-by-rc look like an armed-and-stamped
 * one. */
void annot_show_set(int mask)
{
  int old;
  if(!xctx) return;
  old = xctx->annot_show;
  xctx->annot_show = mask;
  tclsetintvar("annot_show", xctx->annot_show);
  if(!mask) { my_strdup(_ALLOC_ID_, &xctx->annot_root, NULL); return; }
  /* 1244 / ISSUE 1247 -- A PURE DECLUTTER TOGGLE DOES NOT ADOPT A MASK IT DID NOT ARM.
   * Measured before the change: an xschemrc-armed `annot_show 3` reaches xctx through
   * annot_show_sync_cache() and is therefore NEVER stamped -- decision D2 of issue
   * 0688, and what makes a rc-armed annotation survive File > Open. Two `Ctrl-Alt-6`
   * presses are a NET-ZERO PAIR whose advertised effect is nothing (3 -> 11 -> 3), but
   * each of them went through this setter and stamped the root, so the pair silently
   * converted that annotation into one the next File > Open cleared. CONTROL/VARIANT,
   * both driven: with no presses the mask survives the open; with the pair it read 0.
   * Row A25 is that pair of runs.
   *
   * THE TEST IS `THE DECLUTTER BIT AND NOTHING ELSE MOVED`, exact rather than subset,
   * and the exactness is what keeps issue 0688 whole: any write that changes an
   * ARMING bit -- including a write that changes nothing at all, which is how a menu
   * or a script says "annotate THIS sheet" -- still stamps, so a setter-armed mask
   * still names its sheet and is still dropped when the root moves (row A26).
   * REJECTED, and it is refuted by measurement rather than by taste: "do not stamp
   * when the mask is unchanged" does not fix 1247 at all -- the pair is 3 -> 11 -> 3
   * and BOTH writes change the mask. Also rejected: routing the xschemrc arm through
   * this setter, which reverses decision D2 of 0688 outright.
   *
   * ⚠ THIS IS A LADDER L3 CALL AND THE QUESTION IS THE USER'S. After it, pressing the
   * declutter chord on an rc-armed sheet leaves the mask rc-armed; today that press
   * adopts it and the next File > Open clears it. Recorded as `rule` debt
   * 1244_A3_rc_armed_stamp. See doc/claude/issues/1247-*.md. */
  if(old && (old ^ mask) == ANNOT_SHOW_NOPARAM) return;
  my_strdup(_ALLOC_ID_, &xctx->annot_root, xctx->sch[0]);
}

/* 0688 -- THE CLEAR. "Is this mask still about the sheet that is loaded?" If the
 * root moved, the annotation goes with it.
 *
 * ⚠ IT TOUCHES NO WAVEFORM DATABASE, AND THAT IS THE POINT. The reverted attempt
 * cleared op/dc/tran at the session path and RE-READ; when the re-read hit a raw
 * ngspice was mid-rewrite (readable but truncated) the user's loaded database was
 * destroyed and nothing replaced it. This writes one int, one Tcl var and one
 * path stamp and never opens a file. A raw legitimately stays in the registry
 * across a File > Open -- coming back to the first sheet answers out of memory.
 *
 * A NULL stamp is "never armed through the setter" and is left ALONE: an
 * `set annot_show 1` in the user's xschemrc (honoured at xinit.c:3839) never
 * passes through annot_show_set, so it is never stamped and must never be
 * cleared. That is decision D2 and it is what keeps this fix inside the 0683
 * ruling's scope. */
static int annot_backup_load = 0; /* issue 1953: load_backup_as() is reading a sheet's autosave file */

void annot_show_check_root(void)
{
  if(!xctx) return;
  if(!xctx->annot_show) return;
  if(!xctx->annot_root) return;
  if(xctx->sch[0] && !strcmp(xctx->annot_root, xctx->sch[0])) return;
  /* issue 1953: THE ROOT'S OWN AUTOSAVE FILE IS THE ROOT SHEET. load_backup_as() (save.c) reads a
   * sheet with unsaved edits through load_schematic() under the autosave file's own name and gives
   * the sheet its name back only after that load has returned, so on the way back up to an edited
   * ROOT sheet (go_back(), `xschem load_backup`) this check saw sch[0] == "<cell>~.sch" and took it
   * for another design. backup_file_name() only builds a name: nothing is read or written here.
   * ONLY WHILE load_backup_as() IS READING IT (annot_show_backup_load): the same file opened by
   * hand, or by a script, is another design in the window and clears the mask as it always did --
   * the annotation of the bench must not stand on a window that shows another file. */
  if(annot_backup_load) {
    char bak[PATH_MAX];
    if(xctx->sch[0] && backup_file_name(bak, S(bak), xctx->annot_root) && !strcmp(bak, xctx->sch[0])) return;
  }
  annot_show_set(0);
}

/* issue 1953: load_backup_as() (save.c) brackets its load_schematic() with (1) and (0) */
void annot_show_backup_load(int on)
{
  annot_backup_load = on;
}

/* issue 1962 -- THE OP VALUES OF THE RUN BEFORE AN EDIT ARE MARKED (doc/claude/issues/1962-*.md).
 * WHAT THE MARK MEANS (the ruling of 7 December, second pass): THE SHEET IN THIS WINDOW IS NOT
 * THE SHEET OF THE NETLIST THE DRAWN VALUES COME FROM. So the two sheets are COMPARED, by what
 * they hold, and nothing is counted: no undo position, no modified flag, no file time of a sheet.
 *   op_sheet_sig()            what a sheet holds for a netlist, as one number: every instance
 *                             (symbol, place, orientation, attributes) and every wire (its line,
 *                             its attributes). The instances are summed, so their order does not
 *                             count; a wire adds the difference of its two ends' numbers, so a
 *                             wire cut in two at a point of its own length adds the same as the
 *                             uncut one (a netlist does that to the sheet in memory). Texts and
 *                             drawn shapes are not in it: they are not in a netlist.
 *   op_values_netlisted()     the `netlist` branch of the dispatcher calls it when the netlister
 *                             is back: the sheet's number is kept as the reference that WAITS
 *                             (op_pend), with the time.
 *   op_values_note()          update_op() (save.c), the one publisher of point 0, calls it.
 *                             Results NEWER than every results file drawn in this session are a
 *                             new run's: the waiting reference becomes the one in force (op_ref),
 *                             when the results were written after that netlist. New results with
 *                             NO new netlist (a Run of the deck that is there, the next point of
 *                             a campaign) keep the reference of the last netlist. Only where
 *                             nothing of the design was netlisted in this session is the sheet
 *                             as it is when the values are loaded the reference. The same
 *                             results drawn again, or older ones (ASE-L
 *                             switches between the results it holds while it plots and
 *                             measures), change nothing. So an edit made WHILE the simulation
 *                             runs stays marked when the run ends, and the values of the run
 *                             before stay marked until the new ones are drawn.
 *   op_values_loaded()        load_schematic() (save.c) calls it at its end: a sheet with no
 *                             reference gets the sheet as loaded as one.
 *   op_values_old()           1 when the sheet shown is not its reference, or when another
 *                             sheet of the same design (the same top sheet) was not its
 *                             reference when it was last asked (op_diff): an edit in a block
 *                             below marks the bench too, an edited bench the blocks below it.
 *                             A sheet with no reference (a block, another design) gets one the
 *                             first time it is asked: the sheet as it is shown then; such a
 *                             reference lasts until the next new results.
 * The references are kept by the sheet's file name for the whole session, not by window: a tab
 * or window opened on a sheet that another one holds marked is marked too, saved or not.
 * Nothing is latched: a sheet that is its reference again (an undo, a redo, a reload from the
 * disk, a gesture given up) has no mark. A save does not take the mark away: the sheet is
 * still not the netlist's.
 * COST. The number is worked out again only when the sheet changed (set_modify()'s counter, the
 * undo position, the two counts, a load): once per edit, where the autosave file is written too.
 * A redraw compares integers and looks up one name per level. */
static Str_hashtable op_ref = {NULL, 0};   /* sheet name -> "<kind><serial>:<number>" */
static Str_hashtable op_pend = {NULL, 0};  /* sheet name -> "<number>", of the last netlist */
static Str_hashtable op_diff = {NULL, 0};  /* sheets found not to be their reference, last time asked */
static double op_pend_time = 0.0;          /* when that netlist was written */
static double op_gen_time = 0.0;           /* time of the newest results file drawn in this session */
static unsigned int op_gen = 0;            /* counts the new results */

static unsigned int op_mix(unsigned int h, unsigned int v)
{
  h ^= v + 0x9e3779b9u + (h << 6) + (h >> 2);
  return h;
}

static unsigned int op_coord(double v)
{
  return (unsigned int)(int)floor(v * 16.0 + 0.5);
}

static unsigned int op_sheet_sig(void)
{
  int i;
  unsigned int sig = 0, h;
  for(i = 0; i < xctx->instances; ++i) {
    xInstance *inst = &xctx->inst[i];
    h = str_hash(inst->name ? inst->name : "");
    h = op_mix(h, str_hash(inst->prop_ptr ? inst->prop_ptr : ""));
    h = op_mix(h, op_coord(inst->x0));
    h = op_mix(h, op_coord(inst->y0));
    h = op_mix(h, (unsigned int)(inst->rot * 2 + inst->flip));
    sig += h;
  }
  for(i = 0; i < xctx->wires; ++i) {
    xWire *w = &xctx->wire[i];
    unsigned int dir, p, e1, e2;
    double x1 = w->x1, y1 = w->y1, x2 = w->x2, y2 = w->y2;
    if(x2 < x1 || (x2 == x1 && y2 < y1)) { double t; t = x1; x1 = x2; x2 = t; t = y1; y1 = y2; y2 = t; }
    /* its attributes without `lab`: the netlister writes the net's name there (netlist.c), on a
     * sheet nobody edited */
    p = str_hash((w->prop_ptr && w->prop_ptr[0]) ? subst_token(w->prop_ptr, "lab", NULL) : "");
    if(y1 == y2) dir = op_mix(1u, op_coord(y1));              /* the line it lies on */
    else if(x1 == x2) dir = op_mix(2u, op_coord(x1));
    else dir = op_mix(3u, op_coord((y2 - y1) / (x2 - x1) * 64.0));
    dir = op_mix(dir, p);
    e1 = op_mix(op_mix(dir, op_coord(x1)), op_coord(y1));
    e2 = op_mix(op_mix(dir, op_coord(x2)), op_coord(y2));
    sig += e2 - e1;
  }
  sig = op_mix(sig, (unsigned int)xctx->instances);
  return sig ? sig : 1u;
}

/* the sheet's number, worked out again only when the sheet changed */
static unsigned int op_sheet_sig_cached(void)
{
  unsigned int sch = xctx->sch[xctx->currsch] ? str_hash(xctx->sch[xctx->currsch]) : 0;
  if(!xctx->op_sig_valid || xctx->op_sig_seq != xctx->modify_seq || xctx->op_sig_undo != xctx->cur_undo_ptr ||
     xctx->op_sig_ni != xctx->instances || xctx->op_sig_nw != xctx->wires || xctx->op_sig_sch != sch) {
    xctx->op_sig = op_sheet_sig();
    xctx->op_sig_valid = 1;
    xctx->op_sig_seq = xctx->modify_seq;
    xctx->op_sig_undo = xctx->cur_undo_ptr;
    xctx->op_sig_ni = xctx->instances;
    xctx->op_sig_nw = xctx->wires;
    xctx->op_sig_sch = sch;
  }
  return xctx->op_sig;
}

static void op_table_set(Str_hashtable *t, const char *name, const char *value)
{
  if(!t->table) str_hash_init(t, 257);
  str_hash_lookup(t, name, value, XINSERT);
}

static void op_ref_set(const char *name, char kind, unsigned int sig)
{
  char v[80];
  my_snprintf(v, S(v), "%c%u:%u", kind, op_gen, sig);
  op_table_set(&op_ref, name, v);
}

/* the dispatcher's `netlist` branch, when the netlister is back and the sheet it started from
 * is the sheet of the window again */
void op_values_netlisted(void)
{
  char v[40];
  const char *name;
  if(!xctx || xctx->currsch < 0 || !(name = xctx->sch[xctx->currsch]) || !name[0]) return;
  if(op_pend.table) str_hash_free(&op_pend);
  xctx->op_sig_valid = 0; /* a netlist may cut wires in memory and says nothing */
  my_snprintf(v, S(v), "%u", op_sheet_sig_cached());
  op_table_set(&op_pend, name, v);
  op_pend_time = (double)time(NULL);
}

/* 1: a netlist of this session is the reference for the design in this window: its top sheet,
 * or the sheet shown, has a reference that came from a netlist (kind N; M is the sheet as it
 * was when values were loaded by hand, L a block as first shown) */
static int op_values_netlisted_here(void)
{
  int k;
  const char *names[2];
  if(!op_ref.table || xctx->currsch < 0) return 0;
  names[0] = xctx->sch[0];
  names[1] = xctx->sch[xctx->currsch];
  for(k = 0; k < 2; ++k) {
    Str_hashentry *e;
    if(!names[k] || !names[k][0]) continue;
    e = str_hash_lookup(&op_ref, names[k], NULL, XLOOKUP);
    if(e && e->value && e->value[0] == 'N') return 1;
  }
  return 0;
}

void op_values_note(void)
{
  struct stat buf;
  double t;
  int i;
  const char *name;
  if(!xctx || !xctx->raw || !xctx->raw->rawfile || stat(xctx->raw->rawfile, &buf)) return;
  t = (double)buf.st_mtime;
  if(op_gen_time != 0.0 && t <= op_gen_time) return; /* results this session drew already, or older ones */
  op_gen_time = t;
  if(!(op_pend.table && t >= op_pend_time - 2.0) && op_values_netlisted_here()) {
    /* NEW RESULTS WITH NO NEW NETLIST (a Run of the deck that is there, the next point of a
     * campaign, a saved result of this deck displayed): they come from the netlist whose sheets
     * are the reference already. Nothing moves: the references, the sheets found to differ and
     * the references of the blocks all stay. */
    return;
  }
  ++op_gen;
  if(op_diff.table) str_hash_free(&op_diff);
  if(op_pend.table && t >= op_pend_time - 2.0) {
    /* the run of the last netlist: its sheets are the reference now */
    for(i = 0; i < op_pend.size; ++i) {
      Str_hashentry *e;
      for(e = op_pend.table[i]; e; e = e->next) {
        op_ref_set(e->token, 'N', (unsigned int)strtoul(e->value, NULL, 10));
      }
    }
    str_hash_free(&op_pend);
  } else if(xctx->currsch >= 0 && (name = xctx->sch[xctx->currsch]) && name[0]) {
    /* nothing of this design was ever netlisted in this session (values loaded from a results
     * file by hand): the sheet as it is when they are loaded */
    xctx->op_sig_valid = 0;
    op_ref_set(name, 'M', op_sheet_sig_cached());
  }
}

/* 1: the sheet `name`, whose number is `sig`, is not its reference. A sheet with no reference
 * of this generation gets `sig` as one (a block, another design: as first shown). */
static int op_sheet_old(const char *name, unsigned int sig)
{
  Str_hashentry *e;
  unsigned int gen = 0, ref = 0;
  char kind = 0;
  int old;
  if(!name || !name[0]) return 0;
  e = op_ref.table ? str_hash_lookup(&op_ref, name, NULL, XLOOKUP) : NULL;
  if(e && e->value) sscanf(e->value, "%c%u:%u", &kind, &gen, &ref);
  if(!e || (kind == 'L' && gen != op_gen)) {
    op_ref_set(name, 'L', sig);
    ref = sig;
  }
  old = (ref != sig);
  if(old) {
    /* kept with the design it was seen in: the top sheet of the window that shows it */
    if(!op_diff.table) str_hash_init(&op_diff, 17);
    str_hash_lookup(&op_diff, name, xctx->sch[0] ? xctx->sch[0] : "", XINSERT);
  }
  else if(op_diff.table) str_hash_lookup(&op_diff, name, NULL, XDELETE);
  return old;
}

int op_values_old(void)
{
  int i;
  const char *top;
  if(!xctx || op_gen == 0 || xctx->currsch < 0) return 0;
  if(op_sheet_old(xctx->sch[xctx->currsch], op_sheet_sig_cached())) return 1;
  /* ANOTHER SHEET OF THIS DESIGN (above the one shown, below it, in another tab) that was not
   * its reference when it was last asked: the values drawn here come from that netlist too.
   * The table holds the sheets found so, a handful at most, each with the top sheet of the
   * window it was seen in; it is emptied by every new results. */
  top = xctx->sch[0] ? xctx->sch[0] : "";
  if(op_diff.table) {
    for(i = 0; i < op_diff.size; ++i) {
      Str_hashentry *e;
      for(e = op_diff.table[i]; e; e = e->next) {
        if(e->value && !strcmp(e->value, top)) return 1;
      }
    }
  }
  return 0;
}

/* the two clear_undo() call it before they empty the list, which is at every load: the
 * sheet's number is worked out again for what is loaded */
void op_values_undo_cleared(void)
{
  if(xctx) xctx->op_sig_valid = 0;
}

/* load_schematic() calls it at its end: a sheet with no reference gets one as it is loaded,
 * not at its first redraw (a script edits before any redraw). Nothing before the first results. */
void op_values_loaded(void)
{
  Str_hashentry *e;
  unsigned int gen = 0, ref = 0;
  char kind = 0;
  const char *name;
  if(!xctx || op_gen == 0 || xctx->currsch < 0 || !(name = xctx->sch[xctx->currsch]) || !name[0]) return;
  e = op_ref.table ? str_hash_lookup(&op_ref, name, NULL, XLOOKUP) : NULL;
  if(e && e->value) sscanf(e->value, "%c%u:%u", &kind, &gen, &ref);
  if(e && !(kind == 'L' && gen != op_gen)) return; /* it has one; what differs is said at a redraw, not here */
  xctx->op_sig_valid = 0;
  op_ref_set(name, 'L', op_sheet_sig_cached());
}

/* xwin_exit() (xinit.c): the three tables are given back */
void op_values_exit(void)
{
  if(op_ref.table) str_hash_free(&op_ref);
  if(op_pend.table) str_hash_free(&op_pend);
  if(op_diff.table) str_hash_free(&op_diff);
}

/* the line is on the sheet when values are: one of the three value switches on, results loaded */
int op_values_mark_shown(void)
{
  if(!xctx || !xctx->raw) return 0;
  if(!(xctx->annot_show & (ANNOT_SHOW_OP | ANNOT_SHOW_VOLTAGE | ANNOT_SHOW_TRAN))) return 0;
  return op_values_old();
}

const char *op_values_mark_text(void)
{
  return "Values of the run before an edit. Netlist and Run draws the new ones.";
}

/* draw() calls it once per redraw, after the sheet. The line keeps its place and its size on the
 * screen whatever the zoom. A redraw limited to an area (a move, a property) may not hold the
 * line's place: when the mark comes or goes in one, a full redraw is asked for once. */
void op_values_mark_draw(void)
{
  int old = op_values_mark_shown();
  if(old != xctx->op_old_drawn) {
    if(xctx->bbox_set) {
      if(!xctx->op_old_redraw) {
        xctx->op_old_redraw = 1;
        tcleval("after idle {catch {xschem redraw}}");
      }
    } else {
      xctx->op_old_drawn = old;
      xctx->op_old_redraw = 0;
    }
  }
  if(old) {
    draw_string(PINLAYER, NOW, op_values_mark_text(), 0, 0, 0, 0,
                X_TO_XSCHEM(xctx->xrect[0].x + 8), Y_TO_XSCHEM(xctx->xrect[0].y + 6),
                0.3 * xctx->zoom, 0.3 * xctx->zoom);
  }
}

/* 0615 -- THE COLOUR HALF, ONE helper for all SIX colour sites (draw.c x2,
 * svgdraw.c x2, psprint.c x2), the same three-back-end fan-out text_hidden() has.
 * Returns -1 for "no override", so every caller is one `else if` and nothing else
 * moves. An override in draw.c alone would mean the schematic on screen and the
 * exported PDF disagree -- 0615's sharpest landmine.
 *
 * THE REQUEST WAS "for node voltage display, use white, not same color as the OP
 * info". There is no layer that is white in BOTH palettes -- layer 9 is #ffffff on
 * the default dark one and #00aaaa on the default light one -- so a hard #ffffff
 * would satisfy the request on the user's setup and silently delete the annotation
 * for a light-palette user. A dedicated layer INDEX travels through the existing
 * per-layer colour machinery instead: white out of the box, a real colour on light,
 * remappable in one line of xschemrc with no rebuild. Layer 9 is the user's own
 * ratification ("Go with layer 9 for node voltages", issue 0615).
 *
 * PRECEDENCE, deliberately: the override LOSES to a per-instance `text_layer_<n>=`
 * token (get_sym_text_layer), to only_probes, to disabled==1/2 and to a highlighted
 * instance (inst.color != -10000); it WINS over the text's own `layer=`, which it has
 * to -- every shipped node-voltage carrier spells layer=15 explicitly, so respecting
 * it would make 0615 a no-op.
 *
 * BRANCH CURRENTS ARE NOT HERE, AND THAT HALF SURVIVED THE REVERSAL (issue 0678).
 * Decision D4 of 0614 ruled two things about `@spice_get_current*`: that it followed
 * the voltage SWITCH, and that it kept its own layer 17 (`#00ffcc` in both palettes,
 * 84 shipped records). The user drove a real sky130 bench on 2026-08-24 and reversed
 * the FIRST half only -- a source's branch current is that DEVICE's terminal current,
 * device OP info, so its VISIBILITY answers to `6` (bit0), not `Alt-6`. See
 * annot_class_mask below, and doc/claude/issues/0678-*.md. The COLOUR half is
 * untouched and this function still tests TEXT_ANNOT_VOLTAGE alone: the 15-vs-17
 * distinction is one the user already has, and folding it away would be a loss, not
 * a fix.
 *
 * THE ctx GUARD IS INVARIANT I7's, and it is the same one text_hidden() applies:
 * a schematic-own NON-FLOATER bare token is a literal string the user typed, not an
 * annotation, so it neither hides nor recolours. */
int annot_text_layer(int flags, int ctx)
{
  if(!xctx) return -1;
  if(!(flags & TEXT_ANNOT_VOLTAGE)) return -1;
  if(ctx != TEXT_CTX_INSTANCE && !(flags & TEXT_FLOATER)) return -1;
  /* Any index outside [1, cadlayers) means NO OVERRIDE (decision D7). The documented
   * off switch (-1) therefore also covers 0 == BACKLAYER and any atoi garbage, so a
   * typo in xschemrc cannot make annotations invisible in a way indistinguishable
   * from the feature being broken. */
  if(xctx->annot_voltage_layer <= 0 || xctx->annot_voltage_layer >= cadlayers) return -1;
  return xctx->annot_voltage_layer;
}

/* 0678 -- WHICH annot_show BIT OWNS AN IMPLICIT CONTENT CLASS. Returns the mask bit
 * to test, or 0 for "no implicit class here". Shaped exactly like its colour twin
 * annot_text_layer(flags, ctx) above so the two answers cannot drift (invariant I1),
 * and it is the ONE place the grouping is written down: the two flag bits (xschem.h
 * 422-423) are separate PRECISELY so re-pointing a class is this one line, and
 * 0678 forbids folding them back into a single test.
 *
 * THE GROUPING, AND WHY IT CHANGED. Decision D4 of issue 0614 put both classes on
 * the voltage switch, grouping them by WHERE THE NUMBER COMES FROM in the raw. The
 * user drove a real sky130 bench on 2026-08-24 and grouped them by WHAT THE NUMBER
 * IS ABOUT -- "ALT-6 is doing its job for node voltages - but it's also displaying
 * OP info of voltage sources - namely their current. That should be controlled by 6
 * key, not Alt-6." A source's branch current is that DEVICE's terminal current,
 * exactly like a FET's id; a node voltage is a property of the NET. So:
 *   TEXT_ANNOT_VOLTAGE -> ANNOT_SHOW_VOLTAGE  (bit1, `Alt-6`)  net quantity
 *   TEXT_ANNOT_CURRENT -> ANNOT_SHOW_OP       (bit0, `6`)      device OP info
 * `Ctrl-6 -> nothing` (issue 0613) is unaffected: mask 0 clears both bits.
 * Only the VISIBILITY half moved -- annot_text_layer() still tests the voltage flag
 * alone, so currents keep layer 17. See doc/claude/issues/0678-*.md.
 *
 * ⚠ THE ctx TERM IS INVARIANT I7's AND IT LIVES IN HERE ON PURPOSE. Splitting the
 * old single test into two answers would otherwise mean writing the same guard
 * twice, and a dropped copy silently deletes a literal string a user typed. Measured
 * on this tree with no raw loaded: a SYMBOL text `@spice_get_voltage` emits no
 * element at all, so classifying it costs literally nothing -- but a SCHEMATIC-OWN
 * NON-FLOATER `T {@spice_get_voltage} ... {layer=15}` renders the LITERAL STRING,
 * because get_text_floater() translates only floaters. Blanking that at mask 0 would
 * be a text that has sat on their sheet for years vanishing because of a mask they
 * never touched. The same is true of the `@spice_get_current` spelling (measured;
 * tests/headless/test_op_annot.tcl rows U27 and U33). The exemption is for the
 * IMPLICIT class ONLY -- an author who typed `hide=voltage` on a top-level text
 * declared a class explicitly and still follows bit1, which is why the two classes
 * need two different bits. */
static int annot_class_mask(int flags, int ctx)
{
  if(ctx != TEXT_CTX_INSTANCE && !(flags & TEXT_FLOATER)) return 0;
  /* 0868 -- TWO BITS, ONE CONTENT CLASS. bit1 is the operating-point node
   * voltage (`Alt-6`), bit2 the TRANSIENT node voltage at a requested time
   * point (`Alt-Shift-6` / ASE-L Results > Annotate). They render the same
   * texts, so this returns BOTH and text_hidden()'s `annot_show & m` shows the
   * class when EITHER switch is on. Measured before the change: `xschem set
   * annot_show 4` read back 4 and painted nothing at all -- a mode the user can
   * select and not see (row V7 of tests/headless/test_op_annot.tcl). What the
   * two bits do NOT share is where the number came from, and that provenance
   * travels in the minted sentence, not in a second render path. Row V9 forbids
   * the shortcut of making bit2 an alias that sets bit1. */
  if(flags & TEXT_ANNOT_VOLTAGE) return ANNOT_SHOW_VOLTAGE | ANNOT_SHOW_TRAN;
  if(flags & TEXT_ANNOT_CURRENT) return ANNOT_SHOW_OP;
  return 0;
}

/* 1244 (item A3) -- THE DECLUTTER'S PER-INSTANCE GATE, declared here and defined
 * beside get_annot_overlay() below because it needs that function's own precondition
 * chain and its cache. 1 == "this instance got operating-point numbers", which is
 * RULING D-6 in one predicate: an annotated FET is decluttered, a hierarchical block
 * and a descriptor-less cap or resistor are not. */
static int annot_instance_annotated(int n);

/* 1244 (item A3) -- THE DECLUTTER'S EXEMPTION TEST. 1 == "the declutter must not
 * touch this text". RULING D-1, the user verbatim: "even pin labels can be hidden
 * when user is hiding other things that are not @name. We are only interested in name
 * and annotation of OP info." So the exemption list has exactly two members: the
 * device NAME, and anything that IS operating-point annotation.
 *
 * ⚠ ONLY THE NAME IS TESTED HERE, AND THE OTHER MEMBER'S ABSENCE IS DELIBERATE, NOT
 * AN OMISSION. The rung sits BELOW both class arms of text_hidden_core(), so any text
 * carrying an annotation class -- explicit `hide=op` / `hide=voltage`, or the implicit
 * content class -- has ALREADY returned by the time the rung is reached: the second
 * member is unreachable here, and its guarantee is the PLACEMENT, which row A20 of
 * tests/headless/test_annot_declutter_1244.tcl reads back out of the C. Spelling it
 * out anyway would cost more than it documents, and both spellings are pinned against
 * by a row this item does not own: a second call to the content-class-to-mask helper
 * reds row U35 of tests/headless/test_op_annot.tcl ("defined once and called once"),
 * and writing the two content flags as one OR-ed test is verbatim the folded
 * expression the SAME row forbids -- issue 0678's own landmine. Two dead lines are
 * not worth reopening either.
 *
 * So what is load-bearing here is the one line that IS present: TEXT_ANNOT_NAME (item
 * A2) has exactly one reader in the whole program, and this is it. */
static int annot_declutter_exempt(int flags)
{
  return (flags & TEXT_ANNOT_NAME) ? 1 : 0;   /* D-1: the device name always survives */
}

/* 1 == this text must not be drawn. ctx is TEXT_CTX_INSTANCE when iterating a
 * symbol's text[] while drawing an instance, TEXT_CTX_SCHEMATIC when iterating the
 * schematic's own xctx->text[]. `n` is the INSTANCE INDEX in an instance context and
 * -1 wherever there is no instance to name.
 *
 * ⚠ WHY A THIRD ARGUMENT AND NOT A THIRD CONTEXT VALUE (item A3, ladder L2). The
 * declutter's gate is PER INSTANCE and draw_symbol() walks symptr->text[j] -- the
 * SYMBOL's text array, shared by every instance of that symbol -- so the answer
 * cannot live in xText.flags. The plan proposed carrying it as a new context value
 * TEXT_CTX_INSTANCE_ANNOTATED; that was measured and rejected. The mask helper
 * and annot_text_layer() both open with `ctx != TEXT_CTX_INSTANCE`, so a fourth
 * context value silently kills the implicit node-voltage class and 0615's colour
 * override on exactly the annotated instances the feature targets -- and a ctx VALUE
 * cannot carry the datum anyway, so each of the six instance sites would have had to
 * compute the gate itself and pick between two constants: six copies of one decision.
 * The split leaves both guards, and get_annot_overlay()'s synthetic probe, untouched. */
static int text_hidden_core(int flags, int ctx, int n)
{
  /* 0614/0678: the IMPLICIT content class, tested FIRST and never both with an
   * explicit one. ⚠ THAT SENTENCE IS TRUE OF THE TWO MASK-NAMED BITS ONLY (tightened
   * by item A3): set_text_flags() adds TEXT_ANNOT_VOLTAGE / TEXT_ANNOT_CURRENT only
   * when the `hide=` chain set no bit, so a text carrying one of THOSE carries no
   * HIDE_TEXT* bit and m == 0 falls through to exactly the tests the old single `if`
   * fell through to. TEXT_ANNOT_NAME is set UNCONDITIONALLY and is deliberately not
   * named by the content-class-to-mask helper, so it is not a visibility authority,
   * gates nothing here, and can move no text between the annotation mask and
   * View > Show hidden texts. Its one reader is annot_declutter_exempt() above. */
  int m = annot_class_mask(flags, ctx);
  if(m) return (xctx->annot_show & m) ? 0 : 1;
  if(flags & HIDE_TEXT_OP)      return (xctx->annot_show & ANNOT_SHOW_OP)      ? 0 : 1;
  /* 0868: an author's EXPLICIT `hide=voltage` follows both node-voltage
   * switches too -- the implicit class above and this one must not disagree
   * about which masks show a node voltage, or the same number would appear on
   * one sheet and vanish on another for the same mask. */
  if(flags & HIDE_TEXT_VOLTAGE)
    return (xctx->annot_show & (ANNOT_SHOW_VOLTAGE | ANNOT_SHOW_TRAN)) ? 0 : 1;
  /* 1244 -- THE DECLUTTER RUNG (item A3, feature 1244). On an instance that actually
   * got operating-point numbers, with BOTH bit0 and bit3 of the mask set, every text
   * that is neither the device name nor operating-point annotation is hidden, and the
   * draw-time overlay block prints the numbers in their place.
   *
   * THE MASK TEST IS FIRST DELIBERATELY: it is two int compares, and until both bits
   * are set nothing below it is evaluated -- no exemption walk, and above all no
   * per-instance gate, whose first uncached call per device per epoch tclevals into
   * ::op_annot::text. With the feature off the rung costs one AND and one compare.
   *
   * IT IS AN AND-GATE, WHICH IS RULING D-8 IN ONE EXPRESSION ("Declutter is active
   * ONLY when OP info (6 key triggered) is displayed"): bit3 alone is armed, not
   * active, and with bit0 clear the bit changes nothing at all -- invariant I-C, rows
   * A5 and A16 of tests/headless/test_annot_declutter_1244.tcl, both PERMANENT.
   *
   * ⚠ ITS POSITION IS FORCED, ON BOTH SIDES, AND NEITHER SIDE IS STYLISTIC.
   * BELOW the two class arms, because get_annot_overlay()'s eleventh call site asks
   * this predicate `text_hidden(HIDE_TEXT_OP, TEXT_CTX_INSTANCE)` as a proxy for
   * "should the overlay paint?" -- that probe returns at the HIDE_TEXT_OP arm above,
   * and it passes n == -1, so the rung is unreachable for it TWICE OVER. A declutter
   * that switched the annotation overlay off would be the feature eating itself, and
   * it would look like success in a suite that only checked that the parameters
   * vanished (row A9 is the one that would notice).
   * ABOVE the View > Show hidden texts arm, because both shipped Op-Annotate menu
   * bodies (src/xschem.tcl) turn that switch ON one line before writing the mask --
   * so a rung below it would be a no-op on the exact workflow the feature was written
   * for. Row A10 measures that; row A20 reads the order back out of this function. */
  if(n >= 0 &&
     (xctx->annot_show & (ANNOT_SHOW_OP | ANNOT_SHOW_NOPARAM)) ==
                         (ANNOT_SHOW_OP | ANNOT_SHOW_NOPARAM) &&
     !annot_declutter_exempt(flags) &&
     annot_instance_annotated(n)) {
       /* ⚠ THE COUNTER IS NOT THE RUNG -- ISSUE 1270. The `return 1` above is the
        * VISIBILITY answer and its position is forced (see the paragraph above);
        * the COUNT is a different question. Visibility only needs to know that
        * something says "hide". The status line asks who said it FIRST, because
        * its sentence is "other device text IS HIDDEN" -- a claim about what the
        * user can no longer see, not about which predicate fired. The three lines
        * below are exactly the ones that would have hidden this text anyway, so a
        * counter bumped unconditionally here says a declutter happened on any
        * annotated device whose only non-@name text already carries hide=instance
        * (57 shipped xschem_library/devices/*.sym) or hide=true -- a sheet that is
        * byte-identical at mask 1 and mask 9. That is issue 1257's own defect in a
        * fourth state, and it is what refuted item A7's first attempt.
        *
        * THE show_hidden_texts ARM IS LOAD-BEARING, in the direction people forget:
        * with View > Show hidden texts ON -- which both shipped Op-Annotate menu
        * bodies turn on one line before writing the mask -- a hide=instance text IS
        * drawn, so the rung really does take it away and the counter MUST bump. A
        * guard testing only the two HIDE_* bits would fix the chord and break the
        * menu. Rows A64/A65 drive both halves. */
       if(xctx->show_hidden_texts ||
          (!(flags & HIDE_TEXT) &&
           !(ctx == TEXT_CTX_INSTANCE && (flags & HIDE_TEXT_INSTANTIATED))))
         ++annot_declutter_count;
       return 1;
     }
  if(xctx->show_hidden_texts) return 0;
  if(flags & HIDE_TEXT) return 1;
  if(ctx == TEXT_CTX_INSTANCE && (flags & HIDE_TEXT_INSTANTIATED)) return 1;
  return 0;
}

/* THE TWO-ARGUMENT ENTRY -- every context that has no instance index to give: the
 * five TEXT_CTX_SCHEMATIC sites (draw.c, svgdraw.c, psprint.c, actions.c) and
 * get_annot_overlay()'s synthetic literal probe. It passes n = -1, which is the
 * second half of why that probe's answer is bit-for-bit what it was before the
 * declutter existed. A DELEGATE, not a second builder: there is one core. */
int text_hidden(int flags, int ctx)
{
  return text_hidden_core(flags, ctx, -1);
}

/* THE INSTANCE ENTRY -- the six sites that walk a SYMBOL's text[] while drawing or
 * measuring instance n: draw_symbol() and draw_temp_symbol() and inst_text_bbox()
 * (draw.c), svg_draw_symbol() (svgdraw.c), ps_draw_symbol() (psprint.c) and
 * symbol_bbox() (select.c). Every one of them already had `n` (or `i`) in scope.
 *
 * ⚠ symbol_bbox() IS ONE OF THE SIX ON PURPOSE, AND IT MOVES THE CLICK TARGET. It
 * gates the loop that GROWS inst[i].x1..y2 past the symbol body, and
 * find_closest_element() (findnet.c) uses POINTINSIDE against exactly that box as
 * its candidate gate -- so a decluttered device's clickable area shrinks to what is
 * still drawn. That is the correct answer (the text is not there any more) but it is
 * user-visible: measured and recorded in rows A14/A15, and as `rule` debt
 * 1244_A3_click_target. Leaving this site on the two-argument entry would have been
 * the opposite defect -- a pick that answers over blank canvas. */
int text_hidden_inst(int flags, int n)
{
  return text_hidden_core(flags, TEXT_CTX_INSTANCE, n);
}

/* ----------------------------------------------------------------------------
 * S9 -- THE DRAW-TIME OP-ANNOTATION OVERLAY (doc/claude/specs/op_annotation.md).
 *
 * S6 shipped a CARRIER: the user places one devices/annotate_params per device
 * and types the device's name into its `ref=`. This is the second carrier: the
 * block is drawn ON THE DEVICE, with no placed symbol and no text record at all.
 *
 * ONE shared reader, THREE thin call sites (draw.c, svgdraw.c, psprint.c), and
 * every policy decision here so the screen and the two exports cannot disagree:
 *
 *   D1  THE GATE IS A NON-BLANK op_annot::text BLOCK, not "the symbol type has a
 *       registered descriptor". Spec 4.2 (issue 0425) and 4.3 both rule: skip on
 *       a blank DEVPATH, never on a blank descriptor -- the `type=` key is shared
 *       by every PDK and by the generic xschem_library/devices/*.sym, so with
 *       only sky130 registered devices/nmos.sym answers descriptor?=1, devpath {}.
 *       The descriptor gate would paint a block on 13 generic symbols.
 *   D2  THE MASK GATE IS text_hidden(HIDE_TEXT_OP, TEXT_CTX_INSTANCE), i.e. the
 *       overlay is exactly as visible as a `hide=op` text on an instance would
 *       be. HIDE_TEXT_OP is tested first in text_hidden and answers only to
 *       annot_show, so this is the mask alone -- through S7's single predicate,
 *       and NOT a fourth inline `xctx->annot_show & ANNOT_SHOW_OP` test.
 *   D9  It also obeys xctx->sym_txt, hide_texts=true (HIDE_SYMBOL_TEXTS) and
 *       hide=true (HIDE_INST): a user who switched symbol text off must not
 *       still get a block of numbers pinned to the instance.
 *   I4  NOTHING HERE MODIFIES THE SCHEMATIC. No instance placed, no set_modify,
 *       no byte written. Every path is a read.
 *
 * PERFORMANCE (the step's named risk). Measured on this tree before the cache:
 * one uncached op_annot::text sweep costs +0.67 ms on bandgap_opamp (73 inst /
 * 13 devices), +1.22 ms on test_comparator and +2.49 ms on top -- 20..35% of a
 * frame with the annotation gate closed, and +66..100% with a raw loaded (the
 * sky130 descriptor's two pinexpr rows add two more `xschem translate` calls per
 * FET). So the block is cached PER INSTANCE, lazily, and flushed wholesale by
 * annot_overlay_sync() whenever the observed-state epoch moves.
 * ------------------------------------------------------------------------- */

/* forward: the numeric-token reader defined with the pin-name layout below.
 * annot_dx / annot_dy are read with exactly the same helper, and the same
 * "absent token -> default" rule, as P6's name_dx / name_dy -- deliberately. */
static double pin_dtok(const char *prop, const char *tok, double dflt);

/* The render constants are lifted VERBATIM from the shipped carrier symbol
 * xschem_library/devices/annotate_params.sym, whose one text record is
 *   T {tcleval([op_annot::text @ref ])} 5 5 0 0 0.2 0.2 {layer=15
 *   font=Monospace hide=op}
 * so a placed carrier (S6) and the overlay (S9) render the same block in the
 * same fill, family and size when both are on screen. The carrier's SECOND text
 * record (`T {@ref} ... layer=4`) is deliberately NOT ported: it exists only so
 * a FLOATING annotator can say which device it belongs to, and the overlay is
 * drawn on the device itself. */
#define ANNOT_OVERLAY_SIZE  0.2
#define ANNOT_OVERLAY_LAYER 15
#define ANNOT_OVERLAY_DX    5.0
#define ANNOT_OVERLAY_DY    0.0

/* monotonic count of blocks this reader approved. draw()'s entire body is inside
 * if(has_x), so `xschem get annot_overlay_count` is the only seam any automated
 * check can use to prove the screen call site exists. Mirrors draw_count. */
unsigned int annot_overlay_count = 0;

/* monotonic count of WHOLESALE cache flushes (S9b). Read with
 * `xschem get annot_overlay_flushes`. Without this seam every staleness check in
 * the suite is satisfiable by flushing on EVERY frame -- i.e. by deleting the
 * cache -- which is precisely the +1.77 / +3.05 / +3.33 ms regression the cache
 * exists to avoid, and which no other check can see. Bumped INSIDE
 * annot_overlay_sync() at the moment of the flush and NEVER inside
 * annot_data_changed() (decision D1): several hooks legitimately fire for ONE
 * user action -- a `reload` bumps via remove_symbols() AND clear_drawing() --
 * so a counter of invalidation REQUESTS would report 2 where 1 flush happened. */
unsigned int annot_overlay_flushes = 0;

/* 1257 -- monotonic count of texts the DECLUTTER rung above actually took off the
 * sheet. Read with `xschem get annot_declutter_count`, in the same shape as the two
 * counters above it.
 *
 * ⚠ IT MEASURES THE RUNG, IT DOES NOT RE-DERIVE THE GATE, and that distinction is
 * the whole reason it exists. After the value gate landed, `annot_show` carrying
 * bit0|bit3 stopped meaning "the sheet is decluttered": on a sheet with no results
 * file -- and on one whose raw loads but publishes nothing for the device -- the
 * mask is armed and NOTHING is hidden, while `op_annot::_annotated` answers 1 in the
 * second of those exactly as it does in the first. Every status-line producer that
 * asked the MASK therefore described a declutter that did not happen (issue 1257).
 * The honest answer is a measurement taken where the decision is made, so this is
 * bumped on the rung's single `return 1` and nowhere else; a Tcl caller brackets one
 * `update_all_sym_bboxes` + `redraw` with two reads and the DELTA is the answer.
 *
 * ⚠ NOT annot_overlay_count WEARING A NEW NAME. That one moves for every annotated
 * instance at bit0 alone, i.e. it says "numbers were painted", not "text was taken
 * away"; row A58 of tests/headless/test_annot_declutter_1244.tcl is the
 * discrimination. Both symbol_bbox() and draw_symbol() reach the rung, so the delta
 * is nonzero after a bbox pass alone -- which is what lets the seam work on the
 * hidden-text side even where draw() is not reached. */
unsigned int annot_declutter_count = 0;

/* The observed-state epoch. Any field moving flushes the whole cache.
 * data_seq is the half the epoch CANNOT observe: re-running the same deck and
 * re-annotating republishes into the SAME Raw allocation with identical
 * nvars/level and annot_p 0 -> 0, so without the explicit bump the overlay would
 * keep showing the previous run's numbers (invariant I3's literal wording).
 * desc_gen is invariant I5: a user's op_annot::register in their own rc takes
 * effect ON REDRAW, and nothing in C can otherwise see a Tcl re-registration. */
typedef struct {
  void *ctx;
  void *raw;
  int valid;
  int instances;
  int currsch;
  int annot_show;
  int raw_level;
  int raw_nvars;
  int raw_annot_p;
  unsigned int schhash;
  unsigned int modify_seq;
  unsigned int data_seq;
  int desc_gen;
} Annot_epoch;

static Annot_epoch annot_epoch;      /* zero-initialised: .valid == 0 == "no epoch yet" */
static char **annot_cache = NULL;    /* per-instance rendered block, lazily filled */
static int annot_cache_n = 0;
static int annot_overlay_ok = 0;     /* ::op_annot::text is defined in this interpreter */
static int annot_overlay_busy = 0;   /* re-entrancy guard: a devproc that redraws */
static unsigned int annot_data_seq = 0;
/* issue 1998: how many times a window of this xschem went down or up a level (a way down into a
 * block or a symbol, a way back up). One count for all windows; `xschem get level_moves`.
 * File > Quit Xschem notes it beside each No: when it has moved since, a sheet may have been
 * loaded again with nothing edited, and the second question does not say that the sheet
 * changed (hierarchy_ask_head, xschem.tcl). */
unsigned int level_move_seq = 0;
static int annot_invalidate_held = 0;

/* S9b -- HOLD/RELEASE, depth-counted. ONE caller: prepare_netlist_structs()
 * (netlist.c), whose `set_modify(-2)` is a MAINTENANCE reset of derived data and
 * not a document change. Without the hold that call lands inside the export
 * itself (svg_draw() and create_ps() both run prepare_netlist_structs(0) after
 * their instance loop), so a single `load` + export flushed the cache TWICE:
 * once correctly for the load, and once more at the trailing draw() -- throwing
 * away the very blocks the export had just built and forcing the next frame to
 * rebuild all of them. MEASURED, not theorised: `xschem load -keep_symbols` plus
 * one SVG export moved annot_overlay_flushes by 2 (test rows O32/O34 pin 1).
 *
 * It is SAFE because the hold is strictly downstream: prepare_netlist_structs()
 * does work only when the netlist structs were invalidated, and every path that
 * invalidates them (a document edit, a paste, a property change, a load) has
 * ALREADY bumped through HOOK A or HOOK B before reaching here. The hold drops
 * a redundant bump, never the first one. */
void annot_invalidate_hold(int on)
{
  if(on) ++annot_invalidate_held;
  else if(annot_invalidate_held > 0) --annot_invalidate_held;
}

/* The two OP publishers call this: update_op() (save.c, the point-0 publisher
 * every `annotate_op` / `raw switch` / `update_op` request funnels through) and
 * backannotate_at_cursor_b_pos() (callback.c, the cursor-B live path), plus the
 * S9b invalidation hooks A (clear_drawing), B (set_modify's floater block),
 * C (remove_symbols) and D (the four raw-content mutators). */
void annot_data_changed(void)
{
  if(annot_invalidate_held) return;
  ++annot_data_seq;
}

static void annot_overlay_flush(void)
{
  int i;
  if(annot_cache) {
    for(i = 0; i < annot_cache_n; ++i) {
      if(annot_cache[i]) my_free(_ALLOC_ID_, &annot_cache[i]);
    }
    my_free(_ALLOC_ID_, &annot_cache);
  }
  annot_cache = NULL;
  annot_cache_n = 0;
}

/* Once per frame / per export, beside annot_show_sync_cache(). Compares the epoch
 * and flushes wholesale -- the xText.floater_ptr model (get_text_floater above),
 * not a per-instance field: a field on xInstance would have to be copied,
 * cleared and freed at the nine store/select/paste/undo sites `pin_sel` touches. */
void annot_overlay_sync(void)
{
  Annot_epoch e;
  const char *g;
  /* S9b hardening (decision D8). annot_overlay_busy guarded get_annot_overlay()
   * but NOT this function, which is the one that FREES the cache -- so a devproc
   * that re-enters xschem from inside annot_overlay_cached_text()'s tcleval
   * could free the block the outer frame is still holding (the documented
   * signal-11, issue 0464 residual #2). This NARROWS that window; it does not
   * close it, and 0464 stays open. It cannot move any golden: busy is set only
   * inside the cached-text fill, and no legitimate sync is nested in one. */
  if(annot_overlay_busy) return;
  if(!xctx) {
    annot_overlay_flush();
    annot_epoch.valid = 0;
    annot_overlay_ok = 0;
    return;
  }
  e.valid = 1;
  e.ctx = (void *)xctx;
  e.instances = xctx->instances;
  e.currsch = xctx->currsch;
  e.annot_show = xctx->annot_show;
  e.modify_seq = xctx->modify_seq;
  e.data_seq = annot_data_seq;
  e.schhash = 0;
  if(xctx->currsch >= 0 && xctx->currsch < CADMAXHIER && xctx->sch[xctx->currsch]) {
    e.schhash = str_hash(xctx->sch[xctx->currsch]);
  }
  e.raw = (void *)xctx->raw;
  e.raw_level   = xctx->raw ? xctx->raw->level   : -1;
  e.raw_nvars   = xctx->raw ? xctx->raw->nvars   : -1;
  e.raw_annot_p = xctx->raw ? xctx->raw->annot_p : -1;
  g = tclgetvar("::op_annot::gen");
  e.desc_gen = g ? atoi(g) : -1;
  /* ISSUE 0864 -- THERE WAS A 14th TERM HERE AND IT IS GONE; a reader who
   * remembers it will assume the epoch still has to watch a Tcl variable. It
   * read the shipped "Live annotate probes with 'b' cursor" checkbutton, because
   * that switch used to be op_annot::_annotated's first gate and so flipped
   * every row of every block between its value and blank while moving nothing
   * else -- not modify_seq, not the raw, not ::op_annot::gen, not any field of
   * xctx. After 0864 nothing that RENDERS reads that switch (it means "follow
   * cursor B and re-annotate as it moves"), so the term can no longer tell two
   * frames apart: it is a flush trigger keyed to a variable the block's content
   * does not depend on. Removed rather than left with a corrected comment --
   * the alternative was considered and rejected in 0864. Row O29b slices this
   * function and is the ONLY thing that can see the term come back; O29 stays
   * green either way, which is exactly why O29b exists. */
  if(annot_epoch.valid &&
     e.ctx == annot_epoch.ctx && e.raw == annot_epoch.raw &&
     e.instances == annot_epoch.instances && e.currsch == annot_epoch.currsch &&
     e.annot_show == annot_epoch.annot_show &&
     e.raw_level == annot_epoch.raw_level && e.raw_nvars == annot_epoch.raw_nvars &&
     e.raw_annot_p == annot_epoch.raw_annot_p && e.schhash == annot_epoch.schhash &&
     e.modify_seq == annot_epoch.modify_seq && e.data_seq == annot_epoch.data_seq &&
     e.desc_gen == annot_epoch.desc_gen) return;
  annot_overlay_flush();
  ++annot_overlay_flushes;
  annot_epoch = e;
  /* op_annot.tcl is sourced from xschem.tcl; an installed tree with a stale
   * Makefile (issues 0424/0458) can lack it. Probing ONCE per epoch beats a
   * per-instance tcleval that can only fail -- tcleval() swallows a Tcl error
   * into the empty string but prints two lines to stderr first, which for a
   * per-FET per-frame call is a flood, not a diagnostic. */
  annot_overlay_ok = 0;
  if(interp) {
    const char *r = tcleval("info commands ::op_annot::text");
    if(r && r[0]) annot_overlay_ok = 1;
  }
}

/* The cached block for instance n. NULL == "no cache available"; "" == computed
 * and this device carries no block. The fixed script + a carrier variable avoids
 * every quoting hazard an instance name could raise, and the `catch` keeps a
 * malformed user descriptor (issue 0447: op_annot::register validates only
 * `dict size`) from printing two stderr lines per device per frame. */
static const char *annot_overlay_cached_text(int n)
{
  const char *r;
  if(!annot_cache) {
    if(xctx->instances <= 0) return NULL;
    annot_cache = my_calloc(_ALLOC_ID_, xctx->instances, sizeof(char *));
    if(!annot_cache) return NULL;
    annot_cache_n = xctx->instances;
  }
  if(n < 0 || n >= annot_cache_n) return NULL;
  if(!annot_cache[n]) {
    annot_overlay_busy = 1;
    tclsetvar("::op_annot::_ovi", xctx->inst[n].instname ? xctx->inst[n].instname : "");
    r = tcleval("if {[catch {::op_annot::text $::op_annot::_ovi} ::op_annot::_ovr]}"
                " {set ::op_annot::_ovr {}}\nset ::op_annot::_ovr");
    annot_overlay_busy = 0;
    my_strdup2(_ALLOC_ID_, &annot_cache[n], r ? r : "");
  }
  return annot_cache[n];
}

/* EVERY PRECONDITION OF THE OVERLAY EXCEPT THE MASK (D2) AND THE BLOCK ITSELF (D1),
 * factored out of get_annot_overlay() by item A3 so its two readers cannot drift
 * (invariant I1). 1 == "an overlay block would be legal on instance n right now".
 * The re-entrancy guard is part of it, and it matters more now that symbol_bbox() is
 * one of the gate's callers: filling the cache tclevals ::op_annot::text, which reaches
 * `xschem translate` -> translate() -> prepare_netlist_structs() -- the very machinery
 * symbol_bbox() itself drives ("symbol_bbox() might call translate() that might call
 * prepare_netlist_structs()", save.c in link_symbols_to_instances()). annot_overlay_busy
 * is what keeps that from re-entering the gate.
 * ⚠ CORRECTED 2026-09-02 (item A3's write-up pass): an earlier draft of this comment
 * named the cycle as prepare_netlist_structs() -> check_unique_names() -> symbol_bbox().
 * That edge does not exist -- check_unique_names() has exactly two callers, callback.c
 * and the scheduler verb, and prepare_netlist_structs() is neither. The guard is right;
 * the chain it was justified with was not. */
static int annot_overlay_gate(int n)
{
  if(!xctx) return 0;
  if(annot_overlay_busy) return 0;
  if(!annot_overlay_ok) return 0;
  if(n < 0 || n >= xctx->instances) return 0;
  if(xctx->inst[n].ptr == -1) return 0;
  if(!xctx->sym_txt) return 0;                                    /* D9 */
  if(xctx->inst[n].flags & HIDE_SYMBOL_TEXTS) return 0;           /* D9 */
  /* the same `hide` expression draw_symbol/svg_draw_symbol/ps_draw_symbol compute */
  if((xctx->inst[n].flags & HIDE_INST) ||
     ((xctx->inst[n].ptr + xctx->sym)->flags & HIDE_INST) ||
     (xctx->hide_symbols == 1 && (xctx->inst[n].ptr + xctx->sym)->type &&
      !strcmp((xctx->inst[n].ptr + xctx->sym)->type, "subcircuit")) ||
     (xctx->hide_symbols == 2)) return 0;                         /* D9 */
  return 1;
}

/* 1244 (item A5-a) -- "at least one row carries an ACTUAL VALUE", the value test
 * ruling D-6 needs. Ruling D-6 reaches instances that "got OP numbers"; ::op_annot::text
 * emits its declared rows whether or not any number arrived, so a non-blank block is
 * NOT the same fact.
 *
 * ⚠ A PURE FUNCTION OF THE ALREADY-CACHED BLOCK STRING, AND THAT IS THE WHOLE
 * ANSWER TO ISSUE 0466 (thirteen epoch fields and not one of them moved on `xschem
 * reload`, so the overlay painted the previous file's numbers). This helper reads no
 * Tcl variable, runs no tcleval and never asks the raw, so the gate acquires ZERO
 * invalidation inputs of its own: it rides the ONE wholesale flush the overlay cache
 * already performs on every epoch move (raw pointer / raw_level / raw_nvars /
 * raw_annot_p, annot_show, modify_seq, data_seq, schhash, desc_gen), plus the explicit
 * bumps in clear_drawing (the `xschem reload` path 0466 was filed about), set_modify,
 * remove_symbols, save.c's raw vector edits and update_op(), and the scheduler's
 * `raw set` arm. Value-ness therefore CANNOT be staler than the block
 * get_annot_overlay() paints -- it is derived from that very string. Answering from a
 * SECOND source (::op_annot::_annotated, `xschem raw value`, or a fresh tcleval from
 * inside the gate) would be 0466 re-opened, and is deliberately not done; row A35 of
 * tests/headless/test_annot_declutter_1244.tcl asserts that as STRUCTURE, by slicing
 * this function's body and refusing any such reader in it.
 *
 * ⚠ THE FORMAT READ HERE IS MINTED IN EXACTLY ONE PLACE, the width pass of
 * ::op_annot::text (src/op_annot.tcl): "A blank row is `label =` with NOTHING after the
 * `=`, not even a space; every row ends in exactly one newline." Row A34 pins that
 * contract from the Tcl side, so a change to the mint reds a row instead of silently
 * re-opening this defect.
 *
 * ⚠ THE SPLIT IS THE **LAST** `=` ON THE ROW, NOT THE FIRST -- ISSUE 1258, AND THE
 * FIRST-`=` READING IS A GATE THAT THE DATA IT INSPECTS CAN FOOL. The label half of a
 * row is whatever the user typed in their own `params` list (invariant I5; nothing
 * rejects an `=` in it, and item B5 will let people type these), so a descriptor
 * registered with the label `v=x` mints the BLANK row `v=x =` -- and the first-`=`
 * reading found the `x` after that `=` and called it a value. Measured 2026-09-02 with
 * `xschem raw loaded` = -1, i.e. before any simulation had run: mask 1 drew
 * `M1 VCW=1u PD {v=x =} {q   =}` and mask 9 drew `M1 {v=x =} {q   =}` -- the user's own
 * parameter and pin label traded for two empty rows, which is verbatim the defect item
 * A5-a was written to close. Rows A42/A43 drive it.
 *
 * ⚠ AND THE LAST `=`, NOT THE THREE-BYTE SEPARATOR ` = ` issue 1258 recommends. Both
 * are the same two lines; only one is right. A label spelled `a = b` mints the BLANK
 * row `a = b   =`, which carries ` = ` and which the separator reading therefore calls
 * valued. The last-`=` reading is strictly stronger: the mint always puts the
 * separator's `=` after the whole padded label, so the final `=` of a row IS the
 * separator, whatever the label contains. Row A44 is that difference written as a
 * check. */
static int annot_block_has_value(const char *t)
{
  const char *p, *q, *eq;
  if(!t) return 0;
  eq = NULL;
  for(p = t; ; ++p) {
    if(*p == '=') { eq = p; continue; }
    if(*p != '\n' && *p != '\0') continue;
    /* end of a row: the value field is everything after its LAST `=` */
    if(eq) {
      for(q = eq + 1; q < p; ++q) {
        if(*q != ' ' && *q != '\t') return 1;
      }
    }
    eq = NULL;
    if(*p == '\0') break;
  }
  return 0;
}

/* 1244 (items A3, A5) -- RULING D-6's GATE: "the declutter reaches only instances that
 * got OP numbers", the user's own selection. D9 (the overlay's own precondition chain)
 * AND a block carrying at least one actual VALUE. A hierarchical block keeps its cell
 * name and pin labels; a descriptor-less cap or resistor is untouched; hide_symbols=2
 * closes the gate, so the keep-name render is never doubly stripped (row A17).
 *
 * ⚠ IT MUST NOT CALL get_annot_overlay(), WHICH IS WHY THE CHAIN WAS FACTORED. That
 * function does `++annot_overlay_count` on every success and row O13 of
 * tests/headless/test_op_annot.tcl golds that delta exactly; calling it once per text
 * per instance per frame would both red O13 and destroy the only seam an automated
 * check has on the overlay. D2 is not re-tested here either: the rung's own
 * ANNOT_SHOW_OP term already implies it, and re-asking would be self-referential.
 *
 * ⚠ WHAT "GOT OP NUMBERS" MEANS, MEASURED RATHER THAN ASSUMED -- AND ITEM A3 GOT IT
 * WRONG. ::op_annot::text emits its declared rows even when the raw publishes nothing
 * for a registered device (`zid =`, `zgm =`, with nothing after the `=`), and that
 * block is NON-BLANK, so A3's "non-blank block" gate opened on it. An earlier draft of
 * this comment then claimed the declutter and the overlay "answer to ONE fact and
 * cannot disagree". THAT SENTENCE WAS FALSE, and the measurement is the whole of item
 * A5-a: with `xschem raw loaded` = -1, i.e. BEFORE ANY SIMULATION HAS BEEN RUN, mask 1
 * drew `MA1 A5W=1u {aid =} {agm =}` and mask 9 drew `MA1 {aid =} {agm =}` -- the user
 * pressed 6, pressed Ctrl-Alt-6, and traded W/L for two empty labels. A label with no
 * number did not get an OP number, so the gate demands annot_block_has_value() above.
 * Rows A30 (no raw at all) / A32 (a raw that publishes nothing for this device) / A33
 * (the valued control, which IS still decluttered) drive all three states.
 *
 * ⚠ SO THIS GATE IS NOW STRICTLY STRONGER THAN get_annot_overlay()'s D1 TERM, ON
 * PURPOSE, AND D1 IS UNCHANGED. The overlay keeps PAINTING a label-only block, because
 * a user is entitled to see WHICH parameters this device would show once the raw
 * carries them (invariant I3's spirit: a missing vector renders blank -- never a stale
 * or invented number). The declutter is the stronger half because it removes the
 * USER'S OWN text, so it may fire only where numbers actually replaced it. Row A31
 * golds the overlay's paint delta unmoved across exactly this change; "tidying" the
 * overlay to match the gate would delete op_annot.tcl's deliberate behaviour and is
 * what row A9 exists to catch. Driver ruling; `rule` debt 1244_A3_blank_valued_block
 * stays on the user's queue for confirmation of the gate itself. */
static int annot_instance_annotated(int n)
{
  const char *t;
  if(!annot_overlay_gate(n)) return 0;
  t = annot_overlay_cached_text(n);
  return annot_block_has_value(t);
}

/* 1 == draw instance n's operating-point block, at *x/*y, size *size, layer
 * *layer, text *txt (owned here -- the caller must NOT free it).
 * 0 == this instance carries no block. */
int get_annot_overlay(int n, const char **txt, double *x, double *y,
                      double *size, int *layer)
{
  const char *t;
  int lay;
  if(txt) *txt = NULL;
  if(!annot_overlay_gate(n)) return 0;                            /* D9 + re-entrancy */
  if(text_hidden(HIDE_TEXT_OP, TEXT_CTX_INSTANCE)) return 0;      /* D2: the mask, alone */
  t = annot_overlay_cached_text(n);
  if(!t || !t[0]) return 0;                                       /* D1: a blank block */
  lay = ANNOT_OVERLAY_LAYER;
  if(lay < 0 || lay >= cadlayers) lay = TEXTLAYER;
  /* D7: anchored at the instance's TEXT-FREE bbox corner (xx2, yy1 -- absolute,
   * rot/flip already applied by symbol_bbox), with annot_dx / annot_dy as
   * RELATIVE offsets. Relative, not absolute, for the P6 name_dx/name_dy reason:
   * an absolute override breaks the moment the instance is moved. The block is
   * always upright (rot 0 / flip 0): a 90-degree FET would otherwise print a
   * vertical wall of monospace rows. */
  if(x) *x = xctx->inst[n].xx2 + pin_dtok(xctx->inst[n].prop_ptr, "annot_dx", ANNOT_OVERLAY_DX);
  if(y) *y = xctx->inst[n].yy1 + pin_dtok(xctx->inst[n].prop_ptr, "annot_dy", ANNOT_OVERLAY_DY);
  if(size) *size = ANNOT_OVERLAY_SIZE;
  if(layer) *layer = lay;
  if(txt) *txt = t;
  ++annot_overlay_count;
  return 1;
}

/* ----------------------------------------------------------------------------
 * Cadence-style pin-owned name text (Option B). A symbol PINLAYER pin carries its
 * displayed name as tokens on its B-record prop_ptr (name=, show_pinname=, and
 * name_dx/name_dy/name_size/name_rot/name_flip layout). There is NO standalone name
 * T record on disk. While EDITING a symbol, the name shown next to each pin is a
 * SYNTHESIZED, transient xText "view" (owner_pin_id = owning pin's xRect.id) so the
 * normal select/move/resize/edit machinery applies. Views are never saved
 * (save_text() skips them) and are regenerated here on load.
 * See doc/claude/specs/cadence_pin_name_text.md (P0/P1).
 * ------------------------------------------------------------------------- */

/* read a double-valued token from a prop string, returning dflt if absent/empty */
static double pin_dtok(const char *prop, const char *tok, double dflt)
{
  const char *s = get_tok_value(prop, tok, 0);
  return s[0] ? atof(s) : dflt;
}

/* P5 global pin-name visibility (tri-state, mirrored in the show_pin_names Tcl var):
 * "on" force-shows every owned pin, "off" force-hides all, "auto" (default / unset)
 * defers to each pin's show_pinname token. The global setting WINS over per-pin when
 * on/off (spec doc/claude/specs/cadence_pin_name_text.md §4.8). */
enum { PIN_NAMES_AUTO = 0, PIN_NAMES_ON, PIN_NAMES_OFF };

/* Cached mirror of the show_pin_names Tcl var. pin_name_visible() is evaluated per pin per
 * frame in the draw_symbol instance pass (P6), so a tclgetvar per call is too costly. The
 * cache is refreshed by pin_names_sync_cache() at each BULK visibility evaluation -- draw()
 * (once per frame), synth_pin_views() and pin_views_reconcile_all() (once per pass) -- which
 * covers every path that changes the mode (the `xschem pin_names` command routes through
 * reconcile). A direct `set ::show_pin_names` is picked up on the next such pass. */
static int pin_names_mode = PIN_NAMES_AUTO;
void pin_names_sync_cache(void)
{
  const char *m = tclgetvar("show_pin_names");
  pin_names_mode = (m && !strcmp(m, "on"))  ? PIN_NAMES_ON  :
                   (m && !strcmp(m, "off")) ? PIN_NAMES_OFF : PIN_NAMES_AUTO;
}

/* Effective pin-name visibility from a pin's prop tokens + the global tri-state (§4.8).
 * "owned" == it has a show_pinname token at all (legacy pins have none and are never shown,
 * so their appearance is preserved). Effective show = global==on ? shown : global==off ?
 * hidden : per-pin show_pinname. Reads the cached global (pin_names_sync_cache). Shared by
 * the symbol-edit views (pin_name_shown) and the draw_symbol instance pass (P6). */
int pin_name_visible(const char *prop)
{
  const char *s = get_tok_value(prop, "show_pinname", 0);
  if(!s[0]) return 0;                           /* legacy / un-owned pin: not in the model */
  if(pin_names_mode == PIN_NAMES_ON)  return 1; /* global ON wins: show every owned pin */
  if(pin_names_mode == PIN_NAMES_OFF) return 0; /* global OFF wins: hide every owned pin */
  return strboolcmp(s, "true") ? 0 : 1;         /* AUTO: defer to the per-pin token */
}

static int pin_name_shown(xRect *p) { return pin_name_visible(p->prop_ptr); }

/* [5] Shared reader for a pin's name-label layout + name/font, used by every render backend
 * (draw_symbol / svg_draw_symbol / ps_draw_symbol) so the token set, the defaults
 * (20/-5/0.2/0/0) and the "read name LAST because get_tok_value shares one static buffer"
 * ordering live in ONE place and cannot drift between the screen/SVG/PS outputs. Fills *lay
 * from the numeric tokens and copies the name into *name and, when present, the font into
 * *font (caller frees both). Returns 0 -- and frees *font -- when the pin has no name (nothing
 * to draw). pin_dtok's calls clobber get_tok_value's static buffer, so name/font are read (and
 * copied) after all the numeric reads. */
int get_pin_name_layout(const char *prop, Pin_name_layout *lay, char **name, char **font)
{
  const char *s;
  lay->dx   = pin_dtok(prop, "name_dx",   20.0);
  lay->dy   = pin_dtok(prop, "name_dy",   -5.0);
  lay->size = pin_dtok(prop, "name_size", 0.2);
  lay->rot  = pin_dtok(prop, "name_rot",  0.0);
  lay->flip = pin_dtok(prop, "name_flip", 0.0);
  if(font) { s = get_tok_value(prop, "name_font", 0); if(s[0]) my_strdup(_ALLOC_ID_, font, s); }
  s = get_tok_value(prop, "name", 0);
  if(!s[0]) { if(font) my_free(_ALLOC_ID_, font); return 0; }
  my_strdup2(_ALLOC_ID_, name, s);
  return 1;
}

/* Thread-A deliverable (P9): the single source of truth for "a pin's own name-text size",
 * consumed by the wire-stub / net-label feature (doc/claude/specs/wire_stub_netlabel.md
 * §3.4, §4.2). Returns the yscale of pin 'pin' of symbol 'sym': the pin rect's name_size token
 * when present, else 0.2 -- the SAME fallback get_pin_name_layout() uses when it renders the pin
 * name, so the size reported here always matches what draw_symbol actually draws (a divergent
 * fallback -- e.g. the create-time sym_pin_name_size var -- would size the stub/label differently
 * from the on-screen pin text). Legacy / un-owned pins carry no name_size and get that 0.2. A
 * NULL symbol or an out-of-range/negative pin also yields 0.2 rather than erroring, so a caller
 * can median a mixed pin set without special-casing missing pins. KEEP THE DEFAULT IN SYNC WITH
 * get_pin_name_layout(). */
double get_pin_name_size(xSymbol *sym, int pin)
{
  if(!sym || pin < 0 || pin >= sym->rects[PINLAYER]) return 0.2;
  return pin_dtok(sym->rect[PINLAYER][pin].prop_ptr, "name_size", 0.2);
}

/* -------------------------------------------------------------------------
 * Thread B (wire-stubs + auto net-labels on instance pins). B1 = the median
 * sizing primitive. See doc/claude/specs/wire_stub_netlabel.md.
 * ------------------------------------------------------------------------- */

/* qsort comparator for doubles, ascending. NaN is ordered after every non-NaN (and equal to
 * itself) so the comparator is a strict weak ordering even for a corrupt name_size=nan token: a
 * plain `x<y?-1:x>y?1:0` returns 0 for EVERY comparison involving NaN, which violates qsort's
 * contract and leaves the sort (hence the median) undefined. `x != x` is true iff x is NaN. */
static int cmp_double(const void *a, const void *b)
{
  double x = *(const double *)a, y = *(const double *)b;
  if(x < y) return -1;
  if(x > y) return 1;
  if(x == y) return 0;
  return (x != x) ? ((y != y) ? 0 : 1) : -1;   /* NaN present: sort it last, consistently */
}

/* B1: median of n doubles. Copies the input (so the caller's array is NOT reordered), sorts the
 * copy, and returns the middle element for odd n or the mean of the two middle elements for even
 * n (the textbook median; for n==2 that mean is the only sensible "middle"). n==1 returns a[0];
 * n<=0 returns 0.0. The wire-stub op (§4.2) uses this to reduce the processed pins' name sizes to
 * the ONE size that drives every label + stub in an invocation -- the median resists a minority
 * of outlier pins in a way a plain mean does not. */
double median_double(const double *a, int n)
{
  double *tmp, med;
  int i;
  if(n <= 0) return 0.0;
  if(n == 1) return a[0];
  tmp = my_malloc(_ALLOC_ID_, (size_t)n * sizeof(double));
  for(i = 0; i < n; ++i) tmp[i] = a[i];
  qsort(tmp, (size_t)n, sizeof(double), cmp_double);
  med = (n & 1) ? tmp[n / 2] : (tmp[n / 2 - 1] + tmp[n / 2]) / 2.0;
  my_free(_ALLOC_ID_, &tmp);
  return med;
}

/* B2: is instance i's pin j already connected? Two ways count as connected (both skipped in
 * whole-instance mode):
 *   1. a WIRE -- a wire endpoint AT the pin OR a wire passing THROUGH it, via touch() (the exact
 *      on-segment test the netlister uses in name_attached_inst_to_net), so this agrees with real
 *      netlist connectivity;
 *   2. a COINCIDENT pin of ANOTHER instance (abutment / pin-to-pin placement) -- exact coord
 *      match, since get_inst_pin_coord is exact for on-grid instances (user: treat a coincident
 *      instance pin the same as a wired one).
 * Caller must have built BOTH spatial hashes (hash_wires + hash_instances). See
 * doc/claude/specs/wire_stub_netlabel.md §4.1/§4.5. */
static int pin_is_connected(int i, int j)
{
  double x0, y0, xx, yy;
  Iterator_ctx ctx;
  Wireentry *wp;
  Instentry *ep;
  xWire * const wire = xctx->wire;
  xInstance * const inst = xctx->inst;
  get_inst_pin_coord(i, j, &x0, &y0);
  init_wire_iterator(&ctx, x0 - CADWIREMINDIST, y0 - CADWIREMINDIST,
                           x0 + CADWIREMINDIST, y0 + CADWIREMINDIST);
  while((wp = wire_iterator_next(&ctx)))
    if(touch(wire[wp->n].x1, wire[wp->n].y1, wire[wp->n].x2, wire[wp->n].y2, x0, y0)) return 1;
  init_inst_iterator(&ctx, x0 - CADWIREMINDIST, y0 - CADWIREMINDIST,
                           x0 + CADWIREMINDIST, y0 + CADWIREMINDIST);
  while((ep = inst_iterator_next(&ctx))) {
    int m = ep->n, p, rects;
    if(m == i || inst[m].ptr < 0) continue;    /* skip this instance and symbol-less instances */
    rects = (inst[m].ptr + xctx->sym)->rects[PINLAYER];
    for(p = 0; p < rects; p++) {
      get_inst_pin_coord(m, p, &xx, &yy);
      if(xx == x0 && yy == y0) return 1;        /* another instance's pin lands on this one */
    }
  }
  return 0;
}

/* append (inst,pin) to a growable Pin_stub_target array (doubling; caller frees *list). */
static void stub_target_append(Pin_stub_target **list, int *cnt, int *cap, int inst, int pin)
{
  if(*cnt >= *cap) {
    *cap = *cap ? *cap * 2 : 8;
    my_realloc(_ALLOC_ID_, list, (size_t)*cap * sizeof(Pin_stub_target));
  }
  (*list)[*cnt].inst = inst;
  (*list)[*cnt].pin  = pin;
  ++*cnt;
}

/* B2: build the list of (instance, pin) targets a wire-stub invocation should process
 * (doc/claude/specs/wire_stub_netlabel.md §4.1). Two modes, individually-selected pins WIN; an
 * already-connected pin is skipped in BOTH modes (never double a connection):
 *   - any INST_PIN in the selection -> those (instance, pin) pairs, minus any already connected;
 *   - else every whole instance selected (ELEMENT) -> each of ITS pins not already connected.
 * "connected" == pin_is_connected() (a wire, or a coincident pin of another instance).
 * Returns the count; *out is a my_malloc'd Pin_stub_target[] the caller frees (NULL/0 when there
 * is nothing to do). Schematic-mode only -- a symbol being edited has no placed instances; a
 * symbol-less instance (ptr<0) and stale/generic pin indices are skipped. */
int collect_pin_stub_targets(Pin_stub_target **out)
{
  int i, j, n, rects, cnt = 0, cap = 0, have_pins = 0;
  Pin_stub_target *list = NULL;
  *out = NULL;
  if(!xctx || xctx->netlist_type == CAD_SYMBOL_ATTRS) return 0;
  rebuild_selected_array();
  for(i = 0; i < xctx->lastsel; ++i)
    if(xctx->sel_array[i].type == INST_PIN) { have_pins = 1; break; }
  hash_wires();       /* pin_is_connected() queries the wire ... */
  hash_instances();   /* ... and the instance spatial hash */
  for(i = 0; i < xctx->lastsel; ++i) {
    Selected sel = xctx->sel_array[i];
    if(have_pins) {
      if(sel.type != INST_PIN) continue;                       /* pins win: ignore whole-inst sels */
      n = sel.n;
      if(n < 0 || n >= xctx->instances || xctx->inst[n].ptr < 0) continue;
      rects = (xctx->inst[n].ptr + xctx->sym)->rects[PINLAYER];
      /* an already-connected pin is skipped even when explicitly selected -- never double a
       * connection (user decision 2026-07-01) */
      if((int)sel.col < rects && !pin_is_connected(n, (int)sel.col))
        stub_target_append(&list, &cnt, &cap, n, (int)sel.col);
    } else {
      if(sel.type != ELEMENT) continue;
      n = sel.n;
      if(n < 0 || n >= xctx->instances || xctx->inst[n].ptr < 0) continue;
      rects = (xctx->inst[n].ptr + xctx->sym)->rects[PINLAYER];
      for(j = 0; j < rects; ++j)
        if(!pin_is_connected(n, j)) stub_target_append(&list, &cnt, &cap, n, j);
    }
  }
  *out = list;
  return cnt;
}

/* B3: reduce the targets to the ONE size + derived geometry an invocation uses
 * (doc/claude/specs/wire_stub_netlabel.md §4.2). size = median of the targets' pin-name sizes
 * (get_pin_name_size, robust to an outlier pin -- §4.2 step 2); text_h = a label line's height
 * at that size via text_bbox() (per-line height is ~content-independent, so a representative
 * "Mg" stands in for the not-yet-known net name -- §4.4); stub_len = the smallest cadgrid
 * multiple STRICTLY greater than 2*text_h, so every stub clears 2x its label height AND lands on
 * grid (Req 1 / §4.2 step 4). Returns 0 (leaving *out untouched) when n<=0. Each target's symbol
 * is resolved defensively (ptr<0 -> the 0.2 default) though B2 already filters symbol-less ones. */
int compute_pin_stub_sizing(const Pin_stub_target *t, int n, Pin_stub_sizing *out)
{
  double *sizes, S, H, grid, twoH;
  double rx1, ry1, rx2, ry2, longest;
  int k, cairo_lines;
  if(n <= 0) return 0;
  sizes = my_malloc(_ALLOC_ID_, (size_t)n * sizeof(double));
  for(k = 0; k < n; ++k) {
    int inst = t[k].inst;
    xSymbol *sym = (inst >= 0 && inst < xctx->instances && xctx->inst[inst].ptr >= 0)
                   ? xctx->sym + xctx->inst[inst].ptr : NULL;
    sizes[k] = get_pin_name_size(sym, t[k].pin);
  }
  S = median_double(sizes, n);
  my_free(_ALLOC_ID_, &sizes);
  text_bbox("Mg", S, S, 0, 0, 0, 0, 0.0, 0.0, &rx1, &ry1, &rx2, &ry2, &cairo_lines, &longest);
  H = ry2 - ry1;
  grid = tclgetdoublevar("cadgrid");
  twoH = 2.0 * H;
  out->size = S;
  out->text_h = H;
  out->stub_len = (grid > 0.0) ? (floor(twoH / grid) + 1.0) * grid : twoH + 1.0;
  return 1;
}

/* B4: the stub segment for instance 'inst' pin 'pin', extended outward by 'stub_len'
 * (doc/claude/specs/wire_stub_netlabel.md §4.3). The OUTWARD direction is, in symbol-local
 * coords, (pin center - body center) snapped to the dominant axis (Manhattan, so the stub is
 * orthogonal) then transformed through the instance's rot/flip (ROTATION). Body center uses the
 * symbol's minx/maxx/miny/maxy, which EXCLUDE symbol text (save.c leaves text out of the symbol
 * bbox), i.e. the no-text body box §4.3 asks for. Start = the pin's absolute coord
 * (get_inst_pin_coord); end = start + outward*stub_len. Real pins sit on-grid so end lands on
 * grid without a separate snap (which could otherwise erode the L>2H guarantee for an off-grid
 * pin). Returns 0 for a bad instance/pin. */
int compute_pin_stub_geom(int inst, int pin, double stub_len, Pin_stub_geom *out)
{
  xSymbol *sym;
  double px, py, bcx, bcy, ldx, ldy, lox, loy, adx, ady, sx, sy;
  int rot, flip;
  if(!xctx || inst < 0 || inst >= xctx->instances || xctx->inst[inst].ptr < 0) return 0;
  sym = xctx->sym + xctx->inst[inst].ptr;
  if(pin < 0 || pin >= sym->rects[PINLAYER]) return 0;
  px = (sym->rect[PINLAYER][pin].x1 + sym->rect[PINLAYER][pin].x2) / 2.0;
  py = (sym->rect[PINLAYER][pin].y1 + sym->rect[PINLAYER][pin].y2) / 2.0;
  bcx = (sym->minx + sym->maxx) / 2.0;
  bcy = (sym->miny + sym->maxy) / 2.0;
  ldx = px - bcx;
  ldy = py - bcy;
  /* dominant axis; a pin exactly at the body centre (ldx==ldy==0) defaults to +x */
  if(fabs(ldx) >= fabs(ldy)) { lox = (ldx < 0.0) ? -1.0 : 1.0; loy = 0.0; }
  else                       { lox = 0.0; loy = (ldy < 0.0) ? -1.0 : 1.0; }
  rot = xctx->inst[inst].rot;
  flip = xctx->inst[inst].flip;
  ROTATION(rot, flip, 0.0, 0.0, lox, loy, adx, ady);   /* local outward -> absolute outward */
  get_inst_pin_coord(inst, pin, &sx, &sy);
  out->x1 = sx;
  out->y1 = sy;
  out->x2 = sx + adx * stub_len;
  out->y2 = sy + ady * stub_len;
  out->dx = adx;
  out->dy = ady;
  return 1;
}

/* B5: lab_pin (rot,flip) so its @lab text reads OUTWARD along (dx,dy) -- away from the instance,
 * "flag in the wind" (§4.3). Determined empirically against lab_pin.sym's `T {@lab} -7.5 -8.125
 * 0 1 ...` anchor (text-bbox-centre offset from the connection point): rot=0 draws the text
 * horizontally (flip picks -x vs +x), rot=1 vertically (flip picks -y vs +y). (dx,dy) is one of
 * the four cardinals from compute_pin_stub_geom. */
static void lab_orient(double dx, double dy, short *rot, short *flip)
{
  if(dy == 0.0) { *rot = 0; *flip = (dx > 0.0) ? 1 : 0; }   /* horizontal: text along -x / +x */
  else          { *rot = 1; *flip = (dy > 0.0) ? 1 : 0; }   /* vertical:   text along -y / +y */
}

/* B5: draw a wire stub out of every stub target (collect_pin_stub_targets) and drop a lab_pin
 * net-label "flag" at the far end, oriented so its text reads outward (§4). All targets share one
 * size S + stub length L (compute_pin_stub_sizing). The label net name is
 * [instname_ if inst_prefix][prefix]<pinname>[suffix] (prefix/suffix may be "" ). ONE undo covers
 * the whole operation. Returns the number of stubs added. See doc/claude/specs/wire_stub_netlabel.md.
 * Issue 2384: -1 where there were stubs to make and the label's symbol was found nowhere
 * (own_symbol_path, xschem.tcl): nothing is made, no undo step is pushed, and the sentence
 * that names the file and the cure has been said. The Space key then does not pan
 * (act_add_pin_stubs(), callback.c) and the command writes no live line (perform_action(),
 * scheduler.c: the verb's own arm reads this answer). */
int add_pin_stubs(const char *prefix, const char *suffix, int inst_prefix)
{
  Pin_stub_target *t = NULL;
  Pin_stub_sizing sz;
  char *lab_sym = NULL;
  const char *lp;
  char szbuf[64];
  int nt, k, added = 0, first = 1;
  if(!xctx || xctx->netlist_type == CAD_SYMBOL_ATTRS) return 0;
  if(xctx->readonly) return 0;  /* read-only view: refuse via EVERY entry point (SPACE key, Sym menu, command) */
  if(!prefix) prefix = "";
  if(!suffix) suffix = "";
  nt = collect_pin_stub_targets(&t);
  if(nt <= 0) { my_free(_ALLOC_ID_, &t); return 0; }
  if(!compute_pin_stub_sizing(t, nt, &sz)) { my_free(_ALLOC_ID_, &t); return 0; }
  lp = tcleval("own_symbol_path lab_pin.sym {Add pin stubs + labels}"); /* copy before place_symbol's tcleval */
  if(!lp || !lp[0]) { my_free(_ALLOC_ID_, &t); return -1; } /* issue 2384: said; nothing is made */
  my_strdup(_ALLOC_ID_, &lab_sym, lp);
  my_snprintf(szbuf, S(szbuf), "%g", sz.size);
  xctx->push_undo();
  for(k = 0; k < nt; ++k) {
    Pin_stub_geom g;
    xSymbol *sym;
    const char *pinname, *instname;
    char *netname = NULL, *prop = NULL;
    short lrot, lflip;
    int inst = t[k].inst, pin = t[k].pin;
    if(!compute_pin_stub_geom(inst, pin, sz.stub_len, &g)) continue;
    sym = xctx->sym + xctx->inst[inst].ptr;
    /* net name pieces read BEFORE place_symbol (which may realloc xctx->sym via match_symbol) */
    pinname = get_tok_value(sym->rect[PINLAYER][pin].prop_ptr, "name", 0);
    instname = xctx->inst[inst].instname ? xctx->inst[inst].instname : "";
    if(inst_prefix && instname[0]) my_mstrcat(_ALLOC_ID_, &netname, instname, "_", NULL);
    my_mstrcat(_ALLOC_ID_, &netname, prefix, pinname, suffix, NULL); /* empty parts are skipped */
    /* a nameless pin with no prefix/suffix yields an empty net name: skip it rather than drop
     * a blank lab= net-label (which would name the empty net / error at netlist time).
     * str_is_blank(), not netname[0]: a prefix of " " over a nameless pin passed the old
     * test and emitted `name=l0 lab=  text_size_0=0.2`, whose lab reads back as
     * "text_size_0=0.2" with text_size_0 destroyed. Measured via
     * `xschem add_pin_stubs -prefix { }`. Issue 0183. */
    if(str_is_blank(netname)) { my_free(_ALLOC_ID_, &netname); continue; }
    /* stub wire, from the pin to the stub end. It is STORED with its two end points in
     * order: touch() and dist() (clip.c) read a wire as ordered. For a stub stored
     * pin-first that runs toward smaller coordinates (out of a pin on the upper or the
     * left side of a symbol), and until the sheet was saved and loaded again, touch()
     * answered no at every point and dist() measured only to the nearer end point.
     * So nothing touched that stub and a point on its middle picked nothing: a
     * double click there selected nothing, its pin still read as unconnected, and its
     * label was no part of its net for the double-click grow (rows L12c to L12h of
     * tests/headless/test_dblclick_connected_grow.tcl).
     * The label below still goes to g.x2,g.y2, the stub's far end. */
    {
      double wx1 = g.x1, wy1 = g.y1, wx2 = g.x2, wy2 = g.y2;
      ORDER(wx1, wy1, wx2, wy2);
      storeobject(-1, wx1, wy1, wx2, wy2, WIRE, 0, 0, NULL);
    }
    /* lab_pin at the stub end, oriented so the text reads outward; unique name via uniquify */
    lab_orient(g.dx, g.dy, &lrot, &lflip);
    my_mstrcat(_ALLOC_ID_, &prop, "name=l0 lab=", netname ? netname : "", " text_size_0=", szbuf, NULL);
    place_symbol(-1, lab_sym, g.x2, g.y2, lrot, lflip, prop, 0 /*draw*/, first /*first_call*/, 0 /*push_undo*/);
    first = 0;
    my_free(_ALLOC_ID_, &netname);
    my_free(_ALLOC_ID_, &prop);
    ++added;
  }
  my_free(_ALLOC_ID_, &t);
  my_free(_ALLOC_ID_, &lab_sym);
  /* one batch rebuild + redraw */
  xctx->prep_hi_structs = 0;
  xctx->prep_net_structs = 0;
  xctx->prep_hash_wires = 0;
  xctx->prep_hash_inst = 0;
  if(added) { set_modify(1); draw(); }
  return added;
}

/* [6] Fast global short-circuit for the per-frame draw_symbol pin-name pass: when the
 * show_pin_names tri-state is OFF no owned pin can show, so the whole per-instance pin loop
 * is skippable without a get_tok_value per pin. Reads the cached mode (pin_names_sync_cache
 * runs once per draw()/export, before this is consulted). */
int pin_names_all_off(void) { return pin_names_mode == PIN_NAMES_OFF; }

/* index of the synthesized name view owned by pin id 'pin_id', or -1 if none */
int pin_name_view_of(unsigned int pin_id)
{
  int i;
  if(!pin_id) return -1;
  for(i = 0; i < xctx->texts; ++i)
    if(xctx->text[i].owner_pin_id == pin_id) return i;
  return -1;
}

/* ISSUE 2046 -- ONE TEST OF WHAT A SYMBOL SHEET IS, for everything that makes or keeps the name
 * text a symbol pin owns: the sheet's netlist mode is the symbol mode, OR the sheet is named as
 * a symbol (editing_symbol_view(): a `.sym` name, which is what the Add Pin form asks). The
 * places that make the name texts again (synth_pin_views(), pin_views_reconcile_all()) and the
 * one that keeps them in step with a moved pin (pin_views_reconcile_after_move()) asked the mode
 * alone, while the form that makes the pins asks the name. Where the two differed (a `.sym`
 * sheet after Options > Netlist format / Symbol mode > `Spice netlist`) the first `u` with the
 * undo on disk took the name of EVERY pin off the sheet: pop_undo() (save.c) reads the sheet
 * back in the file format, which holds no such text (save_text()), and synth_pin_views() made
 * none. The pins kept their `name` attribute; the names came back at the next `u` or `U` after
 * the symbol mode was chosen again. */
int symbol_sheet(void)
{
  return xctx && (xctx->netlist_type == CAD_SYMBOL_ATTRS || editing_symbol_view());
}

/* (Re)materialize editable pin-name views for the symbol being edited. Way A: only the
 * live edited document gets views; placed instances draw their names directly from pin
 * tokens in draw_symbol (P6). Idempotent: pins that already have a view are skipped. */
void synth_pin_views(void)
{
  int j, rects;
  if(!xctx) return;
  if(!symbol_sheet()) return;  /* only while editing a symbol (issue 2046: symbol_sheet()) */
  pin_names_sync_cache();                             /* freshen the global tri-state gate */
  rects = xctx->rects[PINLAYER];
  for(j = 0; j < rects; ++j) {
    xRect *p = &xctx->rect[PINLAYER][j];
    const char *name;
    double cx, cy, dx, dy, size, rot, flip;
    if(!pin_name_shown(p)) continue;                  /* legacy/un-owned or hidden */
    if(pin_name_view_of(p->id) >= 0) continue;        /* already materialized */
    cx = (p->x1 + p->x2) / 2.0;
    cy = (p->y1 + p->y2) / 2.0;
    dx   = pin_dtok(p->prop_ptr, "name_dx",   20.0);
    dy   = pin_dtok(p->prop_ptr, "name_dy",   -5.0);
    size = pin_dtok(p->prop_ptr, "name_size", 0.2);
    rot  = pin_dtok(p->prop_ptr, "name_rot",  0.0);
    flip = pin_dtok(p->prop_ptr, "name_flip", 0.0);
    /* fetch name_font then name LAST: get_tok_value() uses one volatile static buffer the
     * pin_dtok() calls above clobber, so build the view's font-only prop (which copies the
     * value) before reading name; create_text() then copies 'name' immediately. */
    {
      const char *nf = get_tok_value(p->prop_ptr, "name_font", 0);
      char *vp = NULL;
      if(nf[0]) my_mstrcat(_ALLOC_ID_, &vp, "font=", nf, NULL);
      /* issue 2389: the pin's own tick, handed to the view that shows its name
       * (overbar_split(), draw.c) */
      if(pin_name_overbar(p->prop_ptr)) my_strcat(_ALLOC_ID_, &vp, vp ? " overbar=true" : "overbar=true");
      name = get_tok_value(p->prop_ptr, "name", 0);
      if(!name[0]) { my_free(_ALLOC_ID_, &vp); continue; } /* nameless pin: nothing to show */
      create_text(0 /* no draw */, cx + dx, cy + dy, (int)rot, (int)flip, name, vp, size, size);
      my_free(_ALLOC_ID_, &vp);
      xctx->text[xctx->texts - 1].owner_pin_id = p->id;
    }
  }
}

/* Create a symbol pin that OWNS its name text (Option B, P2). Stores a PINLAYER rect at
 * (x,y) carrying name=/dir=/show_pinname=true + default name_* layout tokens, then
 * materializes the editable name view (owner_pin_id = the rect's id). 'sel' selects both
 * rect and view (used for interactive placement so they move together; a pure
 * translation preserves the name_dx/name_dy offsets). Returns the new pin index in
 * rect[PINLAYER], or -1. Default name size = sym_pin_name_size Tcl var (fallback 0.2). */
int create_pin(double x, double y, const char *name, const char *dir, unsigned short sel)
{
  char *prop = NULL;
  char nums[160];
  const char *sz;
  int ri, flip;
  double cx, cy, dx, dy, size;
  if(!xctx) return -1;
  if(!name) name = "";
  if(!dir || !dir[0]) dir = "inout";
  flip = (!strcmp(dir, "out") || !strcmp(dir, "inout")) ? 1 : 0;   /* name on the left */
  sz = tclgetvar("sym_pin_name_size");
  size = (sz && sz[0]) ? atof(sz) : 0.2;
  if(size <= 0.0) size = 0.2;
  dx = flip ? -25.0 : 25.0;
  dy = -5.0;
  /* numeric/bounded tokens into a small fixed buffer; the (unbounded) name and dir are
   * concatenated separately so a long pin name is never truncated (cf. old my_mstrcat) */
  my_snprintf(nums, S(nums),
    " show_pinname=true name_dx=%g name_dy=%g name_size=%g%s",
    dx, dy, size, flip ? " name_flip=1" : "");
  /* `name` may legitimately be "" -- the guard above turns a NULL into one, and the
   * argc>5 form of `xschem add_symbol_pin` (scheduler.c:1677) passes argv[4] through
   * unguarded, unlike the other two callers. An unquoted empty value would make
   * get_tok_value() read " dir=in" as the NAME and leave the rect with no `dir` at
   * all -- and dir drives netlist port direction, ERC and set_pin_type. Issue 0183.
   * `dir` needs no such care: it is forced non-empty a few lines above. */
  my_mstrcat_tok(_ALLOC_ID_, &prop, "name", name, NULL);
  my_mstrcat(_ALLOC_ID_, &prop, " dir=", dir, nums, NULL);
  /* issue 1956: the pin and its name made below are the placement's. Issue 2262: a pin a
   * script places with coordinates (sel 0) is not taken in hand */
  if(sel) placement_creates(); else placement_creates_placed();
  storeobject(-1, x - 2.5, y - 2.5, x + 2.5, y + 2.5, xRECT, PINLAYER, sel, prop);
  my_free(_ALLOC_ID_, &prop);
  ri = xctx->rects[PINLAYER] - 1;
  if(ri < 0) return -1;
  cx = (xctx->rect[PINLAYER][ri].x1 + xctx->rect[PINLAYER][ri].x2) / 2.0;
  cy = (xctx->rect[PINLAYER][ri].y1 + xctx->rect[PINLAYER][ri].y2) / 2.0;
  /* Materialize the name view only if effectively shown -- respect the global tri-state so
   * a pin added while show_pin_names=off does not display its name against the setting
   * (P5). When later toggled to auto/on, synth_pin_views/reconcile creates the view. */
  if(pin_name_shown(&xctx->rect[PINLAYER][ri])) {
    create_text(0 /* no draw */, cx + dx, cy + dy, 0, flip, name, NULL, size, size);
    xctx->text[xctx->texts - 1].owner_pin_id = xctx->rect[PINLAYER][ri].id;
    if(sel) xctx->text[xctx->texts - 1].sel = SELECTED;
  }
  return ri;
}

/* issue 2389: give the symbol pin `ri` (an index of rect[PINLAYER]) the Overbar tick and hand
 * it to the view that shows the pin's name, if one is shown. For the Add Pin form in a
 * symbol's window (`xschem add_symbol_pin -place`), right after create_pin(). */
void pin_overbar_set(int ri)
{
  int v;
  xRect *p;
  if(!xctx || ri < 0 || ri >= xctx->rects[PINLAYER]) return;
  p = &xctx->rect[PINLAYER][ri];
  my_strcat(_ALLOC_ID_, &p->prop_ptr, " overbar=true");
  v = pin_name_view_of(p->id);
  if(v >= 0) {
    my_strcat(_ALLOC_ID_, &xctx->text[v].prop_ptr, xctx->text[v].prop_ptr ? " overbar=true" : "overbar=true");
    set_text_flags(&xctx->text[v]);
  }
}

/* issue 2389: the Overbar tick of symbol pin `pi` was `was` before an edit of the pin's
 * attributes (the pin's form, `xschem apply_pin_prop`). Where the edit changed it and the pin
 * does not own its name (no name view: the name is a text of the symbol, as Make symbol
 * writes it), every text of the sheet that is the pin's name and belongs to no pin takes the
 * same tick, so that the block shows what the pin's box says. A pin that owns its name hands
 * the tick to its view in pin_view_refresh(). An edit that leaves the tick as it was changes
 * no text. The caller has taken the undo point. */
void pin_overbar_to_text(int pi, int was)
{
  xRect *p;
  int i, now;
  char *name = NULL;

  if(!xctx || pi < 0 || pi >= xctx->rects[PINLAYER]) return;
  p = &xctx->rect[PINLAYER][pi];
  now = pin_name_overbar(p->prop_ptr);
  if(now == (was ? 1 : 0)) return;
  if(pin_name_view_of(p->id) >= 0) return;
  my_strdup2(_ALLOC_ID_, &name, get_tok_value(p->prop_ptr, "name", 0));
  if(name && name[0]) {
    for(i = 0; i < xctx->texts; ++i) {
      xText *t = &xctx->text[i];
      if(t->owner_pin_id || !t->txt_ptr || strcmp(t->txt_ptr, name)) continue;
      my_strdup(_ALLOC_ID_, &t->prop_ptr, subst_token(t->prop_ptr, "overbar", now ? "true" : NULL));
      set_text_flags(t);
    }
  }
  my_free(_ALLOC_ID_, &name);
}

/* ---- P3 write-through (Option B): keep pin tokens <-> name view in sync. ---------- */

/* index of the PINLAYER rect whose id == 'id', or -1 */
int pin_idx_by_id(unsigned int id)
{
  int j, rects;
  if(!id) return -1;
  rects = xctx->rects[PINLAYER];
  for(j = 0; j < rects; ++j) if(xctx->rect[PINLAYER][j].id == id) return j;
  return -1;
}

/* write view text[ti]'s current geometry/size back into its owning pin's name_* tokens
 * (offset is relative to the pin center, so it is invariant under joint translation) */
void pin_view_writeback(int ti)
{
  xText *v = &xctx->text[ti];
  int pi = pin_idx_by_id(v->owner_pin_id);
  xRect *p;
  double cx, cy;
  char b[80];
  char *pr = NULL;
  if(pi < 0) return;
  p = &xctx->rect[PINLAYER][pi];
  cx = (p->x1 + p->x2) / 2.0;
  cy = (p->y1 + p->y2) / 2.0;
  my_strdup(_ALLOC_ID_, &pr, p->prop_ptr);
  my_snprintf(b, S(b), "%g", v->x0 - cx);   my_strdup(_ALLOC_ID_, &pr, subst_token(pr, "name_dx", b));
  my_snprintf(b, S(b), "%g", v->y0 - cy);   my_strdup(_ALLOC_ID_, &pr, subst_token(pr, "name_dy", b));
  my_snprintf(b, S(b), "%d", (int)v->rot);  my_strdup(_ALLOC_ID_, &pr, subst_token(pr, "name_rot", b));
  my_snprintf(b, S(b), "%d", (int)v->flip); my_strdup(_ALLOC_ID_, &pr, subst_token(pr, "name_flip", b));
  my_snprintf(b, S(b), "%g", v->yscale);    my_strdup(_ALLOC_ID_, &pr, subst_token(pr, "name_size", b));
  my_strdup(_ALLOC_ID_, &p->prop_ptr, pr);
  my_free(_ALLOC_ID_, &pr);
}

/* view text[ti]'s content -> owning pin's name= (editing the label renames the pin) */
void pin_rename_from_view(int ti)
{
  xText *v = &xctx->text[ti];
  int pi = pin_idx_by_id(v->owner_pin_id);
  if(pi < 0 || !v->txt_ptr) return;
  my_strdup(_ALLOC_ID_, &xctx->rect[PINLAYER][pi].prop_ptr,
            subst_token(xctx->rect[PINLAYER][pi].prop_ptr, "name", v->txt_ptr));
}

/* Sync a pin's name view (content + position + size + rot + flip) from its tokens, so
 * the displayed label tracks the name and name_dx/dy/size after a pin property edit.
 * No-op if the pin has no view (e.g. show_pinname false). */
void pin_view_refresh(int pi)
{
  xRect *p = &xctx->rect[PINLAYER][pi];
  int ti = pin_name_view_of(p->id);
  double cx, cy, s;
  int ob;
  if(ti < 0) return;
  ob = pin_name_overbar(p->prop_ptr);  /* issue 2389: read first, it uses get_tok_value() too */
  cx = (p->x1 + p->x2) / 2.0;
  cy = (p->y1 + p->y2) / 2.0;
  /* copy the name first: get_tok_value's static buffer is clobbered by pin_dtok below */
  my_strdup2(_ALLOC_ID_, &xctx->text[ti].txt_ptr, get_tok_value(p->prop_ptr, "name", 0));
  xctx->text[ti].x0 = cx + pin_dtok(p->prop_ptr, "name_dx", 20.0);
  xctx->text[ti].y0 = cy + pin_dtok(p->prop_ptr, "name_dy", -5.0);
  s = pin_dtok(p->prop_ptr, "name_size", 0.2);
  xctx->text[ti].xscale = s;
  xctx->text[ti].yscale = s;
  xctx->text[ti].rot  = (short)pin_dtok(p->prop_ptr, "name_rot", 0.0);
  xctx->text[ti].flip = (short)pin_dtok(p->prop_ptr, "name_flip", 0.0);
  /* font (name_font): set the view's font + keep its font-only prop in sync. Read LAST --
   * the pin_dtok() calls above clobber get_tok_value()'s shared static buffer. */
  {
    const char *nf = get_tok_value(p->prop_ptr, "name_font", 0);
    char *vp = NULL;
    if(nf[0]) my_mstrcat(_ALLOC_ID_, &vp, "font=", nf, NULL);
    /* issue 2389: and the pin's Overbar tick, as synth_pin_views() hands it to a new view; a
     * view made again from its pin would otherwise lose its bar until the symbol is loaded
     * again */
    if(ob) my_strcat(_ALLOC_ID_, &vp, vp ? " overbar=true" : "overbar=true");
    my_strdup(_ALLOC_ID_, &xctx->text[ti].prop_ptr, vp);  /* view prop: the font, the tick */
    my_strdup(_ALLOC_ID_, &xctx->text[ti].font, nf);      /* "" when absent: no custom font */
    my_free(_ALLOC_ID_, &vp);
    if(ob) xctx->text[ti].flags |= TEXT_OVERBAR;
    else xctx->text[ti].flags &= ~TEXT_OVERBAR;
  }
}

/* Recompute a pin's name-label side from its current dir= (in -> right/no-flip,
 * out|inout -> left/flip), writing name_dx/name_flip. Called when the direction
 * changes so the label re-orients to the conventional side. */
void pin_reorient(int pi)
{
  xRect *p = &xctx->rect[PINLAYER][pi];
  const char *dir = get_tok_value(p->prop_ptr, "dir", 0);
  int flip = (!strcmp(dir, "out") || !strcmp(dir, "inout")) ? 1 : 0;
  char b[32];
  char *pr = NULL;
  my_strdup(_ALLOC_ID_, &pr, p->prop_ptr);
  my_snprintf(b, S(b), "%g", flip ? -25.0 : 25.0); my_strdup(_ALLOC_ID_, &pr, subst_token(pr, "name_dx", b));
  my_snprintf(b, S(b), "%d", flip);                my_strdup(_ALLOC_ID_, &pr, subst_token(pr, "name_flip", b));
  my_strdup(_ALLOC_ID_, &p->prop_ptr, pr);
  my_free(_ALLOC_ID_, &pr);
}

/* remove a synthesized name-view text at index ti and compact the text array */
static void pin_view_delete(int ti)
{
  int k;
  my_free(_ALLOC_ID_, &xctx->text[ti].txt_ptr);
  my_free(_ALLOC_ID_, &xctx->text[ti].prop_ptr);
  my_free(_ALLOC_ID_, &xctx->text[ti].font);
  my_free(_ALLOC_ID_, &xctx->text[ti].floater_ptr);
  my_free(_ALLOC_ID_, &xctx->text[ti].floater_instname);
  for(k = ti; k < xctx->texts - 1; ++k) xctx->text[k] = xctx->text[k + 1];
  xctx->texts--;
}

/* Reconcile a pin's name view with show_pinname after a property edit: create the view
 * if now shown and missing, delete it if now hidden, then sync its content/geometry.
 * (show_pinname uncheck must actually hide the label.) */
void pin_view_apply(int pi)
{
  xRect *p = &xctx->rect[PINLAYER][pi];
  int ti = pin_name_view_of(p->id);
  if(!pin_name_shown(p)) {
    if(ti >= 0) pin_view_delete(ti);   /* hidden -> remove the view */
    return;
  }
  if(ti < 0) synth_pin_views();        /* shown but no view -> create it (idempotent) */
  pin_view_refresh(pi);                /* sync content/pos/size/rot/flip from tokens */
}

/* P5 show/hide: bring EVERY owned pin's name view into line with the effective
 * visibility (global show_pin_names tri-state, then per-pin show_pinname). Deletes
 * views that are now hidden, then (re)creates views that are now shown. Called when the
 * global toggle changes. Symbol-edit only; views are derived so this alters no
 * persistent state and needs no undo -- caller redraws. Deleting a view shifts text
 * indices, but we iterate PINLAYER rects and re-look-up each view by pin id, so it is
 * safe. */
void pin_views_reconcile_all(void)
{
  int j, rects, deleted = 0;
  if(!xctx || !symbol_sheet()) return; /* issue 2046: symbol_sheet() */
  pin_names_sync_cache();                             /* freshen the global tri-state gate */
  rects = xctx->rects[PINLAYER];
  for(j = 0; j < rects; ++j) {
    xRect *p = &xctx->rect[PINLAYER][j];
    if(!pin_name_shown(p)) {
      int ti = pin_name_view_of(p->id);
      if(ti >= 0) { pin_view_delete(ti); deleted = 1; }
    }
  }
  /* pin_view_delete() compacts xctx->text, so a still-selected (now deleted or shifted)
   * view would leave sel_array/sel_index dangling -- rebuild it, as the P4 view-drop path
   * does (move.c). */
  if(deleted) { xctx->need_reb_sel_arr = 1; rebuild_selected_array(); }
  synth_pin_views();                   /* create views for pins now shown but missing */
}

/* After a move/rotate/flip commit, reconcile every name view with its pin:
 *  - VIEW was in the move -> record its new offset/rot/flip/size on the pin;
 *  - else only the PIN moved -> reposition the view from the pin tokens (label follows).
 * Keyed on .sel (still set right after the move commit). Symbol-edit only. */
void pin_views_reconcile_after_move(void)
{
  int i;
  if(!symbol_sheet()) return; /* issue 2046: symbol_sheet() */
  for(i = 0; i < xctx->texts; ++i) {
    xText *v = &xctx->text[i];
    int pi;
    if(!v->owner_pin_id) continue;
    pi = pin_idx_by_id(v->owner_pin_id);
    if(pi < 0) continue;
    if(v->sel == SELECTED) {
      pin_view_writeback(i);
    } else if(xctx->rect[PINLAYER][pi].sel == SELECTED) {
      xRect *p = &xctx->rect[PINLAYER][pi];
      double cx = (p->x1 + p->x2) / 2.0, cy = (p->y1 + p->y2) / 2.0;
      v->x0 = cx + pin_dtok(p->prop_ptr, "name_dx", 20.0);
      v->y0 = cy + pin_dtok(p->prop_ptr, "name_dy", -5.0);
    }
  }
}

/* Append one machine-readable issue element "{type idx {name}}" to the Tcl list *res
 * (unbounded, so a long/bus pin name is never truncated). */
static void add_pin_issue(char **res, const char *type, int idx, const char *name)
{
  char idxbuf[32];
  my_snprintf(idxbuf, S(idxbuf), "%d", idx);
  if(*res) my_strcat(_ALLOC_ID_, res, " ");
  my_mstrcat(_ALLOC_ID_, res, "{", type, " ", idxbuf, " {", name ? name : "", "}}", NULL);
}

/* P7 ERC: pin-name integrity check (doc/claude/specs/cadence_pin_name_text.md §4.9).
 * Non-blocking, display/report only -- never changes objects or netlists. Scans the
 * PINLAYER pins of the CURRENT drawing (populated in symbol-edit mode) and flags:
 *   dup       two pins carry the same non-empty name= -- the pin<->view binding and the
 *             netlist pin order are ambiguous (highest value check).
 *   nameless  an OWNED pin (has a show_pinname token) whose name= is empty: it is meant
 *             to display a name but has none.
 *   legacy    an UN-owned pin (no show_pinname token) that still has a real, literal T
 *             name label next to it (owner_pin_id==0, content == pin name): a pre-model
 *             label the P8 migration must adopt/resolve (adoption gap).
 * Appends one "{type idx {name}}" element per issue to the Tcl list *result and emits a
 * human-readable warning per issue via statusmsg(...,2) (the ERC info window). Returns
 * the number of issues found. *result is left NULL when there are none. */
int check_pin_names(char **result)
{
  int i, t, np, n = 0;
  Int_hashtable name_table = {NULL, 0};
  double cg, tol;
  char msg[1024];
  if(!xctx) return 0;
  np = xctx->rects[PINLAYER];

  /* 1. Duplicate pin names. XINSERT_NOREPLACE keeps the FIRST index as the entry value, so
   *    a non-NULL return means this name is already present -> report the later pin. */
  int_hash_init(&name_table, HASHSIZE);
  for(i = 0; i < np; ++i) {
    char *nm = NULL;
    Int_hashentry *e;
    my_strdup(_ALLOC_ID_, &nm, get_tok_value(xctx->rect[PINLAYER][i].prop_ptr, "name", 0));
    if(!nm || !nm[0]) { my_free(_ALLOC_ID_, &nm); continue; } /* empty -> handled by check 2 */
    e = int_hash_lookup(&name_table, nm, i, XINSERT_NOREPLACE);
    if(e) {
      add_pin_issue(result, "dup", i, nm);
      my_snprintf(msg, S(msg),
        "Warning: duplicate pin name '%s' (pin %d duplicates pin %d)", nm, i, e->value);
      statusmsg(msg, 2);
      ++n;
    }
    my_free(_ALLOC_ID_, &nm);
  }
  int_hash_free(&name_table);

  /* 2. Owned but nameless: a show_pinname token present but an empty name=. */
  for(i = 0; i < np; ++i) {
    const char *prop = xctx->rect[PINLAYER][i].prop_ptr;
    if(!get_tok_value(prop, "show_pinname", 0)[0]) continue;     /* un-owned: outside model */
    if(get_tok_value(prop, "name", 0)[0]) continue;             /* has a name: ok */
    add_pin_issue(result, "nameless", i, "");
    my_snprintf(msg, S(msg),
      "Warning: pin %d has show_pinname set but an empty name", i);
    statusmsg(msg, 2);
    ++n;
  }

  /* 3. Legacy adoption gap: an un-owned pin (no show_pinname token) that still has a real,
   *    literal T label (owner_pin_id==0, i.e. NOT a synth view) near it whose content equals
   *    the pin name. Migration (P8) must adopt/resolve it. Proximity mirrors the editprop.c
   *    legacy bind (cadgrid-scaled), floored so a small cadgrid does not miss the default
   *    ~25-unit label offset. */
  cg = tclgetdoublevar("cadgrid");
  tol = cg * 3.0;
  if(tol < 60.0) tol = 60.0;
  for(i = 0; i < np; ++i) {
    xRect *p = &xctx->rect[PINLAYER][i];
    char *nm = NULL;
    double cx, cy;
    if(get_tok_value(p->prop_ptr, "show_pinname", 0)[0]) continue; /* owned: no legacy T */
    my_strdup(_ALLOC_ID_, &nm, get_tok_value(p->prop_ptr, "name", 0));
    if(!nm || !nm[0]) { my_free(_ALLOC_ID_, &nm); continue; }
    cx = (p->x1 + p->x2) / 2.0;
    cy = (p->y1 + p->y2) / 2.0;
    for(t = 0; t < xctx->texts; ++t) {
      xText *tx = &xctx->text[t];
      if(tx->owner_pin_id) continue;                    /* skip synthesized name views */
      if(!tx->txt_ptr || strcmp(tx->txt_ptr, nm)) continue;
      if(fabs(tx->x0 - cx) < tol && fabs(tx->y0 - cy) < tol) {
        add_pin_issue(result, "legacy", i, nm);
        my_snprintf(msg, S(msg),
          "Warning: pin %d ('%s') has an un-adopted legacy name label "
          "(run pin-name migration)", i, nm);
        statusmsg(msg, 2);
        ++n;
        break;
      }
    }
    my_free(_ALLOC_ID_, &nm);
  }
  return n;
}


void reset_caches(void)
{
  int i;
  dbg(1, "reset_caches()\n");
  for(i = 0; i < xctx->wires; i++) {
    set_wire_flags(&xctx->wire[i]);
  }
  for(i = 0; i < xctx->instances; i++) {
    set_inst_flags(&xctx->inst[i]);
  }
  for(i = 0; i < xctx->symbols; i++) {
    /* issue 1603: this unconditional sweep is what makes xSymbol.type non-NULL for the
     * whole of prepare_netlist_structs() and everything downstream of it, including a
     * symbol whose prop_ptr is NULL. See the ⚠ note on the type my_strdup2 inside
     * set_sym_flags(): that normalisation, not the netlisters' own tests, is what keeps
     * a typeless symbol from being a NULL strcmp in the back ends. */
    set_sym_flags(&xctx->sym[i]);
  }
}

/* what:
 * 1: create
 * 0: clear
 */
int set_rect_extraptr(int what, xRect *drptr)
{
  #if HAS_CAIRO==1
  if(what==1) { /* create */
    if(drptr->flags & 1024) { /* embedded image */
      if(!drptr->extraptr) {
        xEmb_image *d;
        d = my_malloc(_ALLOC_ID_, sizeof(xEmb_image));
        d->image = NULL;
        drptr->extraptr = d;
      }
    }
  } else {   /* clear */
    if(drptr->flags & 1024) { /* embedded image */
      if(drptr->extraptr) {
        xEmb_image *d = drptr->extraptr;
        if(d->image) {
           cairo_surface_destroy(d->image);
        }
        my_free(_ALLOC_ID_, &drptr->extraptr);
      }
    }
  }
  #endif
  return 0;
}

void clear_drawing(void)
{
  /* viewer plan item 9: the snap diamond belongs to the drawing that is going
   * away. Nothing to erase (the window is about to be repainted wholesale) --
   * just disarm, or the next hover would try to gctiled-erase a glyph at a
   * stale screen position. */
  xctx->graph_snap_on = 0;
  xctx->graph_snap_have_prev = 0;
 int i,j;
 /* S9 HOOK A (decision D2, issue 0466). THE file-re-read choke point, and the
  * reason this is here rather than in load_schematic() as issue 0466 originally
  * named: load_schematic() (save.c) has an early `return 0` reached AFTER
  * xctx->sch[currsch] is already rewritten, and it covers strictly less. One
  * line here covers `xschem reload` (the FileReload button -- the literal 0466
  * repro), `xschem load` of a different file, `load -keep_symbols` of the SAME
  * path (where remove_symbols never runs, so HOOK C cannot help), descend,
  * ascend, descend_symbol, disk undo via pop_undo(), in-memory undo/redo via
  * mem_restore_slot(), `xschem clear`, font reload and window/tab teardown --
  * the last of which also retires the epoch's dangling-ctx-compared-by-value
  * residual, since the data seq has moved by the time a recycled malloc address
  * could alias. The netlisters reach here per sub-sheet too; that is free (this
  * is a counter bump) but it is why every seam test wraps a SINGLE action. */
 annot_data_changed();
 /* the document is being torn down (load / clear / new / undo reload): any in-flight
  * Add-Pin cursor preview is now invalid, so drop the flag (cadence_pin_name_text.md
  * item #3) -- otherwise it would survive into the next document and mislead the next
  * -place re-arm / abort_operation. wirelabel_preview is cleared alongside it (must hold
  * the "cleared everywhere sympin_preview is" invariant, add_wire_label.md) so a torn-down
  * net-label preview cannot leak its drop-on-copper gate onto the next document's placements. */
 xctx->sympin_preview = 0;
 xctx->wirelabel_preview = 0;
 /* issue 0241: the stamped preview identity belongs to the document going away. The ids in it
  * name objects that no longer exist, and the next document restarts the id counters -- so a
  * survivor could resolve onto an UNRELATED new object and get deleted by the next abort. */
 clear_placement_preview();
 xctx->graph_lastsel = -1;
 /* Waveform markers: the selection is a NUMBER, and the same xctx is reused by
  * `xschem clear`, File>Open in the same tab, `xschem load` and the disk-undo
  * reload. A surviving selection would silently latch onto whatever marker in
  * the NEW document happens to carry that number -- the M1 case, i.e. the
  * common one -- drawing a selection ring the user never asked for and letting
  * Delete destroy that marker. Any in-flight drag dies with the document too.
  * doc/claude/specs/graph_markers.md */
 xctx->graph_marker_sel = -1;
 xctx->graph_marker_n_sel = 0;   /* issue 0189: a surviving SET latches exactly as a
                                  * surviving head does -- same reset class */
 xctx->graph_marker_selgraph = -1;
 xctx->graph_marker_drag = 0;
 xctx->graph_marker_dragmode = GRAPH_MARKER_MODE_NONE;
 xctx->graph_marker_dragnum = -1;
 xctx->graph_marker_draggraph = -1;
 xctx->graph_marker_moved = 0;
 /* issue 0190: an armed axis-region drag zoom is bound to a rect INDEX, and this
  * clear is about to invalidate every one of them. The same xctx is reused by
  * `xschem clear`, File>Open in the tab, `xschem load`, the disk-undo reload and
  * wviewer::regenerate's own clear_drawing, so a surviving arm would commit the
  * drag onto whatever rect lands at that index next. */
 xctx->graph_axis_drag = GRAPH_AXIS_NONE;
 xctx->graph_axis_draggraph = -1;
 xctx->graph_axis_press = 0.0;
 /* viewer plan item 6: the mid-drag shrink preview is transient chrome bound to
  * a graph index that this clear is about to invalidate. Left armed it would
  * shrink whatever trace happened to land at that index next. */
 xctx->graph_preview_scale = 0.0;
 xctx->graph_preview_gi = 0;
 xctx->graph_preview_wave = 0;
 /* issue 0192: the SET joins the same reset class for the same reason -- a
  * surviving arm would shrink whatever traces land at those indices next. */
 xctx->graph_preview_n = 0;
 /* Trace highlights (doc/claude/specs/wave_trace_hilight.md §4.2): the same
  * reset class again, and the entry that makes it load-bearing rather than
  * tidy. wviewer::regenerate calls `xschem clear_drawing` and re-places every
  * strip -- and a plain window RESIZE calls regenerate (landmine 50) -- so a
  * surviving (gi, ni) would highlight whatever trace lands at that index in
  * the rebuilt stack. The set is re-applied from its Tcl authority right after,
  * which is exactly why D4 puts the authority there and not here.
  * The envelope cache goes with it: it is keyed on the raw and the geometry,
  * both of which this clear invalidates, and losing it is a rebuild. */
 xctx->wave_hilight_n = 0;
 wave_hilight_cache_free();
 del_inst_table();
 del_wire_table();
 my_free(_ALLOC_ID_, &xctx->schtedaxprop);
 my_free(_ALLOC_ID_, &xctx->schsymbolprop);
 my_free(_ALLOC_ID_, &xctx->schprop);
 my_free(_ALLOC_ID_, &xctx->schvhdlprop);
 my_free(_ALLOC_ID_, &xctx->schverilogprop);
 my_free(_ALLOC_ID_, &xctx->schspectreprop);
 my_free(_ALLOC_ID_, &xctx->version_string);
 if(xctx->header_text) my_free(_ALLOC_ID_, &xctx->header_text);
 wire_storage_reset();
 inst_storage_reset();
 for(i=0;i<xctx->texts; ++i)
 {
  my_free(_ALLOC_ID_, &xctx->text[i].font);
  my_free(_ALLOC_ID_, &xctx->text[i].floater_instname);
  my_free(_ALLOC_ID_, &xctx->text[i].floater_ptr);
  my_free(_ALLOC_ID_, &xctx->text[i].prop_ptr);
  my_free(_ALLOC_ID_, &xctx->text[i].txt_ptr);
 }
 xctx->texts = 0;
 for(i=0;i<cadlayers; ++i)
 {
  for(j=0;j<xctx->lines[i]; ++j)
  {
   my_free(_ALLOC_ID_, &xctx->line[i][j].prop_ptr);
  }
  for(j=0;j<xctx->rects[i]; ++j)
  {
   my_free(_ALLOC_ID_, &xctx->rect[i][j].prop_ptr);
   set_rect_extraptr(0, &xctx->rect[i][j]);
  }
  for(j=0;j<xctx->arcs[i]; ++j)
  {
   my_free(_ALLOC_ID_, &xctx->arc[i][j].prop_ptr);
  }
  for(j=0;j<xctx->polygons[i]; ++j) {
    my_free(_ALLOC_ID_, &xctx->poly[i][j].x);
    my_free(_ALLOC_ID_, &xctx->poly[i][j].y);
    my_free(_ALLOC_ID_, &xctx->poly[i][j].prop_ptr);
    my_free(_ALLOC_ID_, &xctx->poly[i][j].selected_point);
  }
  xctx->lines[i] = 0;
  xctx->arcs[i] = 0;
  xctx->rects[i] = 0;
  xctx->polygons[i] = 0;
 }
 dbg(1, "clear drawing(): deleted data structures, now deleting hash\n");
 int_hash_free(&xctx->inst_name_table);
 int_hash_free(&xctx->floater_inst_table);
}

/*  xctx->n_active_layers is the total number of layers for hilights. */
void enable_layers(void)
{
  int i;
  char tmp[50];
  int en;
  xctx->n_active_layers = 0;
  for(i = 0; i< cadlayers; ++i) {
    my_snprintf(tmp, S(tmp), "enable_layer(%d)",i);
    en = tclgetboolvar(tmp);
    if(!en) xctx->enable_layer[i] = 0;
    else {
      xctx->enable_layer[i] = 1;
      if(i>=7) {
        xctx->active_layer[xctx->n_active_layers] = i;
        xctx->n_active_layers++;
      }
    }
  }
  build_net_hilight_styles(); /* keep net hilight style table in sync with active layers */
}


/* not used... */
void clear_partial_selected_wires(void)
{
  int j;
  rebuild_selected_array();
  for(j=0; j < xctx->lastsel; ++j) if(xctx->sel_array[j].type == WIRE) {
    int wire = xctx->sel_array[j].n;
    select_wire(wire, 0, 1, 1);
  }
  xctx->need_reb_sel_arr = 1;
  rebuild_selected_array();
}


/* A selected net label whose single pin sits on a stationary device pin with no stationary
 * wire under it (doc/claude/specs/wire_label_ride.md §14.2, revised 2026-11-10). Shared by
 * connect_by_kissing(), which mints the stub such a label drags into a wire, and
 * label_ride_capture(), which must then not leash it. Another net label's pin does not count:
 * a naming anchor is not copper. */
int label_on_bare_device_pin(int inst)
{
  const xSymbol *sym;
  double ax, ay;
  int i, p, np;
  if(inst < 0 || inst >= xctx->instances || xctx->inst[inst].ptr < 0) return 0;
  if(!inst_is_netlabel(inst)) return 0;
  sym = xctx->inst[inst].ptr + xctx->sym;
  if(sym->rects[PINLAYER] < 1) return 0;        /* never trust a silent (0,0) pin */
  get_inst_pin_coord(inst, 0, &ax, &ay);
  for(i = 0; i < xctx->wires; ++i) {
    const xWire *w = &xctx->wire[i];
    if(w->sel) continue;
    if(w->x1 == w->x2 && w->y1 == w->y2) continue; /* degenerate: touch() matches all */
    if(touch(w->x1, w->y1, w->x2, w->y2, ax, ay)) return 0; /* on a wire: the leash owns it */
  }
  for(i = 0; i < xctx->instances; ++i) {
    if(i == inst || xctx->inst[i].ptr < 0 || xctx->inst[i].sel) continue;
    if(inst_is_netlabel(i)) continue;
    sym = xctx->inst[i].ptr + xctx->sym;
    np = sym->rects[PINLAYER];
    for(p = 0; p < np; ++p) {
      double px, py;
      get_inst_pin_coord(i, p, &px, &py);
      if(px == ax && py == ay) return 1;
    }
  }
  return 0;
}

/* Add wires when moving instances or wires */
int connect_by_kissing(void)
{
  xSymbol *symbol;
  int npin, i, j;
  double x0,y0, pinx0, piny0;
  int kissing, changed = 0;
  int k, ii, done_undo = 0;
  /* doc/claude/specs/wire_label_ride.md R3 (S3, change #8): read the ride preference ONCE per
   * sweep -- the wire-endpoint arm below consults it per candidate pin. */
  int label_ride_on = tclgetboolvar("label_ride");
  Wireentry *wptr;
  Instpinentry *iptr;
  int sqx, sqy;
  Str_hashtable coord_table = {NULL, 0}; /* hash table to add new wires at a given position only once */
  char coord[200]; /* string representation of 'x0 y0' or 'pinx0 piny0' */

  str_hash_init(&coord_table, HASHSIZE);
  rebuild_selected_array();
  k = xctx->lastsel;
  prepare_netlist_structs(0); /* rebuild spatial hashes */

  /* add wires to moving instance pins */
  for(j=0;j<k; ++j) if(xctx->sel_array[j].type==ELEMENT) {
    int inst = xctx->sel_array[j].n;
    symbol = xctx->sym + xctx->inst[inst].ptr;
    /* doc/claude/specs/wire_label_ride.md R1 (S1, change #4): a NET LABEL's pin is a naming
     * anchor, not copper. The stub minted below is a gesture artifact -- it is rubber-banded
     * into real copper by the drag, which is what leaks a duplicate collinear N record when the
     * label slides ALONG its wire and leaves a permanent perpendicular stub when it is dragged
     * OFF it (spec §4.1). Nothing reads that stub as the label-to-net connection: the label is
     * bound to the wire by touch() at netlist time (netlist.c:1034), interior included.
     * What replaces it is the LEASH (label_ride_capture/apply, move.c): the label is projected
     * back onto its owner's span at move END, so it can slide along the wire but never leave it.
     * NEVER ship this skip without that leash -- alone it turns an ugly-but-connected stub into
     * a silent orphan. ipin/opin/iopin and every device pin are untouched (inst_is_netlabel is
     * strcmp "label", not IS_LABEL_OR_PIN), and so is the wire-endpoint arm below (change #8,
     * which must ship with RIDE in S3).
     * EXCEPTION, the bare-pin label (user ruling 2026-11-10, spec §14.2 as revised): a net label
     * sitting on a stationary DEVICE pin with no wire under it has no copper to slide along, so the
     * leash used to spring it back and a connected drag could not move it at all. For that label
     * the stub IS minted again, as before S1, and the drag stretches it into a real wire from the
     * pin to where the label is dropped; label_ride_capture() gives such a label no leash.
     * fluid_point_on_copper() would also accept a wire, so the two tests are spelled out here:
     * no unselected non-degenerate wire touches the anchor, and an unselected non-label
     * instance pin sits exactly on it. */
    if(inst_is_netlabel(inst) && !label_on_bare_device_pin(inst)) continue;
    npin = symbol->rects[PINLAYER];
    for(i=0;i<npin; ++i) {
      get_inst_pin_coord(inst, i, &pinx0, &piny0);
      get_square(pinx0, piny0, &sqx, &sqy);
      iptr=xctx->instpin_spatial_table[sqx][sqy];
      wptr=xctx->wire_spatial_table[sqx][sqy];
      kissing=0;
      while(iptr) {
        ii = iptr->n;
        if(ii == inst) {
          iptr = iptr->next;
          continue;
        }
        if( iptr->x0 == pinx0 && iptr->y0 == piny0  && xctx->inst[ii].sel == 0) {
          kissing = 1;
          break;
        }
        iptr = iptr->next;
      }
      while(wptr) {
        xWire *w = &xctx->wire[wptr->n];
        if( touch(w->x1, w->y1, w->x2, w->y2, pinx0, piny0) && w->sel == 0) {
          kissing = 1;
          break;
        }
        wptr = wptr->next;
      }
      if(kissing) {

        if(!done_undo) {
          undo_gesture_note(GEST_UNDO_KISS); /* issue 1976: a start that comes to nothing takes it back */
          xctx->push_undo();
          done_undo = 1;
        }
        my_snprintf(coord, S(coord), "%.16g %.16g", pinx0, piny0);
        if (str_hash_lookup(&coord_table, coord, "", XLOOKUP)==NULL) {
          dbg(1, "connect_by_kissing(): adding wire in %g %g, wires before = %d\n", pinx0, piny0, xctx->wires);
          str_hash_lookup(&coord_table, coord, "", XINSERT);
          storeobject(-1, pinx0, piny0,  pinx0, piny0, WIRE, 0, SELECTED1, NULL);
          changed = 1;
          xctx->prep_hash_wires=0;
          xctx->need_reb_sel_arr = 1;
        }
      }
    }
  }

  /* add wires to moving wire endpoints */
  for(j=0; j < k; ++j) if(xctx->sel_array[j].type == WIRE) {
    int wire = xctx->sel_array[j].n;
    if(xctx->wire[wire].sel != SELECTED) continue; /* skip partially selected wires */
    for(i=0;i<2; ++i) {
      if(i == 0) {
        x0 = xctx->wire[wire].x1;
        y0 = xctx->wire[wire].y1;
      } else {
        x0 = xctx->wire[wire].x2;
        y0 = xctx->wire[wire].y2;
      }

      get_square(x0, y0, &sqx, &sqy);
      iptr=xctx->instpin_spatial_table[sqx][sqy];
      wptr=xctx->wire_spatial_table[sqx][sqy];
      kissing=0;
      while(iptr) {
        ii = iptr->n;
        dbg(1, "connect_by_kissing(): ii=%d, x0=%g, y0=%g,  iptr->x0=%g, iptr->y0=%g\n",
               ii, x0, y0, iptr->x0, iptr->y0);
        /* doc/claude/specs/wire_label_ride.md R3 (S3, change #8): the TETHER. This arm is
         * wire-endpoint driven, so the instance tested through iptr is the STATIONARY one -- a net
         * label sitting on the endpoint of a wire this gesture is about to move. The stub minted
         * below is what has kept such a label attached; RIDE replaces it by carrying the label
         * itself, orientation included, which is the Cadence behaviour and what R1/§5.1 mean by
         * "no invented copper".
         * MUST NOT SHIP WITHOUT RIDE. Post-S2 a mid-span label is interior to one wire and this arm
         * never sees it, but an END-OF-STUB label -- the dominant topology the wire-stub+netlabel
         * idiom produces -- is exactly on the endpoint, and this stub is the only thing holding it.
         * Removing it without the rider widens S2's unmask from mid-span labels to ALL of them.
         * Hence the shared `label_ride` gate: the preference switches the stub and the ride
         * together, so 0 restores pre-S3 behaviour rather than leaving the label with neither.
         * ipin/opin/iopin and every device pin are untouched (inst_is_netlabel is strcmp "label",
         * not IS_LABEL_OR_PIN), and so is the ELEMENT arm above, which handles the mirrored case
         * (a moving DEVICE carrying a stationary label on its pin). */
        if( iptr->x0 == x0 && iptr->y0 == y0  &&  xctx->inst[ii].sel == 0 &&
            !(label_ride_on && inst_is_netlabel(ii)) ) {
          kissing = 1;
          break;
        }
        iptr = iptr->next;
      }
      while(wptr) {
        xWire *w = &xctx->wire[wptr->n];
        if(wire == wptr->n) {
          wptr = wptr->next;
          continue;
        }
        if( touch(w->x1, w->y1, w->x2, w->y2, x0, y0) && w->sel == 0) {
          kissing = 1;
          break;
        }
        wptr = wptr->next;
      }
      if(kissing) {
        if(!done_undo) {
          undo_gesture_note(GEST_UNDO_KISS); /* issue 1976: a start that comes to nothing takes it back */
          xctx->push_undo();
          done_undo = 1;
        }
        my_snprintf(coord, S(coord), "%.16g %.16g", x0, y0);
        if (str_hash_lookup(&coord_table, coord, "", XLOOKUP)==NULL) {
          dbg(1, "connect_by_kissing(): adding wire in %g %g, wires before = %d\n", x0, y0, xctx->wires);
          str_hash_lookup(&coord_table, coord, "", XINSERT);
          storeobject(-1, x0, y0,  x0, y0, WIRE, 0, SELECTED1, NULL);
          changed = 1;
          xctx->prep_hash_wires=0;
          xctx->need_reb_sel_arr = 1;
        }
      }
    }
  }
  str_hash_free(&coord_table);
  rebuild_selected_array();
  return changed;
}

int unselect_partial_sel_wires(void)
{
  xSymbol *symbol;
  int npin, i, j;
  double x0,y0, pinx0, piny0;
  int changed = 0;
  int k;
  Wireentry *wptr;
  int sqx, sqy;

  if(!tclgetboolvar("unselect_partial_sel_wires")) return 0;
  rebuild_selected_array();
  k = xctx->lastsel;
  prepare_netlist_structs(0); /* rebuild spatial hashes */
  /* unselect wires attached to moved instance pins */
  for(j=0;j<k; ++j) if(xctx->sel_array[j].type==ELEMENT) {
    int inst = xctx->sel_array[j].n;
    symbol = xctx->sym + xctx->inst[inst].ptr;
    npin = symbol->rects[PINLAYER];
    for(i=0;i<npin; ++i) {
      get_inst_pin_coord(inst, i, &pinx0, &piny0);
      get_square(pinx0, piny0, &sqx, &sqy);
      wptr=xctx->wire_spatial_table[sqx][sqy];
      while(wptr) {
        xWire *w = &xctx->wire[wptr->n];
        if(touch(w->x1, w->y1, w->x2, w->y2, pinx0, piny0) && w->sel && w->sel != SELECTED) {
          select_wire(wptr->n, 0, 1, 1);
          changed = 1;
        }
        wptr = wptr->next;
      }
    }
  }
  /* unselect wires attached to moved wire endpoints */
  for(j=0; j < k; ++j) if(xctx->sel_array[j].type == WIRE) {
    int wire = xctx->sel_array[j].n;
    if(xctx->wire[wire].sel != SELECTED) continue; /* skip partially selected wires */
    for(i=0;i<2; ++i) {
      if(i == 0) {
        x0 = xctx->wire[wire].x1;
        y0 = xctx->wire[wire].y1;
      } else {
        x0 = xctx->wire[wire].x2;
        y0 = xctx->wire[wire].y2;
      }
      get_square(x0, y0, &sqx, &sqy);
      wptr=xctx->wire_spatial_table[sqx][sqy];
      while(wptr) {
        xWire *w = &xctx->wire[wptr->n];
        if(wire == wptr->n) {
          wptr = wptr->next;
          continue;
        }
        if(touch(w->x1, w->y1, w->x2, w->y2, x0, y0) && w->sel && w->sel != SELECTED) {
          xctx->wire[wptr->n].sel = 0;
          select_wire(wptr->n, 0, 1, 1);
          changed = 1;
        }
        wptr = wptr->next;
      }
    }
  }
  return changed;
}


/* interactive = 0: do not present dialog box
 * interactive = 1: present dialog box
 * interactive = 2: attach lab_show to unconnected pins, no dialog box
 */
/* Issue 2384: answers 1 where it returned for want of one of its three labels (the sentence
 * has been said and nothing was attached), 0 in every other case. */
int attach_labels_to_inst(int interactive) /*  offloaded from callback.c 20171005 */
{
  xSymbol *symbol;
  int npin, i, j;
  double x0,y0, pinx0, piny0;
  short flip, rot, rot1 ;
  xRect *rct;
  char *labname=NULL;
  char *prop=NULL; /*  20161122 overflow safe */
  char *symname_pin = NULL;
  char *symname_wire = NULL;
  char *symname_show = NULL;
  char *type=NULL;
  short dir;
  int k,ii, skip;
  int do_all_inst=0;
  const char *rot_txt;
  int rotated_text=-1;

  Wireentry *wptr;
  Instpinentry *iptr;
  int sqx, sqy;
  int first_call;
  int use_label_prefix;
  int found=0;
  int refused=0;

  /* issue 2384: the three labels are the editor's own symbols (own_symbol_path, xschem.tcl).
   * The first one that is found nowhere is said, with the file and the cure, and the others
   * are not asked: one sentence, and nothing is attached. */
  my_strdup(_ALLOC_ID_, &symname_pin,
            tcleval("own_symbol_path lab_pin.sym {Attach net labels to component instance}"));
  if(symname_pin) my_strdup(_ALLOC_ID_, &symname_wire,
            tcleval("own_symbol_path lab_wire.sym {Attach net labels to component instance}"));
  if(symname_wire) my_strdup(_ALLOC_ID_, &symname_show,
            tcleval("own_symbol_path lab_show.sym {Attach net labels to component instance}"));
  if(symname_pin && symname_wire && symname_show) {
    rebuild_selected_array();
    k = xctx->lastsel;
    first_call=1;
    prepare_netlist_structs(0);
    for(j=0;j<k; ++j) if(xctx->sel_array[j].type==ELEMENT) {
      found=1;
      my_strdup(_ALLOC_ID_, &prop, xctx->inst[xctx->sel_array[j].n].instname);
      my_strcat(_ALLOC_ID_, &prop, "_");
      tclsetvar("custom_label_prefix",prop);

      if(interactive == 1 && !do_all_inst) {
        dbg(1,"attach_labels_to_inst(): invoking tcl attach_labels_to_inst\n");
        tcleval("attach_labels_to_inst");
        if(!strcmp(form_rcode(),"") ) {
          bbox(END, 0., 0., 0., 0.);
          my_free(_ALLOC_ID_, &prop);
          return 0;
        }
      }
      if(interactive != 1 ) {
        tclsetvar("tctx::rcode", "yes");
        tclsetvar("use_lab_wire", "0");
        tclsetvar("use_label_prefix", "0");
        tclsetvar("do_all_inst", "1");
        tclsetvar("rotated_text", "0");
      }
      use_label_prefix = tclgetboolvar("use_label_prefix");
      rot_txt = tclgetvar("rotated_text");
      if(strcmp(rot_txt,"")) rotated_text=atoi(rot_txt);
      my_strdup(_ALLOC_ID_, &type,(xctx->inst[xctx->sel_array[j].n].ptr+ xctx->sym)->type);
      if( type && IS_LABEL_OR_PIN(type) ) {
        continue;
      }
      if(!do_all_inst && tclgetboolvar("do_all_inst")) do_all_inst=1;
      dbg(1, "attach_labels_to_inst(): 1--> %s %.16g %.16g   %s\n",
          xctx->inst[xctx->sel_array[j].n].name,
          xctx->inst[xctx->sel_array[j].n].x0,
          xctx->inst[xctx->sel_array[j].n].y0,
          xctx->sym[xctx->inst[xctx->sel_array[j].n].ptr].name);

      x0 = xctx->inst[xctx->sel_array[j].n].x0;
      y0 = xctx->inst[xctx->sel_array[j].n].y0;
      rot = xctx->inst[xctx->sel_array[j].n].rot;
      flip = xctx->inst[xctx->sel_array[j].n].flip;
      symbol = xctx->sym + xctx->inst[xctx->sel_array[j].n].ptr;
      npin = symbol->rects[PINLAYER];
      rct=symbol->rect[PINLAYER];

      for(i=0;i<npin; ++i) {
         my_strdup(_ALLOC_ID_, &labname,get_tok_value(rct[i].prop_ptr,"name",1));
         dbg(1,"attach_labels_to_inst(): 2 --> labname=%s\n", labname);

         pinx0 = (rct[i].x1+rct[i].x2)/2;
         piny0 = (rct[i].y1+rct[i].y2)/2;

         if(strcmp(get_tok_value(rct[i].prop_ptr,"dir",0),"in")) dir=1; /*  out or inout pin */
         else dir=0; /*  input pin */

         /*  opin or iopin on left of symbol--> reverse orientation 20171205 */
         if(rotated_text ==-1 && dir==1 && pinx0<0) dir=0;

         ROTATION(rot, flip, 0.0, 0.0, pinx0, piny0, pinx0, piny0);

         pinx0 += x0;
         piny0 += y0;

         get_square(pinx0, piny0, &sqx, &sqy);
         iptr=xctx->instpin_spatial_table[sqx][sqy];
         wptr=xctx->wire_spatial_table[sqx][sqy];

         skip=0;
         while(iptr) {
           ii = iptr->n;
           if(ii == xctx->sel_array[j].n) {
             iptr = iptr->next;
             continue;
           }

           if( iptr->x0 == pinx0 && iptr->y0 == piny0 ) {
             skip=1;
             break;
           }
           iptr = iptr->next;
         }
         while(wptr) {
           if( touch(xctx->wire[wptr->n].x1, xctx->wire[wptr->n].y1,
               xctx->wire[wptr->n].x2, xctx->wire[wptr->n].y2, pinx0, piny0) ) {
             skip=1;
             break;
           }
           wptr = wptr->next;
         }
         if(!skip) {
           my_strdup(_ALLOC_ID_, &prop, "name=p1 lab=");
           if(use_label_prefix) {
             my_strcat(_ALLOC_ID_, &prop, (char *)tclgetvar("custom_label_prefix"));
           }
           /*  /20171005 */

           my_strcat(_ALLOC_ID_, &prop, labname);
           dir ^= flip; /*  20101129  20111030 */
           if(rotated_text ==-1) {
             rot1=rot;
             if(rot1==1 || rot1==2) { dir=!dir;rot1 = (short)((rot1+2) %4);}
           } else {
             rot1=(short)((rot+rotated_text)%4); /*  20111103 20171208 text_rotation */
           }
           if(interactive == 2) {
             place_symbol(-1,symname_show, pinx0, piny0, rot1, dir, prop, 2, first_call, 1/*to_push_undo*/);
           } else if(!tclgetboolvar("use_lab_wire")) {
             place_symbol(-1,symname_pin, pinx0, piny0, rot1, dir, prop, 2, first_call, 1/*to_push_undo*/);
           } else {
             place_symbol(-1,symname_wire, pinx0, piny0, rot1, dir, prop, 2, first_call, 1/*to_push_undo*/);
           }
           first_call=0;
         }
         dbg(1, "attach_labels_to_inst(): %d   %.16g %.16g %s\n", i, pinx0, piny0,labname);
      }
    }
    if(first_call == 0) set_modify(1);
    my_free(_ALLOC_ID_, &prop);
    my_free(_ALLOC_ID_, &labname);
    my_free(_ALLOC_ID_, &type);
    if(!found) return 0;
    /*  draw things  */
    if(!first_call) {
      bbox(SET , 0.0 , 0.0 , 0.0 , 0.0);
      draw();
      bbox(END , 0.0 , 0.0 , 0.0 , 0.0);
    }
  } else {
    /* issue 2384: said by own_symbol_path above, in the Command window and on the status line;
     * the answer of this core is that it did nothing for want of its symbol */
    refused = 1;
    dbg(1, "attach_labels_to_inst(): location of schematic labels not found\n");
  }
  /* if hilights are present in schematic propagate to new added labels */
  if(xctx->hilight_nets) {
    propagate_hilights(1, 0, XINSERT_NOREPLACE);
    redraw_hilights(0);
  }
  my_free(_ALLOC_ID_, &symname_pin);
  my_free(_ALLOC_ID_, &symname_wire);
  my_free(_ALLOC_ID_, &symname_show);
  return refused;
}

void delete_files(void)
{
  char str[PATH_MAX + 100];
  rebuild_selected_array();
  if(xctx->lastsel && xctx->sel_array[0].type==ELEMENT) {
    my_snprintf(str, S(str), "delete_files {%s}",
         abs_sym_path(tcl_hook2(xctx->inst[xctx->sel_array[0].n].name), ""));
  } else {
    my_snprintf(str, S(str), "delete_files {%s}",
         abs_sym_path(xctx->sch[xctx->currsch], ""));
  }
  tcleval(str);
}

/* issue 2384: how often a command of this session has said that one of the editor's own
 * symbols is found nowhere (own_symbol_missing_say, xschem.tcl, counts every call). It is
 * the SESSION's count, not one command's: it tells what a command did only where nothing
 * else can run before the command returns. The arm of `xschem print_hilight_net`
 * (scheduler.c), whose core waits for nothing, reads it before and after the core; where it
 * moved it leaves the comment of a door that did nothing (own_symbol_declined()) in the place
 * of a live line. A verb of perform_action() is judged by what its own core answers
 * (add_pin_stubs(), attach_labels_to_inst(), show_unconnected_pins()), never by this count. */
int own_symbol_said(void)
{
  const char *s = Tcl_GetVar(interp, "own_symbol_missing_said", TCL_GLOBAL_ONLY);
  return s ? atoi(s) : 0;
}

/* issue 2384: the wrapper of the press is told that the command `word verb` did nothing
 * (door_press_declined, xschem.tcl, which matches the first words of the wrapper's own
 * line): the menu's entry leaves `# declined: <its command>`, a line typed in the Command
 * window becomes its comment, a call by a script or by a form's own key writes nothing. */
void own_symbol_declined(const char *word, const char *verb)
{
  char cmd[300];
  my_snprintf(cmd, S(cmd), "catch {door_press_declined {%s %s}}", word, verb);
  tcleval(cmd);
}

/* issue 2384: one of the labels attach_labels_to_inst() needs, asked under the name `what`
 * of the command that is about to attach them */
static int own_label_found(const char *file, const char *what)
{
  char cmd[400];
  const char *r;
  my_snprintf(cmd, S(cmd), "own_symbol_path %s {%s}", file, what);
  r = tcleval(cmd);
  return r && r[0];
}

/* issue 2384: the three labels attach_labels_to_inst() needs, asked BEFORE a command that
 * selects on its way to it touches the selection (show_unconnected_pins(), netlist.c), under
 * that command's own name: 1 where all three are found. 0: the first one that is found
 * nowhere has been said and the others were not asked; the caller does nothing. */
int attach_labels_symbols_found(const char *what)
{
  return own_label_found("lab_pin.sym", what) && own_label_found("lab_wire.sym", what) &&
         own_label_found("lab_show.sym", what);
}

void place_net_label(int type)
{
  /* issue 2384: THE LABEL'S SYMBOL IS ASKED FIRST, AND A PLACEMENT THAT PLACED NOTHING TAKES
   * NOTHING IN HAND. The symbol is one of the editor's own (own_symbol_path, xschem.tcl: the
   * library `devices` of the registry where there is one, then the walk of the library path).
   * Found nowhere, the command does nothing at all: no wire, shape, placement or paste under
   * way is ended, nothing is unselected, and the sentence that names the file and the cure has
   * been said. It used to go on: place_symbol() placed nothing and left the selection as it
   * was, and the move started below took THAT selection into the hand as if it were the label
   * (a block selected, Symbol > `Place net wire label`: the block rode the pointer, and Escape
   * deleted it). The same held for every other way place_symbol() places nothing (a symbol
   * view) and for a type that names no label: the move is started only for an instance that
   * was placed. */
  static const char *const own[4] = {
    "own_symbol_path lab_wire.sym {Place net wire label}",
    "own_symbol_path lab_pin.sym {Place net pin label}",
    "own_symbol_path ipin.sym {Place schematic input port}",
    "own_symbol_path opin.sym {Place schematic output port}" };
  char lab[PATH_MAX];
  if(type < 0 || type > 3) return;
  /* a symbol view takes no instance (place_symbol() places none there): nothing is asked,
   * ended or taken in hand, as `xschem add_sch_pin` and `xschem add_wire_label` decline there */
  if(editing_symbol_view()) return;
  /* copied out of the Tcl result before the calls below write theirs */
  my_strncpy(lab, tcleval(own[type]), S(lab));
  if(!lab[0]) {
    /* nothing was placed: the wrapper of the press is told, as every door that did nothing
     * tells it (door_press_declined, xschem.tcl), so that a line typed in the Command window
     * becomes its comment and no live line asks for the label when the log is given again */
    own_symbol_declined("xschem", "net_label");
    return;
  }
  /* phase 2 of doc/claude/suggestions/plan_modal_gesture_exclusion.md (issue 0247) -- see
   * leave_wire_draw_for() in scheduler.c for the rule and why it is not optional. ONE call here
   * covers every route to a net-label placement: Alt+Shift+L (type 0), Ctrl+P (2),
   * Ctrl+Shift+P (3) and the scripted `xschem net_label 0|1|2|3`. All of them arm a cursor
   * placement (START_SYMPIN + a real lab_wire / lab_pin / ipin / opin preview instance riding the
   * pointer); none is a commit form, so there is no coordinate sub-form to exclude here. */
  leave_wire_draw_for("Net label");
  leave_shape_draw_for("Net label");   /* issue 0269 -- phase 3, the SHAPE twin: see leave_shape_draw_for() (callback.c) */
  /* issue 0242 -- see leave_placement_for() (callback.c). The other modal gesture this arm can
   * land on: it ORs START_SYMPIN over a live Add-Wire-Label / Add-Pin preview and shares its
   * STARTMOVE, so the earlier preview instance is left committed in the drawing -- a connected,
   * netlist-visible lab_pin that renames the net under it. Measured as a door on all four types
   * via the scripted `xschem net_label 0|1|2|3` (orphan=1 on each). This arm was NOT in the
   * issue's 17-verb census; the tripwire found it, which is what the tripwire is for. */
  leave_placement_for("Net label");
  /* issue 0265 -- and the third modal gesture this arm can land on: a pending PASTE. The
   * unselect_all(1) inside place_symbol()/place_wire_label() below zeroes ui_state wholesale, so
   * STARTMERGE went away with no delete() and the paste stayed COMMITTED in the drawing. Always
   * after leave_placement_for(): the two share xctx->preview_sel (abort_pending_merge(),
   * callback.c). */
  leave_merge_for("Net label");
  /* issue 2410 -- and a MOVE or a COPY under way: given up first, as at the symbol's doors
   * (the `place_symbol` branch of scheduler.c says why). Measured by the keys of an input
   * pin and of a net label in a move under way: the block stayed where the pointer was,
   * with no undo step. Row N2410-M10 of tests/headless/test_noconn_key_2410.tcl. The
   * sentence names what is taken in hand: a pin (types 2 and 3) or a net label. */
  leave_move_copy_for(type >= 2 ? "Pin" : "Net label");
  if(!place_symbol(-1, lab, xctx->mousex_snap, xctx->mousey_snap, 0, 0, NULL, 4, 1, 1/*to_push_undo*/))
    return; /* nothing was placed: nothing is taken in hand */
  move_objects(START,0,0,0);
  stamp_placement_preview();   /* issue 0241 -- see stamp_placement_preview() in select.c */
  xctx->ui_state |= START_SYMPIN;
}

/* Place one schematic port-pin INSTANCE named <name> at the cursor, SELECTED so it can be
 * dragged as a placement preview -- the schematic analog of create_pin (which places a symbol
 * PINLAYER rect). See doc/claude/specs/schematic_add_pin.md. Direction picks the device symbol:
 *   in -> ipin.sym   out -> opin.sym   inout|other -> iopin.sym
 * The port's net name is its lab= property; "name=p1" lets new_prop_string uniquify the refdes.
 * to_push_undo is 0: the modeless `add_sch_pin -place` driver manages one undo baseline across
 * the per-keystroke re-arms itself. Returns place_symbol()'s result (1 placed, 0 not). */
/* issue 2384: the lookup of the symbol a schematic pin of direction `dir` is an instance of,
 * one of the editor's own (own_symbol_path, xschem.tcl: the registry's library `devices`
 * first, then the walk of the library path; found nowhere, it says the sentence). */
static const char *sch_pin_symbol_ask(const char *dir)
{
  if(!dir || !dir[0]) dir = "inout";
  if(!strcmp(dir, "in"))  return "own_symbol_path ipin.sym {Add Pin}";
  if(!strcmp(dir, "out")) return "own_symbol_path opin.sym {Add Pin}";
  return "own_symbol_path iopin.sym {Add Pin}";
}
/* issue 2384: asked by `xschem add_sch_pin -place` and `xschem add_wire_label -place` BEFORE
 * they end what is under way, let the selection go and push their undo step: 1 where the
 * symbol of the pin (of direction `dir`) or of the wire label is found. 0: it is found
 * nowhere, the sentence has been said, and the command does nothing. */
int sch_pin_symbol_found(const char *dir)
{
  const char *r = tcleval(sch_pin_symbol_ask(dir));
  return r && r[0];
}
int wire_label_symbol_found(void)
{
  const char *r = tcleval("own_symbol_path lab_pin.sym {Add Wire Label}");
  return r && r[0];
}

int place_sch_pin(const char *name, const char *dir, int overbar)
{
  char symbuf[PATH_MAX];
  char *prop = NULL;
  const char *symcmd;
  int r;
  if(!xctx) return 0;
  if(!name) name = "";
  if(!dir || !dir[0]) dir = "inout";
  symcmd = sch_pin_symbol_ask(dir); /* issue 2384 */
  /* copy the resolved path out of the volatile Tcl result BEFORE place_symbol runs its own
   * tclevals (abs_sym_path/is_xschem_file), which would clobber it. */
  my_strncpy(symbuf, tcleval(symcmd), S(symbuf));
  my_mstrcat(_ALLOC_ID_, &prop, "name=p1 lab=", name, NULL);
  /* issue 2389: the form's Overbar tick (overbar_split(), draw.c), written with the name for
   * the reason place_wire_label() below writes vjust here */
  if(overbar) my_strcat(_ALLOC_ID_, &prop, " overbar=true");
  r = place_symbol(-1, symbuf, xctx->mousex_snap, xctx->mousey_snap, 0, 0, prop,
                   4 /* select the new instance */, 1 /* first_call */,
                   0 /* to_push_undo: the -place driver owns the undo baseline */);
  my_free(_ALLOC_ID_, &prop);
  return r;
}

/* Place one Cadence net-label INSTANCE (lab_pin.sym, lab=<name>) at the cursor, SELECTED as a
 * placement preview -- the label twin of place_sch_pin (place_net_label(1) with a pre-filled
 * name). See doc/claude/specs/add_wire_label.md. The net name is the lab= property; "name=l1"
 * lets new_prop_string uniquify the (netlist-irrelevant) refdes. to_push_undo is 0: the modeless
 * `add_wire_label -place` driver owns the single undo baseline across the per-keystroke re-arms.
 * Returns place_symbol()'s result (1 placed, 0 not). */
int place_wire_label(const char *name, int vjust, int overbar)
{
  char symbuf[PATH_MAX];
  char *prop = NULL;
  int r;
  if(!xctx) return 0;
  if(!name) name = "";
  /* copy the resolved path out of the volatile Tcl result BEFORE place_symbol runs its own
   * tclevals (abs_sym_path/is_xschem_file), which would clobber it. */
  my_strncpy(symbuf, tcleval("own_symbol_path lab_pin.sym {Add Wire Label}"), S(symbuf)); /* issue 2384 */
  /* issue 1623: `vjust=1` is the per-instance DISPLAY flag read by sym_text_vstack() (draw.c);
   * lab= itself stays the canonical comma list, never a newline. Written HERE rather than from
   * Tcl after placement because the modeless form re-issues `-place` on every keystroke and
   * this function rebuilds the whole prop each time -- a token applied post-hoc with
   * `xschem setprop instance` would be wiped by the next re-arm (row V20b). */
  my_mstrcat(_ALLOC_ID_, &prop, "name=l1 lab=", name, vjust ? " vjust=1" : "", NULL);
  /* issue 2389: the form's Overbar tick (overbar_split(), draw.c), written here as vjust is */
  if(overbar) my_strcat(_ALLOC_ID_, &prop, " overbar=true");
  r = place_symbol(-1, symbuf, xctx->mousex_snap, xctx->mousey_snap, 0, 0, prop,
                   4 /* select the new instance */, 1 /* first_call */,
                   0 /* to_push_undo: the -place driver owns the undo baseline */);
  my_free(_ALLOC_ID_, &prop);
  return r;
}

/* True when the top-level view currently being edited is a symbol (.sym). Symbol
 * views hold only pins + artwork -- never instances of other symbols -- so instance
 * creation is refused there (see place_symbol). This is deliberately a filename test,
 * NOT netlist_type==CAD_SYMBOL_ATTRS: a freshly loaded EMPTY schematic also carries
 * that netlist_type (load_schematic sets it when instances==0), yet placing the first
 * instance into a blank schematic must be allowed. The ".sym" extension is exactly the
 * signal load_schematic() itself uses to decide symbol-ness. */
int editing_symbol_view(void)
{
  const char *s;
  size_t len;
  if(!xctx) return 0;
  s = xctx->sch[xctx->currsch];
  if(!s) return 0;
  len = strlen(s);
  return (len >= 4 && !strcmp(s + len - 4, ".sym"));
}

/*  draw_sym==4 select element after placing */
/*  draw_sym==2 begin bbox if(first_call), add bbox */
/*  draw_sym==1 begin bbox if(first_call), add bbox, end bbox, draw placed symbols  */
/*  */
/*  first_call: set to 1 on first invocation for a given set of symbols (same prefix) */
/*  set to 0 on next calls, this speeds up searching for unique names in prop string */
/*  returns 1 if symbol successfully placed, 0 otherwise */
/* issue 2284: a pin put on a sheet whose pins all carry one and the same size takes that
 * size: instance n, just given its attributes and its symbol, gets pin_scale=<factor> when it
 * is a pin (ipin, opin, iopin), names no size of its own, and every OTHER pin of the sheet is
 * drawn at one factor that is not the stock size. A sheet with no other pin, with pins of two
 * sizes or with stock pins leaves the new pin as it is. */
static void new_pin_takes_sheet_size(int n)
{
  int i, pins = 0;
  double s = 1.0, f;
  const char *type;
  char val[40];
  if(xctx->inst[n].ptr < 0) return;
  type = xctx->sym[xctx->inst[n].ptr].type;
  if(!type || !IS_PIN(type)) return;
  /* the pin names a size of its own: asked of the attribute (the token reader), not of the
   * word standing somewhere in the text (a pin called my_pin_scale has none) */
  get_tok_value(xctx->inst[n].prop_ptr, "pin_scale", 0);
  if(xctx->tok_size) return;
  for(i = 0; i < xctx->instances; ++i) {
    if(i == n || xctx->inst[i].ptr < 0) continue;
    type = xctx->sym[xctx->inst[i].ptr].type;
    if(!type || !IS_PIN(type)) continue;
    f = inst_pin_scale(i);
    if(pins && f != s) return;
    s = f;
    pins++;
  }
  if(!pins || s == 1.0) return;
  my_snprintf(val, S(val), "%.6g", s);
  /* at the end, one space before it: where `xschem pins_size` writes it and cuts it off */
  my_mstrcat(_ALLOC_ID_, &xctx->inst[n].prop_ptr,
    (xctx->inst[n].prop_ptr && xctx->inst[n].prop_ptr[0]) ? " pin_scale=" : "pin_scale=", val, NULL);
}

int place_symbol(int pos, const char *symbol_name, double x, double y, short rot, short flip,
                   const char *inst_props, int draw_sym, int first_call, int to_push_undo)
/*  if symbol_name is a valid string load specified cell and */
/*  use the given params, otherwise query user */
{
 int i,j,n;
 char name[PATH_MAX];
 char name1[PATH_MAX];
 char tclev = 0;

 /* Render instance creation impotent in a symbol view, from EVERY route: the Cadence
  * `i` form, native `I`, the Insert-symbol dialog, menus, the Library Manager, and the
  * `xschem instance` / `xschem place_symbol` commands all funnel through here, so this
  * single guard covers them all regardless of what they are bound to. Refuse before the
  * file dialog / undo push so nothing is created and no undo slot is spent. The friendly
  * modal lives at the ciform chokepoint; here we just do nothing. */
 if(editing_symbol_view()) return 0;

 if(symbol_name==NULL) {
   tcleval("load_file_dialog {Choose symbol} *.\\{sym,tcl\\} INITIALINSTDIR");
   my_strncpy(name1, tclresult(), S(name1));
 } else {
   my_strncpy(name1, abs_sym_path(trim_chars(symbol_name, " \t\n"), ""), S(name1));
 }
 if(!name1[0]) return 0;
 dbg(1, "place_symbol(): 1: name1=%s first_call=%d\n",name1, first_call);
 /* remove tcleval( given in file selector, if any ... */
 if(strstr(name1, "tcleval(")) {
   tclev = 1;
   my_snprintf(name1, S(name1), "%s", str_replace(name1, "tcleval(", "", 0, -1));
 }
 dbg(1, "place_symbol(): 2: name1=%s\n",name1);

 tcl_call("is_xschem_file", name1, NULL, NULL);
 if(!strcmp(tclresult(), "GENERATOR")) {
   size_t len = strlen(name1);
   if( name1[len - 1] != ')') my_snprintf(name, S(name), "%s()", name1);
   else my_strncpy(name, name1, S(name));
 } else {
   my_strncpy(name, name1, S(name));
 }
 my_strncpy(name1, rel_sym_path(name), S(name1));
 /* ... and re-add tcleval( around relative path symbol name */
 if(tclev) {
   my_snprintf(name, S(name), "tcleval(%s", name1);
 } else {
   my_strncpy(name, name1, S(name));
 }
 if(!name[0]) return 0;
 /* issue 0125 residual: resolve the symbol BEFORE push_undo (match_symbol is
  * idempotent and never returns -1, token.c) so the scope-ammeter refusal below
  * can bail without burning an undo slot. Snapshot-ordering delta is harmless:
  * the undo slot may now contain one extra unreferenced symbol def. */
 i = match_symbol(name);
 /* Pre-flight twin of the in-body scope-ammeter bail (below, at the
  * rects[PINLAYER]==0 arm): a type=scope symbol with no pins needs exactly one
  * selected ELEMENT to link to; refuse BEFORE push_undo and before any mutation.
  * lastsel/sel_array are read raw, in deliberate parity with the in-body check.
  * The in-body bail stays as a backstop for the exotic translate()-swapped-symbol
  * path (that path still burns a slot - documented residual in issue 0125). */
 if(xctx->sym[i].type && !strcmp(xctx->sym[i].type, "scope")
    && xctx->sym[i].rects[PINLAYER] == 0
    && !(xctx->lastsel == 1 && xctx->sel_array[0].type == ELEMENT)) {
   const char msg[]="scope_ammeter is being inserted but no selected ammeter device/vsource to link to\n";
   dbg(0, "%s", msg);
   if(has_x) tclvareval("alert_ {", msg, "} {} 1", NULL);
   return 0;
 }
 if(first_call && to_push_undo) {
   undo_gesture_note(GEST_UNDO_PLACE); /* issue 1977: a placement given up takes this step back */
   xctx->push_undo();
 }
 /* issue 1956: the instance made below is the placement's; nothing else is. Issue 2262: only
  * a symbol that is selected when it is placed (draw_sym & 4) is taken in hand; a script's
  * `xschem instance ...` is not */
 if(draw_sym & 4) placement_creates(); else placement_creates_placed();

 if(i!=-1)
 {
  if(first_call) hash_names(-1, XINSERT);
  check_inst_storage();
  /* issue 1719: a position below -1 appends too, like one past the count always did; it used
   * to run the shift below from slot 0 downwards and write before the array. No caller passes
   * anything but -1 today (row S6 of tests/headless/test_obj_pos_bounds_1719.tcl drives it). */
  if(pos < 0 || pos > xctx->instances) n=xctx->instances;
  else
  {
   xctx->prep_hash_inst = 0; /* instances moved so need to rebuild hash */
   for(j=xctx->instances;j>pos;j--)
   {
    xctx->inst[j]=xctx->inst[j-1];
   }
   n=pos;
  }
  /*  03-02-2000 */
  dbg(1, "place_symbol(): checked inst_ptr storage, sym number i=%d\n", i);
  xctx->inst[n].ptr = i;
  xctx->inst[n].name=NULL;
  xctx->inst[n].lab=NULL;
  dbg(1, "place_symbol(): entering my_strdup: name=%s\n",name);  /*  03-02-2000 */
  my_strdup2(_ALLOC_ID_, &xctx->inst[n].name ,name);
  dbg(1, "place_symbol(): done my_strdup: name=%s\n",name);  /*  03-02-2000 */
  /*  xctx->inst[n].x0=symbol_name ? x : xctx->mousex_snap; */
  /*  xctx->inst[n].y0=symbol_name ? y : xctx->mousey_snap; */
  xctx->inst[n].x0= x ; /*  20070228 x and y given in callback */
  xctx->inst[n].y0= y ;
  xctx->inst[n].rot=symbol_name ? rot : 0;
  xctx->inst[n].flip=symbol_name ? flip : 0;

  xctx->inst[n].flags=0;
  xctx->inst[n].color=-10000; /* small negative values used for simulation */
  xctx->inst[n].sel=0;
  xctx->inst[n].node=NULL;
  xctx->inst[n].prop_ptr=NULL;
  xctx->inst[n].instname=NULL;
  xctx->inst[n].pin_sel=NULL;       /* transient pin selection: a reused slot (after
                                     * inst_delete_compact) may carry a stale/aliased
                                     * pin_sel pointer; clear it (pin_selection.md) */
  xctx->inst[n].pin_sel_size=0;
  dbg(1, "place_symbol() :all inst_ptr members set\n");  /*  03-02-2000 */
  if(inst_props) {
    new_prop_string(n, inst_props, tclgetboolvar("disable_unique_names")); /*  20171214 first_call */
  }
  else {
    set_inst_prop(n); /* no props, get from sym template, also calls new_prop_string() */
  }
  dbg(1, "place_symbol(): done set_inst_prop()\n");  /*  03-02-2000 */


  inst_register(n);/* translate expects the correct balue of xctx->instances */
  /* After having assigned prop_ptr to new instance translate symbol reference
   * to resolve @params  --> res.tcl(@value\) --> res.tcl(100) */
  my_strncpy(name, translate(n, name), S(name));
  /* parameters like res.tcl(@value\) have been resolved, so reload symbol removing previous */
  if(strcmp(name, name1)) {
    remove_symbol(i);
    i = match_symbol(name);
  }
  xctx->inst[n].ptr = i;
  new_pin_takes_sheet_size(n); /* issue 2284 */
  set_inst_flags(&xctx->inst[n]);
  hash_names(n, XINSERT);
  if(first_call && (draw_sym & 3) ) bbox(START, 0.0 , 0.0 , 0.0 , 0.0);
  /* force these vars to 0 to trigger a prepare_netlist_structs(0) needed by symbol_bbox->translate
   * to translate @#n:net_name texts */
  xctx->prep_net_structs=0;
  xctx->prep_hi_structs=0;
  symbol_bbox(n, &xctx->inst[n].x1, &xctx->inst[n].y1,
                    &xctx->inst[n].x2, &xctx->inst[n].y2);
  if(xctx->prep_hash_inst) hash_inst(XINSERT, n); /* no need to rehash, add item */
  /* xctx->prep_hash_inst=0; */

  /* embed a (locked) graph object floater inside the symbol */
  if(xctx->sym[i].type && !strcmp(xctx->sym[i].type, "scope")) {
    char *prop = NULL;

    my_strdup(_ALLOC_ID_, &xctx->inst[n].prop_ptr,
          subst_token(xctx->inst[n].prop_ptr, "attach", xctx->inst[n].instname));
    /* instname is "" (never NULL -- set_inst_flags() fills it via my_strdup2 +
     * get_tok_value) when the scope symbol's template carries no name= token. An
     * unquoted empty value here would make the floater's `name` swallow the whole
     * "flags=graph,unlocked" line below, so the rect would not be a graph at all.
     * Issue 0183. */
    my_mstrcat_tok(_ALLOC_ID_, &prop, "name", xctx->inst[n].instname, "\n");
    my_mstrcat(_ALLOC_ID_, &prop, "flags=graph,unlocked\n", NULL);
    my_mstrcat(_ALLOC_ID_, &prop, "lock=1\n", NULL);
    my_mstrcat(_ALLOC_ID_, &prop, "color=8\n", NULL);
    if(xctx->sym[i].rects[PINLAYER] == 0) {
      if(xctx->lastsel == 1 && xctx->sel_array[0].type==ELEMENT) {
        my_mstrcat(_ALLOC_ID_, &prop, "node=\"tcleval([xschem get_fqdevice [xschem translate ",
                                       xctx->inst[n].instname, " @device]])\"\n", NULL);
        my_strdup(_ALLOC_ID_, &xctx->inst[n].prop_ptr,
            subst_token(xctx->inst[n].prop_ptr, "device", xctx->inst[xctx->sel_array[0].n].instname));
      } else {
        const char msg[]="scope_ammeter is being inserted but no selected ammeter device/vsource to link to\n";
        dbg(0, "%s", msg);
        if(has_x) tclvareval("alert_ {", msg, "} {} 1", NULL);
        #if 1
        if(xctx->inst[n].instname) my_free(_ALLOC_ID_, &xctx->inst[n].instname);
        if(xctx->inst[n].name) my_free(_ALLOC_ID_, &xctx->inst[n].name);
        if(xctx->inst[n].prop_ptr) my_free(_ALLOC_ID_, &xctx->inst[n].prop_ptr);
        if(xctx->inst[n].lab) my_free(_ALLOC_ID_, &xctx->inst[n].lab);
        if(prop) my_free(_ALLOC_ID_, &prop);
        xctx->instances--;
        /* issue 0125 residual: balance the bbox(START) opened at 2567 for this
         * first_call; bailing with bbox_set==1 poisons the NEXT placement
         * (reentrant-bbox error + real alert_ modal from select.c bbox()).
         * Gate mirrors the START gate exactly so a batch-owned bbox (first_call==0)
         * is never closed from here. */
        if(first_call && (draw_sym & 3)) bbox(END, 0.0, 0.0, 0.0, 0.0);
        return 0;
        #endif
      }
    } else if(xctx->sym[i].rects[PINLAYER] == 1) {
      my_mstrcat(_ALLOC_ID_, &prop,
        "node=\"tcleval(",
        "[xschem translate ", xctx->inst[n].instname, " @#0:net_name]",
        ")\"\n", NULL);
    } else {
      my_mstrcat(_ALLOC_ID_, &prop,
        "node=\"tcleval(",
        "[xschem translate ", xctx->inst[n].instname, " @#0:net_name] ",
        "[xschem translate ", xctx->inst[n].instname, " @#1:net_name] -",
        ")\"\n", NULL);
    }
    storeobject(-1, x + 20, y-125, x + 130 , y - 25, xRECT, 2, SELECTED, prop);
    my_free(_ALLOC_ID_, &prop);
  }

  if(draw_sym & 3) {
    bbox(ADD, xctx->inst[n].x1, xctx->inst[n].y1, xctx->inst[n].x2, xctx->inst[n].y2);
  }
  if(draw_sym&1) {
    bbox(SET , 0.0 , 0.0 , 0.0 , 0.0);
    draw();
    bbox(END , 0.0 , 0.0 , 0.0 , 0.0);
  }
  /*   hilight new element 24122002 */

  if(draw_sym & 4 ) {
    start_let_go_note(); /* issue 2303: a symbol taken in hand lets the selection go (save.c) */
    unselect_all(1);
    select_element(n, SELECTED,0, 1);
    drawtemparc(xctx->gc[SELLAYER], END, 0.0, 0.0, 0.0, 0.0, 0.0);
    drawtemprect(xctx->gc[SELLAYER], END, 0.0, 0.0, 0.0, 0.0);
    drawtempline(xctx->gc[SELLAYER], END, 0.0, 0.0, 0.0, 0.0);
    xctx->need_reb_sel_arr = 1;
    rebuild_selected_array(); /* sets  xctx->ui_state |= SELECTION; */
  }

 }
 return 1;
}

/* ISSUE 0258 -- the already-open arm of symbol_in_new_window() below.
 *
 * check_loaded() answers TWO things: "is it open" and "WHERE". symbol_in_new_window() asked for
 * both (it passes win_path) and consumed only the boolean, so the request died there: no window
 * opened, no window switched, nothing said. Measured 2026-08-10 with the .sym already open in
 * .x1.drw and its instance selected -- `xschem check_loaded <sym>` returned ".x1.drw", the exact
 * value this function had in hand, while `xschem symbol_in_new_window` returned empty, left
 * current_win_path on the parent and wrote nothing to the status bar. One level down,
 * `xschem new_schematic create {} <sym> 1` both SAYS "already open: .x1.drw" and SWITCHES there.
 * So the pre-check was deleting the message AND the navigation the user asked for.
 *
 * Ratified rule R1, "whatever you just pressed is what you meant": the user asked to see that
 * symbol, and the window already holding it is the honest fulfilment. new_schematic("switch") is
 * used rather than switch_tab/switch_window directly because it is the one entry that routes a
 * real detached window and a pure tab correctly (xinit.c). The switch is VERIFIED by re-reading
 * current_win_path: switch_tab()/switch_window() both bail on a nonzero semaphore and on a
 * destroyed widget, and a refusal that reported 2 would be a fresh false success of the 0366 class.
 *
 * new_process (Alt+Shift+I) keeps its guard but now refuses OUT LOUD:
 * letting it through would give one .sym two editable views in two processes with no shared modify
 * flag -- a real save-over-each-other path -- so the smallest, least surprising answer is to say
 * why rather than to do nothing.
 *
 * Return: 0 nothing done, 2 switched, 3 refused (new_process). Never 1 -- the caller owns "opened".
 */
static int symbol_already_open(const char *filename, const char *win_path, int new_process)
{
  char msg[PATH_MAX + 160];
  if(new_process) {
    my_snprintf(msg, S(msg),
      "Edit symbol in new process: %s is already open in this process (%s) -- not opening a second copy",
      filename, win_path);
    statusmsg_hold(msg, 1);
    return 3;
  }
  if(!strcmp(win_path, xctx->current_win_path)) {
    my_snprintf(msg, S(msg), "Edit symbol: %s is already open in this window", filename);
    statusmsg_hold(msg, 1);
    return 0;
  }
  new_schematic("switch", win_path, "", 1);
  if(strcmp(xctx->current_win_path, win_path)) {
    /* the switch was refused (semaphore held, or the widget is gone). Say so instead of
     * reporting a navigation that did not happen. */
    my_snprintf(msg, S(msg), "Edit symbol: %s is open in %s but that window cannot be raised now",
                filename, win_path);
    statusmsg_hold(msg, 1);
    return 0;
  }
  /* windowed mode's switch_window() retitles and re-points xctx but never raises the toplevel, so
   * the window the user was just sent to can stay buried behind the one they are looking at.
   * catch-guarded: a tab's toplevel is the main window (a harmless raise) and headless has no Tk. */
  if(has_x) {
    tclvareval("catch {raise [winfo toplevel ", win_path, "]}", NULL);
    tclvareval("catch {focus -force ", win_path, "}", NULL);
  }
  my_snprintf(msg, S(msg), "Edit symbol: %s is already open -- switched to %s", filename, win_path);
  statusmsg_hold(msg, 1);
  return 2;
}

/* Returns what happened, for the `xschem symbol_in_new_window` result (issue 0258; the return
 * shape is 0251's): 0 nothing done, 1 opened, 2 switched to the window that already holds it,
 * 3 refused and said why. The two key entries (callback.c Alt+i / Alt+Shift+I) discard it. */
int symbol_in_new_window(int new_process)
{
  char filename[PATH_MAX];
  char win_path[WINDOW_PATH_SIZE];
  rebuild_selected_array();

  if(xctx->lastsel !=1 || xctx->sel_array[0].type!=ELEMENT) {
    if(tclgetboolvar("search_schematic")) {
      my_strncpy(filename, abs_sym_path(xctx->current_name, ".sym"), S(filename));
    } else {
      my_strncpy(filename, add_ext(xctx->sch[xctx->currsch], ".sym"), S(filename));
    }
    if(new_process) new_xschem_process(filename, 1);
    else {
      /* issue 2000: said; nothing was opened. A tab that shows the symbol needs no place:
       * that road (the question, the way to the tab, the answer 1) is as it was */
      if(!check_loaded(filename, win_path) && no_place_left(1)) return 3;
      new_schematic("create", NULL, filename, 1);
    }
    return 1;
  }
  else {
    my_strncpy(filename, abs_sym_path(tcl_hook2(xctx->inst[xctx->sel_array[0].n].name), ""), S(filename));
    if(!check_loaded(filename, win_path)) {
      if(new_process) new_xschem_process(filename, 1);
      else {
        if(no_place_left(1)) return 3; /* issue 2000: said; nothing was opened */
        new_schematic("create", NULL, filename, 1);
      }
      return 1;
    }
    return symbol_already_open(filename, win_path, new_process);
  }
}

int copy_hierarchy_data(const char *from_win_path, const char *to_win_path)
{
  int n;
  Xschem_ctx **save_xctx;
  Xschem_ctx *from, *to;
  char **sch;
  char **sch_path;
  int *sch_path_hash;
  int *sch_inst_number;
  int *previous_instance;
  Zoom *zoom_array;
  Lcc *hier_attr;
  int i, j;
  Str_hashentry **fromnext;
  Str_hashentry **tonext;


  if(!get_window_count()) { return 0; }
  save_xctx = get_save_xctx();
  n = get_tab_or_window_number(from_win_path);
  if(n >= 0) {
    from = save_xctx[n];
  } else return 0;
  n = get_tab_or_window_number(to_win_path);
  if(n >= 0) {
    to = save_xctx[n];
  } else return 0;
  sch = from->sch;
  sch_path = from->sch_path;
  sch_path_hash = from->sch_path_hash;
  sch_inst_number = from->sch_inst_number;
  previous_instance = from->previous_instance;
  zoom_array = from->zoom_array;
  hier_attr = from->hier_attr;
  to->currsch = from->currsch;
  for(i = 0; i <= from->currsch; i++) {
    my_strdup2(_ALLOC_ID_, &to->sch[i], sch[i]);
    my_strdup2(_ALLOC_ID_, &to->sch_path[i], sch_path[i]);
    to->sch_path_hash[i] = sch_path_hash[i];
    to->sch_inst_number[i] = sch_inst_number[i];
    to->previous_instance[i] = previous_instance[i];
    /* issue 1715: the per-level record of which ancestors left their unsaved edits in a ~ this
     * session wrote travels with the hierarchy, so the new window's go_back restores them too */
    to->sch_backup_mine[i] = from->sch_backup_mine[i];
    /* issue 2077: a level above that is copied from the window the door was pressed in holds
     * nothing of the new window's own */
    to->sch_backup_from_tab[i] = (i < from->currsch && from->sch_backup_mine[i]) ? 1 : 0;
    level_backup_copy_to(to, from, i); /* issue 1999: and what each of those files is */
    /* issue 2096: and what each level above was told of another tab's save. Not the sheet on
     * screen: the new window has read it from the cell, or takes it from the autosave file
     * (load_backup_as_1(), save.c, which asks the tab that holds it) */
    if(i < from->currsch) {
      to->sch_saved_elsewhere[i] = from->sch_saved_elsewhere[i];
      to->sch_told_size[i] = from->sch_told_size[i]; /* issue 2453 */
      memcpy(to->sch_told_sum[i], from->sch_told_sum[i], sizeof(to->sch_told_sum[i]));
    }
    to->sch_readonly[i] = from->sch_readonly[i]; /* issue 1905: and how each level above was open */
    to->zoom_array[i].x = zoom_array[i].x;
    to->zoom_array[i].y = zoom_array[i].y;
    to->zoom_array[i].zoom = zoom_array[i].zoom;
    to->hier_attr[i].x0 = hier_attr[i].x0;
    to->hier_attr[i].y0 = hier_attr[i].y0;
    to->hier_attr[i].rot = hier_attr[i].rot;
    to->hier_attr[i].flip = hier_attr[i].flip;
    to->hier_attr[i].fd = NULL; /* Never used outside load_sym_def() */
    my_strdup2(_ALLOC_ID_, &to->hier_attr[i].prop_ptr, hier_attr[i].prop_ptr);
    my_strdup2(_ALLOC_ID_, &to->hier_attr[i].templ, hier_attr[i].templ);
    my_strdup2(_ALLOC_ID_, &to->hier_attr[i].symname, hier_attr[i].symname);
    my_strdup2(_ALLOC_ID_, &to->hier_attr[i].sym_extra, hier_attr[i].sym_extra);
    to->hier_attr[i].auto_spec = hier_attr[i].auto_spec;   /* issue 1201 */
    if(to->portmap[i].table) str_hash_free(&to->portmap[i]);
    str_hash_init(&to->portmap[i], HASHSIZE);
    for(j = 0; j < HASHSIZE; j++) {
      if(!from->portmap[i].table || !from->portmap[i].table[j]) continue;
      fromnext = &(from->portmap[i].table[j]);
      tonext =  &(to->portmap[i].table[j]);
      while(*fromnext) {
        Str_hashentry *e;
        e = my_calloc(_ALLOC_ID_, 1, sizeof(Str_hashentry));
        e->hash = (*fromnext)->hash;
        my_strdup2(_ALLOC_ID_, &e->token, (*fromnext)->token);
        my_strdup2(_ALLOC_ID_, &e->value, (*fromnext)->value);
        *tonext = e;
        fromnext = &( (*fromnext)->next );
        tonext = &( (*tonext)->next );
      }
    }
  }
  return 1;
}

/*  20111007 duplicate current schematic if no inst selected */
/* if force set to 1 force opening another new schematic even if already open */
/* win: when set, force a real top-level window (create_window) instead of letting
 * the global tabbed_interface decide tab-vs-window (doc/claude/specs/multi_window_detach.md).
 * Used by the cadence "open instance schematic read-only in a new window" flow. */
int schematic_in_new_window(int new_process, int dr, int force, int win)
{
  const char *create_verb = win ? "create_window" : "create";
  char filename[PATH_MAX];
  char win_path[WINDOW_PATH_SIZE];
  rebuild_selected_array();
  if(xctx->lastsel == 0) {
    if(new_process) new_xschem_process(xctx->sch[xctx->currsch], 0);
    else {
      int gf = xctx->graph_flags;
      double c1 = xctx->graph_cursor1_x;
      double c2 = xctx->graph_cursor2_x;
      /* issue 2000: with every place taken a forced open makes nothing: said, and answered 0
       * (it answered 1 before, with nothing opened). Not forced, the sheet is shown already
       * (by this window): the question about it comes first, as before. The count comes after
       * the look at the selection: a selection this opens nothing for answers as it did. */
      if(force && no_place_left(1)) return 0;
      new_schematic(create_verb, force ? "noalert" : "", xctx->sch[xctx->currsch], dr);

      /* propagte raw cursor info to new window */
      xctx->graph_flags = gf;
      xctx->graph_cursor1_x = c1;
      xctx->graph_cursor2_x = c2;
      dbg(1, "path=%s\n", xctx->current_win_path);
    }
    return 1;
  }
  else if(xctx->lastsel > 1) {
    return 0;
  }
  else { /* xctx->lastsel == 1 */
    if(xctx->inst[xctx->sel_array[0].n].ptr < 0 ) return 0;
    if(!(xctx->inst[xctx->sel_array[0].n].ptr+ xctx->sym)->type) return 0;
    if(xctx->sel_array[0].type != ELEMENT) return 0;
    if(                   /*  do not descend if not subcircuit */
       strcmp(
          (xctx->inst[xctx->sel_array[0].n].ptr+ xctx->sym)->type,
           "subcircuit"
       ) &&
       strcmp(
          (xctx->inst[xctx->sel_array[0].n].ptr+ xctx->sym)->type,
           "primitive"
       )
    ) return 0;
    get_sch_from_sym(filename, xctx->inst[xctx->sel_array[0].n].ptr+ xctx->sym, xctx->sel_array[0].n, 0);
    if(force || !check_loaded(filename, win_path)) {
      if(new_process) new_xschem_process(filename, 0);
      else {
        if(no_place_left(1)) return 0; /* issue 2000: said; nothing was opened */
        new_schematic(create_verb, "noalert", filename, dr);
      }
    }
  }
  return 1;
}

void launcher(void)
{
  const char *url;
  char program[PATH_MAX];
  char *command = NULL;
  int n, c;
  char *prop_ptr=NULL;
  rebuild_selected_array();
  tcleval("update");
  if(xctx->lastsel ==1)
  {
    size_t tclcommand_found;
    double mx, my;
    /* the place the click that selected the launcher looked at: action_pos() (issue 2162).
     * The deselect at the end looks there again; at the raw pointer, with a crosshair on the
     * launcher and the arrow beside it, the launcher stayed selected after its command ran. */
    action_pos(&mx, &my);
    n=xctx->sel_array[0].n;
    c=xctx->sel_array[0].col;
    if     (xctx->sel_array[0].type==ELEMENT) prop_ptr = xctx->inst[n].prop_ptr;
    else if(xctx->sel_array[0].type==xRECT)   prop_ptr = xctx->rect[c][n].prop_ptr;
    else if(xctx->sel_array[0].type==POLYGON) prop_ptr = xctx->poly[c][n].prop_ptr;
    else if(xctx->sel_array[0].type==ARC)     prop_ptr = xctx->arc[c][n].prop_ptr;
    else if(xctx->sel_array[0].type==LINE)    prop_ptr = xctx->line[c][n].prop_ptr;
    else if(xctx->sel_array[0].type==WIRE)    prop_ptr = xctx->wire[n].prop_ptr;
    else if(xctx->sel_array[0].type==xTEXT)   prop_ptr = xctx->text[n].prop_ptr;
    my_strdup2(_ALLOC_ID_, &command, get_tok_value(prop_ptr, "tclcommand", 0));
    tclcommand_found = xctx->tok_size;
    if(!tclcommand_found && xctx->sel_array[0].type==ELEMENT) {
      xSymbol *sym = xctx->inst[n].ptr + xctx->sym;
      my_strdup2(_ALLOC_ID_, &command, get_tok_value(sym->prop_ptr, "tclcommand", 0));
    }
    if(strchr(command, '@')) {
      my_strdup2(_ALLOC_ID_, &command, translate3(command, 1, prop_ptr, NULL, NULL, NULL));
      if(xctx->sel_array[0].type==ELEMENT) {
        xSymbol *sym = xctx->inst[n].ptr + xctx->sym;
        if(strchr(command, '@')) {
          my_strdup2(_ALLOC_ID_, &command, translate3(command, 1, sym->prop_ptr, NULL, NULL, NULL));
        }
      }
    }
    my_strncpy(program, get_tok_value(prop_ptr,"program",0), S(program)); /* handle backslashes */
    url = get_tok_value(prop_ptr,"url",0); /* handle backslashes */
    dbg(1, "launcher(): url=%s\n", url);
    if(url[0] || (program[0])) { /* open url with appropriate program */
      tcl_call("launcher", url, program, NULL);
    } else if(command && command[0]){
      dbg(1, "launcher(): command=%s\n", command);
      if(Tcl_GlobalEval(interp, command) != TCL_OK) {
        char errmsg[PATH_MAX + 100];
        my_strncpy(errmsg, tclresult(), S(errmsg)); /* tclsetvar() would invalidate it */
        dbg(0, "%s\n", errmsg);
        if(has_x) tcl_call("alert_", errmsg, NULL, "{}");
        Tcl_ResetResult(interp);
      }
    } else { /* no action defined --> warning */
      const char *msg = "No action on launcher is defined (url or tclcommand)";
      dbg(0, "%s\n", msg);
      /* if(has_x) tclvareval("alert_ {", msg, "} {}", NULL); */ /* commented, annoying */
    }
    my_free(_ALLOC_ID_, &command);
    tcleval("after 300");
    select_object(mx,my,0, 0, NULL);
  }
}


/* get symbol reference of instance 'inst', looking into
 * instance 'schematic' attribute (and appending '.sym') if set
 * or get it from inst[inst].name.
 * perform tcl substitution of the result and
 * return the last 'ndir' directory components of symbol reference. */
const char *get_sym_name(int inst, int ndir, int ext, int abs_path)
{
  const char *sym;
  char *sch = NULL;
  size_t schematic_token_found = 0;

  /* instance based symbol selection */
  /* resolve schematic=generator.tcl( @n ) where n=11 is defined in instance attrs */
  my_strdup2(_ALLOC_ID_, &sch, get_tok_value(xctx->inst[inst].prop_ptr,"schematic", 6));
  schematic_token_found = xctx->tok_size;
  /* ISSUE 1201. The SECOND of the two places that decide which cell body a copy
   * belongs to -- this one writes the name onto the call line, the one in
   * get_additional_symbols() writes the body. Both ask auto_spec_name(), so the
   * call line and the .subckt line can never drift apart about what the copy is
   * called. Outside a SPICE netlist run this is always NULL and nothing here
   * changes. */
  if(!schematic_token_found) {
    const char *auto_sch = auto_spec_name(inst);
    if(auto_sch && auto_sch[0]) {
      my_strdup2(_ALLOC_ID_, &sch, auto_sch);
      schematic_token_found = strlen(auto_sch);
    }
  }
  if(sch && sch[0])
    my_strdup2(_ALLOC_ID_, &sch, translate3(sch, 1, xctx->inst[inst].prop_ptr, NULL, NULL, NULL));
  if(sch && sch[0])
    my_strdup2(_ALLOC_ID_, &sch, tcl_hook2(
       str_replace(sch, "@symname", get_cell(xctx->inst[inst].name, 0), '\\', -1)));

  /*
   * sch = tcl_hook2(str_replace(get_tok_value(xctx->inst[inst].prop_ptr,"schematic", 6), "@symname",
   *      get_cell(xctx->inst[inst].name, 0), '\\', -1));
   */

  dbg(1, "get_sym_name(): sch=%s\n", sch);
  if(schematic_token_found) { /* token exists */
    if(abs_path)
      sym = abs_sym_path(sch, ".sym");
    else
      sym = add_ext(rel_sym_path(sch), ".sym");
  }
  else {
    if(abs_path)
      sym = abs_sym_path(tcl_hook2(xctx->inst[inst].name), "");
    else
      sym = tcl_hook2(xctx->inst[inst].name);
  }

  my_free(_ALLOC_ID_, &sch);
  if(ext) return get_cell_w_ext(sym, ndir);
  else return get_cell(sym, ndir);
}

void copy_symbol(xSymbol *dest_sym, xSymbol *src_sym)
{
  int c, j;

  dest_sym->minx = src_sym->minx;
  dest_sym->maxx = src_sym->maxx;
  dest_sym->miny = src_sym->miny;
  dest_sym->maxy = src_sym->maxy;
  dest_sym->flags = src_sym->flags;
  dest_sym->texts = src_sym->texts;
  dest_sym->file_path = NULL; /* issue 2151: a copy is of the file its original was read from */
  my_strdup(_ALLOC_ID_, &dest_sym->file_path, src_sym->file_path);
  dest_sym->file_st = src_sym->file_st;
  dest_sym->file_nsec = src_sym->file_nsec;
  sym_deps_copy(dest_sym, src_sym); /* issue 2176: and of the other files it was made from */

  dest_sym->name = NULL;
  dest_sym->base_name = NULL; /* this is not allocated and points to the base symbol */
  dest_sym->prop_ptr = NULL;
  dest_sym->type = NULL;
  dest_sym->templ = NULL;
  dest_sym->parent_prop_ptr = NULL;
  my_strdup2(_ALLOC_ID_, &dest_sym->name, src_sym->name);
  my_strdup2(_ALLOC_ID_, &dest_sym->type, src_sym->type);
  my_strdup2(_ALLOC_ID_, &dest_sym->templ, src_sym->templ);
  my_strdup(_ALLOC_ID_, &dest_sym->parent_prop_ptr, src_sym->parent_prop_ptr);
  my_strdup2(_ALLOC_ID_, &dest_sym->prop_ptr, src_sym->prop_ptr);

  dest_sym->line = my_calloc(_ALLOC_ID_, cadlayers, sizeof(xLine *));
  dest_sym->poly = my_calloc(_ALLOC_ID_, cadlayers, sizeof(xPoly *));
  dest_sym->arc = my_calloc(_ALLOC_ID_, cadlayers, sizeof(xArc *));
  dest_sym->rect = my_calloc(_ALLOC_ID_, cadlayers, sizeof(xRect *));
  dest_sym->lines = my_calloc(_ALLOC_ID_, cadlayers, sizeof(int));
  dest_sym->rects = my_calloc(_ALLOC_ID_, cadlayers, sizeof(int));
  dest_sym->arcs = my_calloc(_ALLOC_ID_, cadlayers, sizeof(int));
  dest_sym->polygons = my_calloc(_ALLOC_ID_, cadlayers, sizeof(int));

  dest_sym->text = my_calloc(_ALLOC_ID_, src_sym->texts, sizeof(xText));
  memcpy(dest_sym->lines, src_sym->lines, sizeof(dest_sym->lines[0]) * cadlayers);
  memcpy(dest_sym->rects, src_sym->rects, sizeof(dest_sym->rects[0]) * cadlayers);
  memcpy(dest_sym->arcs, src_sym->arcs, sizeof(dest_sym->arcs[0]) * cadlayers);
  memcpy(dest_sym->polygons, src_sym->polygons, sizeof(dest_sym->polygons[0]) * cadlayers);
  for(c = 0;c<cadlayers; ++c) {
    /* symbol lines */
    dest_sym->line[c] = my_calloc(_ALLOC_ID_, src_sym->lines[c], sizeof(xLine));
    for(j = 0; j < src_sym->lines[c]; ++j) {
      dest_sym->line[c][j] = src_sym->line[c][j];
      dest_sym->line[c][j].prop_ptr = NULL;
      my_strdup(_ALLOC_ID_, &dest_sym->line[c][j].prop_ptr, src_sym->line[c][j].prop_ptr);
    }
    /* symbol rects */
    dest_sym->rect[c] = my_calloc(_ALLOC_ID_, src_sym->rects[c], sizeof(xRect));
    for(j = 0; j < src_sym->rects[c]; ++j) {
      dest_sym->rect[c][j] = src_sym->rect[c][j];
      dest_sym->rect[c][j].prop_ptr = NULL;
      dest_sym->rect[c][j].extraptr = NULL;
      my_strdup(_ALLOC_ID_, &dest_sym->rect[c][j].prop_ptr, src_sym->rect[c][j].prop_ptr);
    }
    /* symbol arcs */
    dest_sym->arc[c] = my_calloc(_ALLOC_ID_, src_sym->arcs[c], sizeof(xArc));
    for(j = 0; j < src_sym->arcs[c]; ++j) {
      dest_sym->arc[c][j] = src_sym->arc[c][j];
      dest_sym->arc[c][j].prop_ptr = NULL;
      my_strdup(_ALLOC_ID_, &dest_sym->arc[c][j].prop_ptr, src_sym->arc[c][j].prop_ptr);
    }
    /* symbol polygons */
    dest_sym->poly[c] = my_calloc(_ALLOC_ID_, src_sym->polygons[c], sizeof(xPoly));
    for(j = 0; j < src_sym->polygons[c]; ++j) {
      int points = src_sym->poly[c][j].points;
      dest_sym->poly[c][j] = src_sym->poly[c][j];
      dest_sym->poly[c][j].prop_ptr = NULL;
      dest_sym->poly[c][j].x = my_malloc(_ALLOC_ID_, points * sizeof(double));
      dest_sym->poly[c][j].y = my_malloc(_ALLOC_ID_, points * sizeof(double));
      dest_sym->poly[c][j].selected_point = my_malloc(_ALLOC_ID_, points * sizeof(unsigned short));
      my_strdup(_ALLOC_ID_, &dest_sym->poly[c][j].prop_ptr, src_sym->poly[c][j].prop_ptr);
      memcpy(dest_sym->poly[c][j].x, src_sym->poly[c][j].x, points * sizeof(double));
      memcpy(dest_sym->poly[c][j].y, src_sym->poly[c][j].y, points * sizeof(double));
      memcpy(dest_sym->poly[c][j].selected_point, src_sym->poly[c][j].selected_point,
           points * sizeof(unsigned short));
    }
  }
  /* symbol texts */
  for(j = 0; j < src_sym->texts; ++j) {
    dest_sym->text[j] = src_sym->text[j];
    dest_sym->text[j].prop_ptr = NULL;
    dest_sym->text[j].txt_ptr = NULL;
    dest_sym->text[j].font = NULL;
    dest_sym->text[j].floater_instname = NULL;
    dest_sym->text[j].floater_ptr = NULL;
    my_strdup2(_ALLOC_ID_, &dest_sym->text[j].prop_ptr, src_sym->text[j].prop_ptr);
    my_strdup2(_ALLOC_ID_, &dest_sym->text[j].floater_ptr, src_sym->text[j].floater_ptr);
    dbg(1, "copy_symbol1(): allocating sym %d text %d\n", dest_sym - xctx->sym, j);
    my_strdup2(_ALLOC_ID_, &dest_sym->text[j].txt_ptr, src_sym->text[j].txt_ptr);
    my_strdup2(_ALLOC_ID_, &dest_sym->text[j].font, src_sym->text[j].font);
    my_strdup2(_ALLOC_ID_, &dest_sym->text[j].floater_instname, src_sym->text[j].floater_instname);
  }
}

void toggle_ignore(void)
{
  int i, n, first = 1;
  char *attr;
  int flag = 0; /* 1: spice_ignore=true, 2: spice_ignore=short */
  const char *ignore_str;
  if(xctx->netlist_type == CAD_VERILOG_NETLIST) attr="verilog_ignore";
  else if(xctx->netlist_type == CAD_VHDL_NETLIST) attr="vhdl_ignore";
  else if(xctx->netlist_type == CAD_TEDAX_NETLIST) attr="tedax_ignore";
  else if(xctx->netlist_type == CAD_SPECTRE_NETLIST) attr="spectre_ignore";
  else if(xctx->netlist_type == CAD_SPICE_NETLIST) attr="spice_ignore";
  else attr = NULL;
  if(attr) {
    rebuild_selected_array();
    for(n=0; n < xctx->lastsel; ++n) {
      if(xctx->sel_array[n].type == ELEMENT) {
        i = xctx->sel_array[n].n;
        if(first) {
          xctx->push_undo();
          first = 0;
        }
        flag = 0;
        ignore_str = get_tok_value(xctx->inst[i].prop_ptr, attr, 0);
        if(!strcmp(ignore_str, "short")) flag = 2;
        else if(!strboolcmp(ignore_str, "true")) flag = 1;

        if(flag == 0) flag = 1;
        else if(flag == 1) flag = 2;
        else flag = 0;

        if(flag == 1) {
          my_strdup(_ALLOC_ID_, &xctx->inst[i].prop_ptr, subst_token(xctx->inst[i].prop_ptr, attr, "true"));
        } else if(flag == 2) {
          my_strdup(_ALLOC_ID_, &xctx->inst[i].prop_ptr, subst_token(xctx->inst[i].prop_ptr, attr, "short"));
        } else {
          my_strdup(_ALLOC_ID_, &xctx->inst[i].prop_ptr, subst_token(xctx->inst[i].prop_ptr, attr, NULL));
        }
        set_inst_flags(&xctx->inst[i]);
        set_modify(1);
        xctx->prep_hash_inst=0;
        xctx->prep_net_structs=0;
        xctx->prep_hi_structs=0;
      }

      if(xctx->sel_array[n].type == WIRE) {
        i = xctx->sel_array[n].n;
        if(first) {
          xctx->push_undo();
          first = 0;
        }
        flag = 0;
        ignore_str = get_tok_value(xctx->wire[i].prop_ptr, attr, 0);
        if(!strcmp(ignore_str, "short")) flag = 2;
        else if(!strboolcmp(ignore_str, "true")) flag = 1;

        if(flag == 0) flag = 1;
        else if(flag == 1) flag = 2;
        else flag = 0;

        if(flag == 1) {
          my_strdup(_ALLOC_ID_, &xctx->wire[i].prop_ptr, subst_token(xctx->wire[i].prop_ptr, attr, "true"));
        } else if(flag == 2) {
          my_strdup(_ALLOC_ID_, &xctx->wire[i].prop_ptr, subst_token(xctx->wire[i].prop_ptr, attr, "short"));
        } else {
          my_strdup(_ALLOC_ID_, &xctx->wire[i].prop_ptr, subst_token(xctx->wire[i].prop_ptr, attr, NULL));
        }

        set_wire_flags(&xctx->wire[i]);
        set_modify(1);
        xctx->prep_hash_wires=0;
        xctx->prep_net_structs=0;
        xctx->prep_hi_structs=0;
      }

    }
    draw();
  }
}

/* ============================================================================
 * ISSUE 1201: THE NETLISTER WRITES THE SPECIALISED COPY OF A CELL BY ITSELF
 * ============================================================================
 *
 * WHAT WENT WRONG FOR THE USER. A designer opens the shipped sky130 bandgap
 * sheet, clicks two of the five passgates and types modelp=pfet_01v8_lvt on
 * them, because those two have to be built from the low-threshold p-device.
 * They press netlist. The deck builds all five out of the ordinary device and
 * the tool says the setting changed nothing. Measured: one cell body, zero
 * occurrences of the device they asked for.
 *
 * The tool COULD always do it. Type a second attribute -- `schematic=` naming a
 * cell name no other copy asks for -- and get_additional_symbols() below writes
 * a second cell body out of the very same sheet, feeds that copy's own property
 * string into it as parent_prop_ptr, and the deck is right. The name in that
 * attribute is not a path; it is just a cell name nobody else uses. So the
 * designer was being asked to invent a unique name for something the netlister
 * could name itself. In Cadence there is no such token: the netlister
 * unique-ifies a specialised body on its own. This is that.
 *
 * WHEN IT FIRES, and both halves are required:
 *   1. the copy sets something the SPICE line it is written through never reads
 *      (the shared classification in token.c, the same one the "your setting
 *      went nowhere" warning uses -- see ua_instance_eligible() and
 *      ua_token_lost() there), AND
 *   2. the cell's OWN drawing uses that setting, as sky130_tests/passgate.sch
 *      uses `model=@modelp` (GUARD AS-BODY, token.c).
 * Half 2 is what keeps this small. "The SPICE line never reads it" alone is
 * true of misspellings and leftovers, and writing a cell body for those would
 * put cells nobody asked for into decks that are correct today.
 *
 * MEASURED ON THE SHIPPED TREES: of the 653 schematics under sky130A,
 * gf180mcuD, ihp-sg13g2, xschem_library and xschem_libs_newsym, not one copy
 * enters this path, because every copy that would qualify already carries a
 * hand-typed `schematic=`. The BEFORE/AFTER byte-diff of all 653 decks is on
 * issue 1201.
 *
 * SCOPE IS THE SPICE DECK ONLY (GUARD AS-MODE). auto_spec_begin() is called
 * from global_spice_netlist() and nowhere else, so the GUI, descend, and the
 * Spectre, VHDL, Verilog and tEDAx netlisters keep exactly today's behaviour.
 * The classification this rests on has only ever run for SPICE anyway --
 * warn_unused_instance_attr() has one call site, inside print_spice_element().
 */

/* auto_spec_on is GUARD AS-MODE itself: outside a SPICE netlist run every
 * question below is answered NULL and nothing in the editor changes. */
static int auto_spec_on = 0;
/* GUARD AS-WHOLE's flag, issue 1204: 1 when the run under way is writing the
 * WHOLE design, 0 when it is writing only the sheet the user is looking at.
 *
 * A READER WOULD ASSUME ONE FLAG WOULD DO -- just don't open the window on the
 * single-sheet arm. It would not, and the reason is measured. auto_spec_on has
 * to keep meaning "a SPICE netlist run owns these tables", because
 * auto_spec_would_specialize() drops the body-read cache whenever no run owns
 * it; with the window shut on the single-sheet arm, every question the warning
 * asks below would re-read the cell's drawing off disk, once per token. And the
 * warning DOES have to ask on that arm -- it is the arm where the setting
 * really did go nowhere and the user has to be told so. So: the window opens on
 * both arms, and only this second flag decides whether names are minted.
 *
 * NO BEHAVIOURAL ROW CAN SEE THIS -- the deck is byte-identical either way and
 * only the user's time is spent -- so row AS57 of
 * tests/headless/test_auto_specialize_1201.tcl pins it structurally. Issue
 * 1210 records the measurement: collapsing the two flags took the fixture cell
 * drawings from 286 disk opens to 295 while every suite in the tree stayed
 * green. */
static int auto_spec_whole = 0;
/* "<symbol reference>\n<the copy's whole property string>" -> the cell name
 * chosen for it, or "" for "this copy gets nothing". Purely a speed memo: the
 * answer is a function of those two things, and get_sym_name() asks it once per
 * token expansion, which on a large sheet is thousands of times. */
static Str_hashtable auto_spec_memo = {NULL, 0};
/* "<symbol reference>\n<canonical setting list>" -> the cell name. THIS is what
 * makes sharing correct: two copies that asked for the same settings land on
 * the same key and therefore on ONE cell body, whatever order they typed them
 * in and whatever else differs between them. */
static Str_hashtable auto_spec_by_set = {NULL, 0};
/* every cell name this run has already handed out -> the sharing key of the
 * copy it was handed to, so GUARD AS-COLLIDE can see a name it minted itself as
 * taken and GUARD AS-CLASH (issue 1212) can tell whether a hand-typed name that
 * lands on one of them was asking for the same thing. AS-COLLIDE only tests for
 * presence, so nothing else moved when the value stopped being "1". */
static Str_hashtable auto_spec_taken = {NULL, 0};
/* GUARD AS-HIER, issue 1212: every cell name a copy ANYWHERE ELSE ON THE
 * DESIGN has typed by hand, read off the sheet files before the first name is
 * minted. See auto_spec_scan_design() below for why a file read and not a
 * walk of loaded instances. */
static Str_hashtable auto_spec_typed = {NULL, 0};
/* The walk happens once per netlist run, lazily, and only if some copy really
 * qualifies -- so a design with nothing to specialise reads no files at all. */
static int auto_spec_scanned = 0;

/* ISSUE 1201. End the window: forget every answer, and stop answering.
 *
 * A reader would assume the tables are harmless to leave lying about, since
 * they only cache. They are not: the sheet a cell is built from is read off
 * DISK, and the file may be edited between two netlist runs of the same
 * session, so an answer kept past the end of a run is an answer about a file
 * that no longer says that. No behavioural row inside one run can see this --
 * within a run the stale answer is the right one -- which is exactly the class
 * of defect this branch has shipped past a green suite before. Row AS30 pins it
 * structurally. */
void auto_spec_end(void)
{
  auto_spec_on = 0;
  auto_spec_whole = 0;                                       /* GUARD AS-WHOLE */
  str_hash_free(&auto_spec_memo);
  str_hash_free(&auto_spec_by_set);
  str_hash_free(&auto_spec_taken);
  str_hash_free(&auto_spec_typed);                            /* GUARD AS-HIER */
  auto_spec_scanned = 0;
  lost_attrs_cache_clear();
}

/* ISSUE 1201. Open the window. Called from global_spice_netlist() immediately
 * before it writes the TOP sheet's own call lines, and from nowhere else. That
 * point matters and is measured -- see the comment at the call site.
 *
 * ISSUE 1204: <whole> is the caller's own `global` flag -- 1 for a netlist of
 * the whole design, 0 for a netlist of just the sheet on screen (Shift-N, or
 * `xschem netlist -nohier`). It decides GUARD AS-WHOLE below and nothing else.
 *
 * ISSUE 1218: that second door used to be described here as a checkbutton
 * labelled with a phrase this build does not have anywhere. Name the doors the
 * user can actually reach. */
void auto_spec_begin(int whole)
{
  auto_spec_end();
  str_hash_init(&auto_spec_memo, 1021);
  str_hash_init(&auto_spec_by_set, 1021);
  str_hash_init(&auto_spec_taken, 1021);
  str_hash_init(&auto_spec_typed, 1021);                      /* GUARD AS-HIER */
  auto_spec_scanned = 0;
  auto_spec_on = 1;
  auto_spec_whole = whole ? 1 : 0;
}

/* GUARD AS-HIER's file reader, issue 1212. The whole of one file, or NULL.
 *
 * A file that cannot be read, or one absurdly large, answers NULL -- which
 * degrades to exactly today's behaviour (the design walk simply learns nothing
 * from that sheet) rather than to a guess. Same shape and same 64 MB ceiling as
 * ua_file_uses_token() in token.c, for the same stated reason: a name can
 * straddle any chunk boundary, so the file is read whole or not at all. */
static char *auto_spec_slurp(const char *path)
{
  struct stat st;
  FILE *f;
  char *buf;
  size_t want;
  size_t got;

  if(!path || !path[0]) return NULL;
  if(stat(path, &st)) return NULL;
  if(st.st_size <= 0) return NULL;
  if((double)st.st_size > 64.0 * 1024.0 * 1024.0) return NULL;
  f = fopen(path, "r");
  if(!f) return NULL;
  want = (size_t)st.st_size;
  buf = my_malloc(_ALLOC_ID_, want + 1);
  if(!buf) { fclose(f); return NULL; }
  got = fread(buf, 1, want, f);
  fclose(f);
  buf[got] = '\0';
  return buf;
}

/* ISSUE 1212. The attribute value that starts at <i> in <b>, written into
 * <out>, with the index just past it returned.
 *
 * The .sch record format quotes a value that contains blanks and escapes a
 * quote inside one with a backslash, so both are honoured here; an unquoted
 * value ends at the first blank or at the '}' that closes the property record.
 * This is the RAW text as the designer typed it -- no token substitution, no
 * generator call -- for the reason GUARD AS-TYPEDNAME gives below: resolving
 * one would run Tcl inside what is only a name-collision test. */
static size_t auto_spec_value_at(const char *b, size_t i, char *out, size_t osize)
{
  size_t w;
  int quoted;

  w = 0;
  quoted = 0;
  if(b[i] == '"') { quoted = 1; ++i; }
  while(b[i]) {
    if(b[i] == '\\' && b[i + 1]) {
      ++i;
      if(w + 1 < osize) out[w++] = b[i];
      ++i;
      continue;
    }
    if(quoted) {
      if(b[i] == '"') { ++i; break; }
    } else if(b[i] == ' ' || b[i] == '\t' || b[i] == '\n' || b[i] == '\r' ||
              b[i] == '}') {
      break;
    }
    if(w + 1 < osize) out[w++] = b[i];
    ++i;
  }
  out[w] = '\0';
  return i;
}

/* ISSUE 1212. Is <name> a `schematic=` value written at the top of <b>, i.e.
 * does this SYMBOL name a drawing of its own? First one only, and only when it
 * is a plain name; "" otherwise. */
static void auto_spec_symbol_body(const char *b, char *out, size_t osize)
{
  size_t i;
  int c;

  out[0] = '\0';
  for(i = 0; b[i]; ++i) {
    if(b[i] != 's' || strncmp(b + i, "schematic=", 10)) continue;
    c = (i > 0) ? (unsigned char)b[i - 1] : ' ';
    if((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') ||
       (c >= '0' && c <= '9') || c == '_') continue;
    auto_spec_value_at(b, i + 10, out, osize);
    if(strchr(out, '@') || strchr(out, '(')) out[0] = '\0';
    return;
  }
}

/* GUARD AS-HIER, issue 1212. Read ONE sheet file: register every cell name a
 * copy on it has typed by hand, then walk into the sheets it places.
 *
 * WHY A FILE AND NOT THE LOADED DESIGN, which is the first thing a reader
 * reaches for. At the moment a name has to be minted, the only sheet that is
 * loaded is the one being written; the netlister descends into the sub-sheets
 * AFTER the top sheet's call lines are already on disk. That ordering is issue
 * 1202's whole defect, and issue 1212 is the same defect one level down: the
 * probe S6a added walks the loaded instances, so it protected ONE SHEET and not
 * a DESIGN. Measured on a two-level fixture: the copy one level down typed
 * modelp=pfet_01v8_hvt and hand-typed its cell name, the top sheet's copy
 * invented that same name, both call lines pointed at one cell built from the
 * OTHER device, and pfet_01v8_hvt appeared nowhere in the deck with not a word
 * said. Rejected alternative, recorded on 1212: load_schematic() the hierarchy
 * up front so the real resolver does the work. It reuses the real resolver and
 * drifts from nothing -- but it reads every sheet twice per netlist, and it
 * cannot run where it is needed, because the mint happens inside spice_netlist()
 * while the top sheet's call lines are being written and loading another sheet
 * there destroys the context being written.
 *
 * THE TOP SHEET REGISTERS NOTHING, and that is not an oversight. Its instances
 * ARE loaded, so GUARD AS-TYPEDNAME below already sees them -- and it sees them
 * with their settings, which lets it exempt a copy that asked for the SAME
 * thing (GUARD AS-TYPEDSAME, issue 1215). A text scan cannot work a setting key
 * out, so a name registered from a file is unconditionally "taken". Registering
 * the top sheet here as well would therefore un-do 1215 for the very sheet
 * 1215 is about. Below the top sheet the conservative answer stands, and it
 * costs at worst a numeric suffix on a cell name.
 *
 * CONSERVATIVE BY CONSTRUCTION, everywhere: anything this cannot parse or
 * resolve for certain it SKIPS, which is exactly today's behaviour. It never
 * guesses a name. The sheets it cannot reach are covered instead by GUARD
 * AS-CLASH below, which tells the designer rather than going quiet.
 *
 * THE TWO BOUNDS ARE LOAD-BEARING and row AS74 requires them by reading this
 * code rather than by running it: two sheets that place each other would walk
 * for ever, and a walk that does not come back is a hung suite, not a failing
 * one. */
static void auto_spec_scan_file(const char *path, int depth, Str_hashtable *seen)
{
  struct stat st;
  char val[PATH_MAX];
  char ref[PATH_MAX];
  char child[PATH_MAX];
  char *b;
  char *sb;
  size_t i;
  size_t j;
  size_t w;
  int c;

  if(!path || !path[0]) return;
  if(depth > CADMAXHIER) return;
  if(str_hash_lookup(seen, path, "", XLOOKUP)) return;
  str_hash_lookup(seen, path, "1", XINSERT);
  b = auto_spec_slurp(path);
  if(!b) return;
  for(i = 0; b[i]; ++i) {
    if(depth > 0 && b[i] == 's' && !strncmp(b + i, "schematic=", 10)) {
      /* not `default_schematic=`, and not the tail of any other name */
      c = (i > 0) ? (unsigned char)b[i - 1] : ' ';
      if(!((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') ||
           (c >= '0' && c <= '9') || c == '_')) {
        j = auto_spec_value_at(b, i + 10, val, S(val));
        /* a generator call or an @-substitution is worked out while the
         * netlist runs and cannot be read off the file beforehand: skip it,
         * and let GUARD AS-CLASH speak for it if it turns into a clash. */
        if(val[0] && !strchr(val, '@') && !strchr(val, '(')) {
          str_hash_lookup(&auto_spec_typed, get_cell(val, 0), "1", XINSERT);
        }
        if(j > i) i = j - 1;
        continue;
      }
    }
    if(b[i] == 'C' && (i == 0 || b[i - 1] == '\n') && b[i + 1] == ' ' &&
       b[i + 2] == '{') {
      w = 0;
      j = i + 3;
      while(b[j] && b[j] != '}') {
        if(w + 1 < S(ref)) ref[w++] = b[j];
        ++j;
      }
      ref[w] = '\0';
      if(j > i) i = j - 1;
      if(!ref[0] || strchr(ref, '@') || strchr(ref, '(')) continue;
      /* the cell's own drawing, beside the symbol, is the ordinary case */
      my_strncpy(child, abs_sym_path(ref, ".sch"), S(child));
      if(child[0] && !stat(child, &st)) {
        auto_spec_scan_file(child, depth + 1, seen);
        continue;
      }
      /* otherwise the symbol may name a drawing of its own */
      my_strncpy(child, abs_sym_path(ref, ".sym"), S(child));
      if(!child[0] || stat(child, &st)) continue;
      sb = auto_spec_slurp(child);
      if(!sb) continue;
      auto_spec_symbol_body(sb, val, S(val));
      my_free(_ALLOC_ID_, &sb);
      if(!val[0]) continue;
      my_strncpy(child, abs_sym_path(val, ".sch"), S(child));
      if(child[0] && !stat(child, &st)) auto_spec_scan_file(child, depth + 1, seen);
    }
  }
  my_free(_ALLOC_ID_, &b);
}

/* GUARD AS-HIER, issue 1212. Learn the cell names the whole design has already
 * typed by hand -- ONCE per netlist run, and only when some copy has actually
 * qualified for a cell of its own.
 *
 * The laziness is the reason this costs nothing on the shipped trees: of the
 * 654 schematics under sky130A, gf180mcuD, ihp-sg13g2, xschem_library and
 * xschem_libs_newsym, not one copy qualifies, so not one of them reads a single
 * extra file. */
static void auto_spec_scan_design(void)
{
  Str_hashtable seen = {NULL, 0};
  const char *top;

  if(auto_spec_scanned) return;
  auto_spec_scanned = 1;
  top = xctx->sch[xctx->currsch];
  if(!top || !top[0]) top = xctx->current_name;
  if(!top || !top[0]) return;
  str_hash_init(&seen, 1021);
  auto_spec_scan_file(top, 0, &seen);
  str_hash_free(&seen);
}

/* GUARD AS-COLLIDE, issue 1201. Is <nm> a name this deck, this design or this
 * disk already means something else by?
 *
 * A NAME THE TOOL INVENTS MUST NEVER LAND ON A CELL THE DESIGN ALREADY HAS.
 * The consequence if it does is not cosmetic: get_additional_symbols() below
 * only falls back to the cell's own drawing when the named file does NOT
 * exist, so a candidate that happens to name a real symbol next door builds
 * this copy out of THAT cell's drawing instead -- a different circuit, quietly,
 * under a name the designer never typed. Five questions, because there are five
 * ways a name can already be spoken for:
 *
 *   * a symbol already loaded in this design, including one this same run has
 *     just minted;
 *   * a name this run has already handed out (two different setting lists whose
 *     names collapse to the same spelling once punctuation is folded to '_');
 *   * a name a designer has TYPED BY HAND on another SHEET of this design --
 *     GUARD AS-HIER, issue 1212, which is the only one of the five that has to
 *     read files, because those sheets are not loaded yet;
 *   * a name a designer has TYPED BY HAND on another copy on this sheet --
 *     GUARD AS-TYPEDNAME below, issue 1202 -- UNLESS that copy is asking for
 *     the very same settings, in which case the two share one cell body and
 *     XSCHEM adopts the name the designer typed: GUARD AS-TYPEDSAME, issue
 *     1215;
 *   * a file on disk, asked BOTH as a bare reference and as a reference in the
 *     base symbol's own library, because that is where a neighbouring cell of
 *     the same family actually lives and a bare name does not resolve there.
 *
 * <mykey> is the sharing key of the copy a name is being minted FOR, or NULL
 * when the caller has none; it is what makes GUARD AS-TYPEDSAME possible and it
 * is used for nothing else.
 */
static int auto_spec_collides(int inst, const char *nm, const char *mykey)
{
  struct stat buf;
  const char *symname;
  const char *iprop;
  const char *ival;
  char *okey = NULL;
  char dirref[PATH_MAX];
  const char *slash;
  size_t dlen;
  size_t saved_tok_size;
  int same;
  int hit;
  int i;

  if(!nm || !nm[0]) return 1;
  for(i = 0; i < xctx->symbols; ++i) {
    if(!xctx->sym[i].name) continue;
    if(!strcmp(get_cell(xctx->sym[i].name, 0), nm)) return 1;
  }
  if(str_hash_lookup(&auto_spec_taken, nm, "", XLOOKUP)) return 1;
  /* GUARD AS-HIER, issue 1212. And a name a designer typed on a sheet ONE
   * LEVEL DOWN, which nothing else here can see: the sub-sheets are not loaded
   * yet and their instances are not in the loop below. auto_spec_scan_design()
   * above reads the design's sheet files before the first name is minted. */
  if(str_hash_lookup(&auto_spec_typed, nm, "", XLOOKUP)) return 1;
  /* GUARD AS-TYPEDNAME, issue 1202. A NAME A DESIGNER TYPED IS SPOKEN FOR, EVEN
   * THOUGH NOTHING ELSE HERE CAN SEE IT YET.
   *
   * A reader would assume the loop over loaded symbols above already covers
   * this -- a copy that names its own cell body gets a symbol of that name, so
   * surely it is loaded. IT IS NOT LOADED YET, and the ordering is the whole
   * defect: the top sheet's call lines are written by spice_netlist() BEFORE
   * get_additional_symbols() builds the symbol blocks for the hand-typed names,
   * so at the moment a name is minted the hand-typed one exists only as text in
   * another copy's property string. Measured before this probe: one copy typed
   * exactly the name the tool would invent and asked for a different device,
   * both copies were pointed at one cell body, and the copy the designer typed
   * by hand silently got the OTHER copy's device with not a word said. That is
   * the same silent loss of a typed setting this whole feature exists to end,
   * which is why it may not ship inside it. Row AS51 drives it.
   *
   * The value is read RAW, never through translate3(): a hand-typed name may be
   * a generator call, and running one for every candidate would evaluate Tcl
   * inside a collision test. A generator's raw text will not equal a name this
   * function invented anyway. Rejected alternative, recorded on issue 1202.
   *
   * tok_size is latched and put back for the reason GUARD UA-TOKSIZE gives in
   * token.c: an observer may never become the reason a real netlist value goes
   * missing. Row AS58 pins this latch and the twin in auto_spec_qualifies(),
   * including the issue-0986-gap-4 case a plain restore count cannot see -- a
   * new way OUT of the latched region, with the restore still sitting there.
   * Issue 1211. */
  hit = 0;
  saved_tok_size = xctx->tok_size;
  for(i = 0; i < xctx->instances; ++i) {
    iprop = xctx->inst[i].prop_ptr;
    if(!iprop || !iprop[0]) continue;
    ival = get_tok_value(iprop, "schematic", 0);
    if(!ival || !ival[0]) continue;
    if(strcmp(get_cell(ival, 0), nm)) continue;
    /* GUARD AS-TYPEDSAME, issue 1215, AND IT IS THE OVER-REFUSAL TWIN OF THE
     * GUARD IT SITS INSIDE. Two copies of ONE cell asking for exactly the SAME
     * settings are one request: they are supposed to share one cell body, and
     * the note this feature prints says so in as many words. Before this test
     * the copy that typed the name won it, the copy that let XSCHEM name it got
     * a second name with a _1 on the end, and the deck carried two cell bodies
     * that were byte-identical -- 314 bytes each, measured -- under a sentence
     * telling the designer they shared one. So a hand-typed name is NOT taken
     * when it belongs to a copy of the same cell asking for the same thing:
     * XSCHEM adopts the name the designer typed, and both call lines name it.
     *
     * EQUAL KEYS REALLY DO MEAN EQUAL CELL BODIES, and that is the invariant
     * this rests on. The only kind of setting that can make two bodies of one
     * cell differ is one the SPICE line drops and the drawing reads -- anything
     * the SPICE line does read is a subcircuit parameter, resolved per call
     * line, the same body either way. The key (GUARD AS-KEY, token.c) is an
     * unambiguous encoding of exactly that set.
     *
     * ⚠ THAT INVARIANT WAS FALSE FOR ONE COMMIT, and issue 1227 is what put it
     * back. A setting whose value the rule REFUSES is left out of the key --
     * and until GUARD AS-STRIP it was still fed to the cell body through the
     * copy's property string, so two copies with equal keys and different
     * refused values really did get one body that matched only one of them.
     * The strip is what makes "equal keys, equal bodies" a fact again rather
     * than a hope, so this exemption -- which hands a designer's own cell name
     * to BOTH copies on the strength of it -- may not be read without it.
     *
     * A copy the key cannot be worked out for -- lost_attrs_typed_copy()
     * answering 0 -- loses the comparison and the name stays taken, which is
     * today's behaviour. Row AS70 drives this; row AS71 is its control, the
     * same shape with the two copies asking for DIFFERENT devices, which must
     * still get two cells. `continue` and not `return`: the tok_size latch
     * region must have no way out of its own, row AS58. */
    same = 0;
    if(mykey && mykey[0] && xctx->inst[i].ptr == xctx->inst[inst].ptr &&
       lost_attrs_typed_copy(i, NULL, &okey) > 0 && okey && !strcmp(okey, mykey))
      same = 1;
    my_free(_ALLOC_ID_, &okey);
    if(!same) { hit = 1; break; }
  }
  xctx->tok_size = saved_tok_size;
  if(hit) return 1;
  if(!stat(abs_sym_path(nm, ".sym"), &buf)) return 1;
  if(!stat(abs_sym_path(nm, ".sch"), &buf)) return 1;
  symname = xctx->sym[xctx->inst[inst].ptr].name;
  slash = symname ? strrchr(symname, '/') : NULL;
  if(slash) {
    dlen = (size_t)(slash - symname) + 1;
    if(dlen < S(dirref) - 1) {
      my_strncpy(dirref, symname, dlen + 1);
      my_strncpy(dirref + dlen, nm, S(dirref) - dlen);
      if(!stat(abs_sym_path(dirref, ".sym"), &buf)) return 1;
      if(!stat(abs_sym_path(dirref, ".sch"), &buf)) return 1;
    }
  }
  return 0;
}

/* ISSUE 1201. DOES THIS COPY QUALIFY FOR A CELL BODY OF ITS OWN? Everything
 * except GUARD AS-MODE and the naming, so that auto_spec_name() (inside a SPICE
 * netlist run) and auto_spec_would_specialize() (the annotation surface, at any
 * time) can never answer differently about the same copy.
 *
 * Returns the number of settings that qualify and hands back the canonical and
 * the human spelling of them, and (issue 1203) the sharing key -- three
 * spellings of one set, each with a different job. See GUARD AS-KEY in token.c
 * for why the readable one may not also be the one that decides sharing. */
static int auto_spec_qualifies(int inst, char **canon, char **settings, char **key)
{
  xSymbol *symptr;
  size_t saved_tok_size;
  int ok;

  if(canon) my_strdup(_ALLOC_ID_, canon, NULL);
  if(settings) my_strdup(_ALLOC_ID_, settings, NULL);
  if(key) my_strdup(_ALLOC_ID_, key, NULL);
  if(inst < 0 || inst >= xctx->instances) return 0;
  if(xctx->inst[inst].ptr < 0) return 0;
  symptr = xctx->inst[inst].ptr + xctx->sym;

  /* Latched for the reason the twin in auto_spec_collides() gives above; row
   * AS58 pins both, issue 1211. */
  saved_tok_size = xctx->tok_size;
  /* GUARD AS-SYMBODY, issue 1201. A SYMBOL that names its own drawing, or says
   * its insides are never to be written out, has already decided which body it
   * uses -- and get_additional_symbols()'s missing-file fallback would silently
   * replace that decision with "<cell>.sch beside the symbol", which is a
   * different drawing. Ten shipped symbols are of this shape. Rejected
   * alternative, recorded on issue 1201: resolve the symbol's own drawing and
   * use THAT as the fallback. More code, it changes an existing fallback, and
   * no shipped cell needs it. */
  get_tok_value(symptr->prop_ptr, "schematic", 0);
  ok = xctx->tok_size ? 0 : 1;
  if(ok) {
    get_tok_value(symptr->prop_ptr, "default_schematic", 0);
    ok = xctx->tok_size ? 0 : 1;
  }
  /* GUARD AS-TMPLMODEL, issue 1201. spice_block_netlist() takes the .subckt
   * name from the symbol template's `model` when it has one, NOT from the
   * symbol's name -- so two specialised copies of such a cell would put two
   * different cell bodies into the deck under ONE name, which is a deck no
   * simulator can read. Zero of the 533 shipped subcircuit symbols do this; the
   * fixture on row AS20 is what proves the guard. */
  if(ok) {
    get_tok_value(symptr->templ, "model", 0);
    ok = xctx->tok_size ? 0 : 1;
  }
  xctx->tok_size = saved_tok_size;
  /* GUARD AS-IGNORE, issue 1201. A copy the SPICE deck does not contain at all,
   * or one written out as a plain wire joining its pins, carries no settings
   * anywhere. Without this it would still grow a cell body nothing calls. */
  if(ok && ((xctx->inst[inst].flags & (SPICE_IGNORE | SPICE_SHORT)) ||
            (symptr->flags & (SPICE_IGNORE | SPICE_SHORT)))) ok = 0;
  if(!ok) return 0;
  /* GUARD AS-EXPLICIT, AS-TYPE, AS-LOST and AS-BODY, all four, and they are the
   * same tests the "your setting went nowhere" warning applies -- one
   * classification, in token.c, asked twice. GUARD AS-ORDER is inside it: the
   * canonical string is sorted by setting name, so two copies that typed the
   * same settings in opposite order are one request and share one body. */
  return lost_attrs_the_cell_body_reads(inst, canon, settings, key);
}

/* ISSUE 1201. WOULD THE NETLISTER GIVE THIS COPY A CELL BODY OF ITS OWN?
 * The same question auto_spec_name() answers, asked OUTSIDE a netlist run and
 * without minting a name or saying anything.
 *
 * WHY IT EXISTS, and it is not a convenience. The annotation surface has to
 * know which model name the DECK will build a device with, so it can ask the
 * results file for that device by the name the simulator gave it
 * (op_annot::model_netlist, src/op_annot.tcl, GUARD GB). Before issue 1201 the
 * only way a copy's own setting could reach the deck was a hand-typed
 * `schematic=`, and GUARD GB tested for exactly that string. Now the netlister
 * does it by itself, so a copy with no attribute on it at all can have its
 * setting in the deck -- and an annotation surface still testing for the
 * attribute would ask the results for a device under a name the simulator never
 * used, and put no numbers, or the wrong ones, on the user's schematic. RULING
 * D5-1. descend_schematic() records this answer per hierarchy level; `xschem
 * globals` publishes it as lcc[N].auto_spec.
 *
 * The body-read cache is dropped on the way out when no netlist run owns it,
 * because outside that window nothing else would ever clear it and the drawing
 * it read may be edited a moment later. */
int auto_spec_would_specialize(int inst)
{
  char *canon = NULL;
  char *settings = NULL;
  int n;

  n = auto_spec_qualifies(inst, &canon, &settings, NULL);
  my_free(_ALLOC_ID_, &canon);
  my_free(_ALLOC_ID_, &settings);
  if(!auto_spec_on) lost_attrs_cache_clear();
  return n > 0 ? 1 : 0;
}

/* ISSUE 1201. The cell name this copy should be built under, or NULL for "leave
 * this copy exactly as it is today".
 *
 * Consulted from the two places that resolve which cell body a copy calls --
 * get_additional_symbols(), which writes the body, and get_sym_name(), which
 * writes the name onto the call line. Both ask THIS function, so the two can
 * never disagree about what a copy is called.
 *
 * The guards, in order, each of which has its own test row:
 *   AS-MODE       we are not inside a SPICE netlist run
 *   AS-WHOLE      this run is writing one sheet, not the whole design, so no
 *                 cell bodies will be written and no names may be minted
 *   AS-SYMBODY    the SYMBOL already has an opinion about which drawing it is
 *                 built from, or says not to write its insides out at all
 *   AS-TMPLMODEL  the symbol's template names the cell body itself
 *   AS-IGNORE     this copy is not written into the SPICE deck at all
 *   AS-EXPLICIT / AS-TYPE / AS-LOST / AS-BODY, all four in token.c
 *   AS-ORDER      the answer is the SET of settings, not the order typed
 *   AS-KEY        which copies SHARE a body is decided by an unambiguous
 *                 encoding of that set, not by the readable name (token.c)
 *   AS-CANON      a readable, deterministic name built from that set
 *   AS-COLLIDE    and never a name something else already answers to
 */
const char *auto_spec_name(int inst)
{
  static char name[256];
  char cand[256];
  char note[1600];
  char e_sheet[160];
  char e_inst[80];
  char e_cell[80];
  char e_set[160];
  char e_new[120];
  char *memokey = NULL;
  char *setkey = NULL;
  char *canon = NULL;
  char *settings = NULL;
  char *key = NULL;
  const char *symname;
  /* ⚠ A COPY, NOT THE POINTER get_cell() HANDS BACK. get_cell() returns a
   * static buffer that the NEXT call overwrites, and auto_spec_collides() below
   * calls it once per loaded symbol. Measured before this copy existed: the
   * note told the user their passgate was "a 130_fd_pr/pfet_01v8" -- the tail
   * of some other symbol's name, left in that buffer. */
  char base[PATH_MAX];
  const char *sheet;
  const char *instname;
  const char *s;
  Str_hashentry *e;
  xSymbol *symptr;
  size_t w;
  int nlost;
  int suffix;
  int c;

  name[0] = '\0';
  if(!auto_spec_on) return NULL;                              /* GUARD AS-MODE */
  /* GUARD AS-WHOLE, issue 1204. A DECK MAY NOT NAME A CELL BODY IT DOES NOT
   * ALSO WRITE, and on this arm it will not write one.
   *
   * A reader would assume that once the window is open the name is always safe
   * to mint, because the body follows. It does not follow here. The bodies are
   * written by get_additional_symbols(1) inside global_spice_netlist()'s
   * `if(global)` block, and `global` is 0 when the user asked for a netlist of
   * just the sheet on screen -- Shift-N, or `xschem netlist -nohier` (issue
   * 1218: this used to name a checkbutton the build does not have) -- so before
   * this guard that run wrote a deck whose call lines named cells nothing
   * defined: not that file, not any other netlist file, not any library on
   * disk. The simulator refuses it, and it is a REGRESSION -- that same door
   * used to write the plain cell name, which the designer's other netlist files
   * do define.
   *
   * RETURNING HERE IS ALSO THE OTHER HALF OF THE FIX, and that is deliberate
   * rather than incidental. The note that tells the user "XSCHEM wrote a
   * separate copy of this cell for you and you need do nothing" is printed at
   * the bottom of this very function, so leaving before it is what stops the
   * tool claiming work it did not do -- RULING D5-1. What the user gets on this
   * arm instead is the plain-English "your setting went nowhere here, netlist
   * the whole design and it will be in the deck" sentence in token.c.
   *
   * The window itself still opens on this arm; see auto_spec_begin() above for
   * why the two flags are not one. */
  if(!auto_spec_whole) return NULL;                          /* GUARD AS-WHOLE */
  if(inst < 0 || inst >= xctx->instances) return NULL;
  if(xctx->inst[inst].ptr < 0) return NULL;
  symptr = xctx->inst[inst].ptr + xctx->sym;
  symname = symptr->name ? symptr->name : "";

  my_strdup2(_ALLOC_ID_, &memokey, symname);
  my_strcat(_ALLOC_ID_, &memokey, "\n");
  my_strcat(_ALLOC_ID_, &memokey,
            xctx->inst[inst].prop_ptr ? xctx->inst[inst].prop_ptr : "");
  e = str_hash_lookup(&auto_spec_memo, memokey, "", XLOOKUP);
  if(e) {
    if(e->value && e->value[0]) my_strncpy(name, e->value, S(name));
    my_free(_ALLOC_ID_, &memokey);
    return name[0] ? name : NULL;
  }

  nlost = auto_spec_qualifies(inst, &canon, &settings, &key);
  if(nlost <= 0 || !canon || !canon[0]) {
    str_hash_lookup(&auto_spec_memo, memokey, "", XINSERT);
    my_free(_ALLOC_ID_, &memokey);
    my_free(_ALLOC_ID_, &canon);
    my_free(_ALLOC_ID_, &settings);
    my_free(_ALLOC_ID_, &key);
    return NULL;
  }

  /* GUARD AS-KEY, issue 1203. WHICH COPIES SHARE A CELL BODY IS DECIDED ON THE
   * UNAMBIGUOUS KEY, NEVER ON THE READABLE NAME.
   *
   * A reader would assume the readable spelling below is good enough to key on,
   * since it is built from the same set. It is not: it joins each setting to
   * its value with one underscore and the pairs to each other with two, so a
   * value that itself contains two underscores spells the same string as two
   * separate settings do. Measured before this: one copy setting
   * `modeln=nfetA__modelp_pfetB` and another setting `modeln=nfetA modelp=pfetB`
   * landed on ONE key, so the second copy was handed the first copy's cell body
   * and BOTH of its own settings vanished from the deck with nothing said.
   * The key from token.c is length-prefixed and cannot do that.
   *
   * The readable name stays ambiguous on purpose -- it is for a person to read
   * in a simulator log -- and two readable names that do collide are separated
   * one step later by GUARD AS-COLLIDE's numeric suffix. */
  my_strdup2(_ALLOC_ID_, &setkey, symname);
  my_strcat(_ALLOC_ID_, &setkey, "\n");
  my_strcat(_ALLOC_ID_, &setkey, key);
  e = str_hash_lookup(&auto_spec_by_set, setkey, "", XLOOKUP);
  if(e && e->value && e->value[0]) {
    my_strncpy(name, e->value, S(name));
    str_hash_lookup(&auto_spec_memo, memokey, name, XINSERT);
    my_free(_ALLOC_ID_, &memokey);
    my_free(_ALLOC_ID_, &setkey);
    my_free(_ALLOC_ID_, &canon);
    my_free(_ALLOC_ID_, &settings);
    my_free(_ALLOC_ID_, &key);
    return name;
  }

  /* GUARD AS-CANON, issue 1201. The name is READABLE and it is a pure function
   * of the setting SET: `passgate__modelp_pfet_01v8_lvt`. A designer reading a
   * simulator log, or a .subckt line, can see at a glance which copy it is and
   * why it exists. Rejected alternative, recorded on issue 1201: an opaque
   * `passgate__auto_7f3a1c9e`, which is shorter and says nothing.
   *
   * Anything a simulator would not accept in a name becomes '_', and a cell
   * whose own name does not begin with a letter gets one, because the result
   * has to be a name a netlist reader accepts (row AS12). The length is capped
   * so a long setting value cannot produce an unreadable line. */
  w = 0;
  my_strncpy(base, get_cell(symname, 0), S(base));
  if(!base[0]) my_strncpy(base, "cell", S(base));
  if(!((base[0] >= 'a' && base[0] <= 'z') || (base[0] >= 'A' && base[0] <= 'Z')))
    cand[w++] = 'x';
  for(s = base; *s && w < 60; ++s) {
    c = (unsigned char)*s;
    cand[w++] = (char)(((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') ||
                        (c >= '0' && c <= '9')) ? c : '_');
  }
  cand[w++] = '_';
  cand[w++] = '_';
  for(s = canon; *s && w < 200; ++s) {
    c = (unsigned char)*s;
    cand[w++] = (char)(((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') ||
                        (c >= '0' && c <= '9')) ? c : '_');
  }
  cand[w] = '\0';

  /* GUARD AS-HIER, issue 1212. Learn what the REST of the design has already
   * named before choosing a name here -- once per netlist run, and only now,
   * i.e. only after a copy has really qualified, so a design with nothing to
   * specialise never opens a file. */
  auto_spec_scan_design();
  suffix = 0;
  while(1) {
    if(suffix == 0) my_strncpy(name, cand, S(name));
    else my_snprintf(name, S(name), "%s_%d", cand, suffix);
    if(!auto_spec_collides(inst, name, key)) break;
    ++suffix;
    /* Nothing a user can type reaches this: it needs a thousand different
     * cells already answering to one family of names. If it ever does, the
     * honest answer is today's behaviour, not a name that means something
     * else. */
    if(suffix > 999) {
      str_hash_lookup(&auto_spec_memo, memokey, "", XINSERT);
      my_free(_ALLOC_ID_, &memokey);
      my_free(_ALLOC_ID_, &setkey);
      my_free(_ALLOC_ID_, &canon);
      my_free(_ALLOC_ID_, &settings);
      my_free(_ALLOC_ID_, &key);
      return NULL;
    }
  }

  str_hash_lookup(&auto_spec_by_set, setkey, name, XINSERT);
  /* THE VALUE IS THE SHARING KEY, issue 1212. GUARD AS-COLLIDE only asks
   * whether the name is present, but GUARD AS-CLASH below needs to know WHAT
   * this name was handed out for, so it can tell a hand-typed name that landed
   * on it and wanted something else. */
  str_hash_lookup(&auto_spec_taken, name, key ? key : "", XINSERT);
  str_hash_lookup(&auto_spec_memo, memokey, name, XINSERT);

  /* ISSUE 1201 AND THE PLAIN-ENGLISH RULING. The user gets a cell name in their
   * deck that nobody typed, so the tool says so ONCE per new cell, in the words
   * a first-time user has: sheet, copy, setting, cell, new name -- and it ends
   * by telling them there is nothing for them to do. It does NOT tell them to
   * type an attribute; that instruction is what this whole issue removes, and
   * rows AS23, AS24 and AS25 assert its absence here and on the two older
   * surfaces that used to give it.
   *
   * Net noise goes DOWN: this line replaces a warning that used to fire on the
   * same copy, and like that warning it is statusmsg(..., 2), which appends to
   * the info window without forcing it open. RULING D5-4: the sentence is
   * assembled by ONE my_snprintf and handed over exactly once.
   *
   * GUARD UA-ELIDE on every variable-length field, so no value a user types can
   * push the last sentence off the end or split the note across two entries. */
  sheet = (xctx->current_name[0]) ? xctx->current_name :
          (xctx->sch[xctx->currsch] ? xctx->sch[xctx->currsch] : "?");
  instname = xctx->inst[inst].instname ? xctx->inst[inst].instname : "?";
  unused_attr_elide(e_sheet, S(e_sheet), sheet, 120, 1);
  unused_attr_elide(e_inst,  S(e_inst),  instname, 60, 0);
  unused_attr_elide(e_cell,  S(e_cell),  base, 60, 0);
  unused_attr_elide(e_set,   S(e_set),   settings ? settings : "", 120, 0);
  unused_attr_elide(e_new,   S(e_new),   name, 100, 0);
  my_snprintf(note, S(note),
    "Note: on sheet %s, %s (a %s) sets %s, and the %s drawing uses that setting "
    "inside it, so XSCHEM wrote a separate copy of %s called %s and pointed %s "
    "at it. Any other copy of %s on this design that asks for the same settings "
    "shares that one. You do not have to add anything to the sheet.",
    e_sheet, e_inst, e_cell, e_set, e_cell, e_cell, e_new, e_inst, e_cell);
  statusmsg(note, 2);

  my_free(_ALLOC_ID_, &memokey);
  my_free(_ALLOC_ID_, &setkey);
  my_free(_ALLOC_ID_, &canon);
  my_free(_ALLOC_ID_, &settings);
  my_free(_ALLOC_ID_, &key);
  return name;
}

/* GUARD AS-CLASH, issue 1212. THE BACKSTOP FOR WHAT THE DESIGN WALK CANNOT
 * REACH -- and the rule that XSCHEM does not go quiet about it.
 *
 * auto_spec_scan_design() reads the design's sheet files to learn which cell
 * names designers have already typed, and it deliberately SKIPS anything it
 * cannot resolve for certain: a sheet named through a generator, or through an
 * @ substitution that is only worked out while the netlist runs. For those, the
 * name XSCHEM invents can still land on a name somebody typed. Before this, the
 * two copies silently shared one cell body and the second designer's setting
 * left the deck without a word -- issue 0982's shape, inside issue 0970's own
 * fix.
 *
 * So when a copy asks for a cell name this run has already handed to a copy
 * that wanted something ELSE, say so, naming the copy, the cell name and the
 * setting that did not reach the simulator, and say what to do about it.
 *
 * SEVERITY 2, the same as every other sentence this feature prints: it appends
 * to the info window and does not force it open. Whether a clash deserves to be
 * louder than that -- to open the window by itself, or to fail the netlist -- is
 * the user's to rule on, and it is on their queue with issue 1212.
 *
 * A copy whose settings cannot be worked out says nothing, which is today's
 * behaviour. Row AS73 drives this; row AS72 is the ordinary case, where the
 * design walk did reach the sheet and no clash happens at all. */
void auto_spec_clash_check(int inst, const char *typed)
{
  Str_hashentry *e;
  char *settings = NULL;
  char *key = NULL;
  char nm[PATH_MAX];
  char note[1600];
  char e_sheet[160];
  char e_inst[80];
  char e_new[120];
  char e_set[160];
  const char *sheet;
  const char *instname;
  int clash;

  if(!auto_spec_on || !auto_spec_whole) return;
  if(!typed || !typed[0]) return;
  if(inst < 0 || inst >= xctx->instances) return;
  if(xctx->inst[inst].ptr < 0) return;
  /* ⚠ A COPY, NOT THE POINTER get_cell() HANDS BACK: it is a static buffer the
   * next call overwrites, and everything below asks other questions first. */
  my_strncpy(nm, get_cell(typed, 0), S(nm));
  e = str_hash_lookup(&auto_spec_taken, nm, "", XLOOKUP);
  if(!e) return;
  clash = 0;
  if(lost_attrs_typed_copy(inst, &settings, &key) > 0 && key && key[0] &&
     settings && settings[0]) {
    if(!e->value || strcmp(e->value, key)) clash = 1;
  }
  if(clash) {
    sheet = (xctx->current_name[0]) ? xctx->current_name :
            (xctx->sch[xctx->currsch] ? xctx->sch[xctx->currsch] : "?");
    instname = xctx->inst[inst].instname ? xctx->inst[inst].instname : "?";
    /* GUARD UA-ELIDE on every variable-length field, issue 0983 */
    unused_attr_elide(e_sheet, S(e_sheet), sheet, 120, 1);
    unused_attr_elide(e_inst,  S(e_inst),  instname, 60, 0);
    unused_attr_elide(e_new,   S(e_new),   nm, 100, 0);
    unused_attr_elide(e_set,   S(e_set),   settings, 120, 0);
    /* RULING D5-4: one my_snprintf, handed over exactly once. */
    my_snprintf(note, S(note),
      "Warning: on sheet %s, the copy %s asks to be built from a cell called "
      "%s, but XSCHEM had already made a cell of that name for another copy on "
      "this design, and that copy asked for different settings. The two end up "
      "sharing the one cell, so %s's own setting %s did not reach the "
      "simulator. Give this copy's cell a name no other copy uses and both will "
      "be built the way you asked.",
      e_sheet, e_inst, e_new, e_inst, e_set);
    statusmsg(note, 2);
  }
  my_free(_ALLOC_ID_, &settings);
  my_free(_ALLOC_ID_, &key);
}

/* issue 2454: while it stands, the symbol each instance's `schematic` attribute names, by instance:
 * get_additional_symbols(1) notes it for sheet_blocks() (-1: the instance names none).
 * additional_symbol_skip: the symbols of the window it does not look at, by symbol */
static int *additional_symbol_of = NULL;
static char *additional_symbol_skip = NULL;

/* what = 1: start
 * what = 0 : end : should NOT be called if match_symbol() has been executed between start & end
 */
void get_additional_symbols(int what)
{
  int i;
  static int num_syms; /* no context switch between start and end so it is safe */
  Int_hashentry *found;
  Int_hashtable sym_table = {NULL, 0};
  struct stat buf;
  int is_gen = 0;

  if(what == 1) { /* start */
    int_hash_init(&sym_table, HASHSIZE);
    num_syms = xctx->symbols;
    for(i = 0; i < xctx->symbols; ++i) {
      if(additional_symbol_skip && additional_symbol_skip[i]) continue;
      int_hash_lookup(&sym_table, xctx->sym[i].name, i, XINSERT);
    }
    /* handle instances with "schematic=..." attribute (polymorphic symbols) */
    for(i=0;i<xctx->instances; ++i) {
      char *spice_sym_def = NULL;
      char *vhdl_sym_def = NULL;
      char *verilog_sym_def = NULL;
      char *spectre_sym_def = NULL;
      char *default_schematic = NULL;
      char *sch = NULL;
      const char *auto_sch = NULL;
      char symbol_base_sch[PATH_MAX] = "";
      size_t schematic_token_found = 0;

      if(xctx->inst[i].ptr < 0) continue;
      dbg(1, "get_additional_symbols(): inst=%d (%s) sch=%s\n",i, xctx->inst[i].name,  sch);
      /* copy instance based *_sym_def attributes to symbol */
      my_strdup(_ALLOC_ID_, &spice_sym_def, get_tok_value(xctx->inst[i].prop_ptr,"spice_sym_def",6));
      my_strdup(_ALLOC_ID_, &spectre_sym_def, get_tok_value(xctx->inst[i].prop_ptr,"spectre_sym_def",6));
      my_strdup(_ALLOC_ID_, &verilog_sym_def, get_tok_value(xctx->inst[i].prop_ptr,"verilog_sym_def",4));
      my_strdup(_ALLOC_ID_, &vhdl_sym_def, get_tok_value(xctx->inst[i].prop_ptr,"vhdl_sym_def",4));

      /* resolve schematic=generator.tcl( @n ) where n=11 is defined in instance attrs */
      my_strdup2(_ALLOC_ID_, &sch, get_tok_value(xctx->inst[i].prop_ptr,"schematic", 6));
      dbg(1, "get_additional_symbols(): schematic=%s\n", sch);
      schematic_token_found = xctx->tok_size;

      /* ISSUE 1201. The copy did not name a cell body of its own -- so ask
       * whether the netlister should name one for it. auto_spec_name() answers
       * NULL for everything except the one shape this issue is about, and
       * always NULL outside a SPICE netlist run. When it does answer, the name
       * takes exactly the route a hand-typed one takes from here on: the file
       * of that name does not exist, so the fallback three lines below points
       * the new symbol block at the cell's own drawing, and parent_prop_ptr
       * further down feeds THIS copy's settings into it. That is the whole
       * mechanism; nothing new was needed for it. */
      if(!schematic_token_found) {
        auto_sch = auto_spec_name(i);
        if(auto_sch && auto_sch[0]) {
          my_strdup2(_ALLOC_ID_, &sch, auto_sch);
          schematic_token_found = strlen(auto_sch);
        }
      }

      my_strdup2(_ALLOC_ID_, &sch, translate3(sch, 1, xctx->inst[i].prop_ptr, NULL, NULL, NULL));
      dbg(1, "  get_additional_symbols(): sch=%s tok_size= %ld\n", sch, xctx->tok_size);

      my_strdup2(_ALLOC_ID_, &sch, tcl_hook2(
         str_replace(sch, "@symname", get_cell(xctx->inst[i].name, 0), '\\', -1)));
      dbg(1, "  get_additional_symbols(): sch=%s\n", sch);

      /* schematic does not exist */
      if(sch[0] && stat(abs_sym_path(sch, ""), &buf)) {
        my_snprintf(symbol_base_sch, PATH_MAX, "%s.sch", get_cell(xctx->sym[xctx->inst[i].ptr].name, 9999));
        dbg(1, "get_additional_symbols(): schematic not existing\n");
        dbg(1, "using: %s\n", symbol_base_sch);
      }
      if(schematic_token_found && sch[0]) { /* `schematic` token exists  and a schematic is specified */
        int j;
        char *sym = NULL;
        char *symname_attr = NULL;
        int ignore_schematic = 0;
        xSymbol *symptr = xctx->inst[i].ptr + xctx->sym;

        my_strdup2(_ALLOC_ID_, &default_schematic, get_tok_value(symptr->prop_ptr,"default_schematic",0));
        ignore_schematic = !strcmp(default_schematic, "ignore");

        /* GUARD AS-CLASH, issue 1212. Asked HERE and not earlier because `sch`
         * has only just become the name that will really be used: an @
         * substitution or a generator is resolved a few lines above, and those
         * are exactly the shapes the design walk had to skip. It says nothing
         * unless this name is one this same run minted for a copy that asked
         * for different settings. */
        auto_spec_clash_check(i, sch);

        dbg(1, "get_additional_symbols(): inst=%d, sch=%s instname=%s\n", i, sch, xctx->inst[i].instname);
        dbg(1, "get_additional_symbols(): current_name=%s\n", xctx->current_name);

        is_gen = is_generator(sch);

        if(is_gen) {
          my_strdup2(_ALLOC_ID_, &sym, sch);
          dbg(1, "get_additional_symbols(): generator\n");
        } else {
          my_strdup2(_ALLOC_ID_, &sym, add_ext(rel_sym_path(sch), ".sym"));
        }

        /* get_cell() returns "" whenever the basename is nothing but an extension --
         * `schematic=foo/` yields sym == "foo/.sym", and get_trailing_path()
         * (token.c:1434-1440) NUL-terminates at the '.' and then returns the text after
         * the '/'. Measured reachable: that instance logs `has_included_subcircuit: :`
         * with an empty cell name. Unquoted, the empty symname would swallow the whole
         * " symref=..." that follows and translate3() would resolve @symname to the
         * symref and @symref to nothing. Issue 0183. */
        my_mstrcat_tok(_ALLOC_ID_, &symname_attr, "symname", get_cell(sym, 0), NULL);
        my_mstrcat(_ALLOC_ID_, &symname_attr, " symref=", get_sym_name(i, 9999, 1, 1), NULL);
        my_strdup(_ALLOC_ID_, &spice_sym_def,
            translate3(spice_sym_def, 1, xctx->inst[i].prop_ptr,
                                         symptr->templ,
                                         symname_attr, NULL));
        my_strdup(_ALLOC_ID_, &spectre_sym_def,
            translate3(spectre_sym_def, 1, xctx->inst[i].prop_ptr,
                                         symptr->templ,
                                         symname_attr, NULL));
        my_free(_ALLOC_ID_, &symname_attr);
        /* if instance symbol has default_schematic set to ignore copy the symbol anyway, since
         * the base symbol will not be netlisted by *_block_netlist() */
        found = ignore_schematic ? NULL : int_hash_lookup(&sym_table, sym, 0, XLOOKUP);
        if(!found) {
          j = xctx->symbols;
          int_hash_lookup(&sym_table, sym, j, XINSERT);
          dbg(1, "get_additional_symbols(): adding symbol %s\n", sym);
          check_symbol_storage();
          /* upstream 88ee177a8: check_symbol_storage() may realloc xctx->sym,
           * moving the block symptr points into */
          symptr = xctx->inst[i].ptr + xctx->sym;
          copy_symbol(&xctx->sym[j], symptr);
          xctx->sym[j].base_name = symptr->name;
          my_strdup(_ALLOC_ID_, &xctx->sym[j].name, sym);

          /* GUARD AS-STRIP, issue 1227. The copy's settings as this new cell
           * body is allowed to see them. For a body the DESIGNER named this is
           * the property string untouched, byte for byte -- explicit beats
           * implicit and no shipped deck moves. For one XSCHEM named by itself,
           * the settings it has just told the designer it could not use are
           * taken out, so they fall back to the symbol's own default instead of
           * walking into the deck as `sky130_fd_pr__` with no device after it.
           * See lost_attrs_strip_unusable() in token.c for the measurement. */
          if(auto_sch && auto_sch[0]) {
            char *stripped = NULL;
            lost_attrs_strip_unusable(i, &stripped);
            my_strdup(_ALLOC_ID_, &xctx->sym[j].parent_prop_ptr, stripped);
            my_free(_ALLOC_ID_, &stripped);
          } else {
            my_strdup(_ALLOC_ID_, &xctx->sym[j].parent_prop_ptr, xctx->inst[i].prop_ptr);
          }
          /* the copied symbol will not inherit the default_schematic attribute otherwise it will also
           * be skipped */
          if(default_schematic) {
            my_strdup(_ALLOC_ID_, &xctx->sym[j].prop_ptr,
              subst_token(xctx->sym[j].prop_ptr, "default_schematic", NULL)); /* delete attribute */
          }
          /* if symbol has no corresponding schematic file use symbol base schematic */
          if(!is_gen && symbol_base_sch[0]) {
            my_strdup(_ALLOC_ID_, &xctx->sym[j].prop_ptr,
              subst_token(xctx->sym[j].prop_ptr, "schematic", symbol_base_sch));
          }
          if(spice_sym_def) {
             my_strdup(_ALLOC_ID_, &xctx->sym[j].prop_ptr,
               subst_token(xctx->sym[j].prop_ptr, "spice_sym_def", spice_sym_def));
          }
          if(spectre_sym_def) {
             my_strdup(_ALLOC_ID_, &xctx->sym[j].prop_ptr,
               subst_token(xctx->sym[j].prop_ptr, "spectre_sym_def", spectre_sym_def));
          }
          if(verilog_sym_def) {
             my_strdup(_ALLOC_ID_, &xctx->sym[j].prop_ptr,
               subst_token(xctx->sym[j].prop_ptr, "verilog_sym_def", verilog_sym_def));
          }
          if(vhdl_sym_def) {
             my_strdup(_ALLOC_ID_, &xctx->sym[j].prop_ptr,
               subst_token(xctx->sym[j].prop_ptr, "vhdl_sym_def", vhdl_sym_def));
          }
          xctx->symbols++;
        } else {
         j = found->value;
        }
        if(additional_symbol_of) additional_symbol_of[i] = j; /* issue 2454 */
        my_free(_ALLOC_ID_, &sym);
        my_free(_ALLOC_ID_, &default_schematic);
      } /* if(xctx->tok_size && sch[0]) */
      my_free(_ALLOC_ID_, &sch);
      my_free(_ALLOC_ID_, &spice_sym_def);
      my_free(_ALLOC_ID_, &spectre_sym_def);
      my_free(_ALLOC_ID_, &vhdl_sym_def);
      my_free(_ALLOC_ID_, &verilog_sym_def);
    } /* for(i=0;i<xctx->instances; ++i) */
    int_hash_free(&sym_table);
  } else { /* end */
    for(i = xctx->symbols - 1; i >= num_syms; --i) {
      remove_symbol(i);
    }
    xctx->symbols = num_syms;
  }
}

/* does symbol `k` have a block in a netlist of the format `fmt`?
 *   BLOCK_NONE    the netlister passes it by
 *   BLOCK_EMPTY   it takes its cell name, and nothing is written (<format>_primitive, no format)
 *   BLOCK_THERE   it is written
 * What the loop over the symbols in global_*_netlist() asks, in its order. */
#define BLOCK_NONE 0
#define BLOCK_EMPTY 1
#define BLOCK_THERE 2
static int block_of_symbol(int k, int fmt, int lvs_ignore)
{
  xSymbol *sym = xctx->sym + k;
  unsigned int ign;
  const char *prim = NULL;
  const char *libs;

  switch(fmt) {
    case CAD_SPICE_NETLIST:   ign = SPICE_IGNORE | SPICE_SHORT; prim = "spice_primitive"; break;
    /* (global_spectre_netlist() asks the SPICE flags here: the block of a symbol with spectre_ignore is
     * written, and nothing calls it) */
    case CAD_SPECTRE_NETLIST: ign = SPICE_IGNORE | SPICE_SHORT; prim = "spectre_primitive"; break;
    case CAD_VERILOG_NETLIST: ign = VERILOG_IGNORE | VERILOG_SHORT; prim = "verilog_primitive"; break;
    case CAD_VHDL_NETLIST:    ign = VHDL_IGNORE | VHDL_SHORT; prim = "vhdl_primitive"; break;
    default:                  ign = TEDAX_IGNORE | TEDAX_SHORT; break;
  }
  if(sym->flags & ign) return BLOCK_NONE;
  if(lvs_ignore && (sym->flags & LVS_IGNORE)) return BLOCK_NONE;
  if(!sym->name || !sym->type || strcmp(sym->type, "subcircuit")) return BLOCK_NONE;
  if(!strcmp(get_tok_value(sym->prop_ptr, "default_schematic", 0), "ignore")) return BLOCK_NONE;
  libs = tclgetvar("xschem_libs");
  if(libs && libs[0]) { /* (asked only where there are any: each symbol's path is worked out in Tcl) */
    char *abs_path = NULL;
    int there;

    /* (a copy: abs_sym_path() answers Tcl's result, and check_lib() evaluates Tcl) */
    my_strdup2(_ALLOC_ID_, &abs_path, abs_sym_path(sym->name, ""));
    there = check_lib(1, abs_path);
    my_free(_ALLOC_ID_, &abs_path);
    if(!there) return BLOCK_NONE;
  }
  if(prim && !strboolcmp(get_tok_value(sym->prop_ptr, prim, 0), "true")) return BLOCK_EMPTY;
  if((fmt == CAD_SPICE_NETLIST || fmt == CAD_SPECTRE_NETLIST) &&
     !get_tok_value(sym->prop_ptr, "format", 0)[0]) return BLOCK_EMPTY;
  return BLOCK_THERE;
}

/* the cells placed on the sheets a walk has been on: the cell name -> the level of the highest sheet
 * it is placed on, a blank, the symbol's name */
static Str_hashtable walk_cells = {NULL, 0};

/* THE SYMBOL THE BLOCK OF EACH INSTANCE OF THE SHEET IS WRITTEN FROM, as the netlister finds it
 * (issue 2454). One block is written for a CELL name (get_cell()), from the first symbol of
 * that name in the netlister's table: the symbols placed, then those get_additional_symbols() makes
 * for a `schematic` attribute. For each instance:
 *   named[i]  the symbol its `schematic` attribute names; -1 where it names none
 *   block[i]  the symbol the block of its cell name is written from; -1 where there is none
 * The window's own table can hold more than the netlister's: the symbols of sheets a walk went down
 * to, and of placements deleted since. The netlister reads its symbols anew, so they are passed
 * by here: the order is the one of the placements. Not so with the undo in memory or
 * `keep_symbols`: there the netlister has the window's table (see erc_name_share()).
 * walk: 0 this sheet alone; SHEET_WALK_FROM, SHEET_WALK_BELOW: the sheets of a walk down the
 * hierarchy are asked one after the other, and a cell placed on one of them is known on the next,
 * unless that one lies deeper: the walk goes down one branch to its end, the netlister takes level
 * after level.
 * The symbols made stay until sheet_blocks_end(). */
#define SHEET_WALK_FROM 1
#define SHEET_WALK_BELOW 2
static void sheet_blocks(int *named, int *block, int fmt, int walk)
{
  int i, j, k, ns = xctx->symbols, n = xctx->instances;
  int lvs_ignore = tclgetboolvar("lvs_ignore");
  int all = xctx->undo_type || tclgetboolvar("keep_symbols");
  char *skip = NULL;
  char *cell = NULL;
  int *order, norder = 0;
  Int_hashtable cells = {NULL, 0};
  Int_hashentry *e;
  Str_hashentry *w;

  order = my_malloc(_ALLOC_ID_, (ns + 1) * sizeof(int));
  if(walk == SHEET_WALK_FROM) {
    str_hash_free(&walk_cells);
    str_hash_init(&walk_cells, HASHSIZE);
  }
  if(all) {
    for(k = 0; k < ns; ++k) order[norder++] = k;
  } else {
    skip = my_malloc(_ALLOC_ID_, ns + 1);
    memset(skip, 1, ns + 1);
    if(walk == SHEET_WALK_BELOW && walk_cells.table) for(k = 0; k < ns; ++k) {
      if(!xctx->sym[k].name || xctx->sym[k].base_name) continue;
      w = str_hash_lookup(&walk_cells, get_cell(xctx->sym[k].name, 0), "", XLOOKUP);
      if(w && atoi(w->value) <= xctx->currsch && !strcmp(strchr(w->value, ' ') + 1, xctx->sym[k].name)) {
        skip[k] = 0;
        order[norder++] = k;
      }
    }
    for(i = 0; i < n; ++i) {
      j = xctx->inst[i].ptr;
      if(j < 0 || !skip[j]) continue;
      skip[j] = 0;
      order[norder++] = j;
    }
  }
  for(i = 0; i < n; ++i) named[i] = -1;
  additional_symbol_of = named;
  additional_symbol_skip = skip;
  get_additional_symbols(1);
  additional_symbol_skip = NULL;
  additional_symbol_of = NULL;
  int_hash_init(&cells, HASHSIZE);
  for(k = 0; k < norder + xctx->symbols - ns; ++k) {
    j = k < norder ? order[k] : ns + k - norder;
    if(!xctx->sym[j].name) continue;
    my_strdup2(_ALLOC_ID_, &cell, get_cell(xctx->sym[j].name, 0));
    if(int_hash_lookup(&cells, cell, 0, XLOOKUP) || !block_of_symbol(j, fmt, lvs_ignore)) continue;
    int_hash_lookup(&cells, cell, j, XINSERT);
    if(walk && k < norder) {
      w = str_hash_lookup(&walk_cells, cell, "", XLOOKUP);
      if(!w || atoi(w->value) > xctx->currsch) {
        char level[40];
        char *value = NULL;

        my_snprintf(level, S(level), "%d ", xctx->currsch);
        my_mstrcat(_ALLOC_ID_, &value, level, xctx->sym[j].name, NULL);
        str_hash_lookup(&walk_cells, cell, value, XINSERT);
        my_free(_ALLOC_ID_, &value);
      }
    }
  }
  for(i = 0; i < n; ++i) {
    block[i] = -1;
    j = named[i] >= 0 ? named[i] : xctx->inst[i].ptr;
    if(j < 0 || !xctx->sym[j].name) continue;
    e = int_hash_lookup(&cells, get_cell(xctx->sym[j].name, 0), 0, XLOOKUP);
    if(e) block[i] = e->value;
  }
  int_hash_free(&cells);
  my_free(_ALLOC_ID_, &cell);
  my_free(_ALLOC_ID_, &skip);
  my_free(_ALLOC_ID_, &order);
}

static void sheet_blocks_end(void)
{
  get_additional_symbols(0);
}

/* ISSUE 2454: WHERE THE NETLIST TAKES THE DEFINITION OF EACH BLOCK OF THE SHEET FROM, for the
 * windows that name it (`xschem instance_definitions`). A text on an instance (`attr`:
 * spice_sym_def, spectre_sym_def, verilog_sym_def, vhdl_sym_def) reaches the netlist only
 * through the symbol get_additional_symbols() makes for a `schematic` attribute; the block of
 * every other instance is written from its symbol. So that function is asked, not its rule
 * written a second time (sheet_blocks()). Tcl's result is a list with one element for each instance:
 *   {from of why by}
 *   from  sheet      no text: the schematic (or whatever stands for it) is written
 *         symbol     the text on the symbol `of`
 *         instance   the text on the instance number `of`, which is another one where two
 *                    instances name one cell: the first of them makes the block
 *   why   the instance carries a text that is NOT used; {} where it carries none or it is used
 *         none       it has no `schematic` attribute
 *         empty      it has one, with nothing in it
 *         taken      the schematic it names has the cell name of the block of the symbol, or of the
 *                    instance number, `by`
 *         left       (a text or none) the netlist holds no block of it at all: its symbol is left
 *                    out; `by` is `ignore` where that is its default_schematic=ignore, which an
 *                    instance that names a schematic gets round
 * `walk` as in sheet_blocks(): a text in the block of another sheet is not seen. */
void instance_definitions(const char *attr, int walk)
{
  int i, j, w, fmt, lvs_ignore, n = xctx->instances;
  int *named, *block, *maker, *state;
  unsigned int ign;
  Tcl_DString ds, one;
  char num[40];

  if(n <= 0 || additional_symbol_of) {
    if(walk == SHEET_WALK_FROM) str_hash_free(&walk_cells);
    Tcl_ResetResult(interp);
    return;
  }
  fmt = !strcmp(attr, "spice_sym_def") ? CAD_SPICE_NETLIST :
        !strcmp(attr, "spectre_sym_def") ? CAD_SPECTRE_NETLIST :
        !strcmp(attr, "verilog_sym_def") ? CAD_VERILOG_NETLIST :
        !strcmp(attr, "vhdl_sym_def") ? CAD_VHDL_NETLIST : CAD_TEDAX_NETLIST;
  /* (an instance of such a symbol is not called either, whatever schematic it names) */
  ign = fmt == CAD_SPICE_NETLIST ? SPICE_IGNORE | SPICE_SHORT : fmt == CAD_SPECTRE_NETLIST ? SPECTRE_IGNORE | SPECTRE_SHORT :
        fmt == CAD_VERILOG_NETLIST ? VERILOG_IGNORE | VERILOG_SHORT : fmt == CAD_VHDL_NETLIST ? VHDL_IGNORE | VHDL_SHORT :
        TEDAX_IGNORE | TEDAX_SHORT;
  lvs_ignore = tclgetboolvar("lvs_ignore");
  named = my_malloc(_ALLOC_ID_, n * sizeof(int));
  block = my_malloc(_ALLOC_ID_, n * sizeof(int));
  sheet_blocks(named, block, fmt, walk);
  /* the first instance that names each symbol made */
  maker = my_malloc(_ALLOC_ID_, (xctx->symbols + 1) * sizeof(int));
  state = my_malloc(_ALLOC_ID_, (xctx->symbols + 1) * sizeof(int));
  for(j = 0; j < xctx->symbols; ++j) maker[j] = state[j] = -1;
  for(i = n - 1; i >= 0; --i) {
    if(named[i] >= 0 && xctx->sym[named[i]].base_name) maker[named[i]] = i;
  }
  Tcl_DStringInit(&ds);
  for(i = 0; i < n; ++i) {
    const char *from = "sheet", *why = "";
    int own = 0;     /* the instance carries a text */
    int of = -1, m, k;

    j = named[i] >= 0 ? named[i] : xctx->inst[i].ptr;
    w = block[i] >= 0 ? block[i] : j;
    m = w >= 0 ? maker[w] : -1;
    if(attr[0]) own = get_tok_value(xctx->inst[i].prop_ptr, attr, 0)[0] != '\0';
    /* (the texts are read where the symbol made has them from: that symbol may be left from
     * a netlist that kept its symbols, made before an edit) */
    if(m >= 0) w = xctx->inst[m].ptr;
    if(attr[0]) {
      /* (one that is empty once its Tcl is worked out does not take the place of the symbol's) */
      if(m >= 0 && get_tok_value(xctx->inst[m].prop_ptr, attr, 0)[0]) {
        from = "instance";
        of = m;
      } else if(w >= 0 && get_tok_value(xctx->sym[w].prop_ptr, attr, 0)[0]) {
        from = "symbol";
      }
    }
    k = block[i] >= 0 ? block[i] : j;
    if(k >= 0 && state[k] < 0) state[k] = block_of_symbol(k, fmt, lvs_ignore);
    if(k >= 0 && (state[k] != BLOCK_THERE || (xctx->inst[i].ptr >= 0 && (xctx->sym[xctx->inst[i].ptr].flags & ign)))) {
      why = "left";
    } else if(own && k >= 0 && !(from[0] == 'i' && of == i)) {
      if(named[i] >= 0) why = "taken";
      else {
        get_tok_value(xctx->inst[i].prop_ptr, "schematic", 6);
        why = xctx->tok_size ? "empty" : "none";
      }
    }
    Tcl_DStringInit(&one);
    Tcl_DStringAppendElement(&one, from);
    if(from[0] == 'i') {
      my_snprintf(num, S(num), "%d", of);
      Tcl_DStringAppendElement(&one, num);
    } else {
      Tcl_DStringAppendElement(&one, w >= 0 && xctx->sym[w].name ? xctx->sym[w].name : "");
    }
    Tcl_DStringAppendElement(&one, why);
    if(why[0] == 't' && m >= 0) {
      my_snprintf(num, S(num), "%d", m);
      Tcl_DStringAppendElement(&one, num);
    } else if(why[0] == 'l') {
      Tcl_DStringAppendElement(&one,
        strcmp(get_tok_value(xctx->sym[k].prop_ptr, "default_schematic", 0), "ignore") ? "" : "ignore");
    } else {
      Tcl_DStringAppendElement(&one, why[0] == 't' && xctx->sym[w].name ? xctx->sym[w].name : "");
    }
    Tcl_DStringAppendElement(&ds, Tcl_DStringValue(&one));
    Tcl_DStringFree(&one);
  }
  sheet_blocks_end();
  my_free(_ALLOC_ID_, &named);
  my_free(_ALLOC_ID_, &block);
  my_free(_ALLOC_ID_, &maker);
  my_free(_ALLOC_ID_, &state);
  Tcl_DStringResult(interp, &ds);
}

/* fallback = 1: if schematic attribute is set but file not existing fallback
 * to defaut symbol schematic (symname.sym -> symname.sch)
 * if inst == -1 use only symbol reference */
/* If 'ref' is a lib-qualified reference "lib/cell" whose schematic view exists
 * (<libpath>/<cell>/schematic/<cell>.sch), return its absolute path, else "".
 * Thin wrapper over the Tcl resolver (library-manager Phase 4). Lets descend and
 * the schematic= override target the cell's schematic VIEW rather than ext-swap
 * the symbol-view path. See doc/claude/code_analysis/library_manager_design.md.
 *
 * ⚠ `ref` IS `.sch` TEXT AND MUST NOT BE CONCATENATED INTO THE SCRIPT -- issue
 * 0827. It used to be spelled
 *     my_snprintf(c, S(c), "cellview_path {%s} schematic", ref); tcleval(c);
 * and both call sites below hand it attacker-controlled bytes: the instance's
 * `schematic=` property value, and the symbol's own name. `\}` is the `.sch`
 * format's OWN escape for a literal brace, so a WELL-FORMED sheet closed the
 * group and the rest of the attribute RAN AS TCL. Driven: ONE mailed `.sch`
 * referencing examples/rlc.sym (which ships with xschem) executed `exec touch`
 * on a plain `xschem descend -inst x1`, --nogui, no dialog. The second door
 * (sym->name) needs an EMBEDDED subcircuit symbol -- a disk symbol whose name
 * carries `}` cannot reach it, because the load falls back to missing.sym and
 * descend_schematic()'s type guard refuses a non-subcircuit -- and was driven
 * too. tcl_call() (util.c) hands `ref` over as a variable; one wrapper, both
 * doors. The PATH_MAX+100 buffer and its silent mid-escape truncation go with
 * it. Rows CVP01-CVP07 in tests/headless/test_raw_read_dispatch.tcl. */
static const char *cellview_sch_path(const char *ref)
{
  return tcl_call("cellview_path", ref ? ref : "", NULL, "schematic");
}

/* ISSUES 1228 / 0979 -- THE ONE PLACE THIS SENTENCE IS WRITTEN.
 * Ruling D5-4: a user-facing sentence is minted in ONE place and rendered by its
 * callers. The two renderings live a few lines apart in get_sch_from_sym(): the
 * question asked when there is a screen to ask it on, and the status line left
 * behind when there is not. A reader would otherwise assume the wording belongs
 * next to the dialog -- it cannot, because the headless path has to say the same
 * thing, and until issue 0979 the headless path said nothing at all.
 * Facts only, ninth-grade English, no internal vocabulary. The tail that says
 * WHAT HAPPENED NEXT ("opened the cell's own schematic instead" / "nothing was
 * opened") belongs to the caller, because only the caller knows. */
static void descend_view_missing_sentence(char *out, size_t len, const char *instname,
                                          const char *want, const char *base)
{
  if(instname && instname[0]) {
    my_snprintf(out, len,
      "The copy named %s on this sheet is set to open the schematic file %s, but that "
      "file is not there. This cell's own schematic file is %s.",
      instname, want ? want : "", base ? base : "");
  } else {
    my_snprintf(out, len,
      "A copy on this sheet is set to open the schematic file %s, but that file is not "
      "there. This cell's own schematic file is %s.",
      want ? want : "", base ? base : "");
  }
}

/* ISSUE 1228. The cell's OWN schematic file, worked out from the symbol alone.
 * Lifted verbatim out of get_sch_from_sym()'s tail, and the lift is what makes the
 * sentence above possible: the question can now NAME the file it is offering
 * instead of asking about a file the person cannot see.
 * A reader would otherwise assume this only ever runs when nothing else resolved.
 * It now also runs to BUILD A SENTENCE, before anything has been decided -- so it
 * must stay free of side effects on xctx and on `filename`. */
static void get_base_sch_from_sym(char *out, xSymbol *sym, int web_url)
{
  const char *symname_tcl = tcl_hook2(sym->name);
  const char *cv;
  struct stat buf;

  if(is_generator(symname_tcl)) my_strncpy(out, symname_tcl, PATH_MAX);
  /* lib-qualified symbol: its schematic lives in the cell's schematic view */
  else if(!web_url && (cv = cellview_sch_path(sym->name))[0]) my_strncpy(out, cv, PATH_MAX);
  else if(tclgetboolvar("search_schematic")) {
    /* for schematics referenced from web symbols do not build absolute path */
    if(web_url) my_strncpy(out, add_ext(sym->name, ".sch"), PATH_MAX);
    else my_strncpy(out, abs_sym_path(sym->name, ".sch"), PATH_MAX);
  } else {
    /* for schematics referenced from web symbols do not build absolute path */
    if(web_url) my_strncpy(out, add_ext(sym->name, ".sch"), PATH_MAX);
    else {
      if(!stat(abs_sym_path(sym->name, ""), &buf)) /* symbol exists. pretend schematic exists too ... */
        my_strncpy(out, add_ext(abs_sym_path(sym->name, ""), ".sch"), PATH_MAX);
      else /* ... symbol does not exist (instances with schematic=... attr) so can not pretend that */
        my_strncpy(out, abs_sym_path(sym->name, ".sch"), PATH_MAX);
    }
  }
}

static void descend_refusal_say(const char *code, const char *detail, const char *brief, const char *whole);

static int descend_not_a_schematic(FILE *fd);

/* issues 2009, 2010: WHERE THE FILE get_sch_from_sym() ANSWERED LAST CAME FROM, for the words of
 * descend_no_sch_file(): 0 the cell's own schematic, 1 the `schematic` attribute of the block, 2
 * the `schematic` attribute of its symbol, 3 a view picked in the form Descend; and the
 * attribute's value as it was read (after its Tcl, if it holds any, was evaluated). Written at
 * the end of get_sch_from_sym(), read by descend_no_sch_file(), which descend_schematic() calls
 * right after it. */
static int descend_sch_origin = 0;
/* issue 2038: the whole sentence of a way down that took the cell's own schematic after `Yes`, kept
 * from get_sch_from_sym() until the sheet is opened (descend_schematic(), after the load); "" when
 * none waits */
static char descend_fallback_whole[2 * PATH_MAX + 512] = "";
/* issue 2119: THE WAY DOWN TOOK THE CELL'S OWN SCHEMATIC IN PLACE OF A FILE THAT A `schematic`
 * ATTRIBUTE NAMES AND THAT IS NOT THERE (after `Yes` at the question, or with no display, where
 * nobody is asked). Set by get_sch_from_sym(), read where descend_schematic() writes the way
 * down to the session log: the line is then `xschem descend -own -inst <name>`, which takes the
 * cell's own schematic again without the question. The plain line, given again from the log,
 * went down into the file that is not there and ended one level down on an empty sheet. */
static int descend_took_own = 0;
static char descend_sch_value[PATH_MAX] = "";
static char descend_sch_base[PATH_MAX] = ""; /* the cell's own schematic file, where an attribute named another */

/* issue 2009: 1 when the way down can open this schematic file: it is there, it is not a folder, it
 * can be read, asked the way the load opens it (my_fopen(), load_schematic()), and it can be a
 * schematic (issue 2010: descend_not_a_schematic()). */
static int descend_sch_file_opens(const char *f)
{
  struct stat sb;
  FILE *fd;
  int notsch;
  if(!f || !f[0] || stat(f, &sb) || S_ISDIR(sb.st_mode)) return 0;
  fd = my_fopen(f, fopen_read_mode);
  if(!fd) return 0;
  notsch = S_ISREG(sb.st_mode) ? descend_not_a_schematic(fd) : 0;
  fclose(fd);
  return !notsch;
}

/* issue 2037: WHAT THE WAY DOWN OF A HAND MAKES OF THE SCHEMATIC FILE f. 0: it is opened (also a
 * generator and a sheet of the web, which are no files to ask for); 1: it is not there; 2: it is
 * there and cannot be read (asked the way the load opens it); 3: it holds something and no record
 * of a schematic (descend_not_a_schematic()); 4: it is a folder. ONE test for two askers: the
 * refusal (descend_no_sch_file()) and the mark on the `View:` line of the form `Descend into ...`
 * (`xschem descend_file_state`, hi_descend_dlg_pathtext, src/xschem.tcl), so that the form cannot
 * mark a file the way down opens, nor show unmarked a file it refuses. Reads only. */
int descend_sch_file_state(const char *f)
{
  struct stat sb;
  FILE *fd;
  int notsch;
  if(!f || !f[0]) return 0;
  if(is_generator(f) || is_from_web(f) || (xctx && is_from_web(xctx->current_dirname))) return 0;
  if(stat(f, &sb)) return 1;
  if(S_ISDIR(sb.st_mode)) return 4;
  fd = my_fopen(f, fopen_read_mode);
  if(!fd) return 2;
  /* (only a plain file is read: a pipe or a device is left to the load, as before) */
  notsch = S_ISREG(sb.st_mode) ? descend_not_a_schematic(fd) : 0;
  fclose(fd);
  return notsch ? 3 : 0;
}

/* issue 2009: THE WORDS OF THE REFUSAL FOR A BLOCK WHOSE `schematic` ATTRIBUTE NAMES A FILE THAT IS
 * NOT THERE. The short form (the status line, the way out first) and the whole sentence (the Command
 * window): they name the block, the attribute's value and the file that is not there.
 * on_inst: 1 the attribute stands on the block itself (it can be cleared there); 0 on its symbol;
 * 2 no attribute: a view picked in the form Descend, whose file went away.
 * base_ok: the cell's own schematic is there, so clearing the attribute is a way down. */
static void descend_attr_missing_words(char *brief, size_t blen, char *whole, size_t wlen,
     const char *iname, const char *value, const char *file, const char *basefile, int on_inst, int base_ok)
{
  const char *tail = strrchr(file, '/');
  const char *btail = strrchr(basefile, '/');
  tail = tail ? tail + 1 : file;
  btail = btail ? btail + 1 : basefile;
  if(on_inst == 2) {
    my_snprintf(brief, blen, "Not going down: pick another view of '%s' in the form. %s is not there.",
                iname, tail);
    my_snprintf(whole, wlen, "Descend: not going down. The view picked for block '%s' is not there: %s. "
                "Pick another view in the form Descend, then go down again. Nothing was opened; the sheet "
                "is as it was.", iname, file);
  } else if(on_inst && base_ok) {
    my_snprintf(brief, blen, "Not going down: correct or clear 'schematic' on '%s' (q). It names %s, "
                "which is not there.", iname, tail);
    my_snprintf(whole, wlen, "Descend: not going down. The 'schematic' attribute of block '%s' names %s, and "
                "that file is not there: %s. Correct the attribute (q) so that it names a schematic that is "
                "there, or clear it to go down into the cell's own schematic (%s), then go down again. "
                "Nothing was opened; the sheet is as it was.", iname, value, file, btail);
  } else if(on_inst) {
    my_snprintf(brief, blen, "Not going down: correct 'schematic' on '%s' (q). It names %s, "
                "which is not there.", iname, tail);
    my_snprintf(whole, wlen, "Descend: not going down. The 'schematic' attribute of block '%s' names %s, and "
                "that file is not there: %s. Correct the attribute (q) so that it names a schematic that is "
                "there, then go down again. (The cell's own schematic, %s, cannot be opened either.) "
                "Nothing was opened; the sheet is as it was.", iname, value, file, btail);
  } else {
    my_snprintf(brief, blen, "Not going down: set 'schematic' on '%s' (q) to a file that is there. Its "
                "symbol names %s, which is not there.", iname, tail);
    my_snprintf(whole, wlen, "Descend: not going down. The symbol of block '%s' names the schematic %s (its "
                "'schematic' attribute), and that file is not there: %s. Give '%s' a 'schematic' attribute "
                "of its own that names a schematic that is there (q), or correct the symbol's, then go down "
                "again. Nothing was opened; the sheet is as it was.", iname, value, file, iname);
  }
}

void get_sch_from_sym(char *filename, xSymbol *sym, int inst, int fallback)
{
  char *sch = NULL;
  char *str_tmp = NULL;
  int web_url = 0;
  struct stat buf;
  int file_exists=0;
  int cancel = 0;
  int is_gen = 0;
  char basefile[PATH_MAX];
  char sentence[2*PATH_MAX + 256];
  char msg[2*PATH_MAX + 512];
  int from_form = 0; /* issue 2009: the file is a view picked in the form Descend */
  int on_inst = 0;   /* issue 2009: the `schematic` attribute stands on the block itself */
  int origin = 0;    /* see descend_sch_origin */
  /* issue 2039: THE FORM OF A WALK THAT A HAND STARTS (fallback 2: `xschem descend -stay`). It is
   * refused all that the doors of a hand are refused, and it never takes the cell's own schematic
   * in place of a file that a `schematic` attribute names and that is not there: nothing is asked
   * in a walk, with or without a display, and the walk does not land on a sheet that the netlist
   * may not have been made from (issue 1233). Refused as `view-missing`, with its sentence. */
  int stay = (fallback == 2);
  /* issue 2119: the form a session log holds for a way down that took the cell's own schematic
   * (fallback 3: `xschem descend -own`): as the user's own way down, with the question answered
   * `Yes` where it would be asked */
  int own = (fallback == 3);

  my_strncpy(filename, "", PATH_MAX);
  basefile[0] = '\0';
  sentence[0] = '\0';
  descend_sch_origin = 0;
  descend_sch_value[0] = '\0';
  descend_sch_base[0] = '\0';

  if(inst >= xctx->instances) {
    dbg(0, "get_sch_from_sym() error: called with invalid inst=%d\n", inst);
    return;
  }

  if(!sym) {
    dbg(0, "get_sch_from_sym() error: called with NULL sym", inst);
    return;
  }

  /* get sch/sym name from parent schematic downloaded from web */
  if(is_from_web(xctx->current_dirname)) {
    web_url = 1;
  }

  dbg(1, "get_sch_from_sym(): current_dirname= %s\n", xctx->current_dirname);
  dbg(1, "get_sch_from_sym(): symbol %s inst=%d web_url=%d\n", sym->name, inst, web_url);
  /* resolve schematic=generator.tcl( @n ) where n=11 is defined in instance attrs */
  if(inst >=0 ) {
    /* hi_descend: one-shot transient view override (doc/claude/specs/hi_descend.md). When the Tcl
     * global hi_descend_view_path is non-empty, resolve THIS one descend into that exact
     * view file instead of the instance/symbol 'schematic' attribute -- so choosing a
     * non-default named view does not rewrite (and dirty) the instance. Single-use: it is
     * cleared immediately, and descend_schematic resolves the target instance before any
     * other get_sch_from_sym call, so netlisting / cellview / go_back callers are
     * unaffected. */
    const char *hi_ov = tclgetvar("hi_descend_view_path");
    if(hi_ov && hi_ov[0]) {
      my_strdup2(_ALLOC_ID_, &str_tmp, hi_ov);
      from_form = 1;
      Tcl_SetVar(interp, "hi_descend_view_path", "", TCL_GLOBAL_ONLY);
    } else {
      /* instance based symbol selection */
      /* resolve schematic=generator.tcl( @n ) where n=11 is defined in instance attrs */
      my_strdup2(_ALLOC_ID_, &str_tmp, get_tok_value(xctx->inst[inst].prop_ptr,"schematic", 6));
    }
    if(str_tmp[0]) on_inst = 1;
    if(str_tmp[0])
      my_strdup2(_ALLOC_ID_, &str_tmp, translate3(str_tmp, 1, xctx->inst[inst].prop_ptr, NULL, NULL, NULL));
    /*
     * my_strdup(_ALLOC_ID_, &str_tmp, translate3(get_tok_value(xctx->inst[inst].prop_ptr,"schematic", 6),
     *          1, xctx->inst[inst].prop_ptr, NULL, NULL, NULL));
     */
  }
  if(!str_tmp || !str_tmp[0]) my_strdup2(_ALLOC_ID_, &str_tmp,  get_tok_value(sym->prop_ptr, "schematic", 6));
  if(str_tmp && str_tmp[0]) { /* schematic attribute in symbol or instance was given */
    /* @symname in schematic attribute will be replaced with symbol name */
    my_strdup2(_ALLOC_ID_, &sch, tcl_hook2(str_replace(str_tmp, "@symname",
       get_cell(sym->name, 0), '\\', -1)));
    if(is_generator(sch)) { /* generator: return as is */
      my_strncpy(filename, sch, PATH_MAX);
      is_gen = 1;
      dbg(1, "get_sch_from_sym(): filename=%s\n", filename);
    } else { /* not generator */
      const char *cv;
      dbg(1, "get_sch_from_sym(): after tcl_hook2 sch=%s\n", sch);
      /* for schematics referenced from web symbols do not build absolute path */
      if(web_url) my_strncpy(filename, sch, PATH_MAX);
      /* a lib-qualified override (lib/cell) points at the cell's schematic view */
      else if((cv = cellview_sch_path(sch))[0]) my_strncpy(filename, cv, PATH_MAX);
      else my_strncpy(filename, abs_sym_path(sch, ""), PATH_MAX);
    }
  }

  /* ISSUE 1229 -- THE EXISTENCE TEST MUST NOT SIT BEHIND THE DISPLAY TEST.
   * This block used to open `if(has_x && fallback && ...)`, and file_exists was
   * assigned NOWHERE ELSE in the function. So with no display and fallback asked
   * for, file_exists stayed 0 and the base-schematic arm below fired even when the
   * copy's own schematic file WAS there -- a headless descend into a perfectly good
   * per-copy `schematic=` setting silently opened the cell's own sheet instead.
   * That was harmless only for as long as nothing could ask for the fallback
   * without a display; issue 1228 gives `xschem descend -fallback` exactly that, so
   * the two repairs have to land together.
   * A reader would otherwise assume this block is about the QUESTION. It is not:
   * the stat is the load-bearing half and the question is the optional half.
   * Netlisting passes fallback = 0, so none of this runs for it. */
  if(fallback && !is_gen && filename[0]) {
    file_exists = !stat(filename, &buf);
    /* the cell's own schematic file: for the sentence below, and for the words of a file that is
     * there and cannot be opened as a schematic (descend_attr_file_words()) */
    get_base_sch_from_sym(basefile, sym, web_url);
    if(!file_exists) {
      const char *iname = (inst >= 0 && xctx->inst[inst].instname) ? xctx->inst[inst].instname : "";
      const char *wantshort;
      const char *baseshort;
      /* The SENTENCE names the two files by file name, the dialog shows the full
       * paths underneath it as data. Not cosmetic: xctx->statusmsg_text is 256
       * bytes (xschem.h), and two absolute paths inside one sentence overflow it
       * and truncate the status line mid-word -- measured on this very fixture,
       * where "Opened the cell's own schematic instead." was cut to "Opened the c".
       * A sentence a person cannot finish reading is not plain English. */
      wantshort = strrchr(filename, '/');
      wantshort = wantshort ? wantshort + 1 : filename;
      baseshort = strrchr(basefile, '/');
      baseshort = baseshort ? baseshort + 1 : basefile;
      if(has_x || stay) {
        /* issue 2009: THE QUESTION IS ASKED ONLY WHERE `Yes` HAS A SHEET TO OPEN (the cell's own
         * schematic can be opened: a file that is there and can be read, a generator, a sheet of the
         * web). Where it has none the box stood before a refusal that was sure, so it is not asked
         * and the way down is refused here, with the file that was asked for in the sentence (for a
         * view picked in the form, from_form, the file the form's line named). The cell's own view
         * picked in the form goes on to descend_no_sch_file(), which names the file to make. */
        int base_ok = is_generator(basefile) || web_url || descend_sch_file_opens(basefile);
        int yes = 0;
        descend_view_missing_sentence(sentence, S(sentence), iname, wantshort, baseshort);
        if(base_ok && own) yes = 1; /* issue 2119: the session answered `Yes` here; nothing is asked */
        else if(base_ok && !stay) {
          my_snprintf(msg, S(msg),
            "%s\n\nThe file it is looking for:\n    %s"
            "\n\nThis cell's own schematic file:\n    %s"
            "\n\nDo you want to open this cell's own schematic instead?"
            "\n\nYes opens it.\nNo leaves you on the sheet you are on now."
            "\n\nTo change which schematic file this copy opens, edit the copy's "
            "'schematic' setting.", sentence, filename, basefile);
          /* two buttons, Yes and No: ask_save's third (Cancel) button meant the same
           * thing as No here and only made the choice ambiguous. issue 1230 */
          /* issue 2196: the box has a title of its own for the length of this question (it read
           * `Ask Save`, and nothing is saved here); ask_save reads ::ask_save_title */
          tclsetvar("ask_save_title", "Open the cell's own schematic?");
          tcl_call("ask_save", msg, NULL, "0");
          yes = !strcmp(tclresult(), "yes");
          tclsetvar("ask_save_title", "");
        } else if(!stay && from_form && !strcmp(filename, basefile)) yes = 1;
        if(!yes) {
          /* ISSUE 1230. Answering anything but Yes used to set fallback = 0 and LEAVE
           * `filename` pointing at the file that is not there; descend_schematic()
           * then loaded it, and because xctx->currsch is incremented BEFORE the load
           * the person ended up one level down on a blank page they had just declined.
           * Refusing has to mean opening nothing. The reason is recorded here so the
           * "has no schematic view" arm in descend_schematic() cannot overwrite it
           * with something that did not happen.
           * issue 2009: said the way the other refusals of the way down are (descend_refusal_say()):
           * the whole sentence in the Command window, its short form, the way out first, in the
           * status line. Until now the status line had a sentence of two file names whose end was
           * cut, and the Command window the line `hi_descend: cannot descend into x9 (view-missing)`. */
          char brief[512];
          char whole[3 * PATH_MAX + 900];
          cancel = 1;
          descend_attr_missing_words(brief, S(brief), whole, S(whole), iname,
              (sch && sch[0]) ? sch : wantshort, filename, basefile, from_form ? 2 : on_inst, base_ok);
          descend_refusal_say("view-missing", NULL, brief, whole);
          my_strncpy(filename, "", PATH_MAX);
        }
      }
      if(!cancel) {
        /* The second rendering of the minted sentence (minted once, rendered here). With a display
         * the person has just said Yes; without one nobody was asked, and this status
         * line is the only thing that says the sheet on screen is not the file the
         * copy names. Before issue 0979 this path said nothing whatsoever. */
        descend_view_missing_sentence(sentence, S(sentence), iname, wantshort, baseshort);
        my_snprintf(msg, S(msg), "%s Opened the cell's own schematic instead.", sentence);
        descend_took_own = 1; /* issue 2119: for the line of this way down in the session log */
        if(has_x) {
          /* issue 2038: ON A DISPLAY THE STATUS LINE GETS A SHORT FORM THAT SAYS WHAT WAS DONE FIRST.
           * The sentence above is some 1400 pixels in a status line of under 900 at 1366x768, and
           * its last words, the ones that say what was done, were cut. The whole sentence goes to
           * the Command window, once, when the sheet has been opened (descend_fallback_whole,
           * said by descend_schematic() after the load): a refusal that still comes after `Yes`
           * (descend_carry_check()) then leaves no line there about a sheet that was not opened.
           * Without a display the status text is all there is and is as it was. */
          char brief[512];
          if(iname[0]) my_snprintf(brief, S(brief), "Opened the cell's own schematic, %s: 'schematic' on '%s' "
                                   "names %s, which is not there.", baseshort, iname, wantshort);
          else my_snprintf(brief, S(brief), "Opened the cell's own schematic, %s: the 'schematic' attribute "
                           "names %s, which is not there.", baseshort, wantshort);
          descend_speak(brief);
          my_strncpy(descend_fallback_whole, msg, S(descend_fallback_whole));
        } else descend_speak(msg);
      }
    }
  }

  /* no schematic attr from instance or symbol -- or there was one and the file it
   * names is not there and the caller asked for the fallback (issue 0979). The
   * body of this branch is now get_base_sch_from_sym() so the sentence above and
   * the file actually opened here can never disagree. */
  if(!cancel && (!str_tmp[0] || (fallback && !is_gen && filename[0] && !file_exists ))) {
    get_base_sch_from_sym(filename, sym, web_url);
  } else if(str_tmp[0]) {
    origin = from_form ? 3 : (on_inst ? 1 : 2);
  }
  descend_sch_origin = origin;
  my_strncpy(descend_sch_value, (sch && sch[0]) ? sch : "", S(descend_sch_value));
  my_strncpy(descend_sch_base, basefile, S(descend_sch_base));
  if(sch) my_free(_ALLOC_ID_, &sch);

  if(web_url && filename[0] && xschem_web_dirname[0]) {
    char sympath[PATH_MAX];

    /* build local cached filename of web_url */
    my_snprintf(sympath, S(sympath), "%s/%s",  xschem_web_dirname, get_cell_w_ext(filename, 0));
    if(stat(sympath, &buf)) { /* not found, download */
      /* download item into ${XSCHEM_TMP_DIR}/xschem_web_xxxxx */
      tcl_call("try_download_url", xctx->current_dirname, filename, NULL);
    }
    if(stat(sympath, &buf)) { /* not found !!! build abs_sym_path to look into local fs and hope fror the best */
      my_strncpy(filename, abs_sym_path(sym->name, ".sch"), PATH_MAX);
    } else {
      my_strncpy(filename, sympath, PATH_MAX);
    }
  }
  my_free(_ALLOC_ID_, &str_tmp);
  dbg(1, "get_sch_from_sym(): sym->name=%s, filename=%s\n", sym->name, filename);
}

/* When descended into an i-th instance of a vector instance this function allows
 * to change the path to the j-th instance. the instnumber parameters follows the same rules
 * as descend_schematic() */
int change_sch_path(int instnumber, int dr)
{
  int level = xctx->currsch - 1;
  char *instname = NULL;
  char *expanded_instname = NULL;
  int inst_mult;
  char *path = NULL;
  char *ptr;
  size_t pathlen;
  int res = 0;
  if(level < 0 ) return 0;
  my_strdup2(_ALLOC_ID_, &instname, get_tok_value(xctx->hier_attr[level].prop_ptr, "name", 0));
  my_strdup2(_ALLOC_ID_, &expanded_instname, expandlabel(instname, &inst_mult));
  my_strdup2(_ALLOC_ID_, &path, xctx->sch_path[xctx->currsch]);
  if(instnumber < 0 ) instnumber += inst_mult+1;
  /* any invalid number->descend to leftmost inst */
  if(instnumber <1 || instnumber > inst_mult) instnumber = 1;
  pathlen = strlen(path);
  if(pathlen == 0) goto end;
  path[pathlen - 1] = '\0';
  ptr = strrchr(path, '.');
  if(!ptr) goto end;
  *(ptr+1) = '\0';
  my_free(_ALLOC_ID_, &xctx->sch_path[xctx->currsch]);
  my_strcat(_ALLOC_ID_, &xctx->sch_path[xctx->currsch], path);
  my_strcat(_ALLOC_ID_, &xctx->sch_path[xctx->currsch], find_nth(expanded_instname, ",", "", 0, instnumber));
  my_strcat(_ALLOC_ID_, &xctx->sch_path[xctx->currsch], ".");
  xctx->sch_path_hash[xctx->currsch] = 0;
  xctx->sch_inst_number[level] = instnumber;
  dbg(1, "instname=%s, path=%s\n", instname, path);
  path[pathlen - 1] = '.';
  res = 1;
  if(dr && has_x) {
    draw();
  }
  end:
  my_free(_ALLOC_ID_, &instname);
  my_free(_ALLOC_ID_, &path);
  my_free(_ALLOC_ID_, &expanded_instname);
  return res;
}

/* ===========================================================================
 * The descend refusal channel. Issues 0249 / 0251 / 0254 / 0256 / 0366.
 * doc/claude/code_analysis/descend_silent_refusal_census.md
 *
 * descend has thirteen refusal sites and, before this, no status protocol: a
 * refused descend was indistinguishable from a successful one at every caller.
 * ONE mechanism closes the batch -- a short reason token recorded on the CURRENT
 * context (xctx->descend_err, read as `xschem get descend_error`) at every
 * `return 0`, plus a status line at the subset of them the user actually asked
 * for.
 *
 * RECORD ALWAYS, SPEAK SELECTIVELY, and the split is the point:
 *   loud  -- the user pressed `i`/`e` on something they picked and nothing
 *            happened (empty/ambiguous selection, a ---MISSING SYMBOL---
 *            placeholder, a symbol with no schematic view, a failed load).
 *   quiet -- the annotation class: 262 shipped lab_pin/gnd/vdd/ipin/title/
 *            launcher/probe symbols have no child schematic and pressing `e`
 *            with one selected never promised a descend. Making those speak adds
 *            one status line per label press and breaks the committed lock
 *            tests/headless/test_descend_inert_class.tcl.
 * A quiet refusal still RECORDS, so a script or a dialog can ask why.
 *
 * Two rules this must not break:
 *  - the reason is a SECOND channel. The "0"/"1" string of `xschem descend` is
 *    load-bearing in src/xschem.tcl, sky130/ihp/cadence glue and
 *    tests/buried_hilight.tcl; it is never widened into a reason string.
 *  - speaking uses statusmsg_hold(), never a plain statusmsg() and never dbg(0).
 *    A plain statusmsg is clobbered one call later by select.c's
 *    "n= x= y= w= h=" info line (issue 0248), and stderr noise is what the
 *    inert-class lock greps for.
 * =========================================================================== */

/* Both verbs call this on entry, so a stale reason can never be read as a fresh
 * one and the SUCCESS path needs no bookkeeping of its own. */
/* issue 2172: xctx->descend_busy_other_told is 1 after the sentence of a window busy for another
 * reason was said in THIS window (descend_busy_say() below); a way down that is entered here then
 * lets it be said whole again at the next such press.
 * THE JOIN WITH ISSUE 2174: the fact was one flag for the whole program, and the line was taken
 * down by comparing the status line's text. Told in one window, a way down entered in ANOTHER
 * cleared the flag: the first window's line was then never taken down by its own way down, and
 * it was told whole again though it had never been free. Now the fact is the window's own
 * (xschem.h), and the line comes down by the mark of its cause (statusmsg_refusal_down(),
 * scheduler.c), which is the window's own too: only the line that is still that refusal's. */
void descend_clear_error(void)
{
  if(xctx) xctx->descend_err[0] = '\0';
  if(xctx && xctx->descend_busy_other_told) {
    xctx->descend_busy_other_told = 0;
    /* and its short form comes off the status line if it still stands there: the window is free
     * and a way down is being entered under a line that says `Not going down` */
    statusmsg_refusal_down(STATUSMSG_REFUSAL_COMMAND);
  }
}

/* The loud/silent predicate. Trivial by design: it exists as a named callee so
 * the split can be neutralized in one place by a sabotage build (`#define
 * descend_speak_p(s) (1)` must turn the inert-class silence rows red). */
int descend_speak_p(int speak)
{
  return speak;
}

/* Say it where a user will actually read it. statusmsg_hold() (issue 0248) owns
 * .statusbar.1 for a few seconds so the selection info line cannot eat it, and
 * it records xctx->statusmsg_text even headless -- which is the test seam
 * (`xschem get statusmsg` / `get statusmsg_hold`). */
void descend_speak(const char *msg)
{
  if(msg && msg[0]) statusmsg_hold((char *)msg, 1);
}

/* code: the stable token a script tests ("no-selection", "not-descendable", ...)
 * detail: appended as "code:detail" when non-empty (the symbol name, the type)
 * msg:  the human sentence, used only when speak
 * speak: 1 = the user asked for this descend, 0 = record only */
void descend_set_error(const char *code, const char *detail, const char *msg, int speak)
{
  if(!xctx) return;
  if(detail && detail[0]) {
    my_snprintf(xctx->descend_err, S(xctx->descend_err), "%s:%s", code, detail);
  } else {
    my_snprintf(xctx->descend_err, S(xctx->descend_err), "%s", code);
  }
  if(descend_speak_p(speak)) descend_speak(msg);
}

/* ISSUE 2103: A WAY DOWN PRESSED WHILE A POINT OF A CAMPAIGN RUNS SAYS THE TRUE REASON. For the
 * time of a point (ASE-L's Campaign, Re-run Point) the schematic window is marked busy, and a
 * way down pressed then is not entered: the dispatcher's `descend` and `descend_symbol` arms
 * answer 0 with the token `busy`, the keys `e` and `i` return (callback.c). Nothing was said,
 * and what stood in the status line was the reason of an EARLIER refusal: after ASE-L's trip
 * could not come back into the block beside an autosave file that could not be written, the
 * line read `Not going down: File > Save first (autosave file not writable).` through the
 * whole point, also once the file could be written again. The refusal stays (the window
 * stays where it is while the point runs); the words are descend_busy_say's (xschem.tcl):
 * one sentence when a campaign or a point of one is under way, nothing otherwise (a dialog
 * of another command: as before). The Tcl result of the command under way is kept.
 * THE SESSION LOG: where the sentence is said, the way down that was not made is no live
 * line. The menu's entry (Edit > Push schematic: menu_action_logged) wrote `xschem descend
 * -fallback` for a press that was not entered, and a replay of the log went down where the
 * session stayed. A comment is written the first time the sentence is said for a point, and
 * at every press the wrapper is told that its line is taken care of (actionlog_cmd_logged). */
static void descend_busy_say_how(const char *verb, int hand)
{
  Tcl_Obj *saved;
  char said;
  int other = 0;
  if(!xctx) return;
  saved = Tcl_GetObjResult(interp);
  Tcl_IncrRefCount(saved);
  tclsetvar("descend_busy_verb", verb ? verb : "Descend");
  tclsetvar("descend_busy_told", "");
  tcleval("if {[info procs descend_busy_say] ne {}} {catch {descend_busy_say $descend_busy_verb}}");
  said = tclgetvar("descend_busy_told") ? tclgetvar("descend_busy_told")[0] : '\0';
  if(said != '1' && said != '0' && hand) {
    /* ISSUE 2172: nothing of a campaign holds this window, and a hand pressed the way down: the
     * sentence of a window busy for another reason (descend_busy_other_say, xschem.tcl) */
    tclsetvar("descend_busy_other_was", xctx->descend_busy_other_told ? "1" : "0"); /* this window's own fact */
    tcleval("if {[info procs descend_busy_other_say] ne {}} {catch {descend_busy_other_say $descend_busy_verb}}");
    said = tclgetvar("descend_busy_told") ? tclgetvar("descend_busy_told")[0] : '\0';
    other = (said == '1' || said == '0');
  }
  Tcl_SetObjResult(interp, saved);
  Tcl_DecrRefCount(saved);
  if(said == '1' && other) {
    /* the way down that was not entered is the comment of a door that was stopped, in that
     * door's own form (door_stop_log() above; no save was asked here, so the answers of an
     * earlier save are put away first), and no live line: the wrapper of the press finds its
     * line taken care of */
    log_action_flush_pending(); /* a click that selected the block comes before this line */
    door_stop_begin();
    door_stop_log(verb && !strcmp(verb, "Descend symbol") ? "xschem descend_symbol" : "xschem descend");
  }
  else if(said == '1') {
    log_action_flush_pending(); /* a click that selected the block comes before this line */
    log_action_noecho("# not going down while a point of a campaign runs: xschem descend");
  }
  else if(said == '0') actionlog_cmd_logged = 1;
  if(said == '1' || said == '0') xctx->descend_busy_other_told = other;
}

/* a way down in the form a hand's door uses (the keys, the dispatcher's plain forms) */
void descend_busy_say(const char *verb)
{
  descend_busy_say_how(verb, 1);
}

/* ISSUE 2172: a way down in the form of a feature's walk or of a script (`-stay`, `-own`, `-inst`,
 * a sheet's number): the campaign's sentence as before, and nothing where the window is busy for
 * another reason: nobody pressed a way down */
void descend_busy_say_walk(const char *verb)
{
  descend_busy_say_how(verb, 0);
}

/* issue 1982: a refusal with a sentence of its own. The token and the short form (the status line,
 * the way out first) as descend_set_error() takes them; the whole sentence for the Command window,
 * said here on a display and left in ::descend_refused_msg (with ::descend_refused_brief) for the
 * form's road (hi_descend_finish, src/xschem.tcl), which says it where there is no display and does
 * not say the raw `hi_descend:` line under it. The way descend_carry_check() (save.c) says its own. */
static int descend_whole_ok = 1; /* 0 while descend_schematic() asks for a quiet walk (no title bit) */
static void descend_refusal_say(const char *code, const char *detail, const char *brief, const char *whole)
{
  descend_set_error(code, detail, brief, 1);
  tclsetvar("descend_refused_msg", whole);
  tclsetvar("descend_refused_brief", brief);
  /* not for the walks that go down quietly (`xschem descend <n> 0`, src/op_annot.tcl; the netlist
   * of every level): they meet a block whose symbol is not found at every walk, and one line per
   * block per walk in the Command window is a flood nobody asked for; the status line they had */
  if(has_x && descend_whole_ok)
    tcleval("if {[info procs ciw_echo] ne {}} {ciw_echo $::descend_refused_msg error}");
}

/* issue 2039: THE SELECTION A REFUSED WALK LEAVES IS A LINE OF THE SESSION LOG. A walk of a hand
 * (`xschem descend -stay`) that is refused stays on its sheet with the block selected and writes
 * no line of a way down. The next key of the user acts on that selection (Delete removed the
 * block), and a replay of the log, which had no line for it, did not. So the selection is
 * written the way a command typed by hand is: `xschem unselect_all` and `xschem select instance
 * {<name>}`. Only where exactly one device is selected and its name can stand in braces;
 * nothing where the refusal left no selection (a load that failed one level down). Asked by the
 * verb's branch (scheduler.c) after a refused `-stay`. */
void descend_stay_log_selection(void)
{
  int i, n = -1, cnt = 0;
  const char *name;
  if(!xctx) return;
  rebuild_selected_array();
  for(i = 0; i < xctx->lastsel; ++i) {
    if(xctx->sel_array[i].type == ELEMENT) {
      if(n < 0) n = xctx->sel_array[i].n;
      ++cnt;
    }
  }
  if(cnt != 1 || xctx->lastsel != 1) return;
  name = xctx->inst[n].instname;
  if(!name || !name[0] || !tcl_braceable(name)) return;
  log_action("xschem unselect_all");
  log_action("xschem select instance {%s}", name);
}

/* Which instance does the user mean? Counted over the ELEMENT entries of the
 * selection -- what `xschem selected_set` reports and what is highlighted on
 * screen -- NOT xctx->lastsel, which also counts INST_PIN pseudo-selections
 * (an instance plus its own pin reads as lastsel 2 while exactly one symbol is
 * selected; the legacy `lastsel > 1` guard refused a selection that does not
 * exist -- issue 0249).
 * multi_ok = 1 keeps descend_schematic's shipped "first ELEMENT, any count"
 * capability; descend_symbol passes 0 and refuses a genuinely ambiguous pick,
 * but now says so.
 * The loop is also the fix for issue 0366: with nothing selected,
 * rebuild_selected_array() leaves the PREVIOUS rebuild's entry in sel_array[0],
 * so a guard phrased as `sel_array[0].type != ELEMENT` re-descended into the
 * last child and returned 1. Nothing here reads sel_array[i] past lastsel. */
int descend_pick_target(int *n, int multi_ok, const char *verb)
{
  int i, nelem = 0, first = -1;
  char msg[256];
  rebuild_selected_array();
  for(i = 0; i < xctx->lastsel; ++i) {
    if(xctx->sel_array[i].type == ELEMENT) {
      if(first < 0) first = xctx->sel_array[i].n;
      ++nelem;
    }
  }
  if(nelem == 0) {
    my_snprintf(msg, S(msg), "%s: select an instance to descend into", verb);
    /* two different mistakes: "you selected nothing" and "you selected something
     * that is not an instance". Same sentence, different token. */
    descend_set_error(xctx->lastsel == 0 ? "no-selection" : "no-instance-selected",
                      NULL, msg, 1);
    return 0;
  }
  if(nelem > 1 && !multi_ok) {
    my_snprintf(msg, S(msg), "%s: select exactly one instance", verb);
    descend_set_error("multi-selection", NULL, msg, 1);
    return 0;
  }
  *n = first;
  return 1;
}

/* The ---MISSING SYMBOL--- placeholder (issue 0254). Its own named guard, tested
 * BEFORE the generic type whitelist on both verbs, because it is the one member
 * of the "type is not subcircuit" family that a user deliberately clicks to find
 * out what broke -- so it must SPEAK the unresolved name, which is live in the
 * caller two lines up. None of the 262 annotation symbols carries type
 * "missing", so the inert-class lock is untouched.
 * A user-authored symbol that really exists on disk and declares type=missing is
 * a different sentence (it is not a lookup failure) but the same token. */
int descend_missing_sym(int n, const char *symname)
{
  struct stat sbuf;
  char msg[PATH_MAX + 128];
  const char *type = (xctx->inst[n].ptr + xctx->sym)->type;
  const char *path;
  if(!type || strcmp(type, "missing")) return 0;
  path = (symname && symname[0] && !is_generator(symname)) ? abs_sym_path(symname, "") : "";
  if(path && path[0] && !stat(path, &sbuf)) {
    my_snprintf(msg, S(msg), "Descend: %s declares type=missing -- nothing to descend into",
                symname);
    descend_set_error("missing-symbol", symname, msg, 1);
    /* issue 1982: this arm has no sentence of its own: none of an earlier refusal is left to be
     * taken for it (descend_refusal_said, descend_refusal_sentence, src/xschem.tcl) */
    tclsetvar("descend_refused_msg", "");
    tclsetvar("descend_refused_brief", "");
  } else {
    /* issue 1982: the sentence in a user's words, whole in the Command window, its short form
     * (the way out first) in the status line; the token is as it was */
    char whole[2 * PATH_MAX + 512];
    const char *iname = xctx->inst[n].instname ? xctx->inst[n].instname : "";
    const char *sn = symname ? symname : "";
    my_snprintf(msg, S(msg), "Not going down: give '%s' a symbol that is there (q), or put %s back. "
                "Its symbol is not found.", iname, get_cell_w_ext(sn, 0));
    my_snprintf(whole, S(whole), "Descend: not going down. The symbol of '%s' is not found: %s. Give '%s' "
                "a symbol that is there (q, the Symbol field), or put that symbol file back and open the "
                "sheet again, then go down again. Nothing was changed.", iname, sn, iname);
    descend_refusal_say("missing-symbol", symname, msg, whole);
  }
  return 1;
}

/* issue 2010: 1 WHEN AN OPEN FILE CANNOT BE A SCHEMATIC: it holds something, and no line of it begins
 * as a record of the sheet's loader does (read_xschem_file(), save.c). A line begins as a record
 * when, after blanks, it has a letter of the loader and then an opening brace (v G K V S E F T C),
 * or blanks and a number (L B P A N), or nothing more: the loader passes over line ends between a
 * record's letter and what follows it, so a letter alone on its line counts. Lines that begin
 * with `#` are comments; a byte order mark at the head is passed over. 0 for an empty file, for
 * blanks and comments alone, and for a file in which ANY line begins as a record does: the loader
 * passes over what it does not know, so a sheet with something else before its first record is
 * read, and is not refused here. The file is read on until a line says it; a file of more than
 * 16 MiB in which none has is not judged (0: it goes down as before). Only what is sure not to
 * be a sheet is refused (a text, a script, a netlist, a picture). The same test in Tcl for the
 * doors that ask before they open a tab: descend_file_not_a_schematic (src/xschem.tcl); row S1 of
 * tests/headless/test_way_down_not_a_schematic_2010.tcl holds the two together. */
static int descend_not_a_schematic(FILE *fd)
{
  int c, d, k, tag, content = 0;
  long n = 0;
  const long cap = 16L * 1024L * 1024L;
  unsigned char head[3];
  if(fread(head, 1, 3, fd) != 3 || head[0] != 0xEF || head[1] != 0xBB || head[2] != 0xBF) rewind(fd);
  for(;;) {
    /* the beginning of a line: blanks are passed over */
    do { c = fgetc(fd); ++n; } while(c == ' ' || c == '\t' || c == '\r' || c == '\f' || c == '\v');
    if(c == EOF) return content;
    if(n > cap) return 0;
    if(c == '\n') continue;
    if(c != '#') {
      content = 1;
      if(c && strchr("vGKVSEFTCLBPAN", c)) {
        tag = c;
        k = 0;
        c = fgetc(fd); ++n;
        while(c == ' ' || c == '\t') { ++k; c = fgetc(fd); ++n; }
        if(c == '{' && strchr("vGKVSEFTC", tag)) return 0;
        if(k && strchr("LBPAN", tag) && (isdigit(c) || c == '-' || c == '+' || c == '.')) return 0;
        /* the letter alone on its line */
        d = c;
        while(d == ' ' || d == '\t' || d == '\r' || d == '\f' || d == '\v') { d = fgetc(fd); ++n; }
        if(d == '\n' || d == EOF) return 0;
        c = d;
      }
    }
    while(c != '\n' && c != EOF) { c = fgetc(fd); if(++n > cap) return 0; }
    if(c == EOF) return content;
  }
}

/* issue 2010: THE WORDS FOR A FILE THAT A `schematic` ATTRIBUTE NAMES AND THAT IS THERE AND CANNOT BE
 * OPENED AS A SCHEMATIC. notsch: 0 it cannot be read, 1 it holds no record of a schematic, 2 it is
 * a folder. The attribute on the block (descend_sch_origin 1) can be corrected, and cleared where
 * the cell's own schematic can be opened; the attribute on the symbol (2) is answered by one of
 * the block's own. The way out comes first in the short form. */
static void descend_attr_file_words(char *brief, size_t blen, char *whole, size_t wlen,
     const char *iname, const char *file, int notsch)
{
  char clear[PATH_MAX + 80];
  const char *tail = strrchr(file, '/');
  const char *btail, *what, *wwhat, *filecure;
  int base_ok;
  tail = tail ? tail + 1 : file;
  /* the cell's own schematic, as get_sch_from_sym() worked it out (descend_sch_base) */
  base_ok = descend_sch_base[0] && (is_generator(descend_sch_base) || descend_sch_file_opens(descend_sch_base));
  btail = strrchr(descend_sch_base, '/');
  btail = btail ? btail + 1 : descend_sch_base;
  if(notsch == 2) {
    what = "is a folder, not a schematic";
    wwhat = "is there and is not a schematic (it is a folder)";
    filecure = "put a schematic in that file's place";
  } else if(notsch) {
    what = "is not a schematic";
    wwhat = "is there and is not a schematic (it holds no record of a schematic)";
    filecure = "put a schematic in that file's place";
  } else {
    what = "cannot be read";
    wwhat = "is there and cannot be read";
    filecure = "make that file readable (its permissions)";
  }
  if(descend_sch_origin == 1) {
    if(base_ok) my_snprintf(clear, S(clear), " or clear it to go down into the cell's own schematic (%s),", btail);
    else clear[0] = '\0';
    if(notsch) my_snprintf(brief, blen, "Not going down: correct%s 'schematic' on '%s' (q). It names %s, which %s.",
                           base_ok ? " or clear" : "", iname, tail, what);
    else my_snprintf(brief, blen, "Not going down: make %s readable, or correct%s 'schematic' on '%s' (q). "
                     "It cannot be read.", tail, base_ok ? " or clear" : "", iname);
    my_snprintf(whole, wlen, "Descend: not going down. The 'schematic' attribute of block '%s' names %s, and "
                "that file %s: %s. Correct the attribute (q) so that it names a schematic that can be "
                "opened,%s or %s, then go down again. Nothing was opened; the sheet is as it was.",
                iname, descend_sch_value, wwhat, file, clear, filecure);
  } else {
    if(notsch) my_snprintf(brief, blen, "Not going down: set 'schematic' on '%s' (q) to a schematic. Its symbol "
                           "names %s, which %s.", iname, tail, what);
    else my_snprintf(brief, blen, "Not going down: make %s readable, or set 'schematic' on '%s' (q). Its "
                     "symbol names it, and it cannot be read.", tail, iname);
    my_snprintf(whole, wlen, "Descend: not going down. The symbol of block '%s' names the schematic %s (its "
                "'schematic' attribute), and that file %s: %s. Give '%s' a 'schematic' attribute of its own "
                "that names a schematic that can be opened (q), or %s, then go down again. Nothing was "
                "opened; the sheet is as it was.", iname, descend_sch_value, wwhat, file, iname, filecure);
  }
}

/* issue 1982: THE BLOCK'S SCHEMATIC FILE IS NOT THERE. Asked by descend_schematic() for the doors a
 * hand presses (they ask for the fallback: `e`, the form `Descend into ...`, Edit > Push schematic,
 * the toolbar, ASE-L's way home), once the file to open is known and BEFORE anything of the path is
 * built or written. Until now the level was pushed first and the load then failed: the window stood
 * one level down on an empty sheet under the missing file's name, after a box `Unable to open file`,
 * and the Command window had `hi_descend: cannot descend into x1 (load-failed)`. Now nothing is
 * opened: the window stays on its sheet and level, and the sentence names the block, the file and
 * what to do. A generator and a sheet from the web are not files to ask for; the scripted verb with
 * no fallback (`xschem descend`, the walks of src/op_annot.tcl) is as it was (`load-failed`, one
 * level down: row A7 of tests/headless/test_descend_doors_1228.tcl). Rows of
 * tests/headless/test_way_down_refused_stays_1982.tcl. */
static int descend_no_sch_file(int n, const char *symname, const char *filename)
{
  char brief[512];
  char whole[3 * PATH_MAX + 900];
  char named[PATH_MAX];
  char symcell[PATH_MAX];
  const char *iname, *tail, *type, *home;
  int notsch = 0;
  int st;
  if(!filename || !filename[0]) return 0;
  /* issue 2037: the one test of the file (descend_sch_file_state()), which the form's `View:`
   * line asks too: what is refused here is what is marked there */
  st = descend_sch_file_state(filename);
  if(!st) return 0;
  iname = xctx->inst[n].instname ? xctx->inst[n].instname : "";
  tail = strrchr(filename, '/');
  tail = tail ? tail + 1 : filename;
  my_strncpy(symcell, get_cell_w_ext(symname ? symname : "", 0), S(symcell));
  if(st != 1) {
    /* THE FILE IS THERE AND CANNOT BE READ. The same defect as a
     * file that is not there (the level pushed, then the load fails), asked the way the load
     * opens it (my_fopen(), load_schematic()), with words of its own */
    /* issue 2010: THE FILE IS THERE, CAN BE READ AND IS NOT A SCHEMATIC (a folder; a file whose
     * lines hold no record the sheet's loader takes: descend_not_a_schematic()). The level was
     * pushed and the load took nothing: the window stood one level down on an empty sheet under
     * that file's name and nothing was said. Refused like a file that is not there. An empty file
     * and a sheet that holds its header alone go down as before. */
    notsch = st == 4 ? 2 : (st == 3 ? 1 : 0);
    /* issue 2010: IT IS THE `schematic` ATTRIBUTE THAT NAMES THIS FILE (descend_sch_origin): the
     * sentence says so, and the ways out are the attribute's (correct it; clear it, where the
     * cell's own schematic can be opened) or the file's */
    if(descend_sch_origin == 1 || descend_sch_origin == 2) {
      descend_attr_file_words(brief, S(brief), whole, S(whole), iname, filename, notsch);
      descend_refusal_say(notsch ? "not-a-schematic" : "schematic-file-unreadable", NULL, brief, whole);
      return 1;
    }
    if(notsch) {
      my_snprintf(brief, S(brief), "Not going down: name a schematic in 'schematic' on '%s' (q). %s is "
                  "there and is not a schematic%s.", iname, tail, notsch == 2 ? " (a folder)" : "");
      my_snprintf(whole, S(whole), "Descend: not going down. The file of the schematic of block '%s' (%s) "
                  "is there and is not a schematic%s: %s. Name a schematic in the 'schematic' attribute of "
                  "'%s' (q), or put a schematic in that file's place, then go down again. Nothing was "
                  "opened; the sheet is as it was.", iname, symcell,
                  notsch == 2 ? " (it is a folder)" : " (it holds no record of a schematic)",
                  filename, iname);
      descend_refusal_say("not-a-schematic", NULL, brief, whole);
      return 1;
    }
    my_snprintf(brief, S(brief), "Not going down: make %s readable, then go down again. "
                "It is there and cannot be read.", tail);
    my_snprintf(whole, S(whole), "Descend: not going down. The schematic of block '%s' (%s) is there and "
                "cannot be read: %s. Make that file readable (its permissions), then go down again. "
                "Nothing was opened; the sheet is as it was.", iname, symcell, filename);
    descend_refusal_say("schematic-file-unreadable", NULL, brief, whole);
    return 1;
  }
  /* A CELL THAT HAS NO SCHEMATIC BY DESIGN (type=primitive: a
   * standard cell, a device of a library) is not told to save one. It says what it is; the one
   * thing there is to look at is its symbol (Edit > Push symbol, row P3 of the suite). */
  type = (xctx->inst[n].ptr + xctx->sym)->type;
  if(type && !strcmp(type, "primitive")) {
    my_snprintf(brief, S(brief), "Not going down: '%s' (%s) is a primitive cell, it has no schematic. "
                "Edit > Push symbol shows its symbol.", iname, symcell);
    my_snprintf(whole, S(whole), "Descend: not going down. '%s' (%s) is a primitive cell: a cell of a "
                "library that has a symbol and no schematic, so there is no sheet under it. Edit > Push "
                "symbol shows its symbol. Nothing was opened; the sheet is as it was.", iname, symcell);
    descend_refusal_say("primitive-no-schematic", NULL, brief, whole);
    return 1;
  }
  /* THE PATH THAT IS NAMED IS THE ONE File > Save as MAKES and
   * the way down then finds (descend_sch_home, src/xschem.tcl: the schematic view of a cell of a
   * library); where that is not known, the file's name alone. In a library the file looked for
   * is beside the symbol, which is not where a save puts it. */
  home = tcl_call("descend_sch_home", symname ? symname : "", NULL, NULL);
  if(home && home[0] == '/') my_strncpy(named, home, S(named));
  else my_strncpy(named, tail, S(named));
  /* short enough for the way out to stand in the status line at the editor's own window width
   * (measured: p2_form of the receipt) */
  my_snprintf(brief, S(brief), "Not going down: save a new sheet as %s, or set 'schematic' on '%s' (q). "
              "That file is not there.", tail, iname);
  my_snprintf(whole, S(whole), "Descend: not going down. The schematic of block '%s' (%s) is not there: "
              "%s. Make that file (a new sheet, saved under that name) or put it back, or name a "
              "schematic that is there in the 'schematic' attribute of '%s' (q), then go down again. "
              "Nothing was opened; the sheet is as it was.", iname, symcell, named, iname);
  descend_refusal_say("schematic-file-missing", NULL, brief, whole);
  return 1;
}

/* fallback = 1: if schematic=.. attr is set but file not existing descend into symbol base schematic
 * instnumber: instance to descend into in case of vector instances (1 = leftmost, -1=rightmost)
 * if set_title == 0 do not set window title (faster)
 *              == 1 do set_title
 *              == 2 do not process instance pins/nets
 *              == 4 do not descend into i-th instance of vecrtor instance. just
 *                 concatenate instance name as is to path and descend.
 *              == 8 a script's own way home (ase::hier_redescend): the sheet left is not asked
 *                 whether its autosave file holds it (issues 1951, 1952; descend_carry_check())
 *              above flags can be ORed together
 * fallback = 3 (issue 2119, `xschem descend -own`): as 1, and the question about the cell's own
 *              schematic is not asked: it is taken (the line a session log holds after `Yes`) */
/* issue 2234: THE LINE OF A WAY DOWN NAMES WHAT THE SESSION TOOK, AND HOLDS THE NAME AS A NAME.
 * `xschem <verb> -inst <name> [1] [-copy <n>] [-view <file>] [-mode edit|read]`, the words after
 * the name only where the way down had them:
 *   -copy <n>   the copy of a bussed block that was entered (1 the leftmost), from the box
 *               `input instance number` or from the form `Descend into ...`: a replay asks no box;
 *   -view <file> the schematic the form's View list gave in place of the block's default one
 *               (the one-shot `hi_descend_view_path`), as the form gave it: a replay goes into
 *               THAT file. Without it a replay stood on the default schematic, and every edit
 *               after it was written into another file than the session's.
 *   -mode edit|read  the mode the form went down in (its Edit, its Read only): a replay makes
 *               the sheet below editable or read-only as the form did, whatever the start's
 *               own mode is (`descend_readonly`); with it the title's number 1 stands right
 *               behind the name. A way down that is not the form's says no mode: it is the
 *               start's, at the session and at the replay.
 * The name and the file are quoted as list words (Tcl_Merge: a plain name is written as it is,
 * `xb[1:0]` becomes `{xb[1:0]}`). Written bare, the line of a bussed block stopped a replay:
 * `invalid command name "1:0"`. The branches `descend` and `descend_symbol` of scheduler() read
 * the line. */
void descend_log_line(const char *verb, int n, const char *instname, int copy, const char *view)
{
  const char *av[8];
  char num[32];
  char *words;
  int ac = 0;
  /* the mode the form `Descend into ...` goes down in (its one-shot, hi_descend_finish):
   * `-mode edit|read` ends the line, and the title's number 1 stands before every other word
   * so that a build that reads the word behind the name as that number reads a number */
  const char *mode = Tcl_GetVar(interp, "hi_descend_mode", TCL_GLOBAL_ONLY);

  av[ac++] = instname;
  if(mode && mode[0]) av[ac++] = "1";
  if(copy > 0) {
    my_snprintf(num, S(num), "%d", copy);
    av[ac++] = "-copy";
    av[ac++] = num;
  }
  if(view && view[0]) {
    av[ac++] = "-view";
    av[ac++] = view;
  }
  if(mode && mode[0]) {
    av[ac++] = "-mode";
    av[ac++] = mode;
  }
  words = Tcl_Merge(ac, av);
  log_action_descend(verb, n, words);
  Tcl_Free(words);
}

int descend_schematic(int instnumber, int fallback, int alert, int set_title)
{
 char *str = NULL;
 char filename[PATH_MAX];
 char descend_logname[256] = ""; /* raw instname captured for the outcome-level action log */
 char descend_logview[PATH_MAX] = ""; /* issue 2234: the form's view, for the same line */
 int descend_logcopy = 0;             /* issue 2234: the copy of a bussed block, 0 for none */
 int inst_mult, inst_number;
 int save_ok = 0;
 int i, n = 0;
 int descend_ok = 1;

 descend_clear_error();
 descend_fallback_whole[0] = '\0'; /* issue 2038: no sentence of an earlier way down waits */
 descend_took_own = 0;
 if(xctx->currsch + 1 >= CADMAXHIER) {
   char msg[128];
   my_snprintf(msg, S(msg), "Descend: maximum hierarchy depth (%d) reached", CADMAXHIER);
   dbg(0, "descend_schematic(): max hierarchy depth reached: %d", CADMAXHIER);
   descend_set_error("maxdepth", NULL, msg, 1);
   return 0;
 }
 /* was: a bare test of sel_array[0].type != ELEMENT (with the lastsel != 1 half
  * commented out). That read entry 0
  * of an array that, with nothing selected, still holds the PREVIOUS rebuild's
  * entry -- so `e`, go_back, `e` descended a second time and reported success
  * (issue 0366). The picker counts live ELEMENT entries instead, and keeps the
  * "first ELEMENT, any count" capability (multi_ok = 1): no descend that
  * succeeds today stops succeeding, 0366's false one excepted. */
 if(!descend_pick_target(&n, 1, "Descend")) {
   dbg(1, "descend_schematic(): wrong selection\n");
   return 0;
 }
 else {
   char symname[PATH_MAX];
   /* no name set for current schematic: save it before descending*/
   if(!strcmp(xctx->sch[xctx->currsch],""))
   {
     char cmd[PATH_MAX+1000];
     char res[PATH_MAX];

     my_strncpy(filename, xctx->sch[xctx->currsch], S(filename));
     my_snprintf(cmd, S(cmd), "save_file_dialog {Save file} * INITIALLOADDIR {%s}", filename);
     tcleval(cmd);
     my_strncpy(res, tclresult(), S(res));
     /* the user's own Cancel is its own feedback: record it, do not narrate it
      * (message built anyway -- speak = 0 is the only thing keeping it quiet) */
     if(!res[0]) {
       descend_set_error("save-cancelled", NULL, "Descend: save cancelled -- not descending", 0);
       return 0;
     }
     dbg(1, "descend_schematic(): saving: %s\n",res);
     save_ok = save_schematic(res, 0);
     if(save_ok==0) {
       descend_set_error("save-failed", NULL,
         "Descend: could not save the current schematic -- not descending", 1);
       return 0;
     }
   }
   /* capture the raw instname NOW: after load_schematic() below, xctx->inst[]
    * is the CHILD's array and n no longer names this instance. Used for the
    * `xschem descend -inst <name>` action-log line. action_log_absorb.md */
   my_strncpy(descend_logname, xctx->inst[n].instname ? xctx->inst[n].instname : "", S(descend_logname));
   my_snprintf(symname, S(symname), "%s", translate(n, xctx->inst[n].name));
   /* issue 0254: the placeholder is checked BEFORE the generic type guard, so the
    * one refusal in this family that a user provoked on purpose can name the
    * symbol that failed to resolve instead of joining the silent class. */
   descend_whole_ok = (set_title & 1) ? 1 : 0; /* issue 1982: see descend_refusal_say() */
   if(descend_missing_sym(n, symname)) { descend_whole_ok = 1; return 0; }
   descend_whole_ok = 1;
   dbg(1, "descend_schematic(): selected:%s\n", xctx->inst[n].name);
   dbg(1, "descend_schematic(): inst type: %s\n", (xctx->inst[n].ptr+ xctx->sym)->type);
   /* THE SILENT ONE (speak = 0), and it must stay silent: this is the annotation
    * class -- labels, ports, title blocks, launchers, probes. Nothing the user saw,
    * typed or clicked promised a descend, so there is nothing to explain; the
    * reason is recorded for whoever asks. Locked by
    * tests/headless/test_descend_inert_class.tcl (262 symbols).
    * Moved AHEAD of get_sch_from_sym(): the type is knowable without resolving a
    * filename, and this keeps the annotation class landing on its own token
    * rather than on the (loud) no-schematic one. */
   if(                   /*  do not descend if not subcircuit */
      (xctx->inst[n].ptr+ xctx->sym)->type &&
      strcmp( (xctx->inst[n].ptr+ xctx->sym)->type, "subcircuit") &&
      strcmp( (xctx->inst[n].ptr+ xctx->sym)->type, "primitive")
   ) {
     /* The sentence is BUILT and then deliberately not said: what keeps this guard
      * quiet is the speak = 0 argument alone, not a missing string. That is what makes
      * the policy testable -- neutralize descend_speak_p() and the inert-class silence
      * rows must go red. */
     char msg[PATH_MAX + 128];
     my_snprintf(msg, S(msg), "Descend: %s is a '%s' symbol -- nothing to descend into",
                 symname, (xctx->inst[n].ptr+ xctx->sym)->type);
     descend_set_error("not-descendable", (xctx->inst[n].ptr+ xctx->sym)->type, msg, 0);
     return 0;
   }
   { /* issue 2234: the form's one-shot view is read before get_sch_from_sym() takes it */
     const char *ov = tclgetvar("hi_descend_view_path");
     if(ov && ov[0]) my_strncpy(descend_logview, ov, S(descend_logview));
   }
   get_sch_from_sym(filename, xctx->inst[n].ptr+ xctx->sym, n, fallback);

   if(!filename[0]) { /* no filename returned from get_sch_from_sym() --> abort */
     /* ISSUE 1230. get_sch_from_sym() now clears the filename when the person answers
      * No to "the schematic file this copy names is not there", and it has ALREADY
      * recorded view-missing with its own sentence. Without this test that accurate
      * reason is overwritten one line later by "has no schematic view" -- which is
      * not what happened: the cell has a schematic, the person declined to open it.
      * Safe because descend_clear_error() runs at the top of this function, well
      * before get_sch_from_sym(), so anything non-empty here was recorded by THIS
      * descend attempt. */
     if(xctx->descend_err[0] == '\0') {
       char msg[PATH_MAX + 128];
       my_snprintf(msg, S(msg), "Descend: %s has no schematic view", symname);
       descend_set_error("no-schematic", NULL, msg, 1);
     }
     return 0;
   }
   /* issue 1982: the file is not there: nothing is opened and the window stays (the doors of a hand) */
   if(fallback && descend_no_sch_file(n, symname, filename)) return 0;
   /* No save prompt on descend: a genuine edit to the parent was already
    * persisted to cellName~.sch by the autosave hook (set_modify -> write_backup),
    * and go_back() reloads that backup, restoring the unsaved edits and the
    * modified flag. Descending is not a save point and never loses data, so it
    * must not prompt. Prompts remain at go_back and window-close, where edits
    * are actually at risk. doc/claude/specs/descend_hierarchy_in_memory.md (B5) */
   /* issue 1716 G1: ...which holds only if a fluid drag still LIVE here (`e` with Button-1 held,
    * Edit > Push during an 'm' move) has declared its shapes: they are committed on screen while
    * the sheet reads clean, so no ~ would be written and the go_back would reload the parent
    * without them. End it as its release would (end_live_fluid_drag(), callback.c) once the
    * refusals above have passed -- a descend refused for a missing symbol, a primitive or a cell
    * with no schematic leaves the drag live, as before -- and before the portmap is prepared,
    * since the END changes the sheet. Only the titled (user) forms, as go_back() asks only when
    * confirming: the no-title walk (`descend 1 0`, src/op_annot.tcl) loads the child without an undo
    * reset, so a parent declared here would hand the child its modified flag. */
   if(set_title & 1) end_live_fluid_drag();
   /* ISSUES 1951, 1952: ...and it holds only while the autosave file IS the sheet. With the
    * autosave off it was not written, an edit made while it was off is not in it, and a write that
    * failed left an older or a cut file: the way back up then read the saved or the older sheet and
    * the edit was gone with nothing said (issue 0626). The user's own way down asks first and does
    * not go down otherwise (descend_carry_check(), save.c: the cases, the sentences). After the
    * refusals above, so a press on a label or a missing symbol says what it said; before anything
    * of the path is built, so a refusal moves nothing. The titled forms only, as the line above;
    * bit 8 of set_title is ASE-L's own way home (ase::hier_redescend, src/ase.tcl), which has its
    * own gate and is as it was. */
   if((set_title & 1) && !(set_title & 8) && !descend_carry_check("Descend")) return 0;
   /*  build up current hierarchy path */
   dbg(1, "descend_schematic(): selected instname=%s\n", xctx->inst[n].instname);

   if(xctx->inst[n].instname && xctx->inst[n].instname[0]) {
     if(set_title & 4)  {
       my_strdup2(_ALLOC_ID_, &str, xctx->inst[n].instname);
       inst_mult = 1;
       instnumber = 1;
     } else {
       my_strdup2(_ALLOC_ID_, &str, expandlabel(xctx->inst[n].instname, &inst_mult));
     }
   } else {
     my_strdup2(_ALLOC_ID_, &str, "");
     inst_mult = 1;
   }
   prepare_netlist_structs(0); /* for portmap feature (mapping subcircuit nodes connected to
                                * ports to upper level) */

   inst_number = 1;
   if(inst_mult > 1) { /* on multiple instances ask where to descend, to correctly evaluate
                          the hierarchy path you descend to */
     if(instnumber == 0 ) {
       const char *inum;
       tclvareval("input_line ", "{input instance number (leftmost = 1) to descend into:\n"
         "negative numbers select instance starting\nfrom the right (rightmost = -1)}"
         " {} 1 6", NULL);
       inum = tclresult();
       dbg(1, "descend_schematic(): inum=%s\n", inum);
       if(!inum[0]) {
         my_free(_ALLOC_ID_, &str);
         /* the user cancelled the iteration prompt: their own Cancel is the feedback */
         descend_set_error("iter-cancelled", NULL,
           "Descend: no instance number given -- not descending", 0);
         return 0;
       }
       inst_number=atoi(inum);
     } else {
       inst_number = instnumber;
     }
     if(inst_number < 0 ) inst_number += inst_mult+1;
     /* any invalid number->descend to leftmost inst */
     if(inst_number <1 || inst_number > inst_mult) inst_number = 1;
     descend_logcopy = inst_number; /* issue 2234: the copy that is entered */
   }

   my_strdup(_ALLOC_ID_, &xctx->sch_path[xctx->currsch+1], xctx->sch_path[xctx->currsch]);
   xctx->sch_path_hash[xctx->currsch+1] =0;
   if(xctx->portmap[xctx->currsch + 1].table) str_hash_free(&xctx->portmap[xctx->currsch + 1]);
   str_hash_init(&xctx->portmap[xctx->currsch + 1], HASHSIZE);

   if(!(set_title & 2)) for(i = 0; i < xctx->sym[xctx->inst[n].ptr].rects[PINLAYER]; i++) {
     const char *pin_name = get_tok_value(xctx->sym[xctx->inst[n].ptr].rect[PINLAYER][i].prop_ptr,"name",0);
     char *pin_node = NULL, *net_node = NULL;
     int k, mult, net_mult;
     char *single_p, *single_n = NULL, *single_n_ptr = NULL;
     char *p_n_s1 = NULL;
     char *p_n_s2 = NULL;

     if(!pin_name[0]) continue;
     if(!xctx->inst[n].node[i]) continue;

     my_strdup2(_ALLOC_ID_, &pin_node, expandlabel(pin_name, &mult));
     my_strdup2(_ALLOC_ID_, &net_node, expandlabel(xctx->inst[n].node[i], &net_mult));

     p_n_s1 = pin_node;
     for(k = 1; k<=mult; ++k) {
         single_p = my_strtok_r(p_n_s1, ",", "", 0, &p_n_s2);
         p_n_s1 = NULL;
         my_strdup2(_ALLOC_ID_, &single_n,
             find_nth(net_node, ",", "", 0, ((inst_number - 1) * mult + k - 1) % net_mult + 1));
         single_n_ptr = single_n;
         if(single_n_ptr[0] == '#') {
           if(mult > 1) {
             my_mstrcat(_ALLOC_ID_, &single_n, "[", my_itoa((inst_mult - inst_number + 1) * mult - k), "]", NULL);
           }
           single_n_ptr = single_n + 1;
         }
         str_hash_lookup(&xctx->portmap[xctx->currsch + 1], single_p, single_n_ptr, XINSERT);
         dbg(1, "descend_schematic(): %s: %s ->%s\n", xctx->inst[n].instname, single_p, single_n_ptr);
     }
     if(single_n) my_free(_ALLOC_ID_, &single_n);
     my_free(_ALLOC_ID_, &net_node);
     my_free(_ALLOC_ID_, &pin_node);
   }

   my_strdup(_ALLOC_ID_, &xctx->hier_attr[xctx->currsch].prop_ptr,
             xctx->inst[n].prop_ptr);
   my_strdup(_ALLOC_ID_, &xctx->hier_attr[xctx->currsch].templ, xctx->sym[xctx->inst[n].ptr].templ);
   my_strdup(_ALLOC_ID_, &xctx->hier_attr[xctx->currsch].sym_extra,
     get_tok_value(xctx->sym[xctx->inst[n].ptr].prop_ptr, "extra", 0));
   /* ISSUE 1201. ⚠ ASKED HERE AND NOWHERE ELSE, AND IT HAS TO BE. The question
    * "would the netlister give this copy a cell body of its own?" needs the
    * PARENT sheet's instance and its symbol, and one line below this the walk
    * is inside the child and neither of them exists any more. The three
    * attribute strings above are recorded for exactly the same reason. Read
    * back from Tcl as lcc[N].auto_spec by op_annot::model_netlist, so the
    * annotation surface asks the results file for the device under the name the
    * simulator really used. */
   xctx->hier_attr[xctx->currsch].auto_spec = auto_spec_would_specialize(n);
   /* GUARD AS-STRIP, issue 1227, AND IT IS THE SAME ANSWER THE DECK GETS. When
    * the netlister is going to give this copy a cell of its own it feeds that
    * cell a property string with the unusable settings taken out
    * (get_additional_symbols above), so the sheet the designer is now standing
    * on has to be read the same way -- otherwise the annotation surface
    * resolves `model=@modeln` to a value the simulator never saw and asks the
    * results file for a device under a name nothing wrote. RULING D5-1. One
    * function answers for both doors; see lost_attrs_strip_unusable(). */
   if(xctx->hier_attr[xctx->currsch].auto_spec) {
     char *stripped = NULL;
     lost_attrs_strip_unusable(n, &stripped);
     my_strdup(_ALLOC_ID_, &xctx->hier_attr[xctx->currsch].prop_ptr, stripped);
     my_free(_ALLOC_ID_, &stripped);
   }

   dbg(1,"descend_schematic(): inst_number=%d\n", inst_number);
   my_strcat(_ALLOC_ID_, &xctx->sch_path[xctx->currsch+1], find_nth(str, ",", "", 0, inst_number));
   my_free(_ALLOC_ID_, &str);
   dbg(1,"descend_schematic(): inst_number=%d\n", inst_number);
   my_strcat(_ALLOC_ID_, &xctx->sch_path[xctx->currsch+1], ".");
   xctx->sch_inst_number[xctx->currsch] = inst_number;
   dbg(1, "descend_schematic(): current path: %s\n", xctx->sch_path[xctx->currsch+1]);
   dbg(1, "descend_schematic(): inst_number=%d\n", inst_number);

   xctx->previous_instance[xctx->currsch]=n;
   xctx->zoom_array[xctx->currsch].x=xctx->xorigin;
   xctx->zoom_array[xctx->currsch].y=xctx->yorigin;
   xctx->zoom_array[xctx->currsch].zoom=xctx->zoom;
   /* issue 1715: record, for the level being left, whether its unsaved edits are in a ~ THIS
    * session wrote -- go_back() adopts that file on the way up and nothing else. */
   xctx->sch_backup_mine[xctx->currsch] = level_backup_is_mine();
   xctx->sch_backup_from_tab[xctx->currsch] = level_from_tab(); /* issue 2077: nothing of this window's own */
   level_backup_note(xctx->currsch); /* issue 1999: what that file is, and its bytes */
   xctx->sch_readonly[xctx->currsch] = xctx->readonly; /* issue 1905: go_back() puts it back */
   undo_park_level(filename, set_title & 1); /* issue 2008: the undo list of the sheet that is left waits for the way back up */
   xctx->currsch++;
   ++level_move_seq; /* issue 1998 */
   hilight_child_pins();
   unselect_all(1);
   dbg(1, "descend_schematic(): filename=%s\n", filename);
   /* we are descending from a parent schematic downloaded from the web */
   if(!tclgetboolvar("keep_symbols")) remove_symbols();
   descend_ok = load_schematic(1, filename, (set_title & 1), alert);
   if(!descend_ok) {
     /* xctx->currsch was ALREADY incremented above, so this 0 does not mean
      * "nothing happened" -- the window is one level down on a page that failed
      * to load and the caller must go_back. Its own token, deliberately not
      * lumped in with the refusals (issue 0250). */
     char msg[PATH_MAX + 128];
     my_snprintf(msg, S(msg), "Descend: could not load %s", filename);
     descend_set_error("load-failed", NULL, msg, 1);
   }
   if(descend_ok) {
     /* Outcome-level action log: record the coordinate-free, replay-stable form
      * `xschem descend -inst <name>`, absorbing the provisional select_at the
      * selecting click stashed (n = the parent instance it selected). Empty name
      * (rare, unnamed instance) falls back to the plain form + a flushed
      * select_at. doc/claude/specs/action_log_absorb.md */
     /* issue 2119: a way down that took the cell's own schematic says so (descend_took_own) */
     /* issue 2234: the line names the copy and the view (descend_log_line()); a way down that
      * took the cell's own schematic names no view, `-own` says which schematic it was */
     if(descend_logname[0] && descend_took_own)
       descend_log_line("descend -own", n, descend_logname, descend_logcopy, NULL);
     else if(descend_logname[0])
       descend_log_line("descend", n, descend_logname, descend_logcopy, descend_logview);
     else log_action(descend_took_own ? "xschem descend -own" : "xschem descend");
     /* issue 2171: for a door into a new tab, whose own line carries this answer (its way down's
      * line is kept out of the log): newwin_door_answers, hi_descend_newwin (xschem.tcl) */
     tclsetvar("descend_took_own_last", descend_took_own ? "1" : "0");
     descend_took_own = 0;
     /* issue 2038: the sheet is open: the whole sentence of a way down that took the cell's own
      * schematic after `Yes` is said in the Command window, once (the status line has its short
      * form: get_sch_from_sym()). Not for a walk that goes down quietly (no title bit), by the
      * rule of descend_refusal_say(). */
     if(descend_fallback_whole[0] && has_x && (set_title & 1)) {
       tclsetvar("descend_fallback_msg", descend_fallback_whole);
       tcleval("if {[info procs ciw_echo] ne {}} {ciw_echo $::descend_fallback_msg note}");
     }
     if(xctx->hilight_nets) {
       prepare_netlist_structs(0);
       propagate_hilights(1, 0, XINSERT_NOREPLACE);
     }
     dbg(1, "descend_schematic(): before zoom(): prep_hash_inst=%d\n", xctx->prep_hash_inst);

     if(xctx->rects[GRIDLAYER] > 0 && tcleval("info exists ngspice::ngspice_data")[0] == '0') {
       Graph_ctx *gr = &xctx->graph_struct;
       xRect *r = &xctx->rect[GRIDLAYER][0];
       if(r->flags & 1) {
         /* ISSUES 0865 / 0868 -- GUARD G2: DESCENDING IS NOT A REQUEST.
          *
          * This was the second of two UNGATED publishers. Walk into a child that
          * happens to carry a graph rect with cursor B on and the child's sheet
          * ACQUIRED a node-voltage annotation -- with `Simulation > Graphs >
          * Live annotate probes with 'b' cursor` in its shipped UNTICKED state,
          * i.e. with the user having asked for nothing. Move the cursor
          * afterwards and the number stays where it was: RULING D5-1, a number
          * that was not measured for the state it is shown in. The user's rule
          * on this whole family is verbatim "MUST ONLY HAPPEN WHEN USER
          * REQUESTS IT!!".
          *
          * The six re-annotate sites the user reaches BY MOVING A CURSOR
          * (callback.c x5, scheduler.c swap_cursors) have always tested this
          * switch; this site and raw_read()'s tail (save.c, guard G1) did not.
          * The spelling is deliberately identical to those six so one grep finds
          * one gate shape.
          *
          * ⚠ WHAT IS DELIBERATELY *NOT* GATED: both arms of `xschem set
          * cursor2_x <t>`. That verb is a sentence somebody TYPED, naming a
          * time, which is what "the user requested it" means; it is also the
          * scripting verb and step S11's only road. See doc/claude/issues/
          * 0868-*.md and row V25 of tests/headless/test_op_annot.tcl, which pins
          * that decision so a later crew meets an explained row rather than what
          * looks like a missed gate.
          *
          * ⚠ THE USER'S ON-REQUEST DOOR IS THE NEW MODE, not this site. Gating
          * here without `xschem annotate_at` / cadence::annot_tran would leave a
          * user who cannot annotate a transient at all -- measured, with the box
          * off no gesture in the program re-measured the stale number.
          *
          * ⚠ ROW V23b GREPS THIS FUNCTION'S BODY for the switch name with C
          * comments STRIPPED, so this paragraph may name it freely and the code
          * line below is what the row actually counts. */
         if(tclgetboolvar("live_cursor2_backannotate") && (xctx->graph_flags & 4)) {
           backannotate_at_cursor_b_pos(r, gr);
         }
       }
     }
   }
   descend_fallback_whole[0] = '\0';
   /* Cadence-style browse mode: a descended schematic opens READ-ONLY by default.
    * Off by default (descend_readonly=0 -> normal editable descend, unchanged);
    * cadence_style_rc turns it on. Only the descended level is forced: ascending
    * (go_back) reloads the parent via load_schematic and gives it back the mode it
    * was in when it was left (sch_readonly[], issue 1905). Edit it with Ctrl-2 /
    * View > Toggle Read Only / the "Descend schematic (edit)" context-menu item. */
   /* ISSUE 0979. Was `descend_ok && tclgetboolvar(...)`. A reader would assume a
    * FAILED descend left nothing behind and so needed no read-only stamp. It does
    * not: xctx->currsch was already incremented above, so the window is one level
    * down on a blank buffer named after the file that could not be loaded. In
    * Cadence-style browse mode that blank buffer came back EDITABLE, so an
    * accidental save would create that junk file -- inside the one mode whose whole
    * purpose is looking without touching. */
   if(tclgetboolvar("descend_readonly")) {
     xctx->readonly = 1;
     set_modify(-1); /* refresh window title to show the read-only marker */
   }
   /* Re-arm the animated-highlight tick (issue 0034): the child reloaded into a fresh
    * context whose per-window animation tick is unarmed, and descend is not a highlight
    * MUTATION (the only thing that otherwise calls net_hilight_anim_update), so without
    * this a blink/marching-ants highlight freezes after descend. Cheap: the function
    * short-circuits to one boolean read when nothing animates. Arms every open window,
    * so the new-window descend path (open_sub_schematic) is covered too. */
   if(descend_ok) net_hilight_anim_update();
   /* Descending changes this window's current level, so a LINKED window one level away must be
    * re-synced from the new state (mirror of the go_back sync). Idempotent + cheap when no
    * linked window exists. issue 0073 child->parent. */
   if(descend_ok) net_hilight_sync_descend_windows();
   zoom_full(1, 0, 1 + 2 * tclgetboolvar("zoom_full_center"), 0.97);
 }
 return descend_ok;
}

/* issue 2116: the one sentence of go_back()'s guard, in the Command window, and its short form,
 * the way out first, in the status line of the window in front (xschem::field_say, issue 1970) */
static void go_back_other_tab_say(void)
{
  tcleval("catch {ciw_echo {Go up: nothing was saved or dropped and no level was left, because "
          "another tab came in front while the question was up. Go to the tab of the block and "
          "go up again.} error}; "
          "catch {xschem::field_say {Go to the tab of the block and go up again: nothing was "
          "saved or dropped (Go up)}}");
}

/* ISSUE 2098 -- A WAY UP THAT WAS NOT MADE LEAVES NO LIVE LINE IN THE SESSION LOG. go_back()
 * writes its own line (`xschem go_back`) only when the level was left. Where it returned with
 * the level kept (Cancel at its question; a Yes whose save did not happen: a No at one of the
 * save's two questions, a write that failed; an answer given after another tab came in front)
 * it wrote nothing, and the wrapper of the menu pick, the toolbar button or the typed line then
 * wrote the door's live line because nothing had logged itself: a replay of that log ran the
 * way up once more, and its question came up where the session had been answered. Now the way up writes a comment
 * in its place, as File > Clear Schematic and File > Open do (door_stop_log(), above):
 * `# declined: xschem go_back` after a Cancel and after an answer given in another tab,
 * `# not saved, answered No: xschem go_back` and `# failed: xschem go_back` after a Yes whose
 * save did not happen. Only the asking form writes it (go_back(1), go_back(3)). */
static void go_back_stop_log(int what)
{
  door_stop_log(what == 1 ? "xschem go_back" : "xschem go_back 3");
}

/*
 * what:
 * 1: ask gui user confirm if schematic modified
 * 2: do *NOT* reset window title
 */
void go_back(int what)
{
 int save_ok;
 int from_embedded_sym;
 int save_modified;
 char filename[PATH_MAX];
 char msg[PATH_MAX + 100];
 int prev_sch_type;
 int confirm = what & 1;
 int set_title = !(what & 2);
 int gave_up = 0;   /* issue 2113: a move (1) or a copy (2) given up, or a cut block put back (4), before the question */
 int had_draw = 0;  /* issue 2114: a wire (5), a line (6), a rectangle (7), a polygon (8) or an
                     * arc (9) was begun when the door was pressed */
 int with_move = 0; /* ... and went with the move, as with Escape (the same numbers) */
 int gave_draw = 0; /* ... or was given up when the level was left */

 save_ok=1;
 dbg(1,"go_back(): sch[xctx->currsch]=%s\n", xctx->sch[xctx->currsch]);
 prev_sch_type = xctx->netlist_type; /* if CAD_SYMBOL_ATTRS do not hilight_parent_pins */
 if(xctx->currsch>0)
 {
  /* ISSUE 2113 -- THE WAY UP GIVES A MOVE OR A COPY UNDER WAY UP BEFORE ITS QUESTION, as a netlist
   * and a save do (door_gives_up_in_hand(), callback.c: the block goes back where it was, no
   * undo step is left, the title is as before the move, what was selected stays selected until
   * the level is left). It replaces the rule of issue 1716 at this door: there a live fluid drag
   * was put down where the pointer was and the question asked about it, and a `Yes` pressed in
   * passing wrote the displaced block into the cell. The question below now asks only about
   * edits made before the move; with none, no box comes. One sentence says it when the door's
   * work is done (door_gave_up_say(), below at each way out).
   * What the give-up leaves alone keeps the old rule (end_live_fluid_drag(), callback.c): a
   * move's bit with nothing selected, a placement or a paste in hand (given up at the `Yes`
   * by save_schematic_asked(), issue 2028). Only when asking: go_back(0|2) is the scripted
   * form, which drops the level's edits unasked. */
  if(confirm) {
    /* issue 2114, read FIRST: the save of a `Yes` below unselects, which takes the bit of a
     * wire, a line or a shape begun off without its teardown when something is selected */
    had_draw = (xctx->ui_state & STARTWIRE) ? 5 : (xctx->ui_state & STARTLINE) ? 6 :
               (xctx->ui_state & STARTRECT) ? 7 : (xctx->ui_state & STARTPOLYGON) ? 8 :
               (xctx->ui_state & STARTARC) ? 9 : 0;
    /* a move or a copy under way goes before the question, and a drawing begun with it
     * (door_before_box(), callback.c: both went, the wire or line command with them) */
    gave_up = door_before_box("Go up", &with_move);
    if(with_move) had_draw = 0;
  }
  /* if current sym/schematic is changed ask save before going up */
  if(xctx->modified)
  {
    if(confirm) {
      char as[PATH_MAX+100];
      int own_n = xctx->window_number; /* issue 2116: the window the question is asked in */
      /* name the cell being left, so the user knows which level this is about */
      my_snprintf(as, S(as), "ask_save {Schematic \"%s\" has unsaved changes.\n\nSave changes to this cell before returning to the upper level?}",
                  get_cell(xctx->sch[xctx->currsch], 0));
      door_stop_begin(); /* issue 2098: what go_back_stop_log() reads is this question's save */
      tcleval(as);
      /* ISSUE 2116 -- AN ANSWER GIVEN AFTER ANOTHER TAB OR WINDOW CAME IN FRONT SAVES NOTHING,
       * DROPS NOTHING AND LEAVES NO LEVEL. No hand gets there (the box holds the pointer and
       * the keyboard); a script that made a tab while the box was up did, and the `Yes` then
       * saved and went up in THAT tab's context, which stands at its top sheet: xschem ended
       * with `free(): invalid pointer`. The number of a window is never given twice
       * (xctx->window_number, issue 2078), so a tab closed and another made in its place is
       * another window too. Only the current context is read. One sentence when the box was
       * answered Yes or No (go_back_other_tab_say()); a Cancel asked for nothing. */
      if(xctx->window_number != own_n) {
        if(strcmp(tclresult(), "")) go_back_other_tab_say();
        go_back_stop_log(what); /* issue 2098: no level was left */
        return;
      }
      /* issue 2028: a symbol, a text or a paste still in hand is given up before this save too
       * (save_schematic_asked()); it was written into the cell put down. A move in mid-air was
       * given up above, before the question (issue 2113) */
      if(!strcmp(tclresult(), "yes") ) {
        save_ok = save_schematic_asked(xctx->sch[xctx->currsch]);
        /* ISSUE 2232 -- THE SAVE OF THIS DOOR'S `Yes` HAS ITS OWN LINE IN THE SESSION LOG, as at
         * File > Open (ask_new_file(), issue 2192). The `Yes` wrote the block's file and the log
         * held `xschem go_back` alone: given again through the replay door, the way up asked
         * its question again, where the session had answered it and written the cell. With
         * the save's line before it the way up finds nothing unsaved and asks nothing. Only
         * where the file was written, and where
         * the line takes no other line out of the log (door_press_is_own, xschem.tcl; a typed
         * line of several commands whose last is this door keeps the commands before it:
         * door_typed_first). The way up writes its own line after it, below. */
        if(save_ok && (!strcmp(tcleval("door_press_is_own {xschem go_back}"), "1") ||
                       !strcmp(tcleval("door_typed_first {xschem go_back} 2"), "1"))) log_action("xschem save");
      }
      else if(!strcmp(tclresult(), "") ) {
        door_before_box_say(gave_up, with_move); /* issue 2113: the level stays, the move is given up */
        go_back_stop_log(what); /* issue 2098: a Cancel leaves no live line */
        return;
      }
      /* "No": discard this level's edits -> drop its cellName~ backup, BUT ONLY IF
       * THIS SESSION WROTE IT (issue 1486). The two usually coincide -- a modified
       * buffer normally means write_backup() ran -- but not when the write was
       * suppressed: with `autosave_backup` off (issue 0601) or a read-only
       * suppression, xctx->modified is 1 and no "~" of ours exists, so the
       * unconditional call deleted a previous session's crash recovery for this
       * cell. Same defect as clear_schematic()'s above, one call site away. */
      else remove_backup_if_owned();
    }
    /* do not automatically save if confirm==0. Script developers should take care of this */
    /*
     * else {
     *   save_ok = save_schematic(xctx->sch[xctx->currsch], 0);
     * }
     */
  }
  if(save_ok==0) {
    /* ISSUE 1975: THE WAY BACK UP ANSWERED `Save` WHOSE SAVE DID NOT HAPPEN STAYS ON THE LEVEL.
     * It said `file opening for write failed! <cell>` in a second alert and went up all the
     * same, away from the edits the save's own alert had just called "still in the window".
     * save_schematic() has said what was not written, why and the way out (issues 1960, 1974);
     * here the level stays as it is and one line says that the way up was not made. */
    fprintf(errfp, "go_back(): %s was not saved: not going up\n", xctx->current_name);
    door_before_box_say(gave_up, with_move); /* issue 2113: before the line below, which then stands */
    go_back_stop_log(what); /* issue 2098: the save of a Yes did not happen and the level stays */
    my_snprintf(msg, S(msg), "Not going up: '%s' was not saved, and its unsaved edits are "
        "still in the window. Save it under another name (File > Save as), or go up again "
        "and answer No to drop the edits.", get_cell_w_ext(xctx->sch[xctx->currsch], 0));
    statusmsg_hold(msg, 1);
    if(has_x) {
      tclsetvar("ciw_line", msg);
      tcleval("if {[info procs ciw_echo] ne {}} {ciw_echo $ciw_line note}");
    }
    return;
  }
  /* ISSUE 2114 -- A WIRE OR A LINE BEGUN IS GIVEN UP WHEN THE LEVEL IS LEFT. It stayed in hand
   * across the way up (the unselect below keeps ui_state when nothing is selected) with its
   * start point on the sheet that was left: the next click stored a wire from there on the
   * sheet above. Given up here, when it is known that the level goes (after the question: at
   * a Cancel, and when the save of a `Yes` does not happen, the level stays and nothing is
   * given up here), by the teardown the
   * other gates use (abort_wire_line_command(), callback.c: the wire or line command goes
   * off too, nothing is stored, no undo step). Only at the door a hand uses (confirm): a
   * script's trip up and down again (go_back(0|2)) comes back to the sheet the wire was
   * begun on. A rectangle, a polygon, an arc or a circle begun goes the same way, by the
   * shapes' own teardown (abort_shape_draw(): a polygon is dropped, not closed and stored).
   * had_draw was read before the question: the drawing was in hand then and the level goes
   * now, so it is given up whatever the save's unselect left of its bits, and the teardown
   * takes the command mode off. A zoom box being dragged is no drawing and is as before. */
  if(had_draw) {
    if(had_draw <= 6) abort_wire_line_command(); else abort_shape_draw();
    gave_draw = had_draw;
  }
  unselect_all(1);
  if(!tclgetboolvar("keep_symbols")) remove_symbols();
  from_embedded_sym=0;
  if(strstr(xctx->sch[xctx->currsch], ".xschem_embedded_")) {
    /* when returning after editing an embedded symbol
     * load immediately symbol definition before going back (.xschem_embedded... file will be lost)
     */
    load_sym_def(xctx->sch[xctx->currsch], NULL);
    from_embedded_sym=1;
  }
  my_free(_ALLOC_ID_, &xctx->sch[xctx->currsch]);
  if(xctx->portmap[xctx->currsch].table) str_hash_free(&xctx->portmap[xctx->currsch]);

  xctx->sch_path_hash[xctx->currsch] = 0;
  xctx->currsch--;
  ++level_move_seq; /* issue 1998 */
  my_free(_ALLOC_ID_, &xctx->hier_attr[xctx->currsch].prop_ptr);
  my_free(_ALLOC_ID_, &xctx->hier_attr[xctx->currsch].templ);
  my_free(_ALLOC_ID_, &xctx->hier_attr[xctx->currsch].sym_extra);
  xctx->hier_attr[xctx->currsch].auto_spec = 0;            /* issue 1201 */
  save_modified = xctx->modified; /* we propagate modified flag (cleared by load_schematic */
                            /* by default) to parent schematic if going back from embedded symbol */

  my_strncpy(filename, xctx->sch[xctx->currsch], S(filename)); /* logical cell name */
  undo_park_leave(); /* issue 2008: was anything changed below, and does the sheet that was left come back? */
  /* If the parent has unsaved edits persisted in its cellName~.sch backup, load
   * those instead of the on-disk cellName.sch -- the buffer's logical identity
   * stays cellName and it returns flagged modified, so descending neither lost
   * edits nor required a save (load_backup_as does the content/identity split). A
   * clean parent (no ~) loads normally. Embedded-symbol returns keep the plain disk
   * path (deferred). doc/claude/specs/descend_hierarchy_in_memory.md
   *
   * ISSUE 1715: ONLY A ~ THIS SESSION WROTE FOR THIS LEVEL. load_backup_as() adopts any ~ that
   * exists, and then set_modify(1) rewrites it and records it as ours -- so a file some other
   * session left beside an UNTOUCHED parent (a crash, a kill, a scripted exit, the cancelled drag
   * of issue 1716) turned the parent dirty on the way up, showed the user that file's geometry
   * instead of the cell's, made "Yes" save it into the cell and made "No" delete a crash recovery
   * that was never ours (issue 1486). descend recorded in sch_backup_mine[] whether the level it
   * left held unsaved edits in a ~ it had written itself; anything else loads the cell from disk
   * and leaves the ~ exactly where it is, neither adopted nor deleted (test_drag_abort_backup_1716 G). */
  {
    int mine = xctx->sch_backup_mine[xctx->currsch];
    /* issue 1999: the file is looked at before it is taken. One that something else has written
     * since this window left the level (another xschem on the same cell) is left as it is, and
     * the window shows its own sheet from the bytes kept at the way down; so it does when the
     * file is gone without this process' doing, or cannot be read (level_backup_replaced(),
     * level_backup_return(), save.c, which says so) */
    int theirs = (mine && !from_embedded_sym) ? level_backup_replaced(xctx->currsch, filename) : 0;
    /* issue 2077: was this level one the window was only given (by a door into a new tab, or by
     * an earlier way up like this one) and never edited? Read before the mark is cleared. */
    int carried = xctx->sch_backup_from_tab[xctx->currsch];
    /* issue 2097: ...and did its way down write nothing of a sheet it only carried? */
    int unwritten = xctx->sch_backup_unwritten[xctx->currsch];
    int took = 0;
    xctx->sch_backup_mine[xctx->currsch] = 0;  /* consumed: this level is current again */
    xctx->sch_backup_from_tab[xctx->currsch] = 0; /* issue 2077: a tab that went up asks as before */
    /* issue 1951: the file the descend noted as this window's is read whatever the autosave
     * setting says now (load_backup_mine(), save.c) */
    if(theirs) level_backup_return(filename, set_title, theirs);
    else if(from_embedded_sym || !mine || !load_backup_mine(filename, set_title)) {
      load_schematic(1, filename, set_title, 1);
    }
    else took = 1; /* the level's own file was read (load_backup_mine() answered 1) */
    /* issue 2077: THE WINDOW CAME UP TO A SHEET IT ONLY CARRIES. Without this note a block's tab
     * that went up to the bench and down again, with nothing edited there, was asked about the
     * bench at its close, and Yes wrote the bench from that tab. The level was given to it and never edited here (carried), and the sheet was
     * read just now from the file of the line of edits it shares with another tab (issue 2040:
     * xctx->backup_shared, set by that load for a level whose sch_backup_tab[] was 3). Noted
     * with the count of edits, which the load took (load_backup_as_1()): a way down again with
     * no edit in between marks the level 2 (level_from_tab(), save.c), and a close in the
     * block's tab then leaves it out of its questions (carried_level(), save.c). An edit on
     * this sheet moves the count and the level asks, as before. */
    if(took && carried && xctx->backup_shared) xctx->backup_from_tab = 2;
    /* issue 2097: the sheet that comes up is not the one this tab showed when it went down:
     * one sentence (way_up_carried_say(), save.c). Only at the door a hand uses (confirm): the
     * walk of a close that asks nothing goes up unasked (go_back(0)) in a tab that is then gone */
    xctx->sch_backup_unwritten[xctx->currsch] = 0;
    if(unwritten && confirm && mine && !theirs && !from_embedded_sym) way_up_carried_say(filename, took);
    /* issue 1999: consumed with the mark; bytes that could not be shown stay held */
    if(!theirs) level_backup_forget(xctx, xctx->currsch);
  }
  undo_park_back(); /* issue 2008: the level's undo list comes back with its sheet, or stays empty */
  /* ISSUE 1905: THE LEVEL COMES BACK IN THE MODE IT WAS LEFT IN. The load above sets the
   * read-only flag from the file's writability alone, so a sheet that was read-only for
   * another reason -- opened read-only (ASE-L's Design Window, Open Recent), or reached by a
   * descend in browse mode (descend_readonly) -- came back EDITABLE: read-only, descend,
   * descend, back up one level, and the sheet could be edited. descend recorded the mode in
   * sch_readonly[]; a level that was read-only is read-only again. A level that was editable
   * stays as the load left it: editable, or read-only when its file is not writable. */
  if(xctx->sch_readonly[xctx->currsch] && !xctx->readonly) {
    xctx->readonly = 1;
    set_modify(-1); /* the window title carries the marker */
  }
  xctx->sch_readonly[xctx->currsch] = 0; /* consumed: this level is current again */
  /* if we are returning from a symbol created from a generator don't set modified flag on parent
   * as these symbols can not be edited / saved as embedded
   * xctx->sch_inst_number[xctx->currsch + 1] == -1 --> we came from an inst with no embed flag set */
  if(from_embedded_sym && xctx->sch_inst_number[xctx->currsch] != -1)
    xctx->modified=save_modified; /* to force ask save embedded sym in parent schematic */

  if(xctx->hilight_nets) {
    if(prev_sch_type != CAD_SYMBOL_ATTRS) hilight_parent_pins();
    propagate_hilights(1, 1, XINSERT_NOREPLACE);
  }
  xctx->xorigin=xctx->zoom_array[xctx->currsch].x;
  xctx->yorigin=xctx->zoom_array[xctx->currsch].y;
  xctx->zoom=xctx->zoom_array[xctx->currsch].zoom;
  xctx->mooz=1/xctx->zoom;

  change_linewidth(-1.);
  draw();
  /* Re-arm the animated-highlight tick after ascending (issue 0034): the parent reloaded
   * into a fresh context whose tick is unarmed; like descend, go_back is not a highlight
   * mutation, so a blink/marching-ants highlight would otherwise freeze on pop. */
  net_hilight_anim_update();
  /* Ascending re-maps this window's highlights to a new current level (hilight_parent_pins
   * above), so a LINKED window one level away must be re-synced from the new state -- e.g. a
   * secondary window that ascends back to depth-1 of the primary must now light the primary's
   * buried-net cue. go_back is not a highlight-mutation hook, so sync explicitly here. Cheap
   * (a no-op when no linked window exists). issue 0073 child->parent. */
  net_hilight_sync_descend_windows();

  /* Self-log at the core (issue 0071 atom 3): go_back() is 1:1 with the user verb
   * "return up one level" -- Ctrl-E, BackSpace and the context menu call it directly
   * (bypassing the scheduler branch), and the Tcl walk-ups (hierarchy_close,
   * descend_hierarchy, traversal) reach it as `xschem go_back`. Those walk-ups must
   * log too: their descends already log via descend_schematic's core self-log, so a
   * silent ascend would leave the replayed hierarchy level drifted. The currsch==0
   * no-op and the Save/No/Cancel "Cancel" path return before this -> no phantom.
   * Wrapper copies (context-menu table, Layer A csv) dedup via actionlog_cmd_logged.
   * doc/claude/code_analysis/action_log_coverage_audit_and_core_selflog_refactor.md */
  if(what == 1) log_action("xschem go_back");
  else log_action("xschem go_back %d", what);
  /* issues 2113, 2114: what the way up gave up, said now that the sheet above is shown, so
   * that it is what stands in the status line; the Command window once */
  door_before_box_say(gave_up, with_move);
  door_gave_up_say(gave_draw, "it was begun on the sheet below");

  dbg(1, "go_back(): current path: %s\n", xctx->sch_path[xctx->currsch]);
 }
}

void clear_schematic(int cancel, int symbol)
{
      int above = 0; /* issue 1994: answers about the edited sheets above are held */
      int typed_own = 0; /* issue 2232: the typed line's own clear is still to be written */
      if(cancel == 1) {
        /* issue 2113: the `save file?` below has a Yes that saves: a move or a copy under way is
         * given up before it (door_before_box(), callback.c; it was put down, issue 1716 G1) */
        int with = 0, gave = door_before_box("Clear", &with);
        door_before_box_say(gave, with);
        /* issue 1994: inside a block, at a hand's door, the edited sheets above are asked
         * about first (clear_asks_above()), then the sheet on screen; nothing is saved,
         * cleared or removed before the last answer */
        above = clear_asks_above();
        if(above == -1) {
          if(typed_load_asks()) typed_line_declined(); /* issue 2029: for the action log */
          /* issue 2192: the same door given up one question earlier than `save file?` leaves
           * the same comment by the same road (door_stop_log(), as in ask_new_file() above):
           * the menu's entry and the key Ctrl-n wrote the live `xschem clear schematic` here,
           * and given again it cleared the block's sheet. Of a typed line of several
           * commands the commands before the door stay live (it was one comment, whole, by
           * the call above alone). */
          door_stop_begin();
          door_stop_log(symbol ? "xschem clear symbol" : "xschem clear schematic");
          return;
        }
        {
          /* ISSUE 2232 -- THE SAVE OF THIS DOOR'S `Yes` HAS ITS OWN LINE IN THE SESSION LOG, as
           * at File > Open (ask_new_file(), issue 2192). The `Yes` wrote the sheet's file and
           * the log held the door's line alone (`xschem clear schematic`): given again
           * through the replay door, the door asked `save file?` again, where the session
           * had answered it and written the file. With the save's line before it the door
           * finds nothing unsaved and asks nothing. Only where save() answered that
           * the file was written under the sheet's own name (not after `No`, not for a
           * read-only sheet, not for a sheet with nothing unsaved, and not for a sheet never
           * saved, whose Save as form writes its own line), and only where the wrapper's own
           * command IS this door or no wrapper writes the press (door_press_is_own,
           * xschem.tcl): any other typed line stays live, whole, as it was. The door's own
           * line is still to come from its wrapper, which writes it only when nothing was
           * written meanwhile: the record is taken back, as save() does after the form of a
           * sheet never saved. */
          int was_modified = xctx->modified, never = sheet_never_saved();
          door_stop_begin(); /* issue 2096 */
          cancel=save(1, 0);
          if(cancel == 1 && was_modified && !never) {
            if(!strcmp(tcleval(symbol ? "door_press_is_own {xschem clear symbol}" :
                                        "door_press_is_own {xschem clear schematic}"), "1")) {
              log_action("xschem save");
              actionlog_cmd_logged = 0;
            /* a typed line of several commands that ENDS in this door: the commands before
             * it, the save, and then the door's own command (door_typed_first and
             * door_typed_own, xschem.tcl), which is written below, AFTER the lines of the
             * walk above a block: written before them, the log given again cleared the
             * window before the walk had saved the bench */
            } else if(!strcmp(tcleval(symbol ? "door_typed_first {xschem clear symbol} 1" :
                                               "door_typed_first {xschem clear schematic} 1"), "1")) {
              log_action("xschem save");
              typed_own = 1;
            }
          }
        }
        if(cancel == -1 && typed_load_asks()) typed_line_declined(); /* issue 2029 */
        if(cancel == -1) door_stop_log(symbol ? "xschem clear symbol" : "xschem clear schematic"); /* issue 2096 */
      }
      if(cancel != -1) { /* -1 means user cancel save request */
        char name[PATH_MAX];
        /* issue 1994: the answers about the sheets above are carried out by the close's own
         * walk (the saves, then what was answered No with its autosave file); the window
         * then stands at its top sheet. A walk that stopped clears nothing. */
        if(above == 1 && !open_carries_above()) return;
        /* issue 2232: the walk's own lines (the saves, the ways up) are lines of this press,
         * and the wrapper adds the door's line only when nothing was written: the log ended
         * on the walk and, given again, on the bench, not on the cleared sheet. Where the
         * press is this door alone the record is taken back, so the door's line follows. */
        if(above == 1 && !strcmp(tcleval(symbol ? "door_press_is_own {xschem clear symbol}" :
                                                  "door_press_is_own {xschem clear schematic}"), "1")) actionlog_cmd_logged = 0;
        if(typed_own) tcleval("door_typed_own"); /* the typed line's own clear, after the walk */
        /* issue 2029: a clear that asked nothing about the sheets above (`xschem clear force`,
         * a script's `xschem clear schematic`) does not take their unsaved edits: an autosave
         * file of a sheet above the one on screen stays beside its cell (the removal below
         * goes by the file this window wrote last, which below an edited bench is the
         * bench's). The next open of that sheet offers the edits. */
        if(above != 1) backup_keep_above();
        /* The current buffer is being discarded (saved above, or the user declined
         * to save). Drop its cellName~.sch autosave backup so a leftover ~ on the
         * next open unambiguously means a crash, not an intentional discard. (A real
         * save already removed it; this no-ops then.) doc/claude/specs/...in_memory.md (B8)
         *
         * ONLY IF THIS SESSION WROTE IT (issue 1486). The buffer being discarded is
         * most often the pristine startup `untitled` placeholder, and then
         * <dir>/untitled~.sch is a PREVIOUS session's crash-recovery autosave of
         * different unsaved work -- the very file xschem_recover_backup() exists to
         * offer back. Deleting one we never wrote is data loss, and it is measured:
         * a plain `xschem clear force` with no edit at all removed a seeded
         * untitled~.sch from the launch directory, which is how a documented test
         * command destroyed a tester's own ~/untitled~.sch.
         *
         * ⚠ B8 HAS TWO DIRECTIONS AND THIS GUARD ONLY ADDRESSES ONE. An earlier
         * revision of this comment said the invariant was "not weakened but
         * STRENGTHENED"; it is not. B8 is "a leftover ~ on the next open
         * unambiguously means a crash", and that is broken both by deleting a ~
         * we did not write (which destroys a real crash's recovery -- the defect
         * above) and by LEAVING one we did (which makes a deliberate discard look
         * like a crash). So the unlink here must still cover EVERY backup this
         * session wrote, including one whose buffer has since been reloaded or
         * replaced -- which is why ownership is a PATH (drop_owned_backup) and not
         * a boolean that load_schematic clears. With the boolean,
         * `load foo; edit; load foo; clear` measurably left foo~.sch behind.
         * Issue 1486, F fix round; rows U1/U4 and U3/U5 hold the two directions. */
        give_up_in_hand(); /* issue 1996: what was begun on the sheet that leaves; before the
                            * removal below, so that nothing it touches is left beside the cell */
        drop_owned_backup();
        xctx->currsch = 0;
        /* issue 2430: a new sheet can have the name of the one before it (`untitled`), so a symbol
         * of Create Instance that waits is told here that its sheet has gone */
        if(has_x) tcleval("catch {formplace::new_sheet}");
        unselect_all(1);
        /* incremental_wire_reroute Phase II: if a fluid stretch gesture is still armed, tearing down
         * the buffer here must drop its move-scoped state -- else a later move_objects(RUBBER) could
         * restore the pre-clear geometry onto the cleared buffer (resurrecting deleted content), and
         * the deep copy / grabbed-coord array would leak. Frees the reroute snapshot (fluid_reroute_
         * discard) and the stretch scope (stretch_grabbed_xy, allocated by select_attached_nets). */
        fluid_reroute_discard();
        move_back_drop();      /* issue 2428 */
        fluid_gesture_free();  /* D1 (Track D): close the Fluid_gesture START snapshot too (clear
                                * is a legitimate 3rd gesture-close point beside move END/ABORT) */
        xctx->stretch_select = 0;
        xctx->stretch_grabbed_n = 0;
        my_free(_ALLOC_ID_, &xctx->stretch_grabbed_xy);
        xctx->fluid_startsel_nid = 0;                   /* issue 0091: drop the user-selected id set */
        my_free(_ALLOC_ID_, &xctx->fluid_startsel_id);
        label_ride_free();  /* wire_label_ride.md S1: a teardown mid-gesture must drop the label
                             * rider set too, else a later move END would leash instance ids that
                             * belong to a different buffer. */
        /* issue 1724: the pin markers belong to the document being discarded. Here
         * and not in clear_drawing(), which descend, go_back and an undo restore
         * run too. Before the draw() below, which is what erases them. */
        pin_marker_clear(NULL);
        remove_symbols();
        clear_drawing();
        /* next free untitled[-n] name, avoiding both files already in pwd_dir -- the very
         * directory the buffer path is composed from just below, which is what issue 0323
         * is about -- and names already open in other windows (issue 0056) */
        if(symbol == 1) {
          xctx->netlist_type = CAD_SYMBOL_ATTRS;
          set_tcl_netlist_type();
          get_unused_untitled_name(pwd_dir, 1, name, S(name));
        } else {
          xctx->netlist_type = CAD_SPICE_NETLIST;
          set_tcl_netlist_type();
          get_unused_untitled_name(pwd_dir, 0, name, S(name));
        }
        my_free(_ALLOC_ID_, &xctx->sch[xctx->currsch]);
        my_mstrcat(_ALLOC_ID_, &xctx->sch[xctx->currsch], pwd_dir, "/", name, NULL);
        my_strncpy(xctx->current_name, name, S(xctx->current_name));
        draw();
        set_modify(0);
        /* a fresh blank untitled buffer is always editable -- there is no file to
         * protect, so clear the read-only flag that may linger from a closed file
         * (e.g. returning to untitled after closing a read-only schematic) */
        xctx->readonly = 0;
        xctx->prep_hash_inst=0;
        xctx->prep_hash_wires=0;
        xctx->prep_net_structs=0;
        xctx->prep_hi_structs=0;
        if(has_x) {
          set_modify(-1);
        }
        /* issue 2031: the cleared sheet is given up, and its undo list goes with it, as at
         * the close of the last tab (issue 2002): `u` on the new sheet brought the cleared
         * sheet back under the new sheet's name. Here, where the clear has happened: not
         * after a question answered Cancel or a walk up that stopped. The lists put aside
         * for the sheets above (issue 2008) go too, with their step files. */
        last_sheet_given_up();
        netlist_notice_down(); /* issue 2455 */
      }
}

/* issue 2002: the close of the last tab (File > Close schematic, Ctrl-w, the tab's own
 * Close; with the tabbed interface off, of the last window) gives the sheet up for an
 * empty new one, and the undo list of the closed sheet goes with it: `u` in the empty
 * window then does nothing, where it brought the closed sheet back under the new sheet's
 * name. The engine's own delete does it: the steps, and for the undo kept on disk the
 * step files and their folder (the next edit makes a new one). Called by the two close
 * arms of `xschem exit` (scheduler.c) right after clear_schematic(), and since issue 2031
 * by clear_schematic() itself after a clear that happened (File > Clear Schematic, its
 * key, File > Clear Symbol, `xschem clear`). */
void last_sheet_given_up(void)
{
  if(xctx) xctx->delete_undo();
}

#ifndef __unix__
/* Source: https://www.tcl.tk/man/tcl8.7/TclCmd/glob.htm */
/* backslash character has a special meaning to glob command,
so glob patterns containing Windows style path separators need special care.*/
void change_to_unix_fn(char* fn)
{
  size_t len, i, ii;
  len = strlen(fn);
  ii = 0;
  for (i = 0; i < len; ++i) {
    if (fn[i]!='\\') fn[ii++] = fn[i];
    else { fn[ii++] = '/'; if (fn[i + 1] == '\\') ++i; }
  }
}
#endif

/* selected: 0 -> all, 1 -> selected, 2 -> hilighted */
void calc_drawing_bbox(xRect *boundbox, int selected)
{
 xRect rect;
 int c, i;
 int count=0;
 #if HAS_CAIRO==1
 int customfont;
 #endif
 char *estr = NULL;

 xctx->show_hidden_texts = tclgetboolvar("show_hidden_texts");
 annot_show_sync_cache();
 boundbox->x1=-100;
 boundbox->x2=100;
 boundbox->y1=-100;
 boundbox->y2=100;
 if(selected != 2) for(c=0;c<cadlayers; ++c)
 {
  int hide_graphs = tclgetboolvar("hide_empty_graphs");
  int waves = (sch_waves_loaded() >= 0);

  for(i=0;i<xctx->lines[c]; ++i)
  {
   if(selected == 1 && !xctx->line[c][i].sel) continue;
   rect.x1=xctx->line[c][i].x1;
   rect.x2=xctx->line[c][i].x2;
   rect.y1=xctx->line[c][i].y1;
   rect.y2=xctx->line[c][i].y2;
   ++count;
   updatebbox(count,boundbox,&rect);
  }

  for(i=0;i<xctx->polygons[c]; ++i)
  {
    double x1=0., y1=0., x2=0., y2=0.;
    int k;
    if(selected == 1 && !xctx->poly[c][i].sel) continue;
    ++count;
    for(k=0; k<xctx->poly[c][i].points; ++k) {
      /* fprintf(errfp, "  poly: point %d: %.16g %.16g\n", k, pp[c][i].x[k], pp[c][i].y[k]); */
      if(k==0 || xctx->poly[c][i].x[k] < x1) x1 = xctx->poly[c][i].x[k];
      if(k==0 || xctx->poly[c][i].y[k] < y1) y1 = xctx->poly[c][i].y[k];
      if(k==0 || xctx->poly[c][i].x[k] > x2) x2 = xctx->poly[c][i].x[k];
      if(k==0 || xctx->poly[c][i].y[k] > y2) y2 = xctx->poly[c][i].y[k];
    }
    rect.x1=x1;rect.y1=y1;rect.x2=x2;rect.y2=y2;
    updatebbox(count,boundbox,&rect);
  }

  for(i=0;i<xctx->arcs[c]; ++i)
  {
    if(selected == 1 && !xctx->arc[c][i].sel) continue;
    arc_bbox(xctx->arc[c][i].x, xctx->arc[c][i].y, xctx->arc[c][i].r, xctx->arc[c][i].a, xctx->arc[c][i].b,
             &rect.x1, &rect.y1, &rect.x2, &rect.y2);
    ++count;
    updatebbox(count,boundbox,&rect);
  }

  for(i=0;i<xctx->rects[c]; ++i)
  {
   if(selected == 1 && !xctx->rect[c][i].sel) continue;
   /* skip graph objects if no datafile loaded */
   if(c == GRIDLAYER && xctx->rect[c][i].flags) {
     if(hide_graphs && !waves) continue;
   }
   rect.x1=xctx->rect[c][i].x1;
   rect.x2=xctx->rect[c][i].x2;
   rect.y1=xctx->rect[c][i].y1;
   rect.y2=xctx->rect[c][i].y2;
   ++count;
   updatebbox(count,boundbox,&rect);
  }
 }
 if(selected == 2 && xctx->hilight_nets) prepare_netlist_structs(0);
 for(i=0;i<xctx->wires; ++i)
 {
   double ov, y1, y2;
   if(selected == 1 && !xctx->wire[i].sel) continue;
   if(selected == 2) {
   /* const char *str;
    * str = get_tok_value(xctx->wire[i].prop_ptr, "lab",0);
    * if(!str[0] || !bus_hilight_hash_lookup(str, 0,XLOOKUP)) continue;
    */
     if(!xctx->hilight_nets || !xctx->wire[i].node ||
       !xctx->wire[i].node[0] || !bus_hilight_hash_lookup(xctx->wire[i].node, 0,XLOOKUP)) continue;
   }
   if(xctx->wire[i].bus == -1.0){
     ov = INT_BUS_WIDTH(xctx->lw)> xctx->cadhalfdotsize ? INT_BUS_WIDTH(xctx->lw) : CADHALFDOTSIZE;
     if(xctx->wire[i].y1 < xctx->wire[i].y2) { y1 = xctx->wire[i].y1-ov; y2 = xctx->wire[i].y2+ov; }
     else                        { y1 = xctx->wire[i].y1+ov; y2 = xctx->wire[i].y2-ov; }
   } else {
     ov = xctx->cadhalfdotsize;
     if(xctx->wire[i].y1 < xctx->wire[i].y2) { y1 = xctx->wire[i].y1-ov; y2 = xctx->wire[i].y2+ov; }
     else                        { y1 = xctx->wire[i].y1+ov; y2 = xctx->wire[i].y2-ov; }
   }
   rect.x1 = xctx->wire[i].x1-ov;
   rect.x2 = xctx->wire[i].x2+ov;
   rect.y1 = y1;
   rect.y2 = y2;
   ++count;
   updatebbox(count,boundbox,&rect);
 }
 if(has_x && selected != 2) {
   for(i=0;i<xctx->texts; ++i)
   {
     int no_of_lines;
     double longest_line;
     if(selected == 1 && !xctx->text[i].sel) continue;

     if(text_hidden(xctx->text[i].flags, TEXT_CTX_SCHEMATIC)) continue;
     #if HAS_CAIRO==1
     customfont = set_text_custom_font(&xctx->text[i]);
     #endif
     estr = my_expand(get_text_floater(i), tclgetintvar("tabstop"));
     if(text_bbox(estr, xctx->text[i].xscale,
           xctx->text[i].yscale,xctx->text[i].rot, xctx->text[i].flip,
           xctx->text[i].hcenter, xctx->text[i].vcenter,
           xctx->text[i].x0, xctx->text[i].y0,
           &rect.x1,&rect.y1, &rect.x2,&rect.y2, &no_of_lines, &longest_line) ) {
       ++count;
       updatebbox(count,boundbox,&rect);
     }
     my_free(_ALLOC_ID_, &estr);
     #if HAS_CAIRO==1
     if(customfont) {
       cairo_restore(xctx->cairo_ctx);
     }
     #endif
   }
 }
 for(i=0;i<xctx->instances; ++i)
 {
  char *type;
  Hilight_hashentry *entry;

  if(selected == 1 && !xctx->inst[i].sel) continue;

  if(selected == 2) {
    int found;
    type = (xctx->inst[i].ptr+ xctx->sym)->type;
    found = 0;
    if( type && IS_LABEL_OR_PIN(type)) {
      entry=bus_hilight_hash_lookup(xctx->inst[i].lab, 0, XLOOKUP );
      if(entry) found = 1;
    }
    if(!found &&  xctx->inst[i].color != -10000 ) {
      found = 1;
    }
    if(!found) continue;
  }

  /* cpu hog 20171206 */
  /*  symbol_bbox(i, &xctx->inst[i].x1, &xctx->inst[i].y1, &xctx->inst[i].x2, &xctx->inst[i].y2); */
  rect.x1=xctx->inst[i].x1;
  rect.y1=xctx->inst[i].y1;
  rect.x2=xctx->inst[i].x2;
  rect.y2=xctx->inst[i].y2;
  /* issue 2389: the strip above a barred name's bar is a size in pixels, another one in
   * sheet units at every zoom. The extent of the sheet is taken without it, so a fit and an
   * export of the whole sheet do not depend on the zoom they were asked at. */
  if(xctx->inst[i].flags & INST_BARBOX) {
    rect.x1 += xctx->inst[i].bar_x;
    rect.y1 += xctx->inst[i].bar_y;
  }
  ++count;
  updatebbox(count,boundbox,&rect);
 }
}

/* flags: bit0: invoke change_linewidth()/xsetLineattributes, bit1: centered zoom */
void zoom_full(int dr, int sel, int flags, double shrink)
{
  xRect boundbox;
  double yzoom;
  double bboxw, bboxh, schw, schh;
  if(flags & 1) {
    if(xctx->change_lw) {
      xctx->lw = 1.;
    }
    xctx->areax1 = -2*INT_LINE_W(xctx->lw);
    xctx->areay1 = -2*INT_LINE_W(xctx->lw);
    xctx->areax2 = xctx->xrect[0].width+2*INT_LINE_W(xctx->lw);
    xctx->areay2 = xctx->xrect[0].height+2*INT_LINE_W(xctx->lw);
    xctx->areaw = xctx->areax2-xctx->areax1;
    xctx->areah = xctx->areay2 - xctx->areay1;
  }
  calc_drawing_bbox(&boundbox, sel);
  dbg(1, "zoom_full: %s, %g %g  %g %g\n",
      xctx->current_win_path, boundbox.x1, boundbox.y1, boundbox.x2, boundbox.y2);
  schw = xctx->areaw-4*INT_LINE_W(xctx->lw);
  schh = xctx->areah-4*INT_LINE_W(xctx->lw);
  bboxw = boundbox.x2-boundbox.x1;
  bboxh = boundbox.y2-boundbox.y1;
  xctx->zoom = bboxw / schw;
  yzoom = bboxh / schh;
  if(yzoom > xctx->zoom) xctx->zoom = yzoom;
  xctx->zoom /= shrink;

  xctx->mooz = 1 / xctx->zoom;
  if(flags & 2) {
    xctx->xorigin = -boundbox.x1 + (xctx->zoom * schw - bboxw) / 2; /* centered */
    xctx->yorigin = -boundbox.y1 + (xctx->zoom * schh - bboxh) / 2; /* centered */
  } else {
    xctx->xorigin = -boundbox.x1 + (1 - shrink) / 2 * xctx->zoom * schw;
    xctx->yorigin = -boundbox.y1 + xctx->zoom * schh - bboxh - (1 - shrink) / 2 * xctx->zoom * schh;
  }
  dbg(1, "zoom_full(): dr=%d sel=%d flags=%d areaw=%d, areah=%d\n", sel, dr, flags, xctx->areaw, xctx->areah);
  dbg(1, "zoom_full(): zoom=%g, xor=%g, yor=%g\n", xctx->zoom, xctx->xorigin, xctx->yorigin);
  dbg(1, "zoom_full(): current_name=%s\n", xctx->current_name);
  if(flags & 1) change_linewidth(-1.);
  /* we do this here since change_linewidth may not be called  if flags & 1 == 0*/
  set_dotsize_from_snap();
  if(dr && has_x) {
    draw();
    redraw_w_a_l_r_p_z_rubbers(1);
  }
}

void view_zoom(double z)
{
  double factor;
  factor = z!=0.0 ? z : CADZOOMSTEP;
  if(xctx->zoom<CADMINZOOM) return;
  xctx->zoom/= factor;
  xctx->mooz=1/xctx->zoom;
  xctx->xorigin=-xctx->mousex_snap+(xctx->mousex_snap+xctx->xorigin)/factor;
  xctx->yorigin=-xctx->mousey_snap+(xctx->mousey_snap+xctx->yorigin)/factor;
  change_linewidth(-1.);

  draw();
  redraw_w_a_l_r_p_z_rubbers(1);
}

void view_unzoom(double z)
{
  double factor;
  factor = z!=0.0 ? z : CADZOOMSTEP;
  if(xctx->zoom>CADMAXZOOM) return;
  xctx->zoom*= factor;
  xctx->mooz=1/xctx->zoom;
  /* 20181022 make unzoom and zoom symmetric  */
  /* keeping the mouse pointer as the origin */
  if(tclgetboolvar("unzoom_nodrift")) {
    xctx->xorigin=-xctx->mousex_snap+(xctx->mousex_snap+xctx->xorigin)*factor;
    xctx->yorigin=-xctx->mousey_snap+(xctx->mousey_snap+xctx->yorigin)*factor;
  } else {
    xctx->xorigin=xctx->xorigin+xctx->areaw*xctx->zoom*(1-1/factor)/2;
    xctx->yorigin=xctx->yorigin+xctx->areah*xctx->zoom*(1-1/factor)/2;
  }
  change_linewidth(-1.);
  draw();
  redraw_w_a_l_r_p_z_rubbers(1);
}

void set_viewport_size(int w, int h, double lw)
{
    xctx->xrect[0].x = 0;
    xctx->xrect[0].y = 0;
    xctx->xrect[0].width = (unsigned short)w;
    xctx->xrect[0].height = (unsigned short)h;
    xctx->areax2 = w+2*INT_LINE_W(lw);
    xctx->areay2 = h+2*INT_LINE_W(lw);
    xctx->areax1 = -2*INT_LINE_W(lw);
    xctx->areay1 = -2*INT_LINE_W(lw);
    xctx->lw = lw;
    xctx->areaw = xctx->areax2-xctx->areax1;
    xctx->areah = xctx->areay2-xctx->areay1;
}

/* item 22: the save also FREEZES the screen mooz a fixed-size (`textpx`) graph
 * sizes its text by (xctx->graph_txt_mooz), and the matching restore thaws it, so
 * an export that rescales mooz to a raster draws that text at its on-screen
 * proportion to the strip. A depth counter, because create_ps(fullzoom) nests
 * ps_embedded_graph's pair inside its own: only the OUTERMOST save captures, only
 * the outermost restore clears. Every caller pairs save and restore with no early
 * return between them (svg_embedded_graph, ps_embedded_graph, create_ps, the six
 * `xschem print` arms, spice_netlist.c's hier_psprint bracket) -- keep it so, or
 * the text scale stays frozen until the next export's restore.
 * ⚠ The nesting is UNOBSERVABLE today: its only nested caller is create_ps, and
 * ps_embedded_graph draws a graph only under HAS_LIBJPEG, which this build lacks,
 * so no row can tell the depth counter from an unconditional clear. It is kept
 * because the inner restore would otherwise thaw the outer export mid-page. */
void save_restore_zoom(int save, Zoom_info *zi)
{
  if(save) {
    if(xctx->graph_txt_mooz_depth++ == 0) xctx->graph_txt_mooz = xctx->mooz;
    dbg(1, "save_restore_zoom: save width= %d, height=%d\n", xctx->xrect[0].width, xctx->xrect[0].height);
    dbg(1, "                   zoom=%g\n", xctx->zoom);
    zi->savew = xctx->xrect[0].width;
    zi->saveh = xctx->xrect[0].height;
    zi->savelw = xctx->lw;
    zi->savexor = xctx->xorigin;
    zi->saveyor = xctx->yorigin;
    zi->savezoom = xctx->zoom;
  } else {
    xctx->xrect[0].x = 0;
    xctx->xrect[0].y = 0;
    xctx->xrect[0].width = (unsigned short)zi->savew;
    xctx->xrect[0].height = (unsigned short)zi->saveh;
    dbg(1, "save_restore_zoom: restore width= %d, height=%d\n", xctx->xrect[0].width, xctx->xrect[0].height);
    xctx->areax2 = zi->savew+2*INT_LINE_W(zi->savelw);
    xctx->areay2 = zi->saveh+2*INT_LINE_W(zi->savelw);
    xctx->areax1 = -2*INT_LINE_W(zi->savelw);
    xctx->areay1 = -2*INT_LINE_W(zi->savelw);
    xctx->lw = zi->savelw;
    xctx->areaw = xctx->areax2-xctx->areax1;
    xctx->areah = xctx->areay2-xctx->areay1;
    xctx->xorigin = zi->savexor;
    xctx->yorigin = zi->saveyor;
    xctx->zoom = zi->savezoom;
    xctx->mooz = 1 / zi->savezoom;
    dbg(1, "                   zoom=%g\n", xctx->zoom);
    if(xctx->graph_txt_mooz_depth > 0 && --xctx->graph_txt_mooz_depth == 0)
      xctx->graph_txt_mooz = 0.0;
  }
}

void zoom_box(double x1, double y1, double x2, double y2, double factor)
{
  double yy1;
  if(factor == 0.) factor = 1.;
  RECTORDER(x1,y1,x2,y2);
  xctx->xorigin=-x1;xctx->yorigin=-y1;
  xctx->zoom=(x2-x1)/(xctx->areaw-4*INT_LINE_W(xctx->lw));
  yy1=(y2-y1)/(xctx->areah-4*INT_LINE_W(xctx->lw));
  if(yy1>xctx->zoom) xctx->zoom=yy1;
  xctx->zoom*= factor;
  xctx->mooz=1/xctx->zoom;
  xctx->xorigin=xctx->xorigin+xctx->areaw*xctx->zoom*(1-1/factor)/2;
  xctx->yorigin=xctx->yorigin+xctx->areah*xctx->zoom*(1-1/factor)/2;
  dbg(1, "zoom_box(): zoom=%g\n", xctx->zoom);
}

void zoom_rectangle(int what)
{
  if( (what & START) )
  {
    xctx->nl_x1=xctx->nl_x2=xctx->mousex_snap;xctx->nl_y1=xctx->nl_y2=xctx->mousey_snap;
    xctx->ui_state |= STARTZOOM;
    xctx->rubber_shown &= ~STARTZOOM; /* nothing stroked yet (sel_rubbers_restamp(), move.c) */
  }
  if( what & END)
  {
    xctx->ui_state &= ~STARTZOOM;
    RECTORDER(xctx->nl_x1,xctx->nl_y1,xctx->nl_x2,xctx->nl_y2);
    drawtemprect(xctx->gctiled, NOW, xctx->nl_xx1, xctx->nl_yy1, xctx->nl_xx2, xctx->nl_yy2);
    if( xctx->nl_x1 != xctx->nl_x2 || xctx->nl_y1 != xctx->nl_y2) {
      xctx->xorigin = -xctx->nl_x1; xctx->yorigin = -xctx->nl_y1;
      xctx->zoom = (xctx->nl_x2 - xctx->nl_x1) / (xctx->areaw - 4 * INT_LINE_W(xctx->lw));
      xctx->nl_yy1=(xctx->nl_y2 - xctx->nl_y1) / (xctx->areah - 4 * INT_LINE_W(xctx->lw));
      if(xctx->nl_yy1 > xctx->zoom) xctx->zoom = xctx->nl_yy1;
      xctx->mooz = 1 / xctx->zoom;
      change_linewidth(-1.);
      draw();
      redraw_w_a_l_r_p_z_rubbers(1);
      dbg(1, "zoom_rectangle(): coord: %.16g %.16g %.16g %.16g zoom=%.16g\n",
        xctx->nl_x1, xctx->nl_y1, xctx->mousex_snap, xctx->mousey_snap, xctx->zoom);
    }
  }
  if(what & RUBBER)
  {
    xctx->nl_xx1=xctx->nl_x1;xctx->nl_yy1=xctx->nl_y1;xctx->nl_xx2=xctx->nl_x2;xctx->nl_yy2=xctx->nl_y2;
    RECTORDER(xctx->nl_xx1,xctx->nl_yy1,xctx->nl_xx2,xctx->nl_yy2);
    drawtemprect(xctx->gctiled,NOW, xctx->nl_xx1,xctx->nl_yy1,xctx->nl_xx2,xctx->nl_yy2);
    xctx->rubber_shown &= ~STARTZOOM;
    xctx->nl_x2=xctx->mousex_snap;xctx->nl_y2=xctx->mousey_snap;


    /*  20171211 update selected objects while dragging */
    rebuild_selected_array();
    bbox(START,0.0, 0.0, 0.0, 0.0);
    bbox(ADD, xctx->nl_xx1, xctx->nl_yy1, xctx->nl_xx2, xctx->nl_yy2);
    bbox(SET,0.0, 0.0, 0.0, 0.0);
    draw_selection(xctx->gc[SELLAYER], 0);
    bbox(END,0.0, 0.0, 0.0, 0.0);

    xctx->nl_xx1=xctx->nl_x1;xctx->nl_yy1=xctx->nl_y1;xctx->nl_xx2=xctx->nl_x2;xctx->nl_yy2=xctx->nl_y2;
    RECTORDER(xctx->nl_xx1,xctx->nl_yy1,xctx->nl_xx2,xctx->nl_yy2);
    /* RUBBER|CLEAR: erase only -- see new_polygon() (abort_shape_draw(), callback.c). The
     * draw_selection() overlay above is NOT skipped: the tiled erase wipes the SELLAYER highlight
     * of everything inside the band bbox, and restoring it is not part of the band. */
    if(!(what & CLEAR)) {
      drawtemprect(xctx->gc[SELLAYER], NOW, xctx->nl_xx1,xctx->nl_yy1,xctx->nl_xx2,xctx->nl_yy2);
      xctx->rubber_shown |= STARTZOOM;
    }
  }
}

#define STORE
void draw_stuff(void)
{
   double x1,y1,w,h, x2, y2;
   int i;
   int n = 200000;
   clear_drawing();
   view_unzoom(40);
   #ifndef STORE
   n /= (cadlayers - 4);
   for(xctx->rectcolor = 4; xctx->rectcolor < cadlayers; xctx->rectcolor++) {
   #else
   #endif
     for(i = 0; i < n; ++i)
      {
       w=(xctx->areaw*xctx->zoom/800) * rand() / (RAND_MAX+1.0);
       h=(xctx->areah*xctx->zoom/80) * rand() / (RAND_MAX+1.0);
       x1=(xctx->areaw*xctx->zoom) * rand() / (RAND_MAX+1.0)-xctx->xorigin;
       y1=(xctx->areah*xctx->zoom) * rand() / (RAND_MAX+1.0)-xctx->yorigin;
       x2=x1+w;
       y2=y1+h;
       ORDER(x1,y1,x2,y2);
       #ifdef STORE
       xctx->rectcolor = (int) (16.0*rand()/(RAND_MAX+1.0))+4;
       storeobject(-1, x1, y1, x2, y2, xRECT,xctx->rectcolor, 0, NULL);
       #else
       drawtemprect(xctx->gc[xctx->rectcolor], ADD, x1, y1, x2, y2);
       #endif
     }

     for(i = 0; i < n; ++i)
      {
       w=(xctx->areaw*xctx->zoom/80) * rand() / (RAND_MAX+1.0);
       h=(xctx->areah*xctx->zoom/800) * rand() / (RAND_MAX+1.0);
       x1=(xctx->areaw*xctx->zoom) * rand() / (RAND_MAX+1.0)-xctx->xorigin;
       y1=(xctx->areah*xctx->zoom) * rand() / (RAND_MAX+1.0)-xctx->yorigin;
       x2=x1+w;
       y2=y1+h;
       ORDER(x1,y1,x2,y2);
       #ifdef STORE
       xctx->rectcolor = (int) (16.0*rand()/(RAND_MAX+1.0))+4;
       storeobject(-1, x1, y1, x2, y2,xRECT,xctx->rectcolor, 0, NULL);
       #else
       drawtemprect(xctx->gc[xctx->rectcolor], ADD, x1, y1, x2, y2);
       #endif
     }

     for(i = 0; i < n; ++i)
     {
       w=xctx->zoom * rand() / (RAND_MAX+1.0);
       h=w;
       x1=(xctx->areaw*xctx->zoom) * rand() / (RAND_MAX+1.0)-xctx->xorigin;
       y1=(xctx->areah*xctx->zoom) * rand() / (RAND_MAX+1.0)-xctx->yorigin;
       x2=x1+w;
       y2=y1+h;
       RECTORDER(x1,y1,x2,y2);
       #ifdef STORE
       xctx->rectcolor = (int) (16.0*rand()/(RAND_MAX+1.0))+4;
       storeobject(-1, x1, y1, x2, y2,xRECT,xctx->rectcolor, 0, NULL);
       #else
       drawtemprect(xctx->gc[xctx->rectcolor], ADD, x1, y1, x2, y2);
       #endif
     }
   #ifndef STORE
     drawtemprect(xctx->gc[xctx->rectcolor], END, 0.0, 0.0, 0.0, 0.0);
   }
   #else
   draw();
   #endif
}

static void restore_selection(double x1, double y1, double x2, double y2)
{
  double xx1,yy1,xx2,yy2;
  int intlw = 2 * INT_LINE_W(xctx->lw) + (int)xctx->cadhalfdotsize;
  xx1 = x1; yy1 = y1; xx2 = x2; yy2 = y2;
  RECTORDER(xx1,yy1,xx2,yy2);
  rebuild_selected_array();
  if(!xctx->lastsel) return;
  bbox(START,0.0, 0.0, 0.0, 0.0);
  bbox(ADD, xx1 - intlw, yy1 - intlw, xx2 + intlw, yy2 + intlw);
  bbox(SET,0.0, 0.0, 0.0, 0.0);
  draw_selection(xctx->gc[SELLAYER], 0);
  bbox(END,0.0, 0.0, 0.0, 0.0);
}

/* ISSUE 2390: THE OPTIONS OF A DRAWING COMMAND REACH WHAT THE COMMAND STORES. A wire, a line,
 * a rectangle, an arc or a circle and a polygon were stored with no attribute, whatever the
 * designer wanted: thick, dashed or filled had to be typed into the property form after each
 * one. The key F3 now brings up an options form while the command is active (command_options_form,
 * xschem.tcl), and what is set there is asked for HERE, at the moment an object is stored:
 * drawn_options() answers the attribute string the form's settings make for `cmd` (wire, line,
 * rect, arc, polygon), spelled as a designer types it into the property form (`bus=true`,
 * `dash=5`, `fill=full`), or NULL where nothing is set. So an option applies from the next
 * piece or shape on and never to what is already on the sheet; the settings are the session's
 * (command_options_prop, xschem.tcl) and a command started again finds them.
 * THE LINE OF THE SESSION LOG CARRIES THE ATTRIBUTE: the coordinate form of each verb takes
 * the attribute string as a word (`xschem wire x1 y1 x2 y2 -1 {bus=true}`, `xschem rect ... -1
 * {dash=5}`, `xschem arc x y r a b layer {fill=full}`, `xschem polygon x y ... {bus=true}`), and
 * the line of an object drawn with nothing set is the line it was. Given again the log stores
 * the same object with the same attribute, whatever the replaying session's own options are:
 * the coordinate forms store what they are given and ask for no option (a script's `xschem
 * wire 0 0 100 0` stays a plain wire).
 * Undo: one step for the object, as before; an option that is set pushes none. */
static const char *drawn_options(const char *cmd, char *buf, size_t size)
{
  const char *r;
  char script[64];
  Tcl_Obj *stood = Tcl_GetObjResult(interp); /* the interpreter's result is the caller's */
  buf[0] = '\0';
  Tcl_IncrRefCount(stood);
  my_snprintf(script, S(script), "command_options_prop %s", cmd);
  if(Tcl_GlobalEval(interp, script) == TCL_OK) {
    r = Tcl_GetStringResult(interp);
    if(r && r[0]) my_strncpy(buf, r, size);
  }
  Tcl_SetObjResult(interp, stood);
  Tcl_DecrRefCount(stood);
  return buf[0] ? buf : NULL;
}

/* the session log's line of a wire or a line just stored: as it was with no option set, the
 * attribute as a word after the position (-1: at the end) with one */
static void log_drawn_piece(const char *verb, const char *opt, double x1, double y1, double x2, double y2)
{
  if(opt) log_action("xschem %s %.16g %.16g %.16g %.16g -1 {%s}", verb, x1, y1, x2, y2, opt);
  else if(!strcmp(verb, "wire")) log_action("xschem wire %.16g %.16g %.16g %.16g", x1, y1, x2, y2);
  else log_action("xschem line %.16g %.16g %.16g %.16g", x1, y1, x2, y2);
}

/* ISSUE 2007: `u` (redo 0) AND `U` (redo 1) INSIDE A RUN OF WIRE PIECES STEP THE RUN ONE POINT.
 * Before, `u` with a wire in hand took back the last piece put down and left the wire starting at
 * the end of the piece that was gone. Now the piece goes and the wire in hand starts where that
 * piece started; `U` makes the piece again and the wire starts at its end. Only while the step on
 * top of the undo list is the run's own (xctx->wire_run_cur/head, noted by new_wire() below): with
 * no piece of the run down, after something else moved the list, or with the undo switched off,
 * this answers 0 and the caller gives the wire up (the `undo` arm of run_core(), scheduler.c).
 * Returns 1 when the key is used up. */
int wire_run_step(int redo)
{
  unsigned int ui2, what;
  int lc, before;
  if(!xctx || xctx->no_undo) return 0;
  /* issue 2045: a run of LINE pieces is stepped the same way; its points are noted in the same
   * place (line_run_note(), below). When both a wire and a line hang (`w` pressed with a line
   * begun, Shift-L with a wire begun: neither key gives the other up) the run is the one that
   * clicked last (xctx->wire_run_what) */
  what = xctx->ui_state & (STARTWIRE | STARTLINE);
  if(what == (STARTWIRE | STARTLINE)) what = xctx->wire_run_what;
  if(what != STARTWIRE && what != STARTLINE) return 0;
  if(xctx->cur_undo_ptr != xctx->wire_run_cur || xctx->head_undo_ptr != xctx->wire_run_head) return 0;
  if(!redo && xctx->wire_run_n <= 0) return 0;
  if(redo && xctx->wire_run_n >= xctx->wire_run_top) return 0;
  ui2 = xctx->ui_state2;
  lc = xctx->last_command;
  before = xctx->cur_undo_ptr;
  /* the band goes before the sheet is replaced */
  if(what == STARTWIRE) new_wire(RUBBER|CLEAR, xctx->mousex_snap, xctx->mousey_snap);
  else new_line(RUBBER|CLEAR, xctx->mousex_snap, xctx->mousey_snap);
  pop_undo_keep_selection(redo, 1);
  /* the pop ends in an unselect that can zero ui_state: the wire is still in hand */
  xctx->ui_state |= what;
  xctx->ui_state2 = ui2;
  xctx->last_command = lc;
  if(xctx->cur_undo_ptr == before) {
    /* the list did not move (its oldest step was written over): the run cannot be stepped */
    xctx->wire_run_n = xctx->wire_run_top = 0;
    xctx->wire_run_x[0] = xctx->nl_x1; xctx->wire_run_y[0] = xctx->nl_y1;
    xctx->wire_run_cur = xctx->cur_undo_ptr; xctx->wire_run_head = xctx->head_undo_ptr;
    if(what == STARTWIRE) new_wire(RUBBER, xctx->mousex_snap, xctx->mousey_snap);
    else new_line(RUBBER, xctx->mousex_snap, xctx->mousey_snap);
    return 0;
  }
  xctx->wire_run_n += redo ? 1 : -1;
  xctx->nl_x1 = xctx->nl_x2 = xctx->mx_double_save = xctx->wire_run_x[xctx->wire_run_n];
  xctx->nl_y1 = xctx->nl_y2 = xctx->my_double_save = xctx->wire_run_y[xctx->wire_run_n];
  xctx->rubber_shown &= ~what;
  xctx->wire_run_cur = xctx->cur_undo_ptr;
  xctx->wire_run_head = xctx->head_undo_ptr;
  /* the band from the new start to the pointer */
  if(what == STARTWIRE) new_wire(RUBBER, xctx->mousex_snap, xctx->mousey_snap);
  else new_line(RUBBER, xctx->mousex_snap, xctx->mousey_snap);
  return 1;
}

void new_wire(int what, double mx_snap, double my_snap)
{
  int modified = 0;
  double nl_xx1, nl_yy1, nl_xx2, nl_yy2;
  if( (what & PLACE) ) {
    /* issue 2007: is the undo list still as this run last left it? (read before the push below) */
    int run_was = (xctx->ui_state & STARTWIRE) != 0;
    int run_holds = run_was && !xctx->no_undo && xctx->cur_undo_ptr == xctx->wire_run_cur &&
                    xctx->head_undo_ptr == xctx->wire_run_head;
    double run_x0 = xctx->nl_x1, run_y0 = xctx->nl_y1;
    if( (xctx->ui_state & STARTWIRE) && (xctx->nl_x1!=xctx->nl_x2 || xctx->nl_y1!=xctx->nl_y2) ) {
      char optbuf[160];
      const char *opt = drawn_options("wire", optbuf, S(optbuf)); /* issue 2390: thick */
      xctx->push_undo();
      if(xctx->manhattan_lines & 1) {
        if(xctx->nl_x2!=xctx->nl_x1) {
          nl_xx1 = xctx->nl_x1; nl_yy1 = xctx->nl_y1;
          nl_xx2 = xctx->nl_x2; nl_yy2 = xctx->nl_y2;
          ORDER(nl_xx1,nl_yy1,nl_xx2,nl_yy1);
          storeobject(-1, nl_xx1,nl_yy1,nl_xx2,nl_yy1,WIRE,0,0,opt);
          /* action-log Layer C (spec section 2): every gesture path (release,
           * intermediate click, persistent mode, infix gui, context menu)
           * places its segment through these storeobject calls, so this is the
           * single recording point; one line per stored segment (manhattan
           * modes place up to two). Replaying `xschem wire ...` stores
           * directly in the scheduler, NOT through new_wire -> no double-log. */
          log_drawn_piece("wire", opt, nl_xx1, nl_yy1, nl_xx2, nl_yy1);
          modified = 1;
          hash_wire(XINSERT, xctx->wires-1, 1);
          drawline(WIRELAYER,NOW, nl_xx1,nl_yy1,nl_xx2,nl_yy1, 0.0, 0, NULL);
        }
        if(xctx->nl_y2!=xctx->nl_y1) {
          nl_xx1 = xctx->nl_x1; nl_yy1 = xctx->nl_y1;
          nl_xx2 = xctx->nl_x2; nl_yy2 = xctx->nl_y2;
          ORDER(nl_xx2,nl_yy1,nl_xx2,nl_yy2);
          storeobject(-1, nl_xx2,nl_yy1,nl_xx2,nl_yy2,WIRE,0,0,opt);
          log_drawn_piece("wire", opt, nl_xx2, nl_yy1, nl_xx2, nl_yy2);
          modified = 1;
          hash_wire(XINSERT, xctx->wires-1, 1);
          drawline(WIRELAYER,NOW, nl_xx2,nl_yy1,nl_xx2,nl_yy2, 0.0, 0, NULL);
        }
      } else if(xctx->manhattan_lines & 2) {
        if(xctx->nl_y2!=xctx->nl_y1) {
          nl_xx1 = xctx->nl_x1; nl_yy1 = xctx->nl_y1;
          nl_xx2 = xctx->nl_x2; nl_yy2 = xctx->nl_y2;
          ORDER(nl_xx1,nl_yy1,nl_xx1,nl_yy2);
          storeobject(-1, nl_xx1,nl_yy1,nl_xx1,nl_yy2,WIRE,0,0,opt);
          log_drawn_piece("wire", opt, nl_xx1, nl_yy1, nl_xx1, nl_yy2);
          modified = 1;
          hash_wire(XINSERT, xctx->wires-1, 1);
          drawline(WIRELAYER,NOW, nl_xx1,nl_yy1,nl_xx1,nl_yy2, 0.0, 0, NULL);
        }
        if(xctx->nl_x2!=xctx->nl_x1) {
          nl_xx1=xctx->nl_x1;nl_yy1=xctx->nl_y1;
          nl_xx2=xctx->nl_x2;nl_yy2=xctx->nl_y2;
          ORDER(nl_xx1,nl_yy2,nl_xx2,nl_yy2);
          storeobject(-1, nl_xx1,nl_yy2,nl_xx2,nl_yy2,WIRE,0,0,opt);
          log_drawn_piece("wire", opt, nl_xx1, nl_yy2, nl_xx2, nl_yy2);
          modified = 1;
          hash_wire(XINSERT, xctx->wires-1, 1);
          drawline(WIRELAYER,NOW, nl_xx1,nl_yy2,nl_xx2,nl_yy2, 0.0, 0, NULL);
        }
      } else {
        nl_xx1 = xctx->nl_x1; nl_yy1 = xctx->nl_y1;
        nl_xx2 = xctx->nl_x2; nl_yy2 = xctx->nl_y2;
        ORDER(nl_xx1,nl_yy1,nl_xx2,nl_yy2);
        storeobject(-1, nl_xx1,nl_yy1,nl_xx2,nl_yy2,WIRE,0,0,opt);
        log_drawn_piece("wire", opt, nl_xx1, nl_yy1, nl_xx2, nl_yy2);
        modified = 1;
        hash_wire(XINSERT, xctx->wires-1, 1);
        drawline(WIRELAYER,NOW, nl_xx1,nl_yy1,nl_xx2,nl_yy2, 0.0, 0, NULL);
      }
      xctx->prep_hi_structs = 0;
      /* W3: a freshly drawn wire may pass under existing pins/net-labels -> split it into
       * inter-attachment segments (maintain = split + pin-aware merge). Gated on autotrim_wires.
       * See doc/claude/specs/wire_segment_splitting.md (W3). */
      if(tclgetboolvar("autotrim_wires")) maintain_wire_segments();
      prepare_netlist_structs(0); /* since xctx->prep_hi_structs==0, do a delete_netlist_structs() first,
                                   * this clears both xctx->prep_hi_structs and xctx->prep_net_structs. */
      if(xctx->hilight_nets) {
        propagate_hilights(1, 1, XINSERT_NOREPLACE);
      }
      draw();
      /* draw_hilight_net(1);*/  /* for updating connection bubbles on hilight nets */
    }
    /* a new segment, not stroked yet: unless the click stored nothing and the stroke on screen is
     * already this same point (sel_rubbers_restamp(), move.c) */
    if(!(xctx->ui_state & STARTWIRE) || modified) xctx->rubber_shown &= ~STARTWIRE;
    xctx->nl_x1 = xctx->nl_x2=mx_snap; xctx->nl_y1 = xctx->nl_y2=my_snap;
    xctx->ui_state |= STARTWIRE;
    xctx->wire_run_what = STARTWIRE; /* issue 2045: the note below is a wire's (wire_run_step()) */
    /* ISSUE 2007: THE RUN'S POINTS, for wire_run_step() above. A first click starts a run; a click
     * that put a piece down adds the point the wire in hand now starts at, and cuts off what `U`
     * could have made again of this run. A piece put down after something else moved the undo
     * list (or with the undo off) starts the count afresh: the pieces before it are no longer
     * known to be the steps on top of the list. */
    if(!run_was) {
      xctx->wire_run_n = xctx->wire_run_top = 0;
      xctx->wire_run_x[0] = mx_snap; xctx->wire_run_y[0] = my_snap;
      xctx->wire_run_cur = xctx->cur_undo_ptr; xctx->wire_run_head = xctx->head_undo_ptr;
    } else if(modified) {
      if(!run_holds) {
        xctx->wire_run_n = 0;
        xctx->wire_run_x[0] = run_x0; xctx->wire_run_y[0] = run_y0;
      }
      if(xctx->no_undo) {
        xctx->wire_run_n = 0;
        xctx->wire_run_x[0] = mx_snap; xctx->wire_run_y[0] = my_snap;
      } else {
        if(xctx->wire_run_n >= WIRE_RUN_MAX) { /* a very long run: its oldest point is forgotten */
          memmove(xctx->wire_run_x, xctx->wire_run_x + 1, WIRE_RUN_MAX * sizeof(double));
          memmove(xctx->wire_run_y, xctx->wire_run_y + 1, WIRE_RUN_MAX * sizeof(double));
          xctx->wire_run_n--;
        }
        xctx->wire_run_n++;
        xctx->wire_run_x[xctx->wire_run_n] = mx_snap; xctx->wire_run_y[xctx->wire_run_n] = my_snap;
      }
      xctx->wire_run_top = xctx->wire_run_n;
      xctx->wire_run_cur = xctx->cur_undo_ptr; xctx->wire_run_head = xctx->head_undo_ptr;
    }
    if(modified) set_modify(1);
  }
  if( what & END) {
    xctx->ui_state &= ~STARTWIRE;
  }
  if( (what & RUBBER)  ) {
    drawtemp_manhattanline(xctx->gctiled, NOW, xctx->nl_x1, xctx->nl_y1, xctx->nl_x2, xctx->nl_y2, 0);
    xctx->rubber_shown &= ~STARTWIRE;
    restore_selection(xctx->nl_x1, xctx->nl_y1, xctx->nl_x2, xctx->nl_y2);
    xctx->nl_x2 = mx_snap; xctx->nl_y2 = my_snap;
    if(!(what & CLEAR)) {
      drawtemp_manhattanline(xctx->gc[WIRELAYER], NOW, xctx->nl_x1, xctx->nl_y1, xctx->nl_x2, xctx->nl_y2, 0);
      xctx->rubber_shown |= STARTWIRE;
    }
  }
}

void change_layer()
{
  int k, n, type, c;
  double x1,y1,x2,y2, a, b, r;
  int modified = 0;

   if(xctx->lastsel) xctx->push_undo();
   for(k=0;k<xctx->lastsel; ++k)
   {
     n=xctx->sel_array[k].n;
     type=xctx->sel_array[k].type;
     c=xctx->sel_array[k].col;
     if(type==LINE && xctx->line[c][n].sel==SELECTED) {
       x1 = xctx->line[c][n].x1;
       y1 = xctx->line[c][n].y1;
       x2 = xctx->line[c][n].x2;
       y2 = xctx->line[c][n].y2;
       storeobject(-1, x1,y1,x2,y2,LINE,xctx->rectcolor, 0, xctx->line[c][n].prop_ptr);
       modified = 1;
     }
     if(type==ARC && xctx->arc[c][n].sel==SELECTED) {
       x1 = xctx->arc[c][n].x;
       y1 = xctx->arc[c][n].y;
       r = xctx->arc[c][n].r;
       a = xctx->arc[c][n].a;
       b = xctx->arc[c][n].b;
       store_arc(-1, x1, y1, r, a, b, xctx->rectcolor, 0, xctx->arc[c][n].prop_ptr);
     }
     if(type==POLYGON && xctx->poly[c][n].sel==SELECTED) {
        store_poly(-1, xctx->poly[c][n].x, xctx->poly[c][n].y,
                       xctx->poly[c][n].points, xctx->rectcolor, 0, xctx->poly[c][n].prop_ptr);
     }
     else if(type==xRECT && xctx->rect[c][n].sel==SELECTED) {
       x1 = xctx->rect[c][n].x1;
       y1 = xctx->rect[c][n].y1;
       x2 = xctx->rect[c][n].x2;
       y2 = xctx->rect[c][n].y2;
       storeobject(-1, x1,y1,x2,y2,xRECT,xctx->rectcolor, 0, xctx->rect[c][n].prop_ptr);
       modified = 1;
     }
     else if(type==xTEXT && xctx->text[n].sel==SELECTED) {
       if(xctx->rectcolor != xctx->text[n].layer) {
         char *p;
         my_strdup2(_ALLOC_ID_, &xctx->text[n].prop_ptr,
           subst_token(xctx->text[n].prop_ptr, "layer", dtoa(xctx->rectcolor) ));
         xctx->text[n].layer = xctx->rectcolor;
         p = xctx->text[n].prop_ptr;
         while(*p) {
           if(*p == '\n') *p = ' ';
           ++p;
         }
         modified = 1;
       }
     }
   }
   if(xctx->lastsel) delete_only_rect_line_arc_poly();
   unselect_all(1);
   if(modified) set_modify(1);
}

void new_arc(int what, double sweep, double mousex_snap, double mousey_snap)
{
  if(what & PLACE) {
    xctx->nl_state=0;
    xctx->nl_r = -1.;
    xctx->nl_sweep_angle=sweep;
    xctx->nl_xx1 = xctx->nl_xx2 = xctx->nl_x1 = xctx->nl_x2 = xctx->nl_x3 = mousex_snap;
    xctx->nl_yy1 = xctx->nl_yy2 = xctx->nl_y1 = xctx->nl_y2 = xctx->nl_y3 = mousey_snap;
    xctx->ui_state |= STARTARC;
    xctx->rubber_shown &= ~STARTARC; /* nothing stroked yet (sel_rubbers_restamp(), move.c) */
  }
  if(what & SET) {
    if(xctx->nl_state==0) {
      xctx->nl_x2 = xctx->mousex_snap;
      xctx->nl_y2 = xctx->mousey_snap;
      drawtempline(xctx->gctiled, NOW, xctx->nl_xx1,xctx->nl_yy1,xctx->nl_xx2,xctx->nl_yy2);
      xctx->rubber_shown &= ~STARTARC; /* the line is gone and no arc is stroked yet */
      restore_selection(xctx->nl_xx1, xctx->nl_yy1, xctx->nl_xx2, xctx->nl_yy2);
      xctx->nl_state=1;
    } else if(xctx->nl_state==1) {
      xctx->nl_x3 = xctx->mousex_snap;
      xctx->nl_y3 = xctx->mousey_snap;
      arc_3_points(xctx->nl_x1, xctx->nl_y1, xctx->nl_x2, xctx->nl_y2,
          xctx->nl_x3, xctx->nl_y3, &xctx->nl_x, &xctx->nl_y, &xctx->nl_r, &xctx->nl_a, &xctx->nl_b);
      if(xctx->nl_sweep_angle==360.) xctx->nl_b=360.;
      if(xctx->nl_r>0.) {
        char optbuf[160];
        const char *opt = drawn_options("arc", optbuf, S(optbuf)); /* issue 2390: dashed, thick, the fill */
        xctx->push_undo();
        drawarc(xctx->rectcolor, NOW, xctx->nl_x, xctx->nl_y, xctx->nl_r, xctx->nl_a, xctx->nl_b, 0, 0.0, 0);
        store_arc(-1, xctx->nl_x, xctx->nl_y, xctx->nl_r, xctx->nl_a, xctx->nl_b, xctx->rectcolor, 0, opt);
        if(opt) log_action("xschem arc %.16g %.16g %.16g %.16g %.16g %d {%s}",
          xctx->nl_x, xctx->nl_y, xctx->nl_r, xctx->nl_a, xctx->nl_b, xctx->rectcolor, opt);
        else log_action("xschem arc %.16g %.16g %.16g %.16g %.16g %d",
          xctx->nl_x, xctx->nl_y, xctx->nl_r, xctx->nl_a, xctx->nl_b, xctx->rectcolor);
        set_modify(1);
        if(opt) draw(); /* the arc as its attributes make it, at once */
      }
      xctx->ui_state &= ~STARTARC;
      xctx->nl_state=0;
    }
  }
  if(what & RUBBER) {
    if(xctx->nl_state==0) {
      drawtempline(xctx->gctiled, NOW, xctx->nl_xx1,xctx->nl_yy1,xctx->nl_xx2,xctx->nl_yy2);
      xctx->rubber_shown &= ~STARTARC;
      restore_selection(xctx->nl_xx1, xctx->nl_yy1, xctx->nl_xx2, xctx->nl_yy2);
      xctx->nl_x2 = xctx->mousex_snap;xctx->nl_y2 = xctx->mousey_snap;
      xctx->nl_xx1 = xctx->nl_x1; /* This **is** needed. Don't remove! */
      xctx->nl_yy1 = xctx->nl_y1; /* This **is** needed. Don't remove! */
      xctx->nl_xx2 = xctx->mousex_snap;
      xctx->nl_yy2 = xctx->mousey_snap;
      ORDER(xctx->nl_xx1,xctx->nl_yy1,xctx->nl_xx2,xctx->nl_yy2);
      /* RUBBER|CLEAR: erase only -- see new_polygon() above (abort_shape_draw(), callback.c) */
      if(!(what & CLEAR)) {
        drawtempline(xctx->gc[SELLAYER], NOW, xctx->nl_xx1,xctx->nl_yy1,xctx->nl_xx2,xctx->nl_yy2);
        xctx->rubber_shown |= STARTARC;
      }
    }
    else if(xctx->nl_state==1) {
      xctx->nl_x3 = xctx->mousex_snap;
      xctx->nl_y3 = xctx->mousey_snap;
      if(xctx->nl_r>0.)
          drawtemparc(xctx->gctiled, NOW, xctx->nl_x, xctx->nl_y, xctx->nl_r, xctx->nl_a, xctx->nl_b);
      xctx->rubber_shown &= ~STARTARC;
      arc_3_points(xctx->nl_x1, xctx->nl_y1, xctx->nl_x2, xctx->nl_y2,
          xctx->nl_x3, xctx->nl_y3, &xctx->nl_x, &xctx->nl_y, &xctx->nl_r, &xctx->nl_a, &xctx->nl_b);
      restore_selection(xctx->nl_xx1, xctx->nl_yy1, xctx->nl_xx2, xctx->nl_yy2);
      arc_bbox(xctx->nl_x, xctx->nl_y, xctx->nl_r, xctx->nl_a, xctx->nl_b,
                &xctx->nl_xx1, &xctx->nl_yy1, &xctx->nl_xx2, &xctx->nl_yy2);
      if(xctx->nl_sweep_angle==360.) xctx->nl_b=360.;
      /* RUBBER|CLEAR: erase only -- see new_polygon() (abort_shape_draw(), callback.c) */
      if(!(what & CLEAR) && xctx->nl_r>0.) {
        drawtemparc(xctx->gc[xctx->rectcolor], NOW,
           xctx->nl_x, xctx->nl_y, xctx->nl_r, xctx->nl_a, xctx->nl_b);
        xctx->rubber_shown |= STARTARC;
      }
    }
  }
}

/* ISSUE 2045: THE POINTS OF A RUN OF LINE PIECES, for wire_run_step() above: what new_wire()
 * notes for a wire at every click, in the same place (xctx->wire_run_*; each first click starts
 * the note afresh, and wire_run_what says whose it is). run_was: a line was in hand
 * before this click; run_holds: the undo list then still read as the run left it; x0, y0: where
 * the line in hand started; modified: the click put a piece down; x, y: the point clicked. */
static void line_run_note(int run_was, int run_holds, double x0, double y0, int modified, double x, double y)
{
  xctx->wire_run_what = STARTLINE;
  if(!run_was) {
    xctx->wire_run_n = xctx->wire_run_top = 0;
    xctx->wire_run_x[0] = x; xctx->wire_run_y[0] = y;
  } else if(modified) {
    if(!run_holds) {
      xctx->wire_run_n = 0;
      xctx->wire_run_x[0] = x0; xctx->wire_run_y[0] = y0;
    }
    if(xctx->no_undo) {
      xctx->wire_run_n = 0;
      xctx->wire_run_x[0] = x; xctx->wire_run_y[0] = y;
    } else {
      if(xctx->wire_run_n >= WIRE_RUN_MAX) { /* a very long run: its oldest point is forgotten */
        memmove(xctx->wire_run_x, xctx->wire_run_x + 1, WIRE_RUN_MAX * sizeof(double));
        memmove(xctx->wire_run_y, xctx->wire_run_y + 1, WIRE_RUN_MAX * sizeof(double));
        xctx->wire_run_n--;
      }
      xctx->wire_run_n++;
      xctx->wire_run_x[xctx->wire_run_n] = x; xctx->wire_run_y[xctx->wire_run_n] = y;
    }
    xctx->wire_run_top = xctx->wire_run_n;
  } else return;
  xctx->wire_run_cur = xctx->cur_undo_ptr; xctx->wire_run_head = xctx->head_undo_ptr;
}

void new_line(int what, double mx_snap, double my_snap)
{
  int modified = 0;
  double nl_xx1, nl_yy1, nl_xx2, nl_yy2;

  if( (what & PLACE) )
  {
    /* issue 2045: is the undo list still as this run last left it? (read before the push below) */
    int run_was = (xctx->ui_state & STARTLINE) != 0;
    int run_holds = run_was && !xctx->no_undo && xctx->cur_undo_ptr == xctx->wire_run_cur &&
                    xctx->head_undo_ptr == xctx->wire_run_head;
    double run_x0 = xctx->nl_x1, run_y0 = xctx->nl_y1;
    if( (xctx->nl_x1!=xctx->nl_x2 || xctx->nl_y1!=xctx->nl_y2) && (xctx->ui_state & STARTLINE) )
    {
      char optbuf[160];
      const char *opt = drawn_options("line", optbuf, S(optbuf)); /* issue 2390: dashed, thick */
      xctx->push_undo();
      if(xctx->manhattan_lines & 1) {
        if(xctx->nl_x2!=xctx->nl_x1) {
          nl_xx1 = xctx->nl_x1; nl_yy1 = xctx->nl_y1;
          nl_xx2 = xctx->nl_x2; nl_yy2 = xctx->nl_y2;
          ORDER(nl_xx1,nl_yy1,nl_xx2,nl_yy1);
          storeobject(-1, nl_xx1,nl_yy1,nl_xx2,nl_yy1,LINE,xctx->rectcolor,0,opt);
          log_drawn_piece("line", opt, nl_xx1, nl_yy1, nl_xx2, nl_yy1);
          modified = 1;
          drawline(xctx->rectcolor,NOW, nl_xx1,nl_yy1,nl_xx2,nl_yy1, 0.0, 0, NULL);
        }
        if(xctx->nl_y2!=xctx->nl_y1) {
          nl_xx1 = xctx->nl_x1; nl_yy1 = xctx->nl_y1;
          nl_xx2 = xctx->nl_x2; nl_yy2 = xctx->nl_y2;
          ORDER(nl_xx2,nl_yy1,nl_xx2,nl_yy2);
          storeobject(-1, nl_xx2,nl_yy1,nl_xx2,nl_yy2,LINE,xctx->rectcolor,0,opt);
          log_drawn_piece("line", opt, nl_xx2, nl_yy1, nl_xx2, nl_yy2);
          modified = 1;
          drawline(xctx->rectcolor,NOW, nl_xx2,nl_yy1,nl_xx2,nl_yy2, 0.0, 0, NULL);
        }
      } else if(xctx->manhattan_lines & 2) {
        if(xctx->nl_y2!=xctx->nl_y1) {
          nl_xx1 = xctx->nl_x1; nl_yy1 = xctx->nl_y1;
          nl_xx2 = xctx->nl_x2; nl_yy2 = xctx->nl_y2;
          ORDER(nl_xx1,nl_yy1,nl_xx1,nl_yy2);
          storeobject(-1, nl_xx1,nl_yy1,nl_xx1,nl_yy2,LINE,xctx->rectcolor,0,opt);
          log_drawn_piece("line", opt, nl_xx1, nl_yy1, nl_xx1, nl_yy2);
          modified = 1;
          drawline(xctx->rectcolor,NOW, nl_xx1,nl_yy1,nl_xx1,nl_yy2, 0.0, 0, NULL);
        }
        if(xctx->nl_x2!=xctx->nl_x1) {
          nl_xx1=xctx->nl_x1;nl_yy1=xctx->nl_y1;
          nl_xx2=xctx->nl_x2;nl_yy2=xctx->nl_y2;
          ORDER(nl_xx1,nl_yy2,nl_xx2,nl_yy2);
          storeobject(-1, nl_xx1,nl_yy2,nl_xx2,nl_yy2,LINE,xctx->rectcolor,0,opt);
          log_drawn_piece("line", opt, nl_xx1, nl_yy2, nl_xx2, nl_yy2);
          modified = 1;
          drawline(xctx->rectcolor,NOW, nl_xx1,nl_yy2,nl_xx2,nl_yy2, 0.0, 0, NULL);
        }
      } else {
        nl_xx1 = xctx->nl_x1; nl_yy1 = xctx->nl_y1;
        nl_xx2 = xctx->nl_x2; nl_yy2 = xctx->nl_y2;
        ORDER(nl_xx1,nl_yy1,nl_xx2,nl_yy2);
        storeobject(-1, nl_xx1,nl_yy1,nl_xx2,nl_yy2,LINE,xctx->rectcolor,0,opt);
        log_drawn_piece("line", opt, nl_xx1, nl_yy1, nl_xx2, nl_yy2);
        modified = 1;
        drawline(xctx->rectcolor,NOW, nl_xx1,nl_yy1,nl_xx2,nl_yy2, 0.0, 0, NULL);
      }
      if(modified) set_modify(1);
      if(modified && opt) draw(); /* issue 2390: the piece as its attributes make it, at once */
    }
    /* a new segment, not stroked yet: see new_wire(). A click that stored nothing keeps the bit
     * only where the stroke on screen is the point clicked: a click with no motion before it may
     * land elsewhere, and the new segment there is not stroked */
    if(!(xctx->ui_state & STARTLINE) || modified || xctx->nl_x1 != mx_snap || xctx->nl_y1 != my_snap ||
       xctx->nl_x2 != mx_snap || xctx->nl_y2 != my_snap) xctx->rubber_shown &= ~STARTLINE;
    xctx->nl_x1=xctx->nl_x2=mx_snap;xctx->nl_y1=xctx->nl_y2=my_snap;
    xctx->ui_state |= STARTLINE;
    line_run_note(run_was, run_holds, run_x0, run_y0, modified, mx_snap, my_snap); /* issue 2045 */
  }
  if( what & END)
  {
    xctx->ui_state &= ~STARTLINE;
  }
  if( (what & RUBBER)  ) {
    drawtemp_manhattanline(xctx->gctiled, NOW, xctx->nl_x1, xctx->nl_y1, xctx->nl_x2, xctx->nl_y2, 0);
    xctx->rubber_shown &= ~STARTLINE;
    restore_selection(xctx->nl_x1, xctx->nl_y1, xctx->nl_x2, xctx->nl_y2);
    xctx->nl_x2 = mx_snap; xctx->nl_y2 = my_snap;
    if(!(what & CLEAR)) {
      drawtemp_manhattanline(xctx->gc[xctx->rectcolor], NOW, xctx->nl_x1, xctx->nl_y1, xctx->nl_x2, xctx->nl_y2, 0);
      xctx->rubber_shown |= STARTLINE;
    }
  }
}

void new_rect(int what, double mousex_snap, double mousey_snap)
{
  int modified = 0;
  double nl_xx1, nl_yy1, nl_xx2, nl_yy2;
  if( (what & PLACE) )
  {
   if( (xctx->nl_x1!=xctx->nl_x2 || xctx->nl_y1!=xctx->nl_y2) && (xctx->ui_state & STARTRECT) )
   {
    int save_draw;
    char optbuf[160];
    const char *opt;
    RECTORDER(xctx->nl_x1,xctx->nl_y1,xctx->nl_x2,xctx->nl_y2);
    xctx->push_undo();
    drawrect(xctx->rectcolor, NOW, xctx->nl_x1,xctx->nl_y1,xctx->nl_x2,xctx->nl_y2, 0.0, 0, -1, -1);
    save_draw = xctx->draw_window;
    xctx->draw_window = 1;
    /* draw fill pattern even in xcopyarea mode */
    filledrect(xctx->rectcolor, NOW, xctx->nl_x1,xctx->nl_y1,xctx->nl_x2,xctx->nl_y2, 1, -1, -1);
    xctx->draw_window = save_draw;
    /* issue 2390: dashed, thick, the fill. Not for a rectangle on the pin layer of a symbol:
     * that one is a pin, and a pin takes none of the rectangle's options */
    opt = (xctx->rectcolor == PINLAYER && editing_symbol_view()) ? NULL :
          drawn_options("rect", optbuf, S(optbuf));
    storeobject(-1, xctx->nl_x1,xctx->nl_y1,xctx->nl_x2,xctx->nl_y2,xRECT,xctx->rectcolor, 0, opt);
    if(opt) log_action("xschem rect %.16g %.16g %.16g %.16g -1 {%s}",
      xctx->nl_x1, xctx->nl_y1, xctx->nl_x2, xctx->nl_y2, opt);
    else log_action("xschem rect %.16g %.16g %.16g %.16g",
      xctx->nl_x1, xctx->nl_y1, xctx->nl_x2, xctx->nl_y2);
    if(opt) draw(); /* the rectangle as its attributes make it, at once */
    modified = 1;
   }
   /* a new rectangle, not stroked yet: see new_wire() */
   if(!(xctx->ui_state & STARTRECT) || modified) xctx->rubber_shown &= ~STARTRECT;
   xctx->nl_x1 = xctx->nl_x2 = mousex_snap;xctx->nl_y1 = xctx->nl_y2 = mousey_snap;
   xctx->ui_state |= STARTRECT;
   if(modified) set_modify(1);
  }
  if( what & END)
  {
   xctx->ui_state &= ~STARTRECT;
  }
  if(what & RUBBER)
  {
   nl_xx1 = xctx->nl_x1;nl_yy1 = xctx->nl_y1;nl_xx2 = xctx->nl_x2;nl_yy2 = xctx->nl_y2;
   RECTORDER(nl_xx1,nl_yy1,nl_xx2,nl_yy2);
   drawtemprect(xctx->gctiled,NOW, nl_xx1,nl_yy1,nl_xx2,nl_yy2);
   xctx->rubber_shown &= ~STARTRECT;
   restore_selection(xctx->nl_x1, xctx->nl_y1, xctx->nl_x2, xctx->nl_y2);
   xctx->nl_x2 = xctx->mousex_snap;xctx->nl_y2 = xctx->mousey_snap;
   nl_xx1 = xctx->nl_x1;nl_yy1 = xctx->nl_y1;nl_xx2 = xctx->nl_x2;nl_yy2 = xctx->nl_y2;
   RECTORDER(nl_xx1,nl_yy1,nl_xx2,nl_yy2);
   /* RUBBER|CLEAR: erase only, no re-stroke -- see the same guard in new_wire()/new_line() and the
    * reason in new_polygon() above (abort_shape_draw(), callback.c). */
   if(!(what & CLEAR)) {
     drawtemprect(xctx->gc[xctx->rectcolor], NOW, nl_xx1,nl_yy1,nl_xx2,nl_yy2);
     xctx->rubber_shown |= STARTRECT;
   }
  }
}


/* issue 2261: do the points of the polygon being drawn lie on fewer than three distinct
 * places? Asked where new_polygon() is about to store it. The closing point of a polygon
 * closed on its first point is the first place again and counts once. */
static int polygon_places_below_three(void)
{
  double px[2] = { 0.0, 0.0 }, py[2] = { 0.0, 0.0 };
  int i, k, places = 0;

  for(i = 0; i < xctx->nl_points && places < 3; ++i) {
    for(k = 0; k < places && k < 2; ++k)
      if(px[k] == xctx->nl_polyx[i] && py[k] == xctx->nl_polyy[i]) break;
    if(k < places) continue;   /* a place seen before */
    if(places < 2) { px[places] = xctx->nl_polyx[i]; py[places] = xctx->nl_polyy[i]; }
    places++;
  }
  return places < 3;
}

void new_polygon(int what, double mousex_snap, double mousey_snap)
{
   char optbuf[160];
   const char *opt = NULL;
   if( what & PLACE ) xctx->nl_points=0; /*  start new polygon placement */

   if(xctx->nl_points >= xctx->nl_maxpoints-1) {  /*  check storage for 2 xctx->nl_points */
     xctx->nl_maxpoints = (1+xctx->nl_points / CADCHUNKALLOC) * CADCHUNKALLOC;
     my_realloc(_ALLOC_ID_, &xctx->nl_polyx, sizeof(double)*xctx->nl_maxpoints);
     my_realloc(_ALLOC_ID_, &xctx->nl_polyy, sizeof(double)*xctx->nl_maxpoints);
   }
   if( what & PLACE )
   {
     /* fprintf(errfp, "new_poly: PLACE, nl_points=%d\n", xctx->nl_points); */
     xctx->nl_polyy[xctx->nl_points]=mousey_snap;
     xctx->nl_polyx[xctx->nl_points]=mousex_snap;
     xctx->nl_points++;
     xctx->nl_polyx[xctx->nl_points]=xctx->nl_polyx[xctx->nl_points-1]; /* prepare next point for rubber */
     xctx->nl_polyy[xctx->nl_points] = xctx->nl_polyy[xctx->nl_points-1];
     /* fprintf(errfp, "added point: %.16g %.16g\n", xctx->nl_polyx[xctx->nl_points-1],
         xctx->nl_polyy[xctx->nl_points-1]); */
     xctx->nl_x1=xctx->nl_x2=mousex_snap;xctx->nl_y1=xctx->nl_y2=mousey_snap;
     xctx->ui_state |= STARTPOLYGON;
     xctx->rubber_shown &= ~STARTPOLYGON; /* nothing stroked yet (sel_rubbers_restamp(), move.c) */
     /* ISSUE 0270 -- the set_modify(1) that used to sit HERE has moved to the commit branch, beside
      * store_poly(). It was the polygon's ONLY modify write, and it fired at the ARM: `xschem
      * polygon gui` on a clean document reported the buffer dirty with nothing stored (measured,
      * modified 0 -> 1). Harmless while the only exit was ESC (which COMMITS the polygon, so the
      * flag became true one call later), but abort_shape_draw() (callback.c) can now abandon the
      * gesture, and a teardown that leaves a false `modified` is the issue 0244 class. Moving it
      * rather than deleting it: the commit branch had no set_modify of its own, so deleting it
      * would stop a finished polygon marking the file dirty at all. */
   }
   if( what & ADD)
   {
     if(mousex_snap < xctx->nl_x1) xctx->nl_x1 = mousex_snap;
     if(mousex_snap > xctx->nl_x2) xctx->nl_x2 = mousex_snap;
     if(mousey_snap < xctx->nl_y1) xctx->nl_y1 = mousey_snap;
     if(mousey_snap > xctx->nl_y2) xctx->nl_y2 = mousey_snap;
     /* closed poly */
     if(what & END) {
       /* delete last rubber */
       drawtemppolygon(xctx->gctiled, NOW, xctx->nl_polyx, xctx->nl_polyy, xctx->nl_points+1, 0);
       xctx->nl_polyx[xctx->nl_points] = xctx->nl_polyx[0];
       xctx->nl_polyy[xctx->nl_points] = xctx->nl_polyy[0];
     /* add point */
     } else if(xctx->nl_polyx[xctx->nl_points] != xctx->nl_polyx[xctx->nl_points-1] ||
          xctx->nl_polyy[xctx->nl_points] != xctx->nl_polyy[xctx->nl_points-1]) {
       xctx->nl_polyx[xctx->nl_points] = mousex_snap;
       xctx->nl_polyy[xctx->nl_points] = mousey_snap;
     } else {
       return;
     }
     xctx->nl_points++;
     /* prepare next point for rubber */
     xctx->nl_polyx[xctx->nl_points]=xctx->nl_polyx[xctx->nl_points-1];
     xctx->nl_polyy[xctx->nl_points]=xctx->nl_polyy[xctx->nl_points-1];
   }
   /* end open or closed poly  by user request */
   if((what & SET || (what & END)) ||
        /* closed poly end by clicking on first point */
        ((what & ADD) && xctx->nl_polyx[xctx->nl_points-1] == xctx->nl_polyx[0] &&
         xctx->nl_polyy[xctx->nl_points-1] == xctx->nl_polyy[0]) ) {
     /* ISSUE 2261 -- A POLYGON OF FEWER THAN THREE POINTS IS NOT STORED. Escape after one or two
      * clicks stored a polygon of one point or of two (an object that cannot be seen, or a
      * line), with an undo step and the `*`; Return after one click stored the same point twice,
      * and a double click after one click two points. The line of each (`xschem polygon 300
      * 300`) given again stored nothing and left the Polygon command waiting for a click,
      * because the `polygon` branch of the dispatcher (scheduler.c) takes fewer than three
      * points as the bare command. Now every end of the command (Escape: abort_operation();
      * Return; the double click; a click on the first point) stores nothing below three points:
      * the rubber is erased, the command is over, no step is pushed, nothing is declared, one
      * held sentence says so, and the session log gets a comment in the place of the line.
      * What is counted is the PLACES the points lie on (polygon_places_below_three()): two
      * clicks and Return, or two clicks and a click on the first point, close the polygon on
      * its first point, which makes three points on two places, a line there and back: not
      * stored either, and no line is written.
      * Rows of tests/headless/test_polygon_below_three_points_2261.tcl. */
     if(polygon_places_below_three()) {
       drawtemppolygon(xctx->gctiled, NOW, xctx->nl_polyx, xctx->nl_polyy, xctx->nl_points+1, 0);
       xctx->rubber_shown &= ~STARTPOLYGON;
       restore_selection(xctx->nl_x1, xctx->nl_y1, xctx->nl_x2, xctx->nl_y2);
       xctx->ui_state &= ~STARTPOLYGON;
       my_free(_ALLOC_ID_, &xctx->nl_polyx);
       my_free(_ALLOC_ID_, &xctx->nl_polyy);
       xctx->nl_maxpoints = xctx->nl_points = 0;
       log_action("# polygon given up: fewer than three points, nothing is stored");
       statusmsg_hold("Polygon: fewer than three points, nothing is stored", 1);
       return;
     }
     opt = drawn_options("polygon", optbuf, S(optbuf)); /* issue 2390: dashed, thick, the fill */
     xctx->push_undo();
     drawtemppolygon(xctx->gctiled, NOW, xctx->nl_polyx, xctx->nl_polyy, xctx->nl_points+1, 0);
     store_poly(-1, xctx->nl_polyx, xctx->nl_polyy, xctx->nl_points, xctx->rectcolor, 0, (char *)opt);
     set_modify(1);   /* ISSUE 0270 -- moved down from the PLACE arm; see the comment there */
     /* action-log Layer C: the stored point list replays through the
      * `xschem polygon x1 y1 ...` coordinate form (Phase 3 slice B);
      * dynamic length, so the line is assembled before logging */
     {
       char *logcmd = NULL, chunk[128];
       int i;
       my_strdup(_ALLOC_ID_, &logcmd, "xschem polygon");
       for(i = 0; i < xctx->nl_points; ++i) {
         my_snprintf(chunk, S(chunk), " %.16g %.16g", xctx->nl_polyx[i], xctx->nl_polyy[i]);
         my_strcat(_ALLOC_ID_, &logcmd, chunk);
       }
       if(opt) { /* issue 2390: the attribute string, the odd last word of the coordinate form */
         my_strcat(_ALLOC_ID_, &logcmd, " {");
         my_strcat(_ALLOC_ID_, &logcmd, opt);
         my_strcat(_ALLOC_ID_, &logcmd, "}");
       }
       log_action("%s", logcmd);
       my_free(_ALLOC_ID_, &logcmd);
     }
     /* fprintf(errfp, "new_poly: finish: nl_points=%d\n", xctx->nl_points); */
     drawtemppolygon(xctx->gc[xctx->rectcolor], NOW, xctx->nl_polyx, xctx->nl_polyy, xctx->nl_points, 0);
     xctx->ui_state &= ~STARTPOLYGON;
     drawpolygon(xctx->rectcolor, NOW, xctx->nl_polyx, xctx->nl_polyy, xctx->nl_points, 0, 0, 0.0, 0);
     my_free(_ALLOC_ID_, &xctx->nl_polyx);
     my_free(_ALLOC_ID_, &xctx->nl_polyy);
     xctx->nl_maxpoints = xctx->nl_points = 0;
     if(opt) draw(); /* the polygon as its attributes make it, at once */
   }
   if(what & RUBBER)
   {
     if(mousex_snap < xctx->nl_x1) xctx->nl_x1 = mousex_snap;
     if(mousex_snap > xctx->nl_x2) xctx->nl_x2 = mousex_snap;
     if(mousey_snap < xctx->nl_y1) xctx->nl_y1 = mousey_snap;
     if(mousey_snap > xctx->nl_y2) xctx->nl_y2 = mousey_snap;
     /* fprintf(errfp, "new_poly: RUBBER\n"); */
     drawtemppolygon(xctx->gctiled, NOW, xctx->nl_polyx, xctx->nl_polyy, xctx->nl_points+1, 0);
     xctx->rubber_shown &= ~STARTPOLYGON;
     xctx->nl_polyy[xctx->nl_points] = mousey_snap;
     xctx->nl_polyx[xctx->nl_points] = mousex_snap;
     restore_selection(xctx->nl_x1, xctx->nl_y1, xctx->nl_x2, xctx->nl_y2);
     /* xctx->nl_x2 = mousex_snap; xctx->nl_y2 = mousey_snap; */
     /* RUBBER|CLEAR erases the band and does NOT re-stroke it -- the idiom new_wire()/new_line()
      * have always had, added here for abort_shape_draw() (callback.c, plan phase 3): a teardown
      * owes the erase, and the erase must tile from save_pixmap BEFORE any full draw() regenerates
      * it. The `nl_points+1` above is load-bearing: index nl_points is the live rubber vertex. */
     if(!(what & CLEAR)) {
       drawtemppolygon(xctx->gc[xctx->rectcolor], NOW, xctx->nl_polyx, xctx->nl_polyy, xctx->nl_points+1, 0);
       xctx->rubber_shown |= STARTPOLYGON;
     }
   }
}

#if HAS_CAIRO==1
int text_bbox(const char *str, double xscale, double yscale,
    short rot, short flip, int hcenter, int vcenter, double x1,double y1, double *rx1, double *ry1,
    double *rx2, double *ry2, int *cairo_lines, double *cairo_longest_line)
{
  int c=0;
  char *str_ptr, *s = NULL;
  double size;
  cairo_text_extents_t ext;
  cairo_font_extents_t fext;
  double ww, hh, maxw;

  /* if no cairo_ctx is available use text_bbox_nocairo().
  * will not match exactly font metrics when doing ps/svg output, but better than nothing */
  if(!has_x && !xctx->cairo_ctx) return text_bbox_nocairo(str, xscale, yscale, rot, flip, hcenter, vcenter, x1, y1,
                                      rx1, ry1, rx2, ry2, cairo_lines, cairo_longest_line);
  size = xscale*52.*cairo_font_scale;

  /*  if(size*xctx->mooz>800.) { */
  /*    return 0; */
  /*  } */

  cairo_set_font_size (xctx->cairo_ctx, size*xctx->mooz);
  cairo_font_extents(xctx->cairo_ctx, &fext);
  ww=0.; hh=1.;
  c=0;
  *cairo_lines=1;
  my_strdup2(_ALLOC_ID_, &s, str);
  str_ptr = s;
  while( s && s[c] ) {
    if(s[c] == '\n') {
      s[c]='\0';
      ++hh;
      (*cairo_lines)++;
      if(str_ptr[0]!='\0') {
        cairo_text_extents(xctx->cairo_ctx, str_ptr, &ext);
        maxw = ext.x_advance > ext.width ? ext.x_advance : ext.width;
        if(maxw > ww) ww= maxw;
      }
      s[c]='\n';
      str_ptr = s+c+1;
    } else {
    }
    ++c;
  }
  if(str_ptr && str_ptr[0]!='\0') {
    cairo_text_extents(xctx->cairo_ctx, str_ptr, &ext);
    maxw = ext.x_advance > ext.width ? ext.x_advance : ext.width;
    if(maxw > ww) ww= maxw;
  }
  my_free(_ALLOC_ID_, &s);
  hh = hh*fext.height * cairo_font_line_spacing;
  *cairo_longest_line = ww;

  *rx1=x1;*ry1=y1;
  if(hcenter) {
    if     (rot==0 && flip == 0) { *rx1-= ww*xctx->zoom/2;}
    else if(rot==1 && flip == 0) { *ry1-= ww*xctx->zoom/2;}
    else if(rot==2 && flip == 0) { *rx1+= ww*xctx->zoom/2;}
    else if(rot==3 && flip == 0) { *ry1+= ww*xctx->zoom/2;}
    else if(rot==0 && flip == 1) { *rx1+= ww*xctx->zoom/2;}
    else if(rot==1 && flip == 1) { *ry1+= ww*xctx->zoom/2;}
    else if(rot==2 && flip == 1) { *rx1-= ww*xctx->zoom/2;}
    else if(rot==3 && flip == 1) { *ry1-= ww*xctx->zoom/2;}
  }

  if(vcenter) {
    if     (rot==0 && flip == 0) { *ry1-= hh*xctx->zoom/2;}
    else if(rot==1 && flip == 0) { *rx1+= hh*xctx->zoom/2;}
    else if(rot==2 && flip == 0) { *ry1+= hh*xctx->zoom/2;}
    else if(rot==3 && flip == 0) { *rx1-= hh*xctx->zoom/2;}
    else if(rot==0 && flip == 1) { *ry1-= hh*xctx->zoom/2;}
    else if(rot==1 && flip == 1) { *rx1+= hh*xctx->zoom/2;}
    else if(rot==2 && flip == 1) { *ry1+= hh*xctx->zoom/2;}
    else if(rot==3 && flip == 1) { *rx1-= hh*xctx->zoom/2;}
  }


  ROTATION(rot, flip, 0.0,0.0, ww*xctx->zoom,hh*xctx->zoom,(*rx2),(*ry2));
  *rx2+=*rx1;*ry2+=*ry1;
  if     (rot==0) {*ry1-=cairo_vert_correct; *ry2-=cairo_vert_correct;}
  else if(rot==1) {*rx1+=cairo_vert_correct; *rx2+=cairo_vert_correct;}
  else if(rot==2) {*ry1+=cairo_vert_correct; *ry2+=cairo_vert_correct;}
  else if(rot==3) {*rx1-=cairo_vert_correct; *rx2-=cairo_vert_correct;}
  RECTORDER((*rx1),(*ry1),(*rx2),(*ry2));
  return 1;
}
int text_bbox_nocairo(const char *str,double xscale, double yscale,
    short rot, short flip, int hcenter, int vcenter, double x1,double y1, double *rx1, double *ry1,
    double *rx2, double *ry2, int *cairo_lines, double *cairo_longest_line)
#else
int text_bbox(const char *str,double xscale, double yscale,
    short rot, short flip, int hcenter, int vcenter, double x1,double y1, double *rx1, double *ry1,
    double *rx2, double *ry2, int *cairo_lines, double *cairo_longest_line)
#endif
{
 register int c=0, length =0;
 double w, h;

  w=0;h=1;
  *cairo_lines = 1;
  if(str!=NULL) while( str[c] )
  {
   if((str)[c++]=='\n') {(*cairo_lines)++; h++; length=0;}
   else length++;
   if(length > w)
     w = length;
  }
  w *= (FONTWIDTH+FONTWHITESPACE)*xscale* tclgetdoublevar("nocairo_font_xscale") * cairo_font_scale;
  *cairo_longest_line = w;
  h *= (FONTHEIGHT+FONTDESCENT+FONTWHITESPACE)*yscale* tclgetdoublevar("nocairo_font_yscale") * cairo_font_scale;
  *rx1=x1;*ry1=y1;
  if(     rot==0) *ry1-=nocairo_vert_correct;
  else if(rot==1) *rx1+=nocairo_vert_correct;
  else if(rot==2) *ry1+=nocairo_vert_correct;
  else            *rx1-=nocairo_vert_correct;

  if(hcenter) {
    if     (rot==0 && flip == 0) { *rx1-= w/2;}
    else if(rot==1 && flip == 0) { *ry1-= w/2;}
    else if(rot==2 && flip == 0) { *rx1+= w/2;}
    else if(rot==3 && flip == 0) { *ry1+= w/2;}
    else if(rot==0 && flip == 1) { *rx1+= w/2;}
    else if(rot==1 && flip == 1) { *ry1+= w/2;}
    else if(rot==2 && flip == 1) { *rx1-= w/2;}
    else if(rot==3 && flip == 1) { *ry1-= w/2;}
  }

  if(vcenter) {
    if     (rot==0 && flip == 0) { *ry1-= h/2;}
    else if(rot==1 && flip == 0) { *rx1+= h/2;}
    else if(rot==2 && flip == 0) { *ry1+= h/2;}
    else if(rot==3 && flip == 0) { *rx1-= h/2;}
    else if(rot==0 && flip == 1) { *ry1-= h/2;}
    else if(rot==1 && flip == 1) { *rx1+= h/2;}
    else if(rot==2 && flip == 1) { *ry1+= h/2;}
    else if(rot==3 && flip == 1) { *rx1-= h/2;}
  }

  ROTATION(rot, flip, 0.0,0.0,w,h,(*rx2),(*ry2));
  *rx2+=*rx1;*ry2+=*ry1;
  RECTORDER((*rx1),(*ry1),(*rx2),(*ry2));
  return 1;
}

/* round() does not exist in C89 */
double my_round(double a)
{
  /* return 0.0 or -0.0 if a == 0.0 or -0.0 */
  return (a > 0.0) ? floor(a + 0.5) : (a < 0.0) ? ceil(a - 0.5) : a;
}

/* snap a schematic coordinate to the current snap grid (cadsnap) -- the
 * "effective" position an interactive click resolves to WHERE THE CROSSHAIR STANDS FOR
 * THE POINTER (action_follows_crosshair(), callback.c). There the action log records this
 * snapped place for a click; where no crosshair stands for the pointer a click reads the
 * arrow's own place and its line names that place, off the grid, and the command `xschem
 * select_at x y` always names the place it was given (log_action_stash_select_at(), util.c;
 * issue 2225; doc/claude/specs/select_at.md). cadsnap <= 0 returns the value unchanged. */
double snap_to_grid(double c)
{
  double s = tclgetcadsnap();
  double r;
  if(s <= 0.0) return c;
  r = my_round(c / s) * s;
  return (r == 0.0) ? 0.0 : r; /* normalize -0.0 so logs never show "-0" */
}

double round_to_n_digits(double x, int n)
{
  double scale;
  if(x == 0.0) return x;
  scale = pow(10.0, ceil(log10(fabs(x))) - n);
  return my_round(x / scale) * scale;
}

double floor_to_n_digits(double x, int n)
{
  double scale;
  if(x == 0.0) return x;
  scale = pow(10.0, ceil(log10(fabs(x))) - n);
  return floor(x / scale) * scale;
}

double ceil_to_n_digits(double x, int n)
{
  double scale;
  if(x == 0.0) return x;
  scale = pow(10.0, ceil(log10(fabs(x))) - n);
  return ceil(x / scale) * scale;
}



int create_text(int draw_text, double x, double y, int rot, int flip, const char *txt,
    const char *props, double hsize, double vsize)
{
  int textlayer;
  xText *t;
  int save_draw;
  #if HAS_CAIRO==1
  const char  *textfont;
  #endif

  check_text_storage();
  t = &xctx->text[xctx->texts];
  t->txt_ptr=NULL;
  t->prop_ptr=NULL;  /*  20111006 added missing initialization of pointer */
  t->floater_ptr = NULL;
  t->font=NULL;
  t->floater_instname=NULL;
  t->owner_pin_id=0; /* ordinary text by default; synth_pin_views() stamps views */
  my_strdup2(_ALLOC_ID_, &t->txt_ptr, txt);
  t->x0=x;
  t->y0=y;
  t->rot=(short int) rot;
  t->flip=(short int) flip;
  t->sel=0;
  t->xscale= hsize;
  t->yscale= vsize;
  my_strdup(_ALLOC_ID_, &t->prop_ptr, props);
  /*  debug ... */
  /*  t->prop_ptr=NULL; */
  dbg(1, "create_text(): done text input\n");
  set_text_flags(t);
  textlayer = t->layer;
  if(textlayer < 0 || textlayer >= cadlayers) textlayer = TEXTLAYER;

  if(draw_text) {
    #if HAS_CAIRO==1
    textfont = t->font;
    if((textfont && textfont[0]) || (t->flags & (TEXT_BOLD | TEXT_OBLIQUE | TEXT_ITALIC))) {
      cairo_font_slant_t slant;
      cairo_font_weight_t weight;
      textfont = (t->font && t->font[0]) ? t->font : tclgetvar("cairo_font_name");
      weight = ( t->flags & TEXT_BOLD) ? CAIRO_FONT_WEIGHT_BOLD : CAIRO_FONT_WEIGHT_NORMAL;
      slant = CAIRO_FONT_SLANT_NORMAL;
      if(t->flags & TEXT_ITALIC) slant = CAIRO_FONT_SLANT_ITALIC;
      if(t->flags & TEXT_OBLIQUE) slant = CAIRO_FONT_SLANT_OBLIQUE;
      cairo_save(xctx->cairo_ctx);
      cairo_save(xctx->cairo_save_ctx);
      xctx->cairo_font =
            cairo_toy_font_face_create(textfont, slant, weight);
      cairo_set_font_face(xctx->cairo_ctx, xctx->cairo_font);
      cairo_set_font_face(xctx->cairo_save_ctx, xctx->cairo_font);
      cairo_font_face_destroy(xctx->cairo_font);
    }
    #endif
    save_draw=xctx->draw_window;
    xctx->draw_window=1;
    overbar_arm(t->flags & TEXT_OVERBAR); /* issue 2389 */
    draw_string(textlayer, NOW, get_text_floater(xctx->texts), t->rot, t->flip,
        t->hcenter, t->vcenter, t->x0,t->y0, t->xscale, t->yscale);
    overbar_arm(0);
    xctx->draw_window = save_draw;
    #if HAS_CAIRO==1
    if((textfont && textfont[0]) || (t->flags & (TEXT_BOLD | TEXT_OBLIQUE | TEXT_ITALIC))) {
      cairo_restore(xctx->cairo_ctx);
      cairo_restore(xctx->cairo_save_ctx);
    }
    #endif
  }
  text_register(xctx->texts);
  return 1;
}

int place_text(int draw_text, double mx, double my)
{
  char *txt, *props, *hsize, *vsize;

  tclsetvar("props","");
  tclsetvar("tctx::retval","");

  if(!tclgetvar("tctx::hsize"))
   tclsetvar("tctx::hsize","0.4");
  if(!tclgetvar("tctx::vsize"))
   tclsetvar("tctx::vsize","0.4");
  {
    Xschem_ctx *own = xctx; /* issue 2078: the form's mark comes off the window that got it */
    int own_n = own->window_number;
    const char *typed;
    own->semaphore++;
    tcleval("enter_text {text:} normal");
    window_mark_lower(own);
    /* and a form answered after another tab came in front makes no text: it would hang on the
     * pointer in that other tab (window_form_elsewhere(), xinit.c) */
    typed = tclgetvar("tctx::retval");
    if(window_form_elsewhere(own_n, typed && typed[0], "Place text")) return 0;
  }

  dbg(1, "place_text(): hsize=%s vsize=%s\n",tclgetvar("tctx::hsize"), tclgetvar("tctx::vsize") );
  /* get: retval, hsize, vsize, props,  */
  txt =  (char *)tclgetvar("tctx::retval");
  props =  (char *)tclgetvar("props");
  hsize =  (char *)tclgetvar("tctx::hsize");
  vsize =  (char *)tclgetvar("tctx::vsize");
  if(!txt || !strcmp(txt,"")) return 0;   /*  dont allocate text object if empty string given */
  undo_gesture_note(GEST_UNDO_PLACE); /* issue 1977: a text given up takes this step back */
  xctx->push_undo();
  dbg(1,"props=%s, txt=%s\n", props, txt);

  placement_creates(); /* issue 1956: the text made below is the placement's; nothing else is */
  create_text(draw_text, mx, my, 0, 0, txt, props, atof(hsize), atof(vsize));
  select_text(xctx->texts - 1, SELECTED, 0, 1);
  rebuild_selected_array(); /* sets xctx->ui_state |= SELECTION */
  drawtemprect(xctx->gc[SELLAYER], END, 0.0, 0.0, 0.0, 0.0);
  drawtempline(xctx->gc[SELLAYER], END, 0.0, 0.0, 0.0, 0.0);
  return 1;
}

void pan(int what, int mx, int my)
{
  int dx, dy, ddx, ddy;
  if(what & START) {
    xctx->mmx_s = xctx->mx_s = mx;
    xctx->mmy_s = xctx->my_s = my;
    xctx->xorig_save = xctx->xorigin;
    xctx->yorig_save = xctx->yorigin;
  }
  else if(what == RUBBER) {
    dx = mx - xctx->mx_s;
    dy = my - xctx->my_s;
    ddx = abs(mx -xctx->mmx_s);
    ddy = abs(my -xctx->mmy_s);
    if(ddx>5 || ddy>5) {
      xctx->xorigin = xctx->xorig_save + dx*xctx->zoom;
      xctx->yorigin = xctx->yorig_save + dy*xctx->zoom;
      draw();
      xctx->mmx_s = mx;
      xctx->mmy_s = my;
    }
  }
}

/* instead of doing a drawtemprect(xctx->gctiled, NOW, ....) do 4
 * XCopy Area operations */
void fix_restore_rect(double x1, double y1, double x2, double y2)
{
  dbg(1, "%g %g %g %g\n", x1, y1, x2, y2);
  /* horizontal lines */
  MyXCopyAreaDouble(display, xctx->save_pixmap, xctx->window, xctx->gc[0],
      x1, y1, x2, y1, x1, y1,
      xctx->lw);

  MyXCopyAreaDouble(display, xctx->save_pixmap, xctx->window, xctx->gc[0],
      x1, y2, x2, y2, x1, y2,
      xctx->lw);

  /* vertical lines */
  MyXCopyAreaDouble(display, xctx->save_pixmap, xctx->window, xctx->gc[0],
      x1, y1, x1, y2, x1, y1,
      xctx->lw);

  MyXCopyAreaDouble(display, xctx->save_pixmap, xctx->window, xctx->gc[0],
      x2, y1, x2, y2, x2, y1,
      xctx->lw);
}


/*  20150927 select=1: select objects, select=0: unselect objects
 * uses static variables:
 *   xctx->nl_xr, xctx->nl_yr, xctx->nl_xr2, xctx->nl_yr2: The selection box
 *   xctx->nl_sel: selection mode (1=select, 0=unselect) as set in what == START
 *   xctx->nl_dir: drag direction: 1=right, 1=left
 *   xctx->nl_sem: semaphore used internally to detect misuse of the function.
 *   xctx->nl_probe: the band is a probe (`xschem pick_band`): drawn and erased as any other,
 *                   and no object is selected or unselected by it. START clears it.
 */
void select_rect(int stretch, int what, int select)
{
 double nl_xx1, nl_yy1, nl_xx2, nl_yy2;
 int incremental_select = tclgetboolvar("incremental_select");
 int sel_touch = tclgetboolvar("select_touch");
 /* the styled selection overlay (selection_style not classic) does not erase the old band with
  * gctiled nor repaint the whole selection: the band's edges are repaired with whatever the band
  * (de)selected, and the new band is painted last, over the selection (sel_band_damage() in
  * move.c). Classic keeps its own sequence. */
 int styled = (sel_style_eff() != SEL_STYLE_CLASSIC);
 dbg(1, "select_rect(): what=%d, mousex_save=%g mousey_save=%g, mousex=%g mousey=%g\n",
        what, xctx->mx_double_save, xctx->my_double_save, xctx->mousex, xctx->mousey);
 if(what & RUBBER)
 {
    if(xctx->nl_sem==0) {
      fprintf(errfp, "ERROR: select_rect() RUBBER called before START\n");
      tcleval("alert_ {ERROR: select_rect() RUBBER called before START} {}");
    }
    nl_xx1=xctx->nl_xr;nl_xx2=xctx->nl_xr2;nl_yy1=xctx->nl_yr;nl_yy2=xctx->nl_yr2;
    RECTORDER(nl_xx1,nl_yy1,nl_xx2,nl_yy2);
    if(styled) sel_band_damage(nl_xx1,nl_yy1,nl_xx2,nl_yy2);
    else drawtemprect(xctx->gctiled,NOW, nl_xx1,nl_yy1,nl_xx2,nl_yy2);
    xctx->nl_xr2=xctx->mousex;xctx->nl_yr2=xctx->mousey;

    /* a probe band (xctx->nl_probe, `xschem pick_band`) is drawn like this one and selects nothing */
    if(xctx->nl_probe) ;
    else if(!xctx->nl_sel || (incremental_select && xctx->nl_dir == 0))
       select_inside(stretch, nl_xx1, nl_yy1, nl_xx2, nl_yy2, xctx->nl_sel);
    else if(incremental_select && xctx->nl_dir == 1 && sel_touch)
       select_touch(nl_xx1, nl_yy1, nl_xx2, nl_yy2, xctx->nl_sel);
    nl_xx1=xctx->nl_xr;nl_xx2=xctx->nl_xr2;nl_yy1=xctx->nl_yr;nl_yy2=xctx->nl_yr2;
    RECTORDER(nl_xx1,nl_yy1,nl_xx2,nl_yy2);
    if(styled) {
      rebuild_selected_array();
      sel_overlay_flush();
      xctx->band_shown = 1;
      sel_band_paint();
    } else {
      drawtemprect(xctx->gc[SELLAYER],NOW, nl_xx1,nl_yy1,nl_xx2,nl_yy2);

      rebuild_selected_array();
      draw_selection(xctx->gc[SELLAYER], 0);
    }
 }
 else if(what & START)
 {
    /*
     * if(xctx->nl_sem==1) {
     *  fprintf(errfp, "ERROR: reentrant call of select_rect()\n");
     *  tcleval("alert_ {ERROR: reentrant call of select_rect()} {}");
     * }
     */
    xctx->nl_sel = select;
    xctx->nl_probe = 0; /* `xschem pick_band start` sets it after this call */
    xctx->ui_state |= STARTSELECT;

    /*  use m[xy]_double_save instead of mouse[xy]_snap */
    /*  to avoid delays in setting the start point of a */
    /*  selection rectangle, this is noticeable and annoying on */
    /*  networked / slow X servers. 20171218 */
    /* xctx->nl_xr=xctx->nl_xr2=xctx->mousex_snap; */
    /* xctx->nl_yr=xctx->nl_yr2=xctx->mousey_snap; */
    xctx->nl_xr=xctx->nl_xr2=xctx->mx_double_save;
    xctx->nl_yr=xctx->nl_yr2=xctx->my_double_save;
    xctx->nl_sem=1;
 }
 else if(what & END)
 {
    RECTORDER(xctx->nl_xr,xctx->nl_yr,xctx->nl_xr2,xctx->nl_yr2);
    if(styled) sel_band_damage(xctx->nl_xr,xctx->nl_yr,xctx->nl_xr2,xctx->nl_yr2);
    else drawtemprect(xctx->gctiled, NOW, xctx->nl_xr,xctx->nl_yr,xctx->nl_xr2,xctx->nl_yr2);

    if(xctx->nl_probe) ; /* a probe band selects nothing: its caller reads the box */
    else if(!sel_touch || xctx->nl_dir == 0)
      select_inside(stretch, xctx->nl_xr,xctx->nl_yr,xctx->nl_xr2,xctx->nl_yr2, xctx->nl_sel);
    else
      select_touch(xctx->nl_xr,xctx->nl_yr,xctx->nl_xr2,xctx->nl_yr2, xctx->nl_sel);

    if(styled) {
      rebuild_selected_array();
      sel_overlay_flush();
    } else draw_selection(xctx->gc[SELLAYER], 0);
    xctx->ui_state &= ~STARTSELECT;
    xctx->nl_sem=0;
    xctx->nl_probe = 0;
 }
}

/* needed to dynamically reassign the `manhattan_lines` value for wire-drawing */
void recompute_orthogonal_manhattanline(double linex1, double liney1, double linex2, double liney2) {
  double origin_shifted_x2, origin_shifted_y2;
  /* Origin shift the cartesian coordinate p2(x2,y2) w.r.t. p1(x1,y1) */
  origin_shifted_x2 = linex2 - linex1;
  origin_shifted_y2 = liney2 - liney1;
  /* Draw whichever component of the resulting orthogonal-wire is bigger (either horizontal or vertical), first */
  if(origin_shifted_x2*origin_shifted_x2 > origin_shifted_y2*origin_shifted_y2)
    xctx->manhattan_lines = 1;
  else
    xctx->manhattan_lines = 2;

  return;
}

