/* File: xinit.c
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
#ifdef __unix__
#include <pwd.h> /* getpwuid */
#endif

static int init_done=0; /* 20150409 to avoid double call by Xwindows close and TclExitHandler */
static XSetWindowAttributes winattr;
static Tk_Window  tkwindow, mainwindow;
static XWMHints *hints_ptr;
static Window topwindow;
static XColor xcolor_exact,xcolor;
typedef int myproc(
             ClientData clientData,
             Tcl_Interp *interp,
             int argc,
             const char *argv[]);

/* variables for handling multiple windows/tabs */
static Xschem_ctx *save_xctx[MAX_NEW_WINDOWS]; /* save pointer to current schematic context structure */
static char window_path[MAX_NEW_WINDOWS][WINDOW_PATH_SIZE];
/* issue 1924: 1 for a window whose redraw-only visit switch_window() refused while another
 * window was busy; windows_redraw_owed() pays */
static char redraw_owed[MAX_NEW_WINDOWS];
/* Win-path of the tab whose content is currently shown on the SHARED .drw canvas (issue 0073
 * animated-highlight). Tabs (empty top_path) all render to the one .drw X window (see the
 * xctx->window = save_xctx[0]->window assignment below), so exactly ONE of them is visible at a
 * time; a detached window (non-empty top_path) owns its own canvas and is unaffected. When a
 * detached window has focus, `xctx` is that window but .drw still shows this tab -- so the
 * multi-window highlight redraw/animation guards must treat THIS tab as visible (animate it) and
 * every OTHER empty-top_path context as a hidden background tab (skip it). Updated on each switch
 * to a tab; defaults to the main window's canvas. */
static char drw_front_win[WINDOW_PATH_SIZE] = ".drw";
/* ==0 if no additional windows/tabs, ==1 if one additional window/tab, ... */
static int window_count = 0;
static int last_created_window = -1;
/* Non-zero while a question of Quit's sweep is up (destroy_all_windows(), destroy_all_tabs()).
 * A window's close button is a window manager's delete request and gets through the dialog's
 * grab: pressed for another window and answered OK while the sweep waited, it freed a context
 * the sweep still held (the one it goes back to at its end) and xschem died. While it is set,
 * destroy_window() and destroy_tab() close nothing: the question that is up comes first.
 * The sibling, for the sweep, of the guard destroy_window() has for its own question
 * (issue 1783; row N5 of tests/headless/test_close_other_window_1720.tcl). */
static int sweep_asking = 0;
static Xschem_ctx *old_xctx;
/* Cadence-style window numbering (doc/claude/specs/window_numbering.md): 1 and 2 are
 * reserved for the CIW and the Library Manager, so editor contexts start at 3 and the
 * counter only ever increments (numbers are never reused when a window closes). */
static int window_number_counter = 3;

/* ----------------------------------------------------------------------- */
/* EWMH message handling routines 20071027... borrowed from wmctrl code */
/* ----------------------------------------------------------------------- */
#define _NET_WM_STATE_REMOVE        0    /* remove/unset property */
#define _NET_WM_STATE_ADD           1    /* add/set property */
#define _NET_WM_STATE_TOGGLE        2    /* toggle property  */

static int client_msg(Display *disp, Window win, char *msg, /* {{{ */
        unsigned long data0, unsigned long data1,
        unsigned long data2, unsigned long data3,
        unsigned long data4) {
    XEvent event;
    long mask = SubstructureRedirectMask | SubstructureNotifyMask;

    event.xclient.type = ClientMessage;
    event.xclient.serial = 0;
    event.xclient.send_event = True;
    event.xclient.message_type = XInternAtom(disp, msg, False);
    event.xclient.window = win;
    event.xclient.format = 32;
    event.xclient.data.l[0] = data0;
    event.xclient.data.l[1] = data1;
    event.xclient.data.l[2] = data2;
    event.xclient.data.l[3] = data3;
    event.xclient.data.l[4] = data4;

    if (XSendEvent(disp, DefaultRootWindow(disp), False, mask, &event)) {
        return EXIT_SUCCESS;
    }
    else {
        fprintf(errfp, "Cannot send %s event.\n", msg);
        return EXIT_FAILURE;
    }
}/*}}}*/

/* Ask the window manager to ACTIVATE (raise to the front + give focus to) the top-level
 * X window 'win' via the EWMH _NET_ACTIVE_WINDOW client message. Unlike a withdraw/
 * deiconify re-map this neither unmaps nor moves the window, so it cannot drift; honored
 * by EWMH window managers that advertise _NET_ACTIVE_WINDOW (e.g. Weston on WSLg). Source
 * indication 2 = "pager / direct user action", which WMs honor in spite of focus-stealing
 * prevention. Used by raise_activate_toplevel (Tcl) for the Library Manager / Create
 * Instance / descend-return raises. (issue 0054) */
int net_active_window(Window win)
{
  int r;
  if(!display || !win) return EXIT_FAILURE;
  r = client_msg(display, win, "_NET_ACTIVE_WINDOW",
                 2 /* source: pager / direct user action */, CurrentTime, 0, 0, 0);
  XFlush(display);
  return r;
}

Xschem_ctx **get_save_xctx(void)
{
  return save_xctx;
}

/* array of tab names to be matched with xctx->current_win_path
 * window_path[0] = .drw
 * window_path[1] = .x3.drw
 * window_path[2] = .x4.drw
 * ...
 */
char *get_window_path(int i)
{
  return window_path[i];
}

/* Resolve open-window slot i (0..MAX_NEW_WINDOWS-1) to its Xschem_ctx and, optionally, its window
 * path. THE single place that encodes the single-schematic / save_xctx[0] invariant: the sole
 * schematic is not yet mirrored into save_xctx[] -- it lives in the live `xctx` -- so slot 0 with no
 * detached windows resolves to xctx, not save_xctx[0]. Returns the slot's context, or NULL if the
 * slot is empty/unused. When win_path != NULL it receives the slot's window path (".drw" for slot 0,
 * get_window_path(i) otherwise; slot 0 is special-cased because window_path[0] is not reliably set in
 * every state). Callers that need extra filtering (skip the current ctx, skip background tabs, match
 * a name) apply it to the returned ctx. Replaces ~6 hand-copied copies of this loop body (the
 * issue-0032 dedup); changing the invariant is now a one-site edit. */
Xschem_ctx *get_window_ctx(int i, const char **win_path)
{
  Xschem_ctx **save_xctx = get_save_xctx();
  Xschem_ctx *ctx = (get_window_count() == 0 && i == 0) ? xctx : save_xctx[i];
  if(win_path) *win_path = (i == 0) ? ".drw" : get_window_path(i);
  return ctx;
}

/* True if any OPEN window/tab OTHER than the live `xctx` already holds a buffer whose
 * basename equals `base`. The untitled namer uses this so a second blank window (Cadence
 * Ctrl-N) does not collide with an unsaved untitled.sch already being edited elsewhere --
 * such a buffer is not on disk, so a stat()-only check would miss it. See issue 0056. */
static int untitled_basename_open(const char *base)
{
  int i;
  for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
    const char *path, *b;
    Xschem_ctx *ctx = get_window_ctx(i, NULL);
    if(!ctx || ctx == xctx) continue;
    path = ctx->sch[ctx->currsch];
    if(!path) continue;
    b = strrchr(path, '/');
    b = b ? b + 1 : path;
    if(!strcmp(b, base)) return 1;
  }
  return 0;
}

/* Pick the next free "untitled[-n].sch" (or .sym when `symbol`) BASENAME into `name`.
 * A candidate is taken if a file with it exists in `dir` OR an open window/tab already
 * edits a buffer with that basename (issue 0056). Callers prepend the directory themselves.
 * Shared by save.c (empty-filename load) and actions.c (discard).
 *
 * `dir` MUST be the same directory the caller composes the buffer path from. It used to be
 * implicit and that was a data-loss bug (issue 0323): the stat() probed a bare relative
 * basename, i.e. the LIVE process cwd, while both callers build the path from $PWD /
 * pwd_dir captured at startup. Tcl's `cd` updates neither, so after any cd the probe and
 * the write landed in different directories -- and the loop would then hand back a name
 * that was already occupied at the destination, silently overwriting an unsaved buffer.
 *
 * The untitled_basename_open() arm below stays directory-blind on purpose: matching on the
 * basename alone can only make it skip a number it did not have to, never reuse one, so it
 * cannot lose data -- and narrowing it is how issue 0056 would come back. */
void get_unused_untitled_name(const char *dir, int symbol, char *name, int namesize)
{
  int n;
  struct stat buf;
  char probe[PATH_MAX];
  const char *ext = symbol ? "sym" : "sch";
  if(!dir || !dir[0]) dir = pwd_dir;
  for(n = 0;; ++n) {
    if(n == 0) my_snprintf(name, namesize, "untitled.%s", ext);
    else my_snprintf(name, namesize, "untitled-%d.%s", n, ext);
    my_snprintf(probe, S(probe), "%s/%s", dir, name);
    if(!stat(probe, &buf)) continue;           /* exists in `dir`, the write destination */
    if(untitled_basename_open(name)) continue; /* open in another window */
    break;
  }
}

Xschem_ctx *get_old_xctx(void)
{
  return old_xctx;
}


int get_last_created_window(void)
{
  return last_created_window;
}

char *get_last_created_window_path(void)
{
  if(last_created_window >= 0) {
    return window_path[last_created_window];
  } else {
    return "";
  }
}

int get_window_count(void)
{
  return window_count;
}

/* Win-path of the tab currently shown on the shared .drw canvas (issue 0073). */
const char *get_drw_front_win(void)
{
  return drw_front_win;
}

/* Record which tab now owns the .drw canvas. Called after a switch sets `xctx`: only a tab
 * (empty top_path) becomes the visible .drw content; switching to a DETACHED window leaves the
 * previously-shown tab on .drw, so this is a no-op for detached windows. */
static void note_drw_front(void)
{
  if((!xctx->top_path || !xctx->top_path[0]) && xctx->current_win_path && xctx->current_win_path[0])
    my_strncpy(drw_front_win, xctx->current_win_path, S(drw_front_win));
}

/* A VISIT (issue 1720). The tab menu (tab_context_menu and tab_ctx_cmd, xschem.tcl) looks at a
 * tab without showing it: `xschem new_schematic switch <tab> {} 0`, something read or saved
 * there, then a switch back. While the visited tab is current the record above names it, which
 * the highlight guards rely on. When the visit started in a SEPARATE window, the way back does
 * not touch the record (note_drw_front() is for tabs), so it went on naming a tab the canvas
 * never showed: the main window's close button and menus then acted on that hidden tab, and
 * the pointer coming back onto the main canvas turned the window to it. So the record as it
 * stood when such a visit began is kept here and put back by new_schematic() when the context
 * returns to a separate window; anything that draws a tab on the canvas ends the visit first
 * (note_drw_front_drawn(), and note_tab_drawn() from draw()), because the canvas then shows
 * that tab. The tab menu's Close answered Cancel comes back with a drawing switch and has
 * drawn no tab: the record is put back there too (row F7). Rows F5 and F6 of tests/headless/test_close_other_window_1720.tcl. */
static char drw_front_before_visit[WINDOW_PATH_SIZE] = "";

/* the record after a tab was DRAWN on the main canvas: a visit, if one was on, is over */
static void note_drw_front_drawn(void)
{
  drw_front_before_visit[0] = '\0';
  note_drw_front();
}

/* draw() says a tab is being drawn on the main canvas: the canvas shows the current tab from
 * now on, so a visit that stayed where it went (`xschem load -window <tab>` from a separate
 * window: a switch that does not draw, then the load draws there) is no visit any more and
 * the record kept for the way back is dropped. Not for a separate window's draw. */
void note_tab_drawn(void)
{
  if(drw_front_before_visit[0] && xctx && (!xctx->top_path || !xctx->top_path[0]))
    drw_front_before_visit[0] = '\0';
}

/* THE CONTEXT THE MAIN WINDOW SHOWS: `.drw`, or with tabs the tab in front of it. Whoever asks
 * "what does the main window act on" asks here (the user's ruling of 2026-11-28 on issue 1720):
 * its close button and its menus (main_window_current, xschem.tcl, through `xschem get
 * drw_front_win`), and an event that arrives through its canvas while a separate window is the
 * current context (handle_window_switching(), callback.c).
 * This is drw_front_win CHECKED against the contexts that exist: destroy_all_tabs() does not
 * move the record when it drops the tab in front, and the place of a closed tab can be taken by
 * a separate window (row F4). A record that no longer names a live tab answers `.drw`. A tab
 * the tab menu only visited is not in the record once the visit is over (drw_front_before_visit
 * above). */
const char *main_window_ctx_path(void)
{
  int n = get_tab_or_window_number(drw_front_win);
  if(n > 0 && n < MAX_NEW_WINDOWS && save_xctx[n] && !strcmp(drw_front_win, window_path[n]) &&
     (!save_xctx[n]->top_path || !save_xctx[n]->top_path[0])) return drw_front_win;
  return ".drw";
}

static int window_state (Display *disp, Window win, char *arg) {/*{{{*/
    char arg_copy[256]; /* overflow safe */
    unsigned long action;
    int i;
    Atom prop1 = 0;
    Atom prop2 = 0;
    char *p1, *p2;
    const char *argerr = "expects a list of comma separated parameters: "
                         "\"(remove|add|toggle),<PROP1>[,<PROP2>]\"\n";

    char tmp_prop1[256], tmp1[256]; /* overflow safe */
    char tmp_prop2[256], tmp2[256]; /* overflow safe */


    if (!arg || strlen(arg) == 0) {
        fputs(argerr, errfp);
        return EXIT_FAILURE;
    }
    dbg(1,"window_state() , win=0x%x arg=%s\n", (int)win, arg);
    my_strncpy(arg_copy, arg, S(arg_copy));
    if ((p1 = strchr(arg_copy, ','))) {

        *p1 = '\0';

        /* action */
        if (strcmp(arg_copy, "remove") == 0) {
            action = _NET_WM_STATE_REMOVE;
        }
        else if (strcmp(arg_copy, "add") == 0) {
            action = _NET_WM_STATE_ADD;
        }
        else if (strcmp(arg_copy, "toggle") == 0) {
            action = _NET_WM_STATE_TOGGLE;
        }
        else {
            fputs("Invalid action. Use either remove, add or toggle.\n", errfp);
            return EXIT_FAILURE;
        }
        p1++;

        /* the second property */
        if ((p2 = strchr(p1, ','))) {
            *p2 = '\0';
            p2++;
            if (strlen(p2) == 0) {
                fputs("Invalid zero length property.\n", errfp);
                return EXIT_FAILURE;
            }
            for( i = 0; p2[i]; ++i) tmp2[i] = (char)toupper( p2[i] );
            tmp2[i] = '\0';
            my_snprintf(tmp_prop2, S(tmp_prop2), "_NET_WM_STATE_%s", tmp2);
            prop2 = XInternAtom(disp, tmp_prop2, False);
        }

        /* the first property */
        if (strlen(p1) == 0) {
            fputs("Invalid zero length property.\n", errfp);
            return EXIT_FAILURE;
        }
        for( i = 0; p1[i]; ++i) tmp1[i] = (char)toupper( p1[i] );
        tmp1[i] = '\0';
        my_snprintf(tmp_prop1, S(tmp_prop1), "_NET_WM_STATE_%s", tmp1);
        prop1 = XInternAtom(disp, tmp_prop1, False);
        dbg(1, "window_state(): issuing client_msg((disp, win, \"_NET_WM_STATE\", %d, %d, %d\n",
            action, prop1, prop2);

        return client_msg(disp, win, "_NET_WM_STATE",
            action, (unsigned long)prop1, (unsigned long)prop2, 0, 0);
    }
    else {
        fputs(argerr, errfp);
        return EXIT_FAILURE;
    }
}/*}}}*/

/* ----------------------------------------------------------------------- */

/* used to set icon */
void windowid(const char *win_path)
{
#ifdef __unix__
  int i;
#endif
  Display *display;
  Tk_Window mainwindow;

  unsigned int ww;
  Window framewin, rootwindow, parent_of_topwindow;
  Window *framewin_child_ptr=NULL;
  unsigned int framewindow_nchildren;

  dbg(1, "windowid(): win_path=%s\n", win_path);
  /* NO TK, NO WINDOW ID (fix round; issue 1492's family). With has_x 0 Tk was never
   * initialised, so Tk_MainWindow() returns NULL and the Tk_Display() below dereferences
   * it -- `xschem windowid .drw` ended the process on both has_x == 0 arms. Tcl_AppInit()
   * guards the identical pair; this one did not. Note the LOCAL `Display *display`
   * declared above SHADOWS the global, which is why the item-A map's compiler enumeration
   * could not see this function at all (A-map.md §6(b)). `gcc -Wshadow` finds them: two in
   * this file (here and the err() handler at ~:372) and two more in draw.c, measured --
   * not "the only ones in the tree", which is the kind of count this project has learned
   * not to quote forward. The scheduler branch refuses the verb with a message naming the
   * cause; this guard is for any other caller.
   * See receipts/A-verify.md */
  if(!has_x) return;
  framewindow_nchildren =0;
  mainwindow=Tk_MainWindow(interp);
  display = Tk_Display(mainwindow);
  tclvareval("winfo id ", win_path, NULL);
  sscanf(tclresult(), "0x%x", (unsigned int *) &ww);
  framewin = ww;
  XQueryTree(display, framewin, &rootwindow, &parent_of_topwindow, &framewin_child_ptr, &framewindow_nchildren);
  dbg(1,"framewinID=%x\n", (unsigned int) framewin);
  dbg(1,"framewin nchilds=%d\n", (unsigned int)framewindow_nchildren);
  dbg(1,"framewin parentID=%x\n", (unsigned int) parent_of_topwindow);
  if (debug_var>=1) {
    if (framewindow_nchildren==0) fprintf(errfp, "no framewin child\n");
    else fprintf(errfp, "framewin child 0=%x\n", (unsigned int)framewin_child_ptr[0]);
  }
  if (framewin_child_ptr!=NULL)
    XFree(framewin_child_ptr);
  /* here I create the icon pixmap,to be used when iconified,  */
#ifdef __unix__
  if(!cad_icon_pixmap) {
    i=XpmCreatePixmapFromData(display,framewin, cad_icon,&cad_icon_pixmap, &cad_icon_mask, NULL);
    dbg(1, "windowid(): creating icon pixmap returned: %d\n",i);
  }
  hints_ptr = XAllocWMHints();
  hints_ptr->icon_pixmap = cad_icon_pixmap ;
  hints_ptr->icon_mask = cad_icon_mask ;
  hints_ptr->flags = IconPixmapHint | IconMaskHint;
  XSetWMHints(display, parent_of_topwindow, hints_ptr);
  XFree(hints_ptr);
#endif
  Tcl_SetResult(interp,"",TCL_STATIC);
}

static int err(Display *display, XErrorEvent *xev)
{
 int l=250;
#ifdef __unix__
 char s[1024];  /* overflow safe 20161122 */
 XGetErrorText(display, xev->error_code, s,l);
 dbg(1, "err(): Err %d :%s maj=%d min=%d\n", xev->error_code, s, xev->request_code,
          xev->minor_code);
#endif
 return 0;
}

unsigned int find_best_color(char colorname[])
{
#ifdef __unix__
 int i;
 double distance=10000000000.0, dist, r, g, b, red, green, blue;
 double deltar,deltag,deltab;
 unsigned int idx;
/*  dbg(1, "find_best_color() start: %g\n", timer(1)); */

 if( XAllocNamedColor(display, colormap, colorname, &xcolor_exact, &xcolor) ==0 )
 {
  for(i=0;i<=255; ++i) {
    xctx->xcolor_array[i].pixel=i;
    XQueryColor(display, colormap, xctx->xcolor_array+i);
  }
  /* debug ... */
  dbg(2, "find_best_color(): Server failed to allocate requested color, finding substitute\n");
  XLookupColor(display, colormap, colorname, &xcolor_exact, &xcolor);
  red = xcolor.red; green = xcolor.green; blue = xcolor.blue;
  idx=0;
  for(i = 0;i<=255; ++i)
  {
   r = xctx->xcolor_array[i].red ; g = xctx->xcolor_array[i].green ; b = xctx->xcolor_array[i].blue;
   deltar = (r - red);deltag = (g - green);deltab = (b - blue);
   dist = deltar*deltar + deltag*deltag + deltab*deltab;
   if( dist <= distance )
   {
    idx = i;
    distance = dist;
   }
  }
 }
 else
 {
  /*XLookupColor(display, colormap, colorname, &xcolor_exact, &xcolor); */
  idx = (int)xcolor.pixel;
 }
 /* dbg(1, "find_best_color() return: %g\n", timer(1)); */
 return idx;
#else
 Tk_Window mainwindow = Tk_MainWindow(interp);
 XColor *xc = Tk_GetColor(interp, mainwindow, colorname);
 /* if (XAllocColor(display, colormap, xc)) return(xc->pixel); */
 if(!xc) return 0; /* Tk_GetColor() returns NULL for an invalid color name */
 return xc->pixel;
#endif
}


static void init_color_array(double dim, double dim_bg)
{
 char s[256]; /* overflow safe 20161122 */
 int i;
 unsigned int r, g, b;
 double tmp_dim;

 for(i=0;i<cadlayers; ++i) {
   my_snprintf(s, S(s), "lindex $tctx::colors %d",i);
   tcleval(s);
   dbg(2, "init_color_array(): color:%s\n",tclresult());

   sscanf(tclresult(), "#%02x%02x%02x", &r, &g, &b);
   if(i == BACKLAYER) tmp_dim = dim_bg;
   else tmp_dim = dim;
   if(tmp_dim>=0.) {
     r +=(int)((51.-r/5.)*tmp_dim);
     g +=(int)((51.-g/5.)*tmp_dim);
     b +=(int)((51.-b/5.)*tmp_dim);
   } else {
     r +=(int)((r/5.)*tmp_dim);
     g +=(int)((g/5.)*tmp_dim);
     b +=(int)((b/5.)*tmp_dim);
   }
   /* fprintf(errfp, "init_color_array: colors: %.16g %.16g %.16g dim=%.16g c=%d\n", r, g, b, dim, i); */
   if(r>0xff) r=0xff;
   if(g>0xff) g=0xff;
   if(b>0xff) b=0xff;
   my_snprintf(s, S(s), "#%02x%02x%02x", r, g, b);
   my_strdup(_ALLOC_ID_, &xctx->color_array[i], s);
 }
}

void init_pixdata()/* populate xctx->fill_type array that is used in create_gc() to set fill styles */
{
 int i,j, full, empty;
 const char *tclpixdata;
 const char *tclword;
 int found_data;

 for(i=0;i<cadlayers; ++i) {
   tclpixdata = Tcl_GetVar2(interp, "pixdata", my_itoa(i), TCL_GLOBAL_ONLY);
   dbg(1, "pixdata(%d)=%s\n", i, tclpixdata);
   full=1; empty=1;
   for(j=0;j<32; ++j) {
     found_data = 0;
     if(tclpixdata) {
       tclvareval("lindex {", tclpixdata, "} ", my_itoa(j >> 1), NULL);
       tclword = tclresult();
       if(tclword[0]) {
         unsigned int word;
         unsigned char byte;
         sscanf(tclword, "%x", &word);
         if(j%2) byte = word & 0xff;
         else    byte = (word >> 8) & 0xff;
         dbg(1, "byte=%02x\n", byte);
         found_data = 1;
         pixdata[i][j] = byte;
       }
     }
     if(!found_data) {
       if(i<sizeof(pixdata_init)/sizeof(pixdata_init[0]))
         pixdata[i][j] = pixdata_init[i][j];
       else
         pixdata[i][j] = 0x00;
     }
     if(pixdata[i][j]!=0xff) full=0;
     if(pixdata[i][j]!=0x00) empty=0;
   }
   if(full) xctx->fill_type[i] = 2;
   else if(empty) xctx->fill_type[i] = 0;
   else xctx->fill_type[i]=1;
   if(rainbow_colors && i>5) xctx->fill_type[i]=2; /* 20171212 solid fill style */
   /*fprintf(errfp, "fill_type[%d]= %d\n", i, xctx->fill_type[i]); */
 }
}

/* THE MARK OF A WAIT (issue 1963).
 * A Tcl proc that waits with the event loop open (a run that is waited for, a point of a
 * campaign) marks its window busy for the time of the wait, so that no key or menu starts
 * an edit under it. It did so with `xschem set semaphore <count + 1>` before the wait and
 * `<count - 1>` after it, each on whatever window was current at that moment. Work in
 * another tab during the wait (File > Open there) made another window current, the mark was
 * taken off that one, and the window that waited stayed busy for good: no way up, no Quit,
 * no switch of tabs, with nothing on screen that said so.
 * window_wait_mark() raises the count of the current window and answers a token (> 0; 0 when
 * nothing was raised). window_wait_unmark() lowers the count on THE WINDOW THE TOKEN WAS
 * GIVEN FOR, whatever is current by then, and answers 1; a window that was closed during the
 * wait is not written into (free_xschem_data() forgets its tokens, so a context made later at
 * the same address is never taken for it) and the answer is 0. The current window is left as
 * it is: the user may have gone to another tab on purpose.
 * Dispatcher: `xschem wait_mark`, `xschem wait_unmark <token>` (scheduler.c).
 * Rows: tests/headless/test_wait_marks_same_window_1963.tcl. */
#define WAIT_MARKS 64
static Xschem_ctx *wait_mark_ctx[WAIT_MARKS];
static int wait_mark_tok[WAIT_MARKS];
static int wait_mark_last = 0;

int window_wait_mark(void)
{
  int i;

  if(!xctx) return 0;
  for(i = 0; i < WAIT_MARKS; ++i) if(!wait_mark_ctx[i]) break;
  if(i == WAIT_MARKS) return 0; /* nothing raised, so nothing is left raised */
  if(wait_mark_last >= INT_MAX - 1) wait_mark_last = 0;
  wait_mark_ctx[i] = xctx;
  wait_mark_tok[i] = ++wait_mark_last;
  xctx->semaphore++;
  return wait_mark_tok[i];
}

/* THE JOIN OF ISSUES 2172 AND 2174: THE WINDOW IS BUSY WITH NOTHING ANY MORE. A way down
 * pressed while another command was under way in ctx left its line in that window's status
 * line (`Not going down: another command is under way in this window. ...`), held and marked
 * with its cause (STATUSMSG_REFUSAL_COMMAND). Here the cause ends: the busy count of ctx is 0
 * again. The line comes down if it is still that refusal's (statusmsg_refusal_down(),
 * scheduler.c: a newer line stays; the other causes are not asked). Called by the three
 * functions that give a count back on the window it was raised on: window_wait_unmark(),
 * window_mark_lower() (the end of every key's handler, callback(); the forms of editprop.c)
 * and window_mark_put(). A count that code lowers by hand is not seen here (issue 2172's
 * Limits): the line then stands until its hold ends, as before. */
static void window_mark_free(Xschem_ctx *ctx)
{
  Xschem_ctx *here = xctx;
  int i, other = 0;

  if(!window_ctx_alive(ctx)) return; /* a window closed while it was marked is not read */
  if(ctx->semaphore > 0) return;
  if(ctx->statusmsg_refusal & STATUSMSG_REFUSAL_COMMAND) {
    xctx = ctx; /* the mark, the record and the hold are read and written through xctx */
    statusmsg_refusal_down(STATUSMSG_REFUSAL_COMMAND);
    xctx = here;
  }
  /* ISSUE 2375: THE LINE OF A PRESS THAT ANOTHER WINDOW HELD BACK. A press on a window's
   * toolbar or menu bar that could not make its window current leaves `Not done (...)` in the
   * status line of the window whose bar was pressed, marked STATUSMSG_REFUSAL_OTHER. What it
   * says is true while some window is busy with a command or holds a copy that rides the
   * pointer. Here, where a window gave its count back, the line comes down once NO window is
   * busy and none holds a copy: in every window whose line is still that refusal's
   * (statusmsg_refusal_down(), scheduler.c: a newer line stays). The count and the windows
   * are only read. */
  for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
    Xschem_ctx *w = get_window_ctx(i, NULL);
    if(!w) continue;
    if(w->semaphore > 0 || (w->ui_state & STARTCOPY)) return;
    if(w->statusmsg_refusal & STATUSMSG_REFUSAL_OTHER) other = 1;
  }
  if(!other) return;
  for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
    Xschem_ctx *w = get_window_ctx(i, NULL);
    if(!w || !(w->statusmsg_refusal & STATUSMSG_REFUSAL_OTHER)) continue;
    xctx = w;
    statusmsg_refusal_down(STATUSMSG_REFUSAL_OTHER);
    xctx = here;
  }
}

int window_wait_unmark(int tok)
{
  int i;
  Xschem_ctx *c;

  if(tok <= 0) return 0;
  for(i = 0; i < WAIT_MARKS; ++i) if(wait_mark_ctx[i] && wait_mark_tok[i] == tok) break;
  if(i == WAIT_MARKS) return 0; /* not given, given back already, or its window was closed */
  c = wait_mark_ctx[i];
  wait_mark_ctx[i] = NULL;
  wait_mark_tok[i] = 0;
  if(c->semaphore > 0) c->semaphore--;
  window_mark_free(c);
  return 1;
}

/* THE BUSY MARK IS THE WINDOW'S OWN (issue 2078).
 * A key marks its window busy for as long as its command runs (callback() raises the count),
 * and a form that waits inside a command raises it once more. Both took the mark off whatever
 * window was in front at the end. A new tab made while a key's form waited (Ctrl-Shift-O, the
 * ` + ` of the tab row, File > Open recent ...) came in front, the mark came off THAT tab, and
 * the tab the key was pressed in stayed busy for good: no key, no click, no way up.
 * So whoever raises the count notes the context it raised it on and lowers it THERE:
 *   window_ctx_alive()  1 when ctx is still one of the editor's windows or tabs (a window
 *                       closed while it was marked is not written into);
 *   window_mark_lower() the count of ctx goes down by one, never below 0;
 *   window_mark_put()   the count of ctx is set (a branch that took the count off for a
 *                       command that switches windows puts it back on the window it took it off).
 * The window in front is left as it is. Rows: tests/headless/test_key_mark_own_window_2078.tcl. */
int window_ctx_alive(const Xschem_ctx *ctx)
{
  int i;

  if(!ctx) return 0;
  if(ctx == xctx) return 1;
  for(i = 0; i < MAX_NEW_WINDOWS; ++i) if(save_xctx[i] == ctx) return 1;
  return 0;
}

void window_mark_lower(Xschem_ctx *ctx)
{
  if(window_ctx_alive(ctx) && ctx->semaphore > 0) ctx->semaphore--;
  window_mark_free(ctx);
}

void window_mark_put(Xschem_ctx *ctx, int count)
{
  if(window_ctx_alive(ctx)) ctx->semaphore = count;
  window_mark_free(ctx);
}

/* A FORM ANSWERED AFTER ANOTHER TAB OR WINDOW CAME IN FRONT CHANGES NOTHING (issue 2078).
 * A form that waits inside a command (the property forms, `Enter text`, `Object Sequence
 * number`, the context menu) handed its answer to code that went on in whatever window was
 * current by then: a tab made or a file opened while the form waited. The global property
 * typed for one sheet was written into the file just opened, a wire's or a text's form into
 * the selection of the other tab, and `q` on a text ended xschem with signal 11 when the tab
 * in front held no text.
 * The command notes the number of its window before the form (xctx->window_number: never
 * given twice, so a tab closed and another made in its place is another window too) and asks
 * here right after it: 1 when the window current now is not that one. The caller then drops
 * the answer: it writes nothing, pushes nothing on an undo list, marks no sheet edited and
 * frees what it holds. Only the current context is read, never the one the form was opened
 * in, which may be gone. When the form was confirmed (`confirmed`), one sentence says it
 * (form_other_tab_say, xschem.tcl); a Cancel asked for no change and says nothing.
 * Rows F of tests/headless/test_key_mark_own_window_2078.tcl. */
int window_form_elsewhere(int own_number, int confirmed, const char *what)
{
  if(xctx && xctx->window_number == own_number) return 0;
  if(confirmed) tclvareval("catch {form_other_tab_say {", what, "}}", NULL);
  return 1;
}

/* the context is about to be freed: its tokens name nothing any more */
static void window_wait_forget(Xschem_ctx *ctx)
{
  int i;

  for(i = 0; i < WAIT_MARKS; ++i) {
    if(wait_mark_ctx[i] == ctx) {
      wait_mark_ctx[i] = NULL;
      wait_mark_tok[i] = 0;
    }
  }
}

static void free_xschem_data()
{
  int i;
  window_wait_forget(xctx); /* issue 1963: a wait that ends later writes nothing into it */
  log_front_forget(xctx);   /* issue 2313: the session log's writer holds its address no more (util.c) */
  xctx->delete_undo();
  for(i = 0; i < CADMAXHIER; ++i) level_backup_forget(xctx, i); /* issue 1999 */
  free_simdata();

  fluid_gesture_drop();     /* issue 2448: a thing still in hand here goes with this window */

  my_free(_ALLOC_ID_, &xctx->node_table);
  my_free(_ALLOC_ID_, &xctx->hilight_table);

  my_free(_ALLOC_ID_, &xctx->wire);
  my_free(_ALLOC_ID_, &xctx->text);
  my_free(_ALLOC_ID_, &xctx->inst);
  for(i=0;i<cadlayers; ++i) {
    my_free(_ALLOC_ID_, &xctx->rect[i]);
    my_free(_ALLOC_ID_, &xctx->line[i]);
    my_free(_ALLOC_ID_, &xctx->poly[i]);
    my_free(_ALLOC_ID_, &xctx->arc[i]);
  }
  my_free(_ALLOC_ID_, &xctx->sym);
  my_free(_ALLOC_ID_, &xctx->rect);
  my_free(_ALLOC_ID_, &xctx->line);
  my_free(_ALLOC_ID_, &xctx->poly);
  my_free(_ALLOC_ID_, &xctx->arc);
  my_free(_ALLOC_ID_, &xctx->rects);
  my_free(_ALLOC_ID_, &xctx->polygons);
  my_free(_ALLOC_ID_, &xctx->arcs);
  my_free(_ALLOC_ID_, &xctx->lines);
  my_free(_ALLOC_ID_, &xctx->maxr);
  my_free(_ALLOC_ID_, &xctx->maxp);
  my_free(_ALLOC_ID_, &xctx->maxa);
  my_free(_ALLOC_ID_, &xctx->maxl);
  my_free(_ALLOC_ID_, &xctx->sel_array);
  my_free(_ALLOC_ID_, &xctx->preview_sel); /* issue 0241: placement preview identity */
  xctx->preview_sel_n = xctx->preview_sel_size = 0;
  my_free(_ALLOC_ID_, &xctx->scope_hi_type);
  my_free(_ALLOC_ID_, &xctx->scope_hi_id);
  pin_marker_clear(NULL);     /* issue 1724: the markers' strings and their array */
  my_free(_ALLOC_ID_, &xctx->fly_shown_net);   /* hover fly-line overlay state (Track B) */
  my_free(_ALLOC_ID_, &xctx->fly_last_net);
  my_free(_ALLOC_ID_, &xctx->fly_seg);
  my_free(_ALLOC_ID_, &xctx->fly_hub_mem);   /* H2 hub-cluster member cache */
  wave_hilight_cache_free();  /* trace-highlight envelopes (the feature's only malloc).
                               * delete_schematic_data() runs clear_drawing() first, which
                               * already freed them, so this is normally a no-op -- but
                               * free_xschem_data is also reached from the scratch-context
                               * path, and my_free tolerates a NULL. */
  for(i=0;i<CADMAXHIER; ++i) {
    if(xctx->portmap[i].table) str_hash_free(&xctx->portmap[i]);
    if(xctx->sch[i]) my_free(_ALLOC_ID_, &xctx->sch[i]);
    if(xctx->sch_path[i]) my_free(_ALLOC_ID_, &xctx->sch_path[i]);
    if(xctx->hier_attr[i].templ) my_free(_ALLOC_ID_, &xctx->hier_attr[i].templ);
    if(xctx->hier_attr[i].prop_ptr) my_free(_ALLOC_ID_, &xctx->hier_attr[i].prop_ptr);
    if(xctx->hier_attr[i].symname) my_free(_ALLOC_ID_, &xctx->hier_attr[i].symname);
    if(xctx->hier_attr[i].sym_extra) my_free(_ALLOC_ID_, &xctx->hier_attr[i].sym_extra);
  }

  my_free(_ALLOC_ID_, &xctx->gridpoint);
  my_free(_ALLOC_ID_, &xctx->biggridpoint);
  my_free(_ALLOC_ID_, &xctx->gc);
  my_free(_ALLOC_ID_, &xctx->gcstipple);
  for(i=0;i<cadlayers; ++i) my_free(_ALLOC_ID_, &xctx->color_array[i]);
  my_free(_ALLOC_ID_, &xctx->color_array);
  my_free(_ALLOC_ID_, &xctx->enable_layer);
  my_free(_ALLOC_ID_, &xctx->active_layer);
  my_free(_ALLOC_ID_, &xctx->net_hilight_style);
  my_free(_ALLOC_ID_, &xctx->top_path);
  my_free(_ALLOC_ID_, &xctx->current_win_path);
  my_free(_ALLOC_ID_, &xctx->fill_type);
  my_free(_ALLOC_ID_, &xctx->format);
  my_free(_ALLOC_ID_, &xctx->custom_format);
  my_free(_ALLOC_ID_, &xctx->annot_root); /* 0688: the annotation mask's root stamp */
  /* Gesture-scoped state that survives if the ctx is torn down MID-GESTURE (closing a tab or the
   * window during a drag). This funnel does not run clear_schematic()/abort_operation() first, so
   * whatever a live move START allocated is otherwise lost with the ctx.
   * wire_label_ride.md S1 rider set; the pre-existing siblings stretch_grabbed_xy (select.c) and
   * fluid_startsel_id (issue 0091), plus the fluid_reroute snapshot, have the same gap and are
   * worth folding into a shared gesture-teardown helper next time this is touched. */
  label_ride_free();
  move_back_drop();  /* issue 2428 */
  /* issue 2285: the record of what a stretch door took (select_attached_nets(), select.c) */
  my_free(_ALLOC_ID_, &xctx->stretch_wait_id);
  my_free(_ALLOC_ID_, &xctx->stretch_wait_was);
  my_free(_ALLOC_ID_, &xctx->stretch_wait_now);
  xctx->stretch_wait_n = 0;
  my_free(_ALLOC_ID_, &xctx);
}

void create_gc(void)
{
  int i;
  for(i=0;i<cadlayers; ++i)
  {
    pixmap[i] = XCreateBitmapFromData(display, xctx->window, (char*)(pixdata[i]),16,16);
    xctx->gc[i] = XCreateGC(display,xctx->window,0L,NULL);
    xctx->gcstipple[i] = XCreateGC(display,xctx->window,0L,NULL);
    XSetStipple(display,xctx->gcstipple[i],pixmap[i]);
    if(xctx->fill_type[i]==2)  XSetFillStyle(display,xctx->gcstipple[i],FillSolid);
    else XSetFillStyle(display,xctx->gcstipple[i],FillStippled);
  }
  /* dedicated GC for the apply-scope highlight overlay (white outline on edit
   * targets); foreground + line width set in build_colors() (theme-aware). */
  xctx->gc_scope = XCreateGC(display,xctx->window,0L,NULL);
  /* dedicated GC for the hover (awareness) highlight; foreground + dashed line
   * style set in build_colors(). hover_type 0 = nothing currently outlined. */
  xctx->gc_hover = XCreateGC(display,xctx->window,0L,NULL);
  xctx->hover_type = 0;
  /* dedicated GCs for the selection overlay when selection_style is not classic
   * (draw_selection() in move.c); colour in build_colors(), widths in sel_style_sync() (the
   * brightbox box's in build_colors(), with the hover GC whose width it shares). */
  xctx->gc_sel = XCreateGC(display,xctx->window,0L,NULL);
  xctx->gc_selhalo = XCreateGC(display,xctx->window,0L,NULL);
  xctx->gc_selbox = XCreateGC(display,xctx->window,0L,NULL);
  /* dedicated GC for the hover fly-line overlay (doc/claude/specs/hover_flylines.md);
   * foreground + dashed line style set in build_colors() from flylines_color/width/dash. */
  xctx->gc_flyline = XCreateGC(display,xctx->window,0L,NULL);
  /* dedicated scratch GC for net highlights; foreground/width/dash are set per
   * wire at draw time from the active NetHilightStyle (see draw_hilight_wire). */
  xctx->gc_hilight = XCreateGC(display,xctx->window,0L,NULL);
  /* dedicated GC for the ASE waveform viewer's active-strip marker (issue 0151);
   * foreground set in build_colors() from graph_active_strip_color. */
  xctx->gc_graph_active = XCreateGC(display,xctx->window,0L,NULL);
}

void free_gc()
{
  int i;
  for(i=0;i<cadlayers; ++i) {
    XFreeGC(display,xctx->gc[i]);
    XFreeGC(display,xctx->gcstipple[i]);
  }
  XFreeGC(display,xctx->gc_scope);
  XFreeGC(display,xctx->gc_hover);
  XFreeGC(display,xctx->gc_sel);
  XFreeGC(display,xctx->gc_selhalo);
  XFreeGC(display,xctx->gc_selbox);
  XFreeGC(display,xctx->gc_flyline);
  XFreeGC(display,xctx->gc_hilight);
  XFreeGC(display,xctx->gc_graph_active);
}

/* Stamp the just-allocated context (global xctx) with the next Cadence-style window
 * number. Call ONLY at the three editor-context birth sites (startup main context,
 * create_new_window, create_new_tab) immediately after alloc_xschem_data(); NOT inside
 * alloc_xschem_data itself (it is shared by the schematic-compare and symbol-preview
 * scratch contexts, which must keep window_number == 0), and NOT on detach (the number
 * rides along with the moved context). See doc/claude/specs/window_numbering.md. */
static void assign_window_number(void)
{
  xctx->window_number = window_number_counter++;
}

/* Hand out the next Cadence-style window number and advance the shared counter
 * (doc/claude/specs/window_numbering.md): the allocator behind
 * `xschem allocate_window_number`, letting non-editor toplevels built in Tcl (the
 * ASE-L session window, doc/claude/specs/ase_l.md) claim numbers from the SAME
 * monotonic, never-reused sequence assign_window_number() stamps on editor
 * contexts -- so no future File>New Window can collide with them. */
int allocate_window_number(void)
{
  return window_number_counter++;
}

static void alloc_xschem_data(const char *top_path, const char *win_path)
{
  int i, j;

  xctx = my_calloc(_ALLOC_ID_, 1, sizeof(Xschem_ctx));
  fluid_gesture_make();                 /* issue 2448 */
  xctx->cur_undo_ptr = 0;
  xctx->head_undo_ptr = 0;
  xctx->tail_undo_ptr = 0;
  xctx->undo_dirname = NULL;
  xctx->infowindow_text = NULL;
  xctx->intuitive_interface = 0;

  if(!strcmp(tclgetvar("undo_type"), "disk")) {
    xctx->undo_type = 0;
    xctx->push_undo = push_undo;
    xctx->pop_undo = pop_undo;
    xctx->delete_undo = delete_undo;
    xctx->clear_undo = clear_undo;

  } else {
    xctx->undo_type = 1; /* "memory" */
    xctx->push_undo = mem_push_undo;
    xctx->pop_undo = mem_pop_undo;
    xctx->delete_undo = mem_delete_undo;
    xctx->clear_undo = mem_clear_undo;
  }
  xctx->undo_initialized = 0;
  xctx->mem_undo_initialized = 0;
  xctx->zoom=CADINITIALZOOM;
  xctx->mooz=1/CADINITIALZOOM;
  xctx->xorigin=CADINITIALX;
  xctx->yorigin=CADINITIALY;
  xctx->raw = NULL;
  xctx->extra_raw_arr = NULL;
  xctx->extra_raw_size = 0;
  xctx->extra_raw_n = 0;
  xctx->extra_idx = 0;
  xctx->extra_prev_idx = 0;
  xctx->graph_master = -1;
  xctx->graph_cursor1_x = 0;
  xctx->graph_cursor2_x = 0;
  xctx->graph_flags = 0;
  xctx->graph_txt_mooz = 0.0;     /* item 22: not frozen (save_restore_zoom) */
  xctx->graph_txt_mooz_depth = 0;
  xctx->graph_top = 0;
  xctx->graph_bottom = 0;
  xctx->graph_left = 0;
  /* issue 0152: wave-bold click anchor. A huge sentinel means "no live press", so a
   * release that arrives without a preceding press can never read as a click. */
  xctx->graph_press_x = xctx->graph_press_y = -1e30;
  /* waveform markers (doc/claude/specs/graph_markers.md): all transient, and the
   * -1 sentinels are meaningful, so they are set explicitly rather than relying
   * on the my_calloc of xctx. */
  xctx->graph_marker_sel = -1;
  xctx->graph_marker_n_sel = 0;   /* issue 0189: 0 <=> graph_marker_sel == -1 */
  xctx->graph_marker_selgraph = -1;
  xctx->graph_marker_drag = 0;
  xctx->graph_marker_dragmode = GRAPH_MARKER_MODE_NONE;
  xctx->graph_marker_dragnum = -1;
  xctx->graph_marker_draggraph = -1;
  xctx->graph_marker_moved = 0;
  xctx->graph_marker_press_x = xctx->graph_marker_press_y = -1e30;
  /* issue 0190: the axis-region drag zoom arm. GRAPH_AXIS_NONE is 0 so the
   * my_calloc already covers it -- written explicitly anyway, beside the marker
   * state it belongs with, and because -1 (draggraph) is a real sentinel. */
  xctx->graph_axis_drag = GRAPH_AXIS_NONE;
  xctx->graph_axis_draggraph = -1;
  xctx->graph_axis_press = 0.0;
  /* viewer plan item 6: the shrink preview. 0.0 IS "off", so the my_calloc
   * already covers it — written explicitly anyway, beside the marker state it
   * belongs with, so a future non-zero default cannot slip in silently. */
  xctx->graph_preview_scale = 0.0;
  xctx->graph_preview_gi = 0;
  xctx->graph_preview_wave = 0;
  /* issue 0192: the SET joins the same reset class for the same reason -- a
   * surviving arm would shrink whatever traces land at those indices in the NEW
   * document. The pair arrays need no clearing: graph_preview_n bounds them. */
  xctx->graph_preview_n = 0;
  /* trace highlights (doc/claude/specs/wave_trace_hilight.md §4.2). 0 IS "no
   * trace highlighted" and the my_calloc already covers it -- written
   * explicitly anyway, beside the marker/preview state it belongs with, so a
   * future non-zero default cannot slip in silently. The three pair arrays and
   * the envelope cache need no clearing: wave_hilight_n bounds the first, and
   * every cache slot's `valid` starts 0 with a NULL `pt`. */
  xctx->wave_hilight_n = 0;
  xctx->graph_lastsel = -1;
  xctx->graph_struct.hilight_wave = -1; /* index of wave */
  xctx->wires = 0;
  xctx->wire_id_counter = 0; /* first stamped wire id will be 1 */
  xctx->inst_id_counter = 0; /* first stamped instance id will be 1 */
  xctx->gfx_id_counter = 0;  /* first stamped graphical-object id will be 1 */
  xctx->text_id_counter = 0; /* first stamped text id will be 1 */
  xctx->instances = 0;
  xctx->symbols = 0;
  xctx->sym_txt = 1;
  xctx->texts = 0;
  xctx->schprop = NULL;     /* SPICE */
  xctx->schtedaxprop=NULL;  /* tEDAx */
  xctx->schvhdlprop=NULL;   /* vhdl property string */
  xctx->schsymbolprop=NULL; /* symbol property string */
  xctx->schverilogprop=NULL;/* verilog */
  xctx->version_string = NULL;
  xctx->header_text = NULL;
  xctx->rectcolor= 4;  /* this is the current layer when xschem started. */
  /* copied from the TCL ev_precision var in draw() and draw_graph() (draw.c) and in
   * kklex() (eval_expr.y -- unconditional, once per lexer token, and the writer
   * issue 1606's reproducer goes through). Those are ALL the writers; each one
   * passes the value through clamp_prec_g(.., DTOA_ENG_BUFSIZE) first. */
  xctx->ev_precision= 4;
  xctx->currsch = 0;
  xctx->constr_mv = 0; /* constrained move (vertical (2) / horizontal (1) ) */
  xctx->ui_state = 0;
  xctx->ui_state2 = 0;
  xctx->lw = 0.0;
  xctx->min_lw = 0;
  xctx->need_reb_sel_arr = 1;
  xctx->lastsel = 0;
  xctx->maxsel = 0;
  xctx->prep_net_structs = 0;
  xctx->netlist_prep_running = 0;
  xctx->prep_hi_structs = 0;
  xctx->simdata = NULL;
  xctx->simdata_ninst = 0;
  xctx->prep_hash_inst = 0;
  xctx->prep_hash_object = 0;
  xctx->prep_hash_wires = 0;
  xctx->modified = 0;
  xctx->semaphore = 0;
  xctx->walk_hold = 0;
  xctx->paste_from = 0;
  xctx->current_name[0] = '\0';
  xctx->sch_to_compare[0] = '\0';
  xctx->tok_size = 0;
  xctx->netlist_name[0] = '\0';
  xctx->plotfile[0] = '\0';
  xctx->netlist_unconn_cnt = 0; /* unique count of unconnected pins while netlisting */
  xctx->current_dirname[0] = '\0';
  for(i = 0; i < NBOXES; ++i) {
    for(j = 0; j < NBOXES; ++j) {
      xctx->instpin_spatial_table[i][j] = NULL;
      xctx->wire_spatial_table[i][j] = NULL;
      xctx->inst_spatial_table[i][j] = NULL;
      xctx->object_spatial_table[i][j] = NULL;
    }
  }
  xctx->n_hash_objects = 0;
  xctx->node_table = my_calloc(_ALLOC_ID_,  HASHSIZE, sizeof(Node_hashentry *));
  xctx->inst_name_table.table = NULL;
  xctx->inst_name_table.size = 0;
  xctx->floater_inst_table.table = NULL;
  xctx->floater_inst_table.size = 0;
  xctx->hilight_table = my_calloc(_ALLOC_ID_,  HASHSIZE, sizeof(Hilight_hashentry *));

  xctx->window = xctx->save_pixmap = 0;
  xctx->xrect[0].width = xctx->xrect[0].height = xctx->xrect[0].x = xctx->xrect[0].y = 0;
#if HAS_CAIRO==1
  xctx->cairo_ctx = xctx->cairo_save_ctx = NULL;
  xctx->cairo_sfc = xctx->cairo_save_sfc = NULL;
  xctx->cairo_font = NULL;
#endif
  xctx->gctiled = 0;
  /* get_unnamed_node() */
  xctx->new_node = 0;
  xctx->node_mult = NULL;
  xctx->node_mult_size = 0;
  /* move.c */
  xctx->rx1 = xctx->rx2 = xctx->ry1 = xctx->ry2 = 0.0;
  xctx->move_rot = 0;
  xctx->move_flip = 0;
  xctx->manhattan_lines = 0;
  xctx->kissing = 0;
  xctx->kiss_id_before = xctx->kiss_id_after = 0;
  xctx->connect_by_kissing = 0;
  xctx->x1 = xctx->y1 = xctx->x2 = xctx->y2 = xctx->deltax = xctx->deltay = 0.0;
  xctx->movelastsel = 0;
  xctx->rotatelocal=0;
  /* new_wire */
  xctx->nl_x1 = xctx->nl_y1 = xctx->nl_x2 = xctx->nl_y2 = 0.0;
  xctx->nl_xx1 = xctx->nl_yy1 = xctx->nl_xx2 = xctx->nl_yy2 = 0.0;
  /* new_arc */
  xctx->nl_x = xctx->nl_y = xctx->nl_r = xctx->nl_a = xctx->nl_b = xctx->nl_x3 = xctx->nl_y3 = 0.0;
  xctx->nl_state = 0;
  xctx->nl_sweep_angle = 0.0;
  /* new_polygon */
  xctx->nl_polyx = xctx->nl_polyy = NULL;
  xctx->nl_points = xctx->nl_maxpoints = 0;
  /* select_rect */
  xctx->nl_xr = xctx->nl_yr = xctx->nl_xr2 = xctx->nl_yr2 = 0.0;
  xctx->nl_sel = xctx->nl_sem = xctx->nl_dir = xctx->nl_probe = 0;

  xctx->hilight_time = 0; /* timestamp for sims */
  xctx->shape_point_selected = 0;
  xctx->drag_elements = 0;
  xctx->drag_given_up = 0;
  xctx->drag_let_go_elsewhere = 0;
  xctx->hilight_nets = 0;
  xctx->hilight_color = 0;
  for(i=0;i<CADMAXHIER; ++i) {
    xctx->sch[i] = NULL;
    xctx->sch_path[i]=NULL;
    xctx->sch_path_hash[i]=0;
    xctx->hier_attr[i].prop_ptr = NULL;
    xctx->hier_attr[i].templ = NULL;
    xctx->hier_attr[i].sym_extra = NULL;
    xctx->hier_attr[i].symname = NULL;
    xctx->hier_attr[i].fd = NULL;
    xctx->portmap[i].table = NULL;
    xctx->portmap[i].size = 0;
  }
  my_strdup(_ALLOC_ID_, &xctx->sch_path[0],".");

  xctx->sch_inst_number[0] = 1;
  xctx->maxt=CADMAXTEXT;
  xctx->maxw=CADMAXWIRES;
  xctx->maxi=ELEMINST;
  xctx->maxs=ELEMDEF;
  xctx->text=my_calloc(_ALLOC_ID_, xctx->maxt,sizeof(xText));
  xctx->wire=my_calloc(_ALLOC_ID_, xctx->maxw,sizeof(xWire));
  xctx->inst=my_calloc(_ALLOC_ID_, xctx->maxi , sizeof(xInstance) );
  xctx->sym=my_calloc(_ALLOC_ID_, xctx->maxs , sizeof(xSymbol) );
  xctx->maxr=my_calloc(_ALLOC_ID_, cadlayers, sizeof(int));
  xctx->maxa=my_calloc(_ALLOC_ID_, cadlayers, sizeof(int));
  xctx->maxp=my_calloc(_ALLOC_ID_, cadlayers, sizeof(int));
  xctx->maxl=my_calloc(_ALLOC_ID_, cadlayers, sizeof(int));
  for(i=0;i<cadlayers; ++i)
  {
    xctx->maxr[i]=CADMAXOBJECTS;
    xctx->maxp[i]=CADMAXOBJECTS;
    xctx->maxl[i]=CADMAXOBJECTS;
    xctx->maxa[i]=CADMAXOBJECTS;
  }
  xctx->rect=my_calloc(_ALLOC_ID_, cadlayers, sizeof(xRect *));
  xctx->line=my_calloc(_ALLOC_ID_, cadlayers, sizeof(xLine *));
  xctx->poly=my_calloc(_ALLOC_ID_, cadlayers, sizeof(xPoly *));
  xctx->arc=my_calloc(_ALLOC_ID_, cadlayers, sizeof(xArc *));
  for(i=0;i<cadlayers; ++i)
  {
    xctx->rect[i]=my_calloc(_ALLOC_ID_, xctx->maxr[i],sizeof(xRect));
    xctx->arc[i]=my_calloc(_ALLOC_ID_, xctx->maxa[i],sizeof(xArc));
    xctx->poly[i]=my_calloc(_ALLOC_ID_, xctx->maxp[i],sizeof(xPoly));
    xctx->line[i]=my_calloc(_ALLOC_ID_, xctx->maxl[i],sizeof(xLine));
  }
  xctx->rects=my_calloc(_ALLOC_ID_, cadlayers, sizeof(int));
  xctx->polygons=my_calloc(_ALLOC_ID_, cadlayers, sizeof(int));
  xctx->arcs=my_calloc(_ALLOC_ID_, cadlayers, sizeof(int));
  xctx->lines=my_calloc(_ALLOC_ID_, cadlayers, sizeof(int));
  xctx->maxsel=MAXGROUP;
  xctx->sel_array=my_calloc(_ALLOC_ID_, xctx->maxsel, sizeof(Selected));
  xctx->first_sel.n = -1;
  xctx->first_sel.type = 0;
  xctx->first_sel.col = 0;
  xctx->biggridpoint=(XSegment*)my_calloc(_ALLOC_ID_, CADMAXGRIDPOINTS,sizeof(XSegment));
  xctx->gridpoint=(XPoint*)my_calloc(_ALLOC_ID_, CADMAXGRIDPOINTS,sizeof(XPoint));
  xctx->enable_drill = 0;
  xctx->prev_set_modify = -1;
  xctx->prev_crossx = xctx->prev_crossy = 0.0;
  xctx->prev_m_crossx = xctx->prev_m_crossy = 0.0;
  xctx->prev_rubberx = xctx->prev_rubbery = 0.0;
  xctx->prev_gridx = xctx->prev_gridy = 0.0;
  xctx->prev_snapx = xctx->prev_snapy = 0.0;
  xctx->closest_pin_found = 0;
  xctx->mouse_inside = 0;
  xctx->pending_fullzoom = 0;
  xctx->step_fullzoom = 0;
  my_strncpy(xctx->hiersep, ".", S(xctx->hiersep));
  xctx->no_undo = 0;
  xctx->draw_single_layer = -1;
  xctx->draw_dots = 1;
  xctx->only_probes = 0;
  xctx->menu_removed = 0; /* fullscreen previous setting */
  xctx->save_lw = 0.0;  /* used to save linewidth when selecting 'only_probes' view */
  xctx->already_selected = 0;
  xctx->onetime = 0; /* callback() static var */
  xctx->mouse_moved = 0; /* set to 0 on button1 press, set o 1 on mouse move */
  xctx->max_globals = 0;
  xctx->size_globals = 0;
  xctx->globals = NULL;
  xctx->global_type = NULL;
  xctx->save_netlist_type = 0;
  xctx->some_nets_added = 0;
  xctx->loaded_symbol = 0;
  xctx->no_draw = 0;
  xctx->bbox_set = 0; /* bbox */
  xctx->old_prop = NULL;
  xctx->edit_sym_i = -1;
  xctx->netlist_commands = 0;
  xctx->draw_pixmap = 1;
  xctx->gc=my_calloc(_ALLOC_ID_, cadlayers, sizeof(GC));
  xctx->gcstipple=my_calloc(_ALLOC_ID_, cadlayers, sizeof(GC));
  xctx->color_array=my_calloc(_ALLOC_ID_, cadlayers, sizeof(char*));
  xctx->enable_layer=my_calloc(_ALLOC_ID_, cadlayers, sizeof(int));
  xctx->crosshair_layer = TEXTLAYER;
  xctx->n_active_layers = 0;
  xctx->active_layer=my_calloc(_ALLOC_ID_, cadlayers, sizeof(int));
  xctx->hide_symbols = 0;
  xctx->netlist_type = CAD_SPICE_NETLIST;
  xctx->format = NULL; /* format string for netlist, (copied from custom_format) otherwise use
                        * "format", "verilog_format", "vhdl_format", "tedax_format" */
  /* user specified format string to use for spice netlist (xschem set format command) */
  xctx->custom_format = NULL;
  xctx->top_path = NULL;
  xctx->current_win_path = NULL;
  my_strdup2(_ALLOC_ID_, &xctx->top_path, top_path);
  my_strdup2(_ALLOC_ID_, &xctx->current_win_path, win_path);
  xctx->fill_type=my_calloc(_ALLOC_ID_, cadlayers, sizeof(int));
  xctx->case_insensitive = 0;
  xctx->show_hidden_texts = 0;
  xctx->annot_show = 0; /* S7: annotation classes off by default (decision D2) */
  /* 0688: the ROOT sheet the mask above was armed for. NULL == never armed
   * through `xschem set annot_show`, which is also what an xschemrc-set mask
   * looks like -- and it must stay that way, or the first real load would clear
   * it (decision D2). Written only by annot_show_set(), freed with the ctx. */
  xctx->annot_root = NULL;
  /* 0615: the layer CONTENT-classified node voltages paint in. 9 is #ffffff on the
   * default dark palette -- the user's ratified choice. Per-context, exactly like
   * annot_show, and mirrored in Tcl (src/xschem.tcl set_ne + tctx::global_list). */
  xctx->annot_voltage_layer = 9;
  xctx->x_strcmp = strcmp;
  xctx->fill_pattern = 1;
  xctx->draw_window = 0;
  xctx->change_lw = 1;
  xctx->do_copy_area = 1;
  xctx->time_last_modify = 0;
}

static void delete_schematic_data(int delete_pixmap)
{
  dbg(1, "delete_schematic_data()\n");
  unselect_all(1);
  /* clear static data in get_tok_value() must be done after unselect_all(1)
   * as this functions re-uses get_tok_value() */
  parse_cmd_string(NULL, NULL); /* clear static data in function */
  get_tok_value(NULL, NULL, 0); /* clear static data in function */
  /* delete inst and wire node fields, delete inst_pin spatial hash, and node hash table */
  delete_netlist_structs();
  clear_all_hilights();      /* data structs for hilighting nets/instances */
  get_unnamed_node(0, 0, 0); /* net### enumerator used for netlisting */
  clear_drawing();
  if(delete_pixmap) {
    resetwin(0, 1, 1, 0, 0);  /* delete preview pixmap, delete cairo surfaces */
    if(has_x) free_gc();
  }
  /* delete instances, wires, lines, rects, arcs, polys, texts, hash_inst, hash_wire,
   * inst & wire .node fields, instance name hash */
  remove_symbols();
  str_replace(NULL, NULL, NULL, 0, -1);
  escape_chars(NULL, "");
  sanitize(NULL);
  is_generator(NULL);
  extra_rawfile(3, NULL, NULL, -1.0, -1.0);
  /* free_rawfile(&xctx->raw, 0); */
  statusmsg("", 1); /* clear allocated string */
  record_global_node(2, NULL, NULL); /* delete global node array */
  free_xschem_data(); /* delete the xctx struct */
}

/* issue 0073 deep-gap net-highlight relay (see doc/claude/code_analysis/
 * net_highlight_linked_windows_agent_guide.md and net_hilight_relay_reconcile() in hilight.c):
 * allocate a WINDOWLESS scratch context for transiently loading an intermediate schematic, so a
 * highlight can be translated across a hierarchy gap of more than one level whose intermediate
 * netlist is loaded in no window. alloc_xschem_data()/delete_schematic_data() are file-static; these
 * thin wrappers expose the same scratch lifecycle compare_schematics() uses (alloc + ... +
 * delete_schematic_data(0), which does NOT touch a gc/pixmap). The caller saves the previous xctx and
 * forces has_x=0 around the scratch so no GC/pixmap code path is taken, then restores both. */
Xschem_ctx *alloc_scratch_xschem_ctx(void)
{
  xctx = NULL;
  alloc_xschem_data("", ".drw");   /* window==save_pixmap==0; no gc created */
  return xctx;
}

void free_scratch_xschem_ctx(void)
{
  delete_schematic_data(0);        /* frees the scratch xctx; delete_pixmap=0 => no resetwin/free_gc */
}

/* issue 2343: THE FILE TO COMPARE WITH CANNOT BE OPENED: THE COMPARE IS GIVEN UP, WITH ONE SENTENCE.
 * With no file chosen (the chooser cancelled, or the menu's tick with nothing set) a sheet is
 * compared with its own file, and a sheet that was never saved has none. The load in
 * compare_schematics() then raised its box `Unable to open file` INSIDE that function, in the
 * scratch context made there, with `compare_sch` still on: every redraw compared again and the
 * box came back without end; a tab closed while it stood (the frame's close button, `No` at its
 * question) ended xschem by a fault, because the function came back into a window that was gone.
 * Now that load raises no box, and it is the test for every kind of name (a file, a
 * generator's name, a name of the web). Where it reads nothing the scratch context is freed,
 * the window's own is put back with its netlist format, the compare is switched off
 * (`compare_sch` 0), no file stays set, one sentence is said (whole in the Command window,
 * short in the status line) and the answer is -1: nothing is drawn or selected, and the sheet
 * in the window stays the one it was. Every call that gives up says the sentence: the menu's
 * entry switches the compare on only where the answer is not -1 (xschem.tcl), so one press
 * comes here once.
 * Suite tests/headless/test_compare_with_no_file_gives_up_2343.tcl. */
int compare_schematics(const char *f)
{
  Int_hashtable table1 = {NULL, 0},  table2 = {NULL, 0};
  Int_hashentry *found;
  char *s = NULL;
  int i;
  size_t l;
  int ret=0; /* ret==0 means no differences found */
  Xschem_ctx *save_xctx;

  int_hash_init(&table1, HASHSIZE);
  int_hash_init(&table2, HASHSIZE);

  dbg(1, "compare_schematics(): xctx->sch_to_compare=%s\n", xctx->sch_to_compare);
  /* set filename of schematic to compare */
  if(f == NULL) {
    tcleval("load_file_dialog {Schematic to compare with} *.\\{sch,sym,tcl\\} INITIALLOADDIR");
    if(tclresult()[0]) my_strncpy(xctx->sch_to_compare, tclresult(), S(xctx->sch_to_compare));
    else my_strncpy(xctx->sch_to_compare, "", S(xctx->sch_to_compare));
  } else if(f[0] != '\0') {
    my_strncpy(xctx->sch_to_compare, f, S(xctx->sch_to_compare));
  }
  if(!xctx->sch_to_compare[0]) {
     my_strncpy(xctx->sch_to_compare, xctx->sch[xctx->currsch], S(xctx->sch_to_compare));
     dbg(0, "Compare current schematic with saved version of itself!\n");
  }

  /* HASH SCHEMATIC 1 */
  for(i = 0; i < xctx->instances; ++i) {
    l =  1024 + strlen(xctx->inst[i].prop_ptr ? xctx->inst[i].prop_ptr : "");
    my_realloc(_ALLOC_ID_, &s, l);
    my_snprintf(s, l, "C %s %g %g %d %d %s",  tcl_hook2(xctx->inst[i].name),
        xctx->inst[i].x0, xctx->inst[i].y0, xctx->inst[i].rot, xctx->inst[i].flip,
        xctx->inst[i].prop_ptr ?  xctx->inst[i].prop_ptr : "");
    int_hash_lookup(&table1, s, i, XINSERT_NOREPLACE);
  }
  for(i=0;i<xctx->wires; ++i)
  {
    l =1024 + strlen(xctx->wire[i].prop_ptr ? xctx->wire[i].prop_ptr : "");
    my_realloc(_ALLOC_ID_, &s, l);
    my_snprintf(s, l, "N %g %g %g %g", xctx->wire[i].x1,  xctx->wire[i].y1,
        xctx->wire[i].x2, xctx->wire[i].y2);
    int_hash_lookup(&table1, s, i, XINSERT_NOREPLACE);
  }


  /* save old xctx and create new xctx for compare schematic */
  save_xctx = xctx;
  xctx = NULL;
  alloc_xschem_data("", ".drw");
  xctx->netlist_type = CAD_SPICE_NETLIST;
  tclsetvar("netlist_type","spice");
  init_pixdata(); /* populate xctx->fill_type array that is used in create_gc() to set fill styles */
  /* draw in same window */
  xctx->window = save_xctx->window;
  /* copy filename from saved schematic ctx */
  my_strncpy(xctx->sch_to_compare, save_xctx->sch_to_compare, S(xctx->sch_to_compare));
  set_snap(0); /* set default value specified in xschemrc as 'snap' else CADSNAP */
  set_grid(0); /* set default value specified in xschemrc as 'grid' else CADGRID */
  create_gc();
  enable_layers();
  build_colors(0.0, 0.0);

  /* copy graphic context data from schematic 1 */
  xctx->areax1 = save_xctx->areax1;
  xctx->areax2 = save_xctx->areax2;
  xctx->areay1 = save_xctx->areay1;
  xctx->areay2 = save_xctx->areay2;
  xctx->areaw = save_xctx->areaw;
  xctx->areah = save_xctx->areah;
  xctx->xrect[0].x = save_xctx->xrect[0].x;
  xctx->xrect[0].y = save_xctx->xrect[0].y;
  xctx->xrect[0].width = save_xctx->xrect[0].width;
  xctx->xrect[0].height = save_xctx->xrect[0].height;
  xctx->save_pixmap = save_xctx->save_pixmap;
  xctx->gctiled = save_xctx->gctiled;
#if HAS_CAIRO==1
  xctx->cairo_ctx = save_xctx->cairo_ctx;
  xctx->cairo_save_ctx = save_xctx->cairo_save_ctx;
#endif

  /* set identical viewport */
  xctx->zoom = save_xctx->zoom;
  xctx->mooz = save_xctx->mooz;
  xctx->xorigin = save_xctx->xorigin;
  xctx->yorigin = save_xctx->yorigin;
  /* Load schematic 2 for comparing: third param 0, do not alter window title; last param 0,
   * no box (issue 2343) */
  if(!load_schematic(1, xctx->sch_to_compare, 0, 0)) { /* issue 2343: given up, see above */
    delete_schematic_data(0); /* do not delete save_pixmap */
    xctx = save_xctx;
    set_tcl_netlist_type();
    tclsetvar("compare_sch", "0");
    tclsetvar("compare_gave_up_file", xctx->sch_to_compare);
    tcleval("catch {ciw_echo \"Compare schematics: nothing is compared, because the file "
            "$::compare_gave_up_file cannot be opened. Choose a file that is there (Highlight > "
            "Set schematic to compare and compare with), or save this sheet first to compare it "
            "with its saved file.\" error}; "
            "catch {xschem::field_say {Choose a file that is there, or save this sheet first: "
            "nothing is compared (Compare schematics)}}");
    xctx->sch_to_compare[0] = '\0';
    int_hash_free(&table1);
    int_hash_free(&table2);
    my_free(_ALLOC_ID_, &s);
    return -1;
  }

  /* HASH SCHEMATIC 2 , CHECK SCHEMATIC 2 WITH SCHEMATIC 1 */
  for(i = 0; i < xctx->instances; ++i) {
    l =  1024 + strlen(xctx->inst[i].prop_ptr ? xctx->inst[i].prop_ptr : "");
    my_realloc(_ALLOC_ID_, &s, l);
    my_snprintf(s, l, "C %s %g %g %d %d %s",  tcl_hook2(xctx->inst[i].name),
        xctx->inst[i].x0, xctx->inst[i].y0, xctx->inst[i].rot, xctx->inst[i].flip,
        xctx->inst[i].prop_ptr ?  xctx->inst[i].prop_ptr : "");
    int_hash_lookup(&table2, s, i, XINSERT_NOREPLACE);
    found = int_hash_lookup(&table1, s, i, XLOOKUP);
    if(!found) {
      dbg(1, "schematic 2 instance %d: %s mismatch or not found in schematic 1\n", i,
         xctx->inst[i].instname ? xctx->inst[i].instname : "");
      xctx->inst[i].sel = SELECTED;
      set_first_sel(ELEMENT, i, 0);
      xctx->need_reb_sel_arr=1;
      ret = 1;
    }
  }
  for(i=0;i<xctx->wires; ++i)
  {
    l =1024 + strlen(xctx->wire[i].prop_ptr ? xctx->wire[i].prop_ptr : "");
    my_realloc(_ALLOC_ID_, &s, l);
    my_snprintf(s, l, "N %g %g %g %g", xctx->wire[i].x1,  xctx->wire[i].y1,
        xctx->wire[i].x2, xctx->wire[i].y2);
    int_hash_lookup(&table2, s, i, XINSERT_NOREPLACE);
    found = int_hash_lookup(&table1, s, i, XLOOKUP);
    if(!found) {
      dbg(1, "schematic 2 net %d: %s mismatch or not found in schematic 1\n", i,
         xctx->wire[i].prop_ptr ? xctx->wire[i].prop_ptr : "");
      xctx->wire[i].sel = SELECTED;
      set_first_sel(WIRE, i, 0);
      xctx->need_reb_sel_arr=1;
      ret = 1;
    }
  }
  /* draw mismatches in red */
  if(ret) {
    rebuild_selected_array();
    draw_selection(xctx->gc[PINLAYER], 0);
  }
  unselect_all(0);

  /* delete compare schematic data */
  delete_schematic_data(0); /* do not delete save_pixmap */

  /* restore schematic 1 */
  xctx = save_xctx;
  set_tcl_netlist_type(); /* issue 2343: the scratch context set the Tcl word to spice */

  /* CHECK SCHEMATIC 1 WITH SCHEMATIC 2*/
  for(i = 0; i < xctx->instances; ++i) {
    l = 1024 + strlen(xctx->inst[i].prop_ptr ? xctx->inst[i].prop_ptr : "");
    my_realloc(_ALLOC_ID_,&s, l);
    my_snprintf(s, l, "C %s %g %g %d %d %s",  tcl_hook2(xctx->inst[i].name),
        xctx->inst[i].x0, xctx->inst[i].y0, xctx->inst[i].rot, xctx->inst[i].flip,
        xctx->inst[i].prop_ptr ?  xctx->inst[i].prop_ptr : "");
    found = int_hash_lookup(&table2, s, i, XLOOKUP);
    if(!found) {
      xctx->inst[i].sel = SELECTED;
      set_first_sel(ELEMENT, i, 0);
      xctx->need_reb_sel_arr=1;
      ret = 1;
    }
  }
  for(i=0;i<xctx->wires; ++i)
  {
    l = 1024 + strlen(xctx->wire[i].prop_ptr ? xctx->wire[i].prop_ptr : "");
    my_realloc(_ALLOC_ID_, &s, l);
    my_snprintf(s, l, "N %g %g %g %g", xctx->wire[i].x1,  xctx->wire[i].y1,
        xctx->wire[i].x2, xctx->wire[i].y2);
    found = int_hash_lookup(&table2, s, i, XLOOKUP);
    if(!found) {
      xctx->wire[i].sel = SELECTED;
      xctx->need_reb_sel_arr=1;
      ret = 1;
    }
  }
  int_hash_free(&table1);
  int_hash_free(&table2);
  rebuild_selected_array();
  draw_selection(xctx->gc[SELLAYER], 0);
  my_free(_ALLOC_ID_, &s);
  return ret;
}


static void xwin_exit(void)
{
 int i;
 int depth;

 if(!init_done) {
   dbg(0, "xwin_exit() double call, doing nothing...\n");
   return;
 }

 /* issue 1964: a point of a campaign whose simulator still runs is ended with xschem, and
  * its log and the campaign's index say `stopped` (ase::campaign_end_at_exit, ase.tcl).
  * First, while every window and the interpreter are whole. Every orderly end passes here
  * (tclexit(): Tcl's `exit`, `xschem exit ... force`, Quit). A plain run is not touched. */
 tcleval("if {[llength [info commands ::ase::campaign_end_at_exit]]} {catch {::ase::campaign_end_at_exit}}");
 /* issue 2246: the last click's `xschem select_at` waits for the next line of the session log
  * (log_action_stash_select_at(), util.c). A Quit writes its own line and that writes the
  * click first; an end with no line of its own (Tcl's `exit`) lost the click. Written here,
  * once: nothing is held after it. */
 log_action_flush_pending();
 /* issue 2303: and the line of a start that let the selection go and ended in no put-down
  * (start_let_go_note(), save.c), after the click's: the last of the log.
  * issue 2328: at an end inside a scope that keeps lines out (a replay run by a script whose
  * file ends xschem) the click's line is written (log_action_flush_pending(), util.c), so the
  * line of the start that let that selection go is written too, with the depth put aside for
  * this one write: the click's line alone would leave the log with a selection the session
  * did not end with, and a Delete after it, when the log is given again, took the device. */
 depth = actionlog_suppress;
 actionlog_suppress = 0;
 if(start_let_go_at_end()) start_let_go_write();
 actionlog_suppress = depth;
 exit_kill_set(""); /* nothing is left for a signal that arrives while xschem ends */
 if(has_x) tcleval("store_geom . [xschem get current_name]");

 if(xctx->infowindow_text) my_free(_ALLOC_ID_, &xctx->infowindow_text);
 if(has_x) new_schematic("destroy_all", "1", NULL, 1);
 drawbezier(xctx->window, xctx->gc[0], 0, NULL, NULL, 0, 0);
 delete_schematic_data(1);
 if(has_x) {
   Tk_DestroyWindow(mainwindow);
   #ifdef __unix__
   if(cad_icon_pixmap) {
     XFreePixmap(display, cad_icon_pixmap);
     XFreePixmap(display, cad_icon_mask);
   }
   #else
   if (cad_icon_pixmap) Tk_FreePixmap(display, cad_icon_pixmap);
   #endif
   #ifdef __unix__
   for(i = 0; i < cadlayers; ++i) XFreePixmap(display,pixmap[i]);
   #else
   for(i = 0; i < cadlayers; ++i) Tk_FreePixmap(display, pixmap[i]);
   #endif
   my_free(_ALLOC_ID_, &pixmap);
 }
 dbg(1, "xwin_exit(): clearing drawing data structures\n");

 /* global context - graphic preferences/settings */
 for(i=0;i<cadlayers; ++i) {
   my_free(_ALLOC_ID_, &pixdata[i]);
 }
 my_free(_ALLOC_ID_, &pixdata);
 op_values_exit(); /* issue 1962 */
 my_free(_ALLOC_ID_, &cli_opt_tcl_command);
 my_free(_ALLOC_ID_, &cli_opt_preinit_command);
 my_free(_ALLOC_ID_, &cli_opt_tcl_post_command);
 clear_expandlabel_data();
 get_sym_template(NULL, NULL); /* clear static data in function */
 list_tokens(NULL, 0); /* clear static data in function */
 translate(-1, NULL); /* clear static data in function */
 sym_text_vstack(-1, NULL, NULL); /* clear static data in function */
 overbar_shown(NULL); /* clear static data in function */
 translate2(NULL, 0, NULL); /* clear static data in function */
 translate3(NULL, 0, NULL, NULL, NULL, NULL); /* clear static data in function */
 subst_token(NULL, NULL, NULL); /* clear static data in function */
 find_nth(NULL, "", "", 0, 0); /* clear static data in function */
 trim_chars(NULL, ""); /* clear static data in function */
 tcl_hook2(NULL); /* clear static data in function */
 save_ascii_string(NULL, NULL, 0); /* clear static data in function */
 eval_expr_clear_table(); /* clear expression parser data */
 dbg(1, "xwin_exit(): removing font\n");
 for(i=0;i<127; ++i) my_free(_ALLOC_ID_, &character[i]);
 dbg(1, "xwin_exit(): closed display\n");
 my_strncpy(cli_opt_filename, "", S(cli_opt_filename));
 my_free(_ALLOC_ID_, &xschem_executable);
 dbg(1, "xwin_exit(): deleted undo buffer\n");
 /* delete cmdline stuff */
 for(i = 0 ; i < cli_opt_argc; ++i) {
   my_free(_ALLOC_ID_, &cli_opt_argv[i]);
 }
 my_free(_ALLOC_ID_, &cli_opt_argv);
 if(xschem_web_dirname[0]) tclvareval("file delete -force ", xschem_web_dirname, NULL);
 if(errfp!=stderr) fclose(errfp);
 errfp=stderr;
 dbg(1, "xwin_exit(): closing tcp servers\n");
 tcleval("if {[info exists xschem_server_getdata(server)]} { close $xschem_server_getdata(server) }");
 tcleval("if {[info exists bespice_server_getdata(server)]} { close $bespice_server_getdata(server) }");
 if(!cli_opt_detach) printf("\n");
 init_done=0; /* 20150409 to avoid multiple calls */
}


/*
 *  color structures in xschem:
 *  - char *xctx->color_array[]:
 *      array of color character  names ("#xxxxxx" hex) indexed by xschem layer number.
 *      these are set from tcl 'color' list variable in init_color_array()
 *  - unsigned int xctx->color_index[]:
 *      array of integers, pixel values, color lookup table, indexed by xschem layer num.
 *      this array is initialized in build_colors() by calling find_best_color()
 *      indexes are returned from XAllocNamedColor()
 *      these are used in XSetForeground and XSetBackground calls:
 *        XSetForeground(display, gc, xctx->color_index[i])
 *  - XColor xctx->xcolor_array[]:
 *      array of 256 XColor structures:
 *      typedef struct {
 *        unsigned long pixel; //  pixel value
 *        unsigned short red, green, blue; // rgb values
 *        char flags; // DoRed, DoGreen, DoBlue 	
 *        char pad;
 *      } XColor;
 *      This array is used temporarily in find_best_color() to store all
 *      allocated colors in case of pseudocolor visuals to find best substitute when
 *      XAllocNamedColor fails to find the requested "color_array[i]".
 *      When all xctx->color_index[] are populated with pixel values xctx->xcolor_array[]
 *      is reset with the xschem layer colors in build_colors() using XLookupColor():
 *        for(i=0;i<cadlayers; ++i) {
 *          XLookupColor(display, colormap, xctx->color_array[i], &xcolor_exact, &xcolor);
 *          xctx->xcolor_array[i] = xcolor;
 *        }
 *
 *
 *
 */
/* A selection-look number: 1 and *v if s is a finite number, surrounding blanks allowed; 0 for
 * anything else (unset, empty, `abc`, `16px`, `nan`, `inf`, `1e400`, `12 13`). atof()/atoi() read
 * a non-numeric word as 0 (doc/claude/selection_look_batch/receipts/M1-verify.md, F2, and
 * C-fences.md, F-C2). v - v == 0.0 is false for a NaN and for an infinity. */
static int sel_num(const char *s, double *v)
{
  char *end = NULL;
  double d;
  if(!s || !s[0]) return 0;
  d = strtod(s, &end);
  if(!end || end == s) return 0; /* nothing was read */
  while(*end && isspace((unsigned char)*end)) ++end; /* only blanks may follow it */
  if(*end || d - d != 0.0) return 0;
  *v = d;
  return 1;
}

/* Resolve the selection-overlay settings into xctx (selection_style, selection_halo_width,
 * selection_text_style, selection_text_own_px) and size the two selection GCs from the current
 * line width. Called by build_colors() (startup, a
 * theme switch, the View menu), by change_linewidth() (zoom moves the base width) and at the top
 * of draw(), so `set selection_style ...` takes effect on the next redraw. The style is CACHED
 * between redraws on purpose: an erase must use the style its draw used, and both happen between
 * two draw() calls. An unset, empty or unknown style word is the branch default (brightbox, user
 * ruling 2026-11-15). */
void sel_style_sync(void)
{
  const char *s, *hw, *ts, *op;
  int w, lw;
  double v;
  if(!xctx) return;
  s = tclgetvar("selection_style");
  hw = tclgetvar("selection_halo_width");
  ts = tclgetvar("selection_text_style");
  op = tclgetvar("selection_text_own_px");
  /* compare_schematics paints its mismatches through draw_selection() with its own GC, so a
   * compare view keeps the classic overlay whatever the style */
  if(s && !strcmp(s, "classic")) xctx->sel_style = SEL_STYLE_CLASSIC;
  else if(tclgetboolvar("compare_sch")) xctx->sel_style = SEL_STYLE_CLASSIC;
  else if(s && !strcmp(s, "bright")) xctx->sel_style = SEL_STYLE_BRIGHT;
  else if(s && !strcmp(s, "halo")) xctx->sel_style = SEL_STYLE_HALO;
  else xctx->sel_style = SEL_STYLE_BRIGHTBOX;
  /* `own` and `colour` (or `color`) in every styled look; `auto`, the default, and any other word:
   * own in halo, colour in bright and brightbox (user ruling 2026-11-15,
   * doc/claude/selection_look_batch/PLAN.md) */
  if(ts && !strcmp(ts, "own")) xctx->sel_text_style = SEL_TEXT_OWN;
  else if(ts && (!strcmp(ts, "colour") || !strcmp(ts, "color"))) xctx->sel_text_style = SEL_TEXT_COLOUR;
  else xctx->sel_text_style = (xctx->sel_style == SEL_STYLE_HALO) ? SEL_TEXT_OWN : SEL_TEXT_COLOUR;
  /* selection_text_own_px: a number (sel_num()), else the default; a non-numeric word read as 0
   * would be the band on every text, the heaviest look, the one the cut-off exists to prevent */
  if(!sel_num(op, &v)) v = SEL_TEXT_OWN_PX;
  xctx->sel_text_own_px = v < 0.0 ? 0.0 : v;
  if(xctx->sel_style == SEL_STYLE_CLASSIC) xctx->sel_pend_n = 0;
  /* selection_halo_width: a number (sel_num()), else 3, the Tcl default (set_ne in xschem.tcl);
   * clamped to 0..20 before the conversion, and a fraction truncated as atoi() did */
  if(!sel_num(hw, &v)) v = 3.0;
  if(v < 0.0) v = 0.0;
  if(v > 20.0) v = 20.0;
  w = (int)v;
  xctx->sel_halo_px = w;
  if(has_x && xctx->gc_sel && xctx->gc_selhalo) {
    lw = XLINEWIDTH(xctx->lw);
    XSetLineAttributes(display, xctx->gc_sel, lw, LineSolid, LINECAP, LINEJOIN);
    XSetLineAttributes(display, xctx->gc_selhalo, lw + 2 * w, LineSolid, LINECAP, LINEJOIN);
  }
}

/* ---- selection dim (doc/claude/specs/selection_dim.md) ----
 * While something is selected, everything else is painted in colours moved towards the
 * background, so the selection is what the eye finds. Asked for by the selection_dim setting
 * (always, while a selection exists) or by the peek button (while it is down).
 *
 * The dim colours are a second colour table per context. draw() paints the document in two
 * passes: what is not selected with the dim table swapped into the layer GCs, color_index[] and
 * xcolor_array[], then what is selected with the layers' own colours back. Net highlights and
 * pin markers follow, dim, and then the overlays (selection, scope outline, hover, crosshair) in
 * the layers' own colours. Outside draw() the GCs always hold the layers' own colours, so nothing
 * else that paints has to know. The frame goes to save_pixmap as painted, which is what the
 * overlay's erase copies back; a frame painted for one selection is therefore repainted when the
 * selection changes (sel_dim_sync()). */

/* selection_dim_percent: how far a colour moves towards the background's, 0 (not at all) to 100
 * (the background itself). A number (sel_num()), else SEL_DIM_PERCENT; clamped. */
int sel_dim_percent(void)
{
  double v;
  if(!sel_num(Tcl_GetVar(interp, "selection_dim_percent", TCL_GLOBAL_ONLY), &v)) v = SEL_DIM_PERCENT;
  if(v < 0.0) v = 0.0;
  if(v > 100.0) v = 100.0;
  return (int)(v + 0.5);
}

/* The selection_dim setting. Read with no error message left behind: sel_dim_sync() asks at the
 * end of every xschem command, the ones run before xschem.tcl has set the variable included, and
 * the command's own result is the interpreter's result by then. Unset, empty and a word that is
 * no boolean are off. */
static int sel_dim_setting(void)
{
  int b = 0;
  const char *s = Tcl_GetVar(interp, "selection_dim", TCL_GLOBAL_ONLY);
  if(!s || !s[0]) return 0;
  if(Tcl_GetBoolean(NULL, s, &b) != TCL_OK) return 0;
  return b;
}

/* What this context's next full draw paints: 0 a plain frame; 1 a dim one around the selection
 * (the setting or the peek asks for it, the amount is not zero and something is selected); 2 a
 * dim one around the net and instance highlights (the peek only, with nothing selected: a Find
 * in its default mode highlights what it finds and selects nothing, and the peek is there to
 * show what the last command picked out). The only_probes view recolours every layer by its own
 * rule and is left alone. So is a waveform viewer window: nothing there is looked for by
 * selecting it, and a strip that is selected to be moved must not lose its traces to the dim. */
int sel_dim_wanted(void)
{
  if(!has_x || !xctx) return 0;
  if(xctx->only_probes || xctx->wave_viewer) return 0;
  if(!xctx->sel_dim_hold && !sel_dim_setting()) return 0;
  if(sel_dim_percent() <= 0) return 0;
  rebuild_selected_array();
  if(xctx->lastsel > 0) return 1;
  if(xctx->sel_dim_hold && xctx->hilight_nets) return 2;
  return 0;
}

/* The selection as one number: which objects are selected, not how (a wire end counts as its
 * wire). A dim frame is painted for one selection, what is selected in its own colours and the
 * rest dim, so sel_dim_sync() repaints it when this number is no longer the one it was painted
 * for. FNV-1a over the selected array. */
unsigned int sel_dim_signature(void)
{
  unsigned int h = 2166136261u;
  int i;
  if(!xctx) return 0;
  rebuild_selected_array();
  for(i = 0; i < xctx->lastsel; ++i) {
    h = (h ^ (unsigned int)xctx->sel_array[i].type) * 16777619u;
    h = (h ^ (unsigned int)xctx->sel_array[i].n) * 16777619u;
    h = (h ^ xctx->sel_array[i].col) * 16777619u;
  }
  return (h ^ (unsigned int)xctx->lastsel) * 16777619u;
}

static unsigned int sel_dim_mix(unsigned int c, unsigned int bg, int pct)
{
  return (c * (unsigned int)(100 - pct) + bg * (unsigned int)pct + 50u) / 100u;
}

/* The dim tables for pct, from the layers' own colours: call only while those are in
 * xcolor_array[] (sel_dim_apply() does). find_best_color() uses xcolor_array[] as scratch when the
 * colormap is full, so the table is put back after the loop. */
static void sel_dim_build(int pct)
{
  int i;
  unsigned int br, bg, bb;
  XColor own[256];
  memcpy(own, xctx->xcolor_array, sizeof(own));
  br = own[BACKLAYER].red >> 8; bg = own[BACKLAYER].green >> 8; bb = own[BACKLAYER].blue >> 8;
  for(i = 0; i < cadlayers && i < 256; ++i) {
    char s[16];
    unsigned int r, g, b;
    r = sel_dim_mix(own[i].red >> 8, br, pct);
    g = sel_dim_mix(own[i].green >> 8, bg, pct);
    b = sel_dim_mix(own[i].blue >> 8, bb, pct);
    my_snprintf(s, S(s), "#%02x%02x%02x", r, g, b);
    xctx->sel_dim_index[i] = find_best_color(s);
    xctx->sel_dim_xcolor[i] = own[i];
    xctx->sel_dim_xcolor[i].pixel = xctx->sel_dim_index[i];
    xctx->sel_dim_xcolor[i].red = (unsigned short)(r * 257u);
    xctx->sel_dim_xcolor[i].green = (unsigned short)(g * 257u);
    xctx->sel_dim_xcolor[i].blue = (unsigned short)(b * 257u);
  }
  memcpy(xctx->xcolor_array, own, sizeof(own));
  xctx->sel_dim_pct = pct;
  xctx->sel_dim_built = 1;
}

/* Put the dim colours into the layer GCs and the two colour tables (on), or the layers' own back
 * (off). The background layer keeps its colour. Whoever turns it on turns it off again before it
 * returns: draw(), and the painters that join a dim frame from outside it (sel_dim_enter()).
 * The colours are the ones of the percent the FRAME was painted with (draw() sets it on a full
 * redraw), not of the percent as it reads now: a painter that repairs or adds to a frame must
 * match it, and the frame is repainted whole when the amount has changed (sel_dim_sync()). */
void sel_dim_apply(int on)
{
  int i, pct;
  if(!has_x || !xctx) return;
  on = on ? 1 : 0;
  if(on == xctx->sel_dim_applied) return;
  if(on) {
    pct = xctx->sel_dim_frame_pct;
    if(!xctx->sel_dim_built || xctx->sel_dim_pct != pct) sel_dim_build(pct);
  }
  for(i = 0; i < cadlayers && i < 256; ++i) {
    if(i == BACKLAYER) continue;
    if(on) {
      xctx->sel_undim_index[i] = xctx->color_index[i];
      xctx->sel_undim_xcolor[i] = xctx->xcolor_array[i];
      xctx->color_index[i] = xctx->sel_dim_index[i];
      xctx->xcolor_array[i] = xctx->sel_dim_xcolor[i];
    } else {
      xctx->color_index[i] = xctx->sel_undim_index[i];
      xctx->xcolor_array[i] = xctx->sel_undim_xcolor[i];
    }
    XSetForeground(display, xctx->gc[i], xctx->color_index[i]);
    XSetForeground(display, xctx->gcstipple[i], xctx->color_index[i]);
  }
  xctx->sel_dim_applied = on;
}

/* For a painter of the document that runs outside draw(): a net highlighted just now, a wire or
 * a shape just placed, a graph repainted on its own. Over a frame that was painted dim it must
 * use the dim colours, or it stands out until the next redraw. sel_dim_enter() puts them in when
 * the frame is dim and they are not in already, and says whether it did; sel_dim_leave() takes
 * that answer and puts the layers' own colours back. Inside draw() both do nothing. */
int sel_dim_enter(void)
{
  if(!has_x || !xctx || !xctx->sel_dim_drawn || xctx->sel_dim_applied) return 0;
  /* draw(), or a painter of something selected, has settled the colours itself (sel_dim_only,
   * xschem.h); an export is never dim */
  if(xctx->sel_dim_only || xctx->sel_dim_export) return 0;
  sel_dim_apply(1);
  return 1;
}

void sel_dim_leave(int entered)
{
  if(entered) sel_dim_apply(0);
}

/* r,g,b (16 bit) as painted inside a dim draw: moved towards the background by the percent the
 * tables were built for. Unchanged outside one. For the colours that are not a layer's: a net
 * highlight style with a colour of its own. */
void sel_dim_rgb16(unsigned short *r, unsigned short *g, unsigned short *b)
{
  const XColor *bk;
  int pct;
  if(!xctx || !xctx->sel_dim_applied) return;
  pct = xctx->sel_dim_pct;
  bk = &xctx->xcolor_array[BACKLAYER];
  *r = (unsigned short)(sel_dim_mix(*r >> 8, bk->red >> 8, pct) * 257u);
  *g = (unsigned short)(sel_dim_mix(*g >> 8, bk->green >> 8, pct) * 257u);
  *b = (unsigned short)(sel_dim_mix(*b >> 8, bk->blue >> 8, pct) * 257u);
}

/* one 8 bit channel out of a TrueColor pixel, and back into its place */
static unsigned int sel_dim_chan(unsigned long p, unsigned long mask)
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

static unsigned long sel_dim_unchan(unsigned int v, unsigned long mask)
{
  int shift = 0, bits = 0;
  unsigned long m = mask;
  if(!mask) return 0;
  while(!(m & 1UL)) { m >>= 1; ++shift; }
  while(m & 1UL) { m >>= 1; ++bits; }
  if(bits >= 8) return ((unsigned long)v << (bits - 8)) << shift;
  return ((unsigned long)v >> (8 - bits)) << shift;
}

/* A pixel as painted inside a dim draw; unchanged outside one, and on a visual that is not
 * TrueColor, where a pixel is an index and says nothing about its colour. */
unsigned int sel_dim_pixel(unsigned int pix)
{
  const XColor *bk;
  unsigned int r, g, b;
  int pct;
  if(!has_x || !xctx || !xctx->sel_dim_applied || !visual || visual->class != TrueColor) return pix;
  pct = xctx->sel_dim_pct;
  bk = &xctx->xcolor_array[BACKLAYER];
  r = sel_dim_mix(sel_dim_chan(pix, visual->red_mask), bk->red >> 8, pct);
  g = sel_dim_mix(sel_dim_chan(pix, visual->green_mask), bk->green >> 8, pct);
  b = sel_dim_mix(sel_dim_chan(pix, visual->blue_mask), bk->blue >> 8, pct);
  return (unsigned int)(sel_dim_unchan(r, visual->red_mask) | sel_dim_unchan(g, visual->green_mask) |
                        sel_dim_unchan(b, visual->blue_mask) |
                        (pix & ~(visual->red_mask | visual->green_mask | visual->blue_mask)));
}

/* A graph trace's SHADE (draw_graph(): a colour token `<layer>+<pct>` or `<layer>-<pct>`; issue
 * 1780). pct > 0 moves the colour that far towards white, pct < 0 towards black, and the layer GCs
 * and the two colour tables hold the result until graph_shade(0, ...) puts the layer's own colour
 * back. `layer` is the one layer to shade; -1 shades every layer a trace can be drawn in (4 and
 * up: a rainbow graph walks through them). The colour moved is the one the layer holds NOW, so
 * inside a dim draw the shade is a shade of the dim colour. One shade is in at a time: a second
 * call takes the first one out before it puts its own in. A colour with no room towards the end
 * asked for goes towards the other one (below). */
void graph_shade(int pct, int layer)
{
  static int on = 0, first = 0, last = -1;
  static unsigned int save_index[256];
  static XColor save_xcolor[256];
  int i;
  unsigned int t, p;
  if(!xctx) return;
  if(on) {
    for(i = first; i <= last; ++i) {
      xctx->color_index[i] = save_index[i];
      xctx->xcolor_array[i] = save_xcolor[i];
      if(has_x) {
        XSetForeground(display, xctx->gc[i], xctx->color_index[i]);
        XSetForeground(display, xctx->gcstipple[i], xctx->color_index[i]);
      }
    }
    on = 0;
  }
  if(pct == 0) return;
  if(pct > 95) pct = 95;
  if(pct < -95) pct = -95;
  t = pct > 0 ? 255u : 0u;
  p = (unsigned int)(pct > 0 ? pct : -pct);
  if(layer >= 0) { first = last = layer; }
  else { first = 4; last = cadlayers - 1; }
  if(first < 0) first = 0;
  if(last > 255) last = 255;
  if(last >= cadlayers) last = cadlayers - 1;
  if(first > last) return;
  for(i = first; i <= last; ++i) {
    save_index[i] = xctx->color_index[i];
    save_xcolor[i] = xctx->xcolor_array[i];
  }
  for(i = first; i <= last; ++i) {
    unsigned int r, g, b, pix, r0, g0, b0, d;
    r0 = save_xcolor[i].red >> 8; g0 = save_xcolor[i].green >> 8; b0 = save_xcolor[i].blue >> 8;
    r = sel_dim_mix(r0, t, (int)p);
    g = sel_dim_mix(g0, t, (int)p);
    b = sel_dim_mix(b0, t, (int)p);
    /* NO ROOM THAT WAY: a white trace cannot go towards white, and its later version came out
     * in the trace's own colour. When the shade moves the colour by less than a sixteenth of the
     * way across, it is taken towards the other end instead: 20 less far for a shade that was
     * towards white (10 at least), 20 further for one that was towards black (95 at most). The
     * two amounts differ so that the shades of the default list (40 -35 65 -60) stay four
     * colours at either end: on white 20 35 45 60 towards black, on black 40 55 65 80 towards
     * white. With one rule for both ends a black trace's first and fourth later versions were
     * one grey. */
    d = (r > r0 ? r - r0 : r0 - r) + (g > g0 ? g - g0 : g0 - g) + (b > b0 ? b - b0 : b0 - b);
    if(d < 48u) {
      unsigned int t2 = t ? 0u : 255u;
      unsigned int p2 = t ? (p > 30u ? p - 20u : 10u) : (p < 75u ? p + 20u : 95u);
      r = sel_dim_mix(r0, t2, (int)p2);
      g = sel_dim_mix(g0, t2, (int)p2);
      b = sel_dim_mix(b0, t2, (int)p2);
    }
    pix = save_index[i];
    if(has_x) {
      if(visual && visual->class == TrueColor) {
        pix = (unsigned int)(sel_dim_unchan(r, visual->red_mask) | sel_dim_unchan(g, visual->green_mask) |
                             sel_dim_unchan(b, visual->blue_mask) |
                             (pix & ~(visual->red_mask | visual->green_mask | visual->blue_mask)));
      } else {
        /* find_best_color() uses xcolor_array[] as scratch when the colormap is full */
        XColor keep[256];
        char s[16];
        memcpy(keep, xctx->xcolor_array, sizeof(keep));
        my_snprintf(s, S(s), "#%02x%02x%02x", r, g, b);
        pix = find_best_color(s);
        memcpy(xctx->xcolor_array, keep, sizeof(keep));
      }
    }
    xctx->color_index[i] = pix;
    xctx->xcolor_array[i].pixel = pix;
    xctx->xcolor_array[i].red = (unsigned short)(r * 257u);
    xctx->xcolor_array[i].green = (unsigned short)(g * 257u);
    xctx->xcolor_array[i].blue = (unsigned short)(b * 257u);
    if(has_x) {
      XSetForeground(display, xctx->gc[i], pix);
      XSetForeground(display, xctx->gcstipple[i], pix);
    }
  }
  on = 1;
}

/* Repaint this context when the frame in its window is not the one wanted now: dim and nothing
 * is selected any more, plain and something is, or dim for another selection or by another
 * percent than the ones it was painted with. Called when an xschem
 * command has finished (xschem() in scheduler.c, which every canvas event comes through as
 * `xschem callback`), so a selection made by a click, a key, a menu or a script is followed by its
 * frame without any of them asking. With the setting off and no peek it returns on three tests.
 * So is a dim frame that a painter outside draw() put undimmed strokes into (SEL_DIM_NOTE(),
 * xschem.h). A redraw limited to a bbox keeps the look the rest of the frame has (draw()), so it
 * is not asked for one. The command's result is the interpreter's result when this runs, and
 * draw() evaluates Tcl: the result is put back. */
void sel_dim_sync(void)
{
  static int busy = 0; /* the repaint below must never start another one */
  int want;
  Tcl_Obj *res;
  if(busy || !has_x || !xctx || !xctx->window || xctx->no_draw || xctx->bbox_set) return;
  if(!xctx->sel_dim_drawn && !xctx->sel_dim_hold && !sel_dim_setting()) return;
  want = sel_dim_wanted();
  if(want == xctx->sel_dim_drawn && !xctx->sel_dim_stale &&
     (!want || (xctx->sel_dim_frame_pct == sel_dim_percent() &&
                xctx->sel_dim_sig == sel_dim_signature()))) return;
  res = Tcl_GetObjResult(interp);
  Tcl_IncrRefCount(res);
  busy = 1;
  draw();
  busy = 0;
  Tcl_SetObjResult(interp, res);
  Tcl_DecrRefCount(res);
}

/* Flip the selection_dim setting (the key, the menu entry, `xschem toggle_selection_dim`) and
 * say in the status line which way it went. The frame follows in sel_dim_sync(). The action log
 * gets the state reached, not the flip, as toggle_stretch_cmd() gives it (callback.c). */
void sel_dim_toggle(void)
{
  char msg[200];
  int on = !sel_dim_setting();
  int pct = sel_dim_percent();
  int nsel = 0;
  tclsetboolvar("selection_dim", on);
  log_action("xschem set selection_dim %d", on);
  if(xctx) {
    rebuild_selected_array();
    nsel = xctx->lastsel;
  }
  /* my_snprintf() (util.c) has no "%%": the percent sign goes in as a %s argument */
  if(!on) my_snprintf(msg, S(msg), "Dim unselected objects: OFF");
  else if(pct <= 0)
    my_snprintf(msg, S(msg), "Dim unselected objects: ON, but the amount is 0%s"
                " (View > Dimming amount)", "%");
  else if(nsel > 0)
    my_snprintf(msg, S(msg), "Dim unselected objects: ON (%d%s)", pct, "%");
  else /* short: the status field cuts a longer line off in a window of the default size */
    my_snprintf(msg, S(msg), "Dim unselected objects: ON (%d%s). It shows with the next selection",
                pct, "%");
  statusmsg_hold(msg, 1);
}

/* The peek: dim while the button is down, whatever the setting says. on = 1 at the press, 0 at
 * the release. The frame follows in sel_dim_sync(). It brings out the selection, or, with nothing
 * selected, what is highlighted (sel_dim_wanted()). With neither there is nothing to bring out,
 * and the status line says so instead of a frame that does not change. */
void sel_dim_peek(int on)
{
  if(!xctx) return;
  xctx->sel_dim_hold = on ? 1 : 0;
  if(!on) return;
  rebuild_selected_array();
  if(xctx->lastsel <= 0 && !xctx->hilight_nets)
    statusmsg_hold("Dim: nothing is selected or highlighted, so there is nothing to bring out", 1);
  else if(sel_dim_percent() <= 0)
    statusmsg_hold("Dim: the amount is 0% (View > Dimming amount)", 1);
}

/* Clip every GC a window-only overlay paints through to xr[0..n-1], for the styled overlay
 * repair (sel_overlay_flush() in move.c); undone by sel_reset_clip_rects(), which puts back a
 * bbox-limited redraw's clip if one is in force. Text glyphs, the one thing the overlay paints
 * with cairo, are clipped per text instead (sel_cairo_clip() in draw.c), each to the one rect
 * holding it: cairo antialiases a glyph run a multi-box clip cuts across differently from the
 * run unclipped. */
void sel_set_clip_rects(XRectangle *xr, int n)
{
  int i;
  for(i = 0; i < cadlayers; ++i) {
    XSetClipRectangles(display, xctx->gc[i], 0, 0, xr, n, Unsorted);
    XSetClipRectangles(display, xctx->gcstipple[i], 0, 0, xr, n, Unsorted);
  }
  XSetClipRectangles(display, xctx->gctiled, 0, 0, xr, n, Unsorted);
  XSetClipRectangles(display, xctx->gc_hilight, 0, 0, xr, n, Unsorted);
  XSetClipRectangles(display, xctx->gc_sel, 0, 0, xr, n, Unsorted);
  XSetClipRectangles(display, xctx->gc_selhalo, 0, 0, xr, n, Unsorted);
  XSetClipRectangles(display, xctx->gc_selbox, 0, 0, xr, n, Unsorted);
  XSetClipRectangles(display, xctx->gc_scope, 0, 0, xr, n, Unsorted);
  XSetClipRectangles(display, xctx->gc_hover, 0, 0, xr, n, Unsorted);
  XSetClipRectangles(display, xctx->gc_flyline, 0, 0, xr, n, Unsorted);
  sel_cairo_clip(xr, n);
}

/* Wall-clock ms once the X server has carried out every request sent so far: the drag probe's
 * frame clock (sel_styled_show() in move.c). */
double sel_frame_clock(void)
{
  Tcl_Time t;
  #ifdef __unix__
  XSync(display, False);
  #else
  XFlush(display);
  #endif
  Tcl_GetTime(&t);
  return (double)t.sec * 1000.0 + (double)t.usec / 1000.0;
}

void sel_reset_clip_rects(void)
{
  int i;
  sel_cairo_clip(NULL, 0);
  for(i = 0; i < cadlayers; ++i) {
    XSetClipMask(display, xctx->gc[i], None);
    XSetClipMask(display, xctx->gcstipple[i], None);
  }
  XSetClipMask(display, xctx->gctiled, None);
  XSetClipMask(display, xctx->gc_hilight, None);
  XSetClipMask(display, xctx->gc_sel, None);
  XSetClipMask(display, xctx->gc_selhalo, None);
  XSetClipMask(display, xctx->gc_selbox, None);
  XSetClipMask(display, xctx->gc_scope, None);
  XSetClipMask(display, xctx->gc_hover, None);
  XSetClipMask(display, xctx->gc_flyline, None);
  /* a bbox-limited redraw's X clip (xctx->xrect[0] is its rect again by now); its cairo clip
   * was never touched, and set_clip_mask(SET) only intersects it with the same rect again */
  if(xctx->bbox_set) set_clip_mask(SET);
}

int build_colors(double dim, double dim_bg)
{
    int i;
    dbg(1, "build_colors(): dim=%g, dim_bg=%g\n", dim, dim_bg);
    /* selection dim: every layer colour is set afresh below, so the dim tables made from the old
     * ones are void, and the GCs hold the layers' own colours again */
    xctx->sel_dim_built = 0;
    xctx->sel_dim_applied = 0;
    if(tclgetboolvar("dark_colorscheme")) {
      tcleval("llength $dark_colors");
      if(atoi(tclresult())>=cadlayers){
        tcleval("set tctx::colors $dark_colors");
      }
    } else {
      tcleval("llength $light_colors");
      if(atoi(tclresult()) >=cadlayers){
        tcleval("set tctx::colors $light_colors");
      }
    }
    tcleval("llength $tctx::colors");
    if(atoi(tclresult())<cadlayers){
      fprintf(errfp,"Tcl var tctx::colors not set correctly\n");
      return -1; /* fail */
    } else {
      tcleval("regsub -all {\"} $tctx::colors {} svg_colors");
      tcleval("regsub -all {#} $svg_colors {0x} svg_colors");
    }
    init_color_array(dim, dim_bg);
    if(has_x) for(i=0;i<cadlayers; ++i)
    {
     xctx->color_index[i] = find_best_color(xctx->color_array[i]);
    }
    if(has_x) for(i=0;i<cadlayers; ++i)
    {
      XSetBackground(display, xctx->gc[i], xctx->color_index[0]); /* for dashed lines 'off' color */
      XSetForeground(display, xctx->gc[i], xctx->color_index[i]);
      XSetForeground(display, xctx->gcstipple[i], xctx->color_index[i]);
    }
    /* apply-scope highlight color (decision doc D1): theme-aware default — white
     * on the dark scheme, a near-black high-contrast stroke on the light scheme —
     * overridable by the Tcl var ::slickprop_highlight_color. Width (D4) is a
     * fixed screen-pixel halo (so it reads as a halo and is zoom-independent),
     * tunable via ::slickprop_highlight_width (default 2). */
    if(has_x) {
      const char *hc = tclgetvar("slickprop_highlight_color");
      const char *hw = tclgetvar("slickprop_highlight_width");
      int width = (hw && hw[0]) ? atoi(hw) : 2;
      if(width < 0) width = 0; /* 0 = thin (server-fast) line; negative is invalid */
      if(!hc || !hc[0]) hc = tclgetboolvar("dark_colorscheme") ? "#ffffff" : "#101010";
      XSetForeground(display, xctx->gc_scope, find_best_color((char *)hc));
      XSetLineAttributes(display, xctx->gc_scope, width, LineSolid, LINECAP, LINEJOIN);
    }
    /* selection overlay colour (selection_style not classic). Theme-aware default, overridable
     * by ::selection_color. NOT white on dark: white is the apply-scope outline (gc_scope above),
     * which draw() strokes ON TOP of the selection and must still read as a separate cue; yellow
     * is the hover dash, cyan/green/red are wires/symbols/pins, and amber (#fdb200) is the last
     * hilight-net layer of both palettes. Orange is the hue left over: bright on black and, as a
     * deeper orange, strong on white, so selection reads as one hue in both themes. Inside a halo
     * band it also keeps the green symbol stroke legible, which amber measured weaker at. An
     * unparseable name falls back to the default rather than to whatever the allocator guesses. */
    if(has_x) {
      const char *sc = tclgetvar("selection_color");
      const char *defc = tclgetboolvar("dark_colorscheme") ? "#ff8000" : "#e05a00";
      unsigned int pix;
      #ifdef __unix__
      XColor sxc, sxce;
      if(!sc || !sc[0] || !XLookupColor(display, colormap, sc, &sxce, &sxc)) {
        sc = defc;
        XLookupColor(display, colormap, sc, &sxce, &sxc);
      }
      #else
      Tk_Window mainwindow = Tk_MainWindow(interp);
      XColor sxc, *sxp;
      if(!sc || !sc[0]) sc = defc;
      sxp = Tk_GetColor(interp, mainwindow, sc);
      if(!sxp) { sc = defc; sxp = Tk_GetColor(interp, mainwindow, sc); }
      if(sxp) { sxc = *sxp; Tk_FreeColor(sxp); } else { sxc.red = 65535; sxc.green = 32768; sxc.blue = 0; }
      #endif
      pix = find_best_color((char *)sc);
      XSetForeground(display, xctx->gc_sel, pix);
      XSetForeground(display, xctx->gc_selhalo, pix);
      XSetForeground(display, xctx->gc_selbox, pix);
      xctx->sel_rgb[0] = sxc.red; xctx->sel_rgb[1] = sxc.green; xctx->sel_rgb[2] = sxc.blue;
    }
    sel_style_sync();
    /* hover (awareness) highlight GC: a MILD, DASHED outline (default yellow,
     * minimum weight) under the tracking cursor. Color via hover_highlight_color,
     * weight via hover_highlight_width (screen px; 0 = thinnest server line). The
     * dash makes it read as "awareness", distinct from selection / scope outlines. */
    if(has_x) {
      const char *hc = tclgetvar("hover_highlight_color");
      const char *hw = tclgetvar("hover_highlight_width");
      int width = (hw && hw[0]) ? atoi(hw) : 1;
      char dashes[2];
      if(width < 0) width = 0;
      if(!hc || !hc[0]) hc = "yellow";
      XSetForeground(display, xctx->gc_hover, find_best_color((char *)hc));
      XSetLineAttributes(display, xctx->gc_hover, width, LineOnOffDash, LINECAP, LINEJOIN);
      dashes[0] = 4; dashes[1] = 4;
      XSetDashes(display, xctx->gc_hover, 0, dashes, 2);
      /* selection_style brightbox's box: the hover outline's width, solid, in the selection
       * colour set above (draw_sel_entry() in move.c) */
      XSetLineAttributes(display, xctx->gc_selbox, width, LineSolid, LINECAP, LINEJOIN);
      xctx->sel_box_px = width;
    }
    /* hover fly-line overlay GC (doc/claude/specs/hover_flylines.md): a thin DASHED colored
     * line from the hovered net to its implicitly-connected clusters. flylines_color is a
     * layer-color index (not a name, unlike gc_hover), flylines_width the screen weight,
     * flylines_dash the on/off dash length. Placeholder look (C2); soft-glow deferred (B4). */
    if(has_x) {
      int col = tclgetintvar("flylines_color");
      int width = tclgetintvar("flylines_width");
      int dash = tclgetintvar("flylines_dash");
      char dashes[2];
      if(col < 0 || col >= cadlayers) col = 4 % cadlayers;
      if(width < 0) width = 0;
      if(dash <= 0) dash = 4;
      XSetForeground(display, xctx->gc_flyline, find_best_color(xctx->color_array[col]));
      XSetLineAttributes(display, xctx->gc_flyline, width, LineOnOffDash, LINECAP, LINEJOIN);
      dashes[0] = dash; dashes[1] = dash;
      XSetDashes(display, xctx->gc_flyline, 0, dashes, 2);
    }
    /* ASE waveform viewer active-strip marker GC (issue 0151,
     * doc/claude/specs/waveform_viewer_modes.md): a SOLID bar at the right edge of
     * the viewer's target strip. graph_active_strip_color is an X color name or
     * "#rrggbb" (NOT a layer index, like gc_hover) so the dull yellow is stable
     * whatever the user did to the layer palette; resolved here so a theme switch
     * or an explicit `xschem build_colors` re-resolves it. */
    if(has_x) {
      const char *ac = tclgetvar("graph_active_strip_color");
      if(!ac || !ac[0]) ac = "#a0a000";
      XSetForeground(display, xctx->gc_graph_active, find_best_color((char *)ac));
    }
    if(has_x) for(i=0;i<cadlayers; ++i) {
#ifdef __unix__
      XLookupColor(display, colormap, xctx->color_array[i], &xcolor_exact, &xcolor);
      xctx->xcolor_array[i] = xcolor;
#else
      Tk_Window mainwindow = Tk_MainWindow(interp);
      XColor *xc = Tk_GetColor(interp, mainwindow, xctx->color_array[i]);
      xctx->xcolor_array[i] = *xc;
#endif
    }
    if(has_x) tcleval("reconfigure_layers_menu");
    return 0; /* success */
}

void set_clip_mask(int what)
{
  int i;
  if(what == SET) {
    for(i=0;i<cadlayers; ++i)
    {
      #if 1 /* set to 0 to emulate Windows that does not have this function */
      XSetClipRectangles(display, xctx->gc[i], 0,0, xctx->xrect, 1, Unsorted);
      XSetClipRectangles(display, xctx->gcstipple[i], 0,0, xctx->xrect, 1, Unsorted);
      #endif
    }
    #if 1 /* set to 0 to emulate Windows that does not have this function */
    XSetClipRectangles(display, xctx->gctiled, 0,0, xctx->xrect, 1, Unsorted);
    /* net highlight scratch GC must honor the same bbox clip as the layer GCs,
     * else highlights smear outside a partial/bbox-bounded redraw */
    XSetClipRectangles(display, xctx->gc_hilight, 0,0, xctx->xrect, 1, Unsorted);
    /* the styled selection overlay is drawn where gc[SELLAYER] was, so it clips the same */
    XSetClipRectangles(display, xctx->gc_sel, 0,0, xctx->xrect, 1, Unsorted);
    XSetClipRectangles(display, xctx->gc_selhalo, 0,0, xctx->xrect, 1, Unsorted);
    XSetClipRectangles(display, xctx->gc_selbox, 0,0, xctx->xrect, 1, Unsorted);
    #endif
    #if HAS_CAIRO==1
    cairo_rectangle(xctx->cairo_ctx, xctx->xrect[0].x, xctx->xrect[0].y,
                    xctx->xrect[0].width, xctx->xrect[0].height);
    cairo_clip(xctx->cairo_ctx);
    cairo_rectangle(xctx->cairo_save_ctx, xctx->xrect[0].x, xctx->xrect[0].y,
                    xctx->xrect[0].width, xctx->xrect[0].height);
    cairo_clip(xctx->cairo_save_ctx);
    #endif
  } else if(what == END) {
    for(i=0;i<cadlayers; ++i)
    {
     XSetClipMask(display, xctx->gc[i], None);
     XSetClipMask(display, xctx->gcstipple[i], None);
    }
    XSetClipMask(display, xctx->gctiled, None);
    XSetClipMask(display, xctx->gc_hilight, None);
    XSetClipMask(display, xctx->gc_sel, None);
    XSetClipMask(display, xctx->gc_selhalo, None);
    XSetClipMask(display, xctx->gc_selbox, None);
    #if HAS_CAIRO==1
    cairo_reset_clip(xctx->cairo_ctx);
    cairo_reset_clip(xctx->cairo_save_ctx);
    #endif
  }
}
#ifdef __unix__
/* moved here to avoid Xorg-specific calls in move.c */
int pending_events(void)
{
  return XPending(display);
}
#endif

/* topwin: .drw (always in tabbed interface) or .x1.drw, .x2.drw ... for multiple windows */
void toggle_fullscreen(const char *topwin)
{
  char fullscr[]="add,fullscreen";
  char normal[]="remove,fullscreen";
  unsigned int topwin_id = 0;
  Window rootwindow, parent_id = 0;
  Window *framewin_child_ptr=NULL;
  unsigned int framewindow_nchildren;
  int fs;
  const char *own;
  char *toplevel;

  dbg(1, "toggle_fullscreen(): topwin=%s\n", topwin);
  /* GUARD THE FUNCTION, NOT ONLY THE VERB (fix round; issue 1492). The implement round
   * put its refusal on the `xschem fullscreen` scheduler branch, which left the KEYBOARD
   * route into the same function wide open: `xschem callback .drw 2 100 100 92 0 0 0` --
   * the backslash key, handle_key_press() case '\\' -- still ended the process at
   * XQueryTree(display, topwin_id, ...) below (measured; gdb #0 XQueryTree
   * #1 toggle_fullscreen #2 callback). An exhaustive KeyPress sweep (ASCII 32-126 plus 60
   * keysyms x five modifier states) found this to be the one surviving killer, which is
   * the argument for guarding here: `winfo id .` has no Tk to answer it and the window
   * manager this function messages does not exist either. The scheduler refusal stays, so
   * the VERB still reports the cause instead of silently doing nothing.
   * See doc/claude/issues/1492-*.md and receipts/A-verify.md */
  if(!has_x) return;
  /* THE WINDOW NAMED IS THE WINDOW ACTED ON (issue 2345). The state (the Tcl variable
   * `fullscreen`) and the bars taken off (xctx->menu_removed) are kept per window, and this
   * function read and wrote those of the CURRENT window whatever canvas it was given: with a
   * second window named while the main window was current (`xschem fullscreen .x1.drw`, or the
   * key typed in the second window while the pointer rested in the main one) the main window's
   * state was stepped and its bars were taken off at its own size, no window went to full
   * screen (`winfo id` was asked with the main window's empty top_path), and the window named
   * was not touched. Now the context the canvas shows is made current first, by the door every
   * other change of window uses (new_schematic("switch", ...)): `.drw` shows the main window's
   * sheet or, with tabs, the tab in front (main_window_ctx_path()). Where that door refuses
   * (the current window is busy: a key that reaches here from callback() while another window
   * is current and could not be made current by handle_window_switching(), callback.c), or the
   * name is no window of this session, nothing is done: no state is stepped, no bar is moved.
   * Nor away from a window with a copy riding the pointer (STARTCOPY), as the key's door and
   * the menus' (menu_window_current, xschem.tcl): the copy would be left out of the mouse's reach.
   * Rows G2345-C* and G2345-K* of tests/headless/test_fullscreen_own_window_2345.tcl. */
  own = strcmp(topwin, ".drw") ? topwin : main_window_ctx_path();
  if(strcmp(xctx->current_win_path, own)) {
    if(own[0] != '.' || get_tab_or_window_number(own) < 0) return;
    /* A step that is refused says so where it was asked for: one sentence in the Command
     * window and its short form in the status line of the window named (fullscreen_refused,
     * xschem.tcl). No error is raised: an error from a menu's entry ends in Tk's error box,
     * and the entry View > Fullscreen of another window's bar comes here. */
    if(xctx->ui_state & STARTCOPY) {
      tclvareval("catch {fullscreen_refused {", own, "}}", NULL);
      return;
    }
    new_schematic("switch", own, "", 1);
    if(strcmp(xctx->current_win_path, own)) {
      tclvareval("catch {fullscreen_refused {", own, "}}", NULL);
      return;
    }
  }
  /* xctx->top_path is empty string for main window or .x1, .x2, ... for additional windows */
  toplevel = (xctx->top_path[0] ? xctx->top_path : ".");
  tclvareval("winfo id ", toplevel, NULL);
  if(sscanf(tclresult(), "0x%x", (unsigned int *) &topwin_id) != 1) return;
  XQueryTree(display, topwin_id, &rootwindow, &parent_id, &framewin_child_ptr, &framewindow_nchildren);
  fs = tclgetintvar("fullscreen");
  fs = (fs+1)%3;
  if(fs==1) tclsetvar("fullscreen","1");  /* full screen with menubar, toolbar, tabs, statusbar */
  else if(fs==2) tclsetvar("fullscreen","2"); /* full screen with only drawing area */
  else tclsetvar("fullscreen","0"); /* normal view */

  dbg(1, "toggle_fullscreen(): fullscreen=%d\n", fs);
  if(fs==2) {
    if(tclgetboolvar("toolbar_visible")) {
      xctx->menu_removed |= 2; /* menu_removed bit 1 == 1: toolbar was removed */
      tclvareval("toolbar_hide ", xctx->top_path, NULL);
    }
    tclvareval("pack forget ", xctx->top_path, ".tabs", NULL);
    tclvareval("pack forget ", xctx->top_path, ".statusbar", NULL);
    tclvareval(toplevel, " configure -menu {}", NULL);
    xctx->menu_removed |= 1; /* menu_removed bit 0 == 1: other bars were removed */
  } else if(xctx->menu_removed) { /* bars were removed so pack them back */
    tclvareval("pack forget ", xctx->top_path, ".drw", NULL);
    tclvareval("pack ", xctx->top_path, ".statusbar  -side bottom -fill x", NULL);
    tclvareval("pack ", xctx->top_path, ".drw  -side right -fill both -expand true", NULL);
    /* the window's OWN bar, <window>.menubar. A second window was handed the main window's
     * here, whose menus make the MAIN window current when they are posted: a pick in the
     * second window's bar was then carried out in the main window's sheet, the fault of
     * issue 1720 back through this door (issue 2327, row K2327-W4) */
    tclvareval(toplevel, " configure -menu ", xctx->top_path, ".menubar", NULL);
    if(tclgetboolvar("tabbed_interface")) {
      tclvareval("pack_tabs", NULL);
    }
    if(xctx->menu_removed & 2) tclvareval("toolbar_show ", xctx->top_path, NULL);
    xctx->menu_removed=0;
  }
  /* THE FULL ZOOM OWED TO THE SIZE EVENT OF A STEP IS COUNTED BY ITSELF (issue 2351). The three
   * steps set xctx->pending_fullzoom, the count of a window that is being opened, and while
   * that count reads 1 handle_window_switching() (callback.c) makes no other window current:
   * no Enter, no FocusIn, no key of another window is followed. A size event spends it. Where
   * none follows the step (a window manager that leaves the frame as it is: the first step
   * changes nothing there) the window stayed the current one whatever the pointer and the
   * keyboard did next, and a key typed in another window edited THIS window's sheet: the
   * Delete key deleted what was selected here. Where one follows, the Enter of the window
   * the pointer came to rest on when this one shrank back arrived before it and was dropped.
   * A step opens no window: its zoom is owed by a count of its own, spent by resetwin() at
   * the same place and never asked by that guard. Rows G2351-* of
   * tests/headless/test_fullscreen_step_leaves_no_guard_2351.tcl. */
  if(fs == 1) {
    xctx->step_fullzoom=1;
    window_state(display , parent_id,fullscr); /* full screen with menus and toolbars */
  } else if(fs == 2) {
    /* THE WINDOW STAYS AT FULL SCREEN ON THIS STEP (issue 2345). It was taken out of full
     * screen and put back at once (the state `normal`, then `fullscreen`). For that moment the
     * window had its own size again and the pointer could lie over ANOTHER window of this
     * session: that window's Enter made it current and gave it the keyboard
     * (handle_window_switching(), callback.c), the window manager put the full-screen window
     * under it, and the two then took the keyboard from each other in turns; with tabs, the
     * way back through switch_tab() wrote the other window's state over the main window's and
     * the bars did not come back. The bars taken off above change the drawing area's size by
     * themselves, once: one size event, one full zoom owed to it (resetwin() spends
     * step_fullzoom), and the zoom_full() below for a window whose size does not
     * change. Measured with and without the pair under openbox and with no window manager, at
     * 1920x1080 and 1366x768: the same window, drawing area and zoom after the step (rows
     * G2345-Z* of tests/headless/test_fullscreen_own_window_2345.tcl). The message that asks
     * for full screen is sent again: it changes nothing for a window that is there. */
    xctx->step_fullzoom=1;
    window_state(display , parent_id,fullscr); /* full screen, only drawing area */
  } else {
    xctx->step_fullzoom=1;
    window_state(display , parent_id,normal); /* normal view */
    /* when switching back from fullscreen multiple ConfigureNotify events are generated.
     * the owed full zoom does not work on the last correct ConfigureNotify event,
     * so we zoom_full() again */
  }
  zoom_full(1, 0, 1 + 2 * tclgetboolvar("zoom_full_center"), 0.97); /* draw */
  /* the step is made: the sentence of a step that was refused in this window comes down
   * where its status line still shows it (fullscreen_stepped, xschem.tcl) */
  tclvareval("catch {fullscreen_stepped {", xctx->current_win_path, "}}", NULL);
}


static void tclexit(ClientData s)
{
  dbg(1, "tclexit() INVOKED\n");
  if(init_done) xwin_exit();
}

static int source_tcl_file(char *s)
{
  char tmp[1024];
  if(Tcl_EvalFile(interp, s)==TCL_ERROR) {

    fprintf(errfp, "Tcl_AppInit() error: can not execute %s, please fix:\n", s);
    fprintf(errfp, "%s", tclresult());
    #if TCL_MAJOR_VERSION > 8 || (TCL_MAJOR_VERSION == 8 && TCL_MINOR_VERSION >= 6) /* Tcl_GetErrorLine: 8.6+ (incl. Tcl 9; old `&& MINOR>=6` was false on 9.0) */
    fprintf(errfp, "\nLine No: %d\n", Tcl_GetErrorLine(interp));
    #endif
    fprintf(errfp, "\n");
    #if TCL_MAJOR_VERSION > 8 || (TCL_MAJOR_VERSION == 8 && TCL_MINOR_VERSION >= 6) /* Tcl_GetErrorLine: 8.6+ (incl. Tcl 9; old `&& MINOR>=6` was false on 9.0) */
    my_snprintf(tmp, S(tmp), "tk_messageBox -icon error -type ok -message \
       {Tcl_AppInit() err 1: can not execute %s, please fix:\n%s\nLine No: %d\n}",
       s, tclresult(), Tcl_GetErrorLine(interp));
    #else
    my_snprintf(tmp, S(tmp), "tk_messageBox -icon error -type ok -message \
       {Tcl_AppInit() err 1: can not execute %s, please fix:\n%s\n}",
       s, tclresult());
    #endif
    /* automation sessions (--pipe / -q script drivers) must never raise a MODAL
     * error dialog: it litters the desktop and blocks until a human clicks OK
     * (a whole test-audit run can queue dozens). The error is already on stderr
     * above; only an interactive GUI session gets the messageBox. */
    if(has_x && !cli_opt_pipe && !cli_opt_quit) {
      tcleval( "wm withdraw .");
      tcleval( tmp);
      Tcl_Exit(EXIT_FAILURE);
    }
    return TCL_ERROR;
  }
  return TCL_OK;
}

int preview_window(const char *what, const char *win_path, const char *fname)
{
  int result = 0;
  static int last_preview = 0;
  static char *current_file[10] = {NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL};
  /* save pointer to current schematic context structure */
  Xschem_ctx *save_xctx = NULL;
  /* save pointer to current schematic context structure */
  static Xschem_ctx *preview_xctx[10] = {NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL};
  static Tk_Window tkpre_window[10] = {NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL};
  static int semaphore=0;

  /* NO TK, NO PREVIEW PANE (fix round; issue 1492's family). Every branch below starts
   * with Tk_NameToWindow(interp, win_path, mainwindow), and `mainwindow` is NULL with
   * has_x 0 -- the process died there. The guard is before the semaphore on purpose: it
   * must not leave the semaphore raised for the next caller.
   * See receipts/A-verify.md */
  if(!has_x) return 0;
  /* avoid reentrant calls for example if an alert box is displayed while loading file to preview,
   * and an Expose event calls another preview draw */
  if(semaphore) return 0;
  ++semaphore;
  dbg(1, "preview_window(): what=%s, win_path=%s, fname=%s\n",
     what, win_path ? win_path : "<NULL>", fname ? fname : "<NULL>");
  dbg(1, "------\n");
  if(!strcmp(what, "create") && last_preview < 4) {
    int i;
    dbg(1, "preview_window() create, save ctx, win_path=%s\n", win_path);

    for(i = 0; i < 10; i++) {
      if(tkpre_window[i] == NULL) break;
    }
    dbg(1, "preview_window(): create slot %d\n", i);
    if(i < 10) {
      tkpre_window[i] = Tk_NameToWindow(interp, win_path, mainwindow);
      if(tkpre_window[i]) {
        Tk_MakeWindowExist(tkpre_window[i]);
        result = 1;
        last_preview++;
      }
    }
  }
  else if(!strcmp(what, "draw") ) {
    int i, save_grid = tclgetboolvar("draw_grid");
    /* tclvareval("save_ctx ", xctx->current_win_path, NULL); */
    for(i = 0; i < 10; i++) {
      if(Tk_NameToWindow(interp, win_path, mainwindow) == tkpre_window[i] && tkpre_window[i]) break;
    }
    dbg(1, "preview_window(): draw slot %d\n", i);
    if(i < 10) {
      save_xctx = xctx; /* save current schematic */
      xctx = preview_xctx[i];
      if(fname && fname[0] && (!current_file[i] || strcmp(fname, current_file[i])) ) {
        if(current_file[i]) {
          delete_schematic_data(1);
        }
        my_strdup(_ALLOC_ID_, &current_file[i], fname);
        xctx = NULL;      /* reset for preview */
        alloc_xschem_data(save_xctx->top_path, save_xctx->current_win_path); /* alloc data into xctx */
        init_pixdata(); /* populate xctx->fill_type array that is used in create_gc() to set fill styles */
        preview_xctx[i] = xctx;
        preview_xctx[i]->window = Tk_WindowId(tkpre_window[i]);
        create_gc();
        enable_layers();
        build_colors(0.0, 0.0);
        resetwin(1, 0, 1, 0, 0);  /* create preview pixmap.  resetwin(create_pixmap, clear_pixmap, force) */
        dbg(1, "preview_window() draw, load schematic\n");
        load_schematic(1,fname, 0, 1);
      } else {
        if(xctx) resetwin(1, 1, 0, 0, 0);  /* resetwin(create_pixmap, clear_pixmap, force) */
      }
      Tcl_SetVar(interp, "draw_grid", "0", TCL_GLOBAL_ONLY);
      zoom_full(1, 0, 1 + 2 * tclgetboolvar("zoom_full_center"), 0.97); /* draw */
      Tcl_SetVar(interp, "draw_grid", save_grid ? "1" : "0",  TCL_GLOBAL_ONLY);
      xctx = save_xctx;
      result = 1;
    }
    /* if(xctx->current_win_path) tclvareval("restore_ctx ", xctx->current_win_path, NULL); */
  }
  else if(!strcmp(what, "destroy") || !strcmp(what, "close")) {
    int i;
    dbg(1, "preview_window(): %s\n", what);
    for(i = 0; i < 10; i++) {
      if(Tk_NameToWindow(interp, win_path, mainwindow) == tkpre_window[i] && tkpre_window[i]) break;
    }
    dbg(1, "preview_window(): destroy slot %d\n", i);
    if(i < 10) {
      if(preview_xctx[i]) {
        save_xctx = xctx; /* save current schematic */
        xctx = preview_xctx[i];
        if(current_file[i]) {
          delete_schematic_data(1);
          preview_xctx[i] = NULL;
        }
        my_free(_ALLOC_ID_, &current_file[i]);
        xctx = save_xctx; /* restore schematic */
        save_xctx = NULL;
        /* set_modify(-1); */ /* no more needed as load_schematic() called with reset_undo=0 */
        result = 1;
        if(!strcmp(what, "destroy")) {
          Tk_DestroyWindow(tkpre_window[i]);
        }
        tkpre_window[i] = NULL;
        last_preview--;
      }
    }
  }
  semaphore--;
  return result;
}

/* win_path: window path (.drw, .x2.drw, ...) or filename (poweramp.sch) */
int get_tab_or_window_number(const char *win_path)
{
  int i, n = -1;
  Xschem_ctx *ctx;
  for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
    if(!strcmp(win_path, window_path[i])) {
      n = i;
      break;
    }
  }
  if(n == -1) {
    for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
      ctx = get_window_ctx(i, NULL);
      if(ctx && !strcmp(win_path, get_cell_w_ext(ctx->current_name, 0))) {
        n = i;
        break;
      }
    }
  }
  return n;
}

/* swap primary view (.drw) with first valid tab (x1.drw, x2.drw, ...)
 * used for window close ('xschem exit' command) */
/* issue 0847: the context a closing window's document is swapped WITH must not be a
 * WAVEFORM VIEWER.
 *
 * swap_tabs() and swap_windows() both used to take `the first non-NULL save_xctx[j]`,
 * j from 1. With a viewer open that is the viewer -- so closing the design (Ctrl-W ->
 * `xschem exit`) teleported the viewer's untitled buffer into the main window and then
 * destroyed the viewer's own toplevel. Measured in the user's session log via
 * window_report, 2026-08-26: `.` went from 'xschem [3] - tb_bandgap.sch (read-only)' to
 * 'xschem [5] - untitled.sch (read-only)' and `.x1` disappeared, in one keystroke. That
 * is the "my schematic window vanished" report, and it had been blamed on window
 * management races for days.
 *
 * Issue 0172 already noticed the neighbouring hazard and fixed the wrong half: it swaps
 * the wave_viewer BRAND back so the surviving canvas is not mis-branded, but nobody asked
 * whether a viewer should be a swap TARGET at all. It should not -- a viewer is a
 * surface, not a document the user asked to keep.
 *
 * Returns the index of the first swappable (non-viewer) context, or -1 if there is none.
 * Callers that get -1 must NOT swap: leave the others in their own windows and clear the
 * closing one instead.
 *
 * Issue 2422: WITH TABS ONLY A TAB OF THE MAIN WINDOW IS SWAPPABLE. A tab that was detached,
 * or a sheet opened in a window of its own, has its own toplevel (a non-empty top_path): it
 * was taken too where it stood in a lower slot than the next tab, or was the only other
 * sheet, and the close of the main window's first tab removed that window and put its sheet
 * into the main one. With separate windows (tabbed_interface off) every place is a window,
 * and the main window takes the sheet and the place on the screen of another: as before. */
int first_swappable_ctx(void)
{
  int j;
  int tabs = tclgetboolvar("tabbed_interface");
  for(j = 1; j < MAX_NEW_WINDOWS; j++) {
    if(save_xctx[j] && !save_xctx[j]->wave_viewer &&
       !(tabs && save_xctx[j]->top_path && save_xctx[j]->top_path[0])) return j;
  }
  return -1;
}

/* issue 2422: 1 while the session holds a schematic beside the one in the main window's first
 * place, in a tab or in a window of its own (a Waveform Viewer's window is none, issue 0847).
 * The close of the main window's own sheet ends xschem only when this answers 0. It is not
 * the question first_swappable_ctx() answers: a detached window is no sheet to take in, and
 * xschem must not end under it. */
int other_schematic_open(void)
{
  int j;
  if(!window_count) return 0;
  for(j = 1; j < MAX_NEW_WINDOWS; j++) {
    if(save_xctx[j] && !save_xctx[j]->wave_viewer) return 1;
  }
  return 0;
}

void swap_tabs(void)
{
  int wc = window_count;
  if(!tclgetboolvar("tabbed_interface")) return;
  if(wc) {
    Xschem_ctx *ctx;
    char *tmp;
    Window window;
    int i = 0;
    int j;
    int wv;
    /* issue 0847: never swap a WAVEFORM VIEWER into the closing window's place. */
    j = first_swappable_ctx();
    if(j < 0) {
      dbg(0, "swap_tabs(): no non-viewer tab to swap to found\n");
      return;
    }
    if(!save_xctx[i]) {
      dbg(0, "swap_tabs(): no tab to swap from found\n");
      return;
    }
    /* issue 2319: the Results window's pick keeps the name of the tab or window it was
     * started in, and the names stay with the places while the sheets change places: it is
     * told the two names before anything is exchanged (rdw::pick_ctx_moved, src/rdw.tcl) */
    tclvareval("if {[llength [info commands ::rdw::pick_ctx_moved]]} {catch {::rdw::pick_ctx_moved {",
               save_xctx[i]->current_win_path, "} {", save_xctx[j]->current_win_path, "}}}", NULL);

    tmp = save_xctx[i]->top_path;
    save_xctx[i]->top_path = save_xctx[j]->top_path;
    save_xctx[j]->top_path = tmp;

    tmp = save_xctx[i]->current_win_path;
    save_xctx[i]->current_win_path = save_xctx[j]->current_win_path;
    save_xctx[j]->current_win_path = tmp;

    /* Swap the X Window id too (as swap_windows does). For genuine tabs both slots share the .drw
     * X window, so this is a no-op; but a FORCE-WINDOW (schematic_in_new_window ... window) has its
     * OWN X window, and without this swap the surviving primary context would keep the sub-window's
     * id -- which is then DESTROYED below -- and draw into a dead drawable (frozen main window). */
    window = save_xctx[i]->window;
    save_xctx[i]->window = save_xctx[j]->window;
    save_xctx[j]->window = window;

    /* issue 0172: the "this is a waveform viewer" brand belongs to the Tk SURFACE -- its
     * WaveViewer bindtags and viewer menubar stay on the widget and do NOT move when the
     * two contexts change places -- so it is swapped back exactly like top_path /
     * current_win_path / window above. Without it, closing the main window while a viewer
     * is open re-homes the viewer's context onto .drw and brands that ordinary editor
     * canvas a viewer for the rest of the session, so .drw is never a pristine-untitled
     * reuse target again (measured). The sibling per-context flags (readonly, no_grid,
     * no_snap, graph_snap) have exactly the same surface-vs-document mismatch and are
     * deliberately left alone here; see doc/claude/issues/0186-viewer-context-destroyed-by-reload-and-inplace-loads.md */
    wv = save_xctx[i]->wave_viewer;
    save_xctx[i]->wave_viewer = save_xctx[j]->wave_viewer;
    save_xctx[j]->wave_viewer = wv;

    ctx = save_xctx[i];
    save_xctx[i] = save_xctx[j];
    save_xctx[j] = ctx;

    /* update filenames on tab buttons */
    ctx = xctx;
    xctx = save_xctx[i];
    set_modify(-1);
    xctx = save_xctx[j];
    set_modify(-1);
    xctx = ctx;
    set_modify(-1);
    /* set context to tab that is about to be deleted */
    new_schematic("switch_tab", save_xctx[j]->current_win_path, NULL, 1);
  }
}

/* swap primary view (.drw) with first valid window (x1.drw, x2.drw, ...)
 * used for window close ('xschem exit' command)
 * if dr == 1 do draw and don't move following window onto first. This is used if
 * primary windows is about to be deleted */
void swap_windows(int dr)
{
  int wc = window_count;
  if(tclgetboolvar("tabbed_interface")) return;
  if(wc) {
    Xschem_ctx *ctx;
    char *tmp;
    char wp_i[WINDOW_PATH_SIZE], wp_j[WINDOW_PATH_SIZE];
    Window window;
    int i = 0, j;
    int wv;
    char geometry[80];

    /* issue 0847: never swap a WAVEFORM VIEWER into the closing window's place. */
    j = first_swappable_ctx();
    if(j < 0) {
      dbg(0, "swap_windows(): no non-viewer window to swap to found\n");
      return;
    }
    if(!save_xctx[i]) {
      dbg(0, "swap_windows(): no tab to swap from found\n");
      return;
    }
    dbg(1, "swap_windows(): i=%d, j=%d\n", i, j);
    /* issue 2319: the Results window's pick keeps the name of the tab or window it was
     * started in, and the names stay with the places while the sheets change places: it is
     * told the two names before anything is exchanged (rdw::pick_ctx_moved, src/rdw.tcl) */
    tclvareval("if {[llength [info commands ::rdw::pick_ctx_moved]]} {catch {::rdw::pick_ctx_moved {",
               save_xctx[i]->current_win_path, "} {", save_xctx[j]->current_win_path, "}}}", NULL);

    my_snprintf(wp_i, S(wp_i), "%s", save_xctx[i]->current_win_path); /* primary (.drw) window */
    my_snprintf(wp_j, S(wp_j), "%s", save_xctx[j]->current_win_path); /* sub (.x?.drw) window */

    /* get sub-window geometry and position. primary window wp_i will be sized and moved there. */
    tclvareval("wm geometry ", save_xctx[j]->top_path, NULL);
    my_snprintf(geometry, S(geometry), "%s", tclresult());
    dbg(1, "geometry=%s\n", geometry);

    /* swap tcl contexts */
    tclvareval("save_ctx ", xctx->current_win_path, NULL);
    tclvareval("restore_ctx ", wp_i, NULL);
    tclvareval("save_ctx ", "_temp", NULL);
    tclvareval("restore_ctx ", wp_j, NULL);
    tclvareval("save_ctx ", wp_i, NULL);
    tclvareval("restore_ctx ", "_temp", NULL);
    tclvareval("save_ctx ", wp_j, NULL);
    tclvareval("delete_ctx _temp", NULL);

    /* swap xschem xctx structs */
    ctx = save_xctx[i];
    save_xctx[i] = save_xctx[j];
    save_xctx[j] = ctx;

    /* re-swap window paths */
    SWAP(save_xctx[i]->top_path, save_xctx[j]->top_path, tmp);
    SWAP(save_xctx[i]->current_win_path, save_xctx[j]->current_win_path, tmp);
    /* re-swap window IDs */
    SWAP(save_xctx[i]->window, save_xctx[j]->window, window);
    /* issue 0172: and re-swap the waveform-viewer brand, which is a property of the Tk
     * SURFACE (WaveViewer bindtags + viewer menubar stay on the widget), not of the
     * document that just moved. See the same swap in swap_tabs() above for what goes
     * wrong without it. */
    SWAP(save_xctx[i]->wave_viewer, save_xctx[j]->wave_viewer, wv);

    new_schematic("switch", wp_i, "", 0);
    /* move primary window to location of deleted window */
    if(!dr) tclvareval("wm withdraw .; update; wm geometry . ", geometry, "; wm deiconify .", NULL);
    resetwin(1, 1, 1, 0, 0);
    if(dr) draw();

    new_schematic("switch", wp_j, "", 0);
    resetwin(1, 1, 1, 0, 0);

    /* 1608: was `my_snprintf(old_win_path, S(old_win_path), "")`. Byte-identical, and the
     * format attribute added to my_snprintf() in util.h makes a zero-length format a
     * -Wformat-zero-length warning in the DEFAULT build, which this tree has none of. */
    old_win_path[0] = '\0';
    if(dr) draw();
  }
}



/* check if filename is already loaded into a tab or window */
/* caller should supply a win_path string for storing matching window path */
/* window_path[0] == ".drw" */
/* window_path[1] == ".x1.drw" */
/* ....                        */
int check_loaded(const char *f, char *win_path)
{
  int i;
  Xschem_ctx *ctx;
  int found = 0;
  my_strncpy(win_path, "", S(window_path[i]));
  for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
    const char *wp;
    ctx = get_window_ctx(i, &wp);  /* wp is ".drw" for slot 0; the slot-0 path rule lives only here now */
    dbg(1, "window_count=%d i=%d\n", window_count, i);
    if(ctx && ctx->sch[ctx->currsch]) {
      dbg(1, "%s <--> %s\n", ctx->sch[ctx->currsch], f);
      if(!strcmp(ctx->sch[ctx->currsch], f)) {
        dbg(1, "check_loaded(): f=%s, sch=%s\n", f, ctx->sch[ctx->currsch]);
        found = 1;
        my_strncpy(win_path, wp, S(window_path[i]));
        break;
      }
    }
  }
  dbg(1, "check_loaded: return %d\n", found);
  return found;
}

/* issue 1954 -- WHERE IS THE SHEET `f` OPEN: SHOWN, OR ABOVE THE SHEET A WINDOW SHOWS. check_loaded()
 * above answers only for the sheet each window SHOWS, and its other callers (get_lastopened, the
 * descend in a new window, `xschem check_loaded`) rely on exactly that, so it is left as it is. A
 * window that went down from `f` into a block still holds it (sch[0 .. currsch-1]) and reads it back
 * on its way up from the cell's one autosave file, which is how two windows on one cell take over
 * each other's unsaved edits (doc/claude/issues/1954-*.md).
 * Returns 0 when no window holds `f`. Else 1, and: win_path = the window, *level = the level `f` has
 * there, *shown = 1 when it is the sheet that window shows, *same = 1 when that window is the asking
 * one (xctx), *showing = the sheet that window shows. Another window is preferred to the asking one,
 * and a window that shows the sheet to one that holds it above. It compares names and reads no file. */
int sheet_open_where(const char *f, char *win_path, int *level, int *shown, int *same, const char **showing)
{
  int i, l, best = 0;
  Xschem_ctx *ctx;
  win_path[0] = '\0';
  *level = -1; *shown = 0; *same = 0; *showing = "";
  if(!f || !f[0]) return 0;
  for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
    const char *wp;
    ctx = get_window_ctx(i, &wp);
    if(!ctx || !wp || !wp[0]) continue;
    for(l = ctx->currsch; l >= 0; --l) {
      int rank;
      if(!ctx->sch[l] || strcmp(ctx->sch[l], f)) continue;
      rank = (ctx == xctx ? 0 : 2) + (l == ctx->currsch ? 2 : 1);
      if(rank > best) {
        best = rank;
        my_strncpy(win_path, wp, WINDOW_PATH_SIZE);
        *level = l;
        *shown = (l == ctx->currsch);
        *same = (ctx == xctx);
        *showing = ctx->sch[ctx->currsch] ? ctx->sch[ctx->currsch] : "";
      }
      break;
    }
  }
  return best > 0;
}

/* issue 1954 -- THE QUESTION FOR THE TWO NEW CASES, AND ONLY AT A DOOR A HAND USES.
 * The OLDER case (another window SHOWS the sheet) is asked by each road's own code, exactly as before
 * issue 1954, for a hand and for a script alike; this function is called where that code did not
 * ask. The new cases: a window went down from `f` and holds it above the sheet it shows, or the asking
 * window itself holds `f` and the open makes another window or tab (`new_view` 1; a load over the
 * window that holds the sheet makes no second view and is not asked).
 * Returns 1 to go on and open, 0 when the user answered Cancel. Nothing is asked, and 1 is returned,
 * when there is no display, when no window holds `f`, and when the request did not come through a
 * door a hand uses: the mark is carried by the request (by_hand, hand_mark_push in xschem.tcl; the
 * doors are listed there). Script text that calls the command itself -- a sourced file, --script,
 * --command, the pipe, the TCP port, an `after` body -- is not asked and gets what it got before.
 * It writes nothing. */
int already_open_ask(const char *f, int new_view)
{
  char wp[WINDOW_PATH_SIZE];
  const char *sh;
  int level, shown, same;
  if(!has_x) return 1;
  if(!sheet_open_where(f, wp, &level, &shown, &same, &sh)) return 1;
  if(same && !new_view) return 1;
  /* issue 2297: a line of a file that Tools > `Replay action log...` is running (replay_quit(live),
   * xschem.tcl; the line is called at the top, `info level` 0) is asked as a hand is. It was
   * not, and where the window in front shows `f` it made a second view of the sheet with no
   * word: the later lines were carried out in the new view. The case where ANOTHER window
   * shows the file was always asked of a replay too, by each road's own code; at Cancel the
   * road stops the replay (replay_tab_stop(), scheduler.c). */
  if(strcmp(tcleval("already_open_by_hand"), "1")) {
    const char *live = Tcl_GetVar(interp, "replay_quit(live)", TCL_GLOBAL_ONLY);
    int line_of_replay = 0;
    if(live && atoi(live) && Tcl_EvalEx(interp, "info level", -1, 0) == TCL_OK)
      line_of_replay = !atoi(Tcl_GetStringResult(interp));
    Tcl_ResetResult(interp);
    if(!line_of_replay) return 1;
  }
  return already_open_box(f);
}

/* issue 1954 -- THE BOX: ONE QUESTION, ONE TEXT (the ruling of 7 December). It puts the question
 * up with the words of already_open_words (xschem.tcl): where the sheet is open and what is at
 * stake. Returns 1 for OK, 0 for Cancel (and for a box that could not come up). It decides nothing
 * about WHO is asked: the older case's five places (ask_new_file(), the `load` and `load_new_window`
 * branches of the dispatcher, create_new_window(), create_new_tab()) call it exactly where they
 * called tk_messageBox before the issue, and already_open_ask() above calls it for the two new
 * cases. The lines those places print without a display are theirs and are as they were. */
int already_open_box(const char *f)
{
  char wp[WINDOW_PATH_SIZE];
  char tail[WINDOW_PATH_SIZE + 40];
  char showing[PATH_MAX];
  const char *sh;
  int level, shown, same;
  if(!sheet_open_where(f, wp, &level, &shown, &same, &sh)) {
    /* the caller found a holder and this did not: say the least that is true */
    my_strncpy(wp, ".drw", S(wp)); shown = 1; same = 0; sh = f;
  }
  my_strncpy(showing, sh, S(showing));
  my_snprintf(tail, S(tail), "%s %d %d", wp, shown, same);
  tcl_call("already_open_question", f, showing, tail);
  return !strcmp(tclresult(), "ok");
}

/* win_path: .drw for main (first) window, .x1.drw, ... for additional windows */
static int switch_window(int *window_count, const char *win_path, int tcl_ctx)
{
  int n;
  char my_win_path[80];
  Tk_Window tkwin=NULL;
  dbg(1, "switch_window(): win_path=%s tcl_ctx=%d\n", win_path, tcl_ctx);
  if(xctx->semaphore) {
    /* issue 1924: a redraw-only visit that is refused because the current window is busy is
     * OWED to the window that asked (its Expose is not served anywhere else): noted here,
     * paid by windows_redraw_owed() when the busy window is free again */
    if(!tcl_ctx && win_path) {
      n = get_tab_or_window_number(win_path);
      if(n >= 0 && n < MAX_NEW_WINDOWS && save_xctx[n] && save_xctx[n] != xctx) redraw_owed[n] = 1;
    }
    return 1; /* some editing operation ongoing. do nothing */
  }
  if(!win_path) {
    dbg(0, "switch_window(): no filename or window path given\n");
    return 1;
  }
  if(win_path && !strcmp(win_path, "previous")) {
    return 1; /* not used in window interface, only for tabbed interface */
  }
  if(!strcmp(win_path, xctx->current_win_path)) return 0; /* already there */
  n = get_tab_or_window_number(win_path);
  if(n == -1) {
    dbg(0, "new_schematic(\"switch\"...): no window to switch to found: %s\n", win_path);
    return 1;
  }
  /* my_win_path is the WIDGET the context draws on, tested below for existence. The tab in front
   * has none of its own: it is what the main canvas shows. This function is also the redraw-only
   * switch of callback() (`switch_no_tcl_ctx`), which borrows the tab in front for an Expose of
   * the main canvas and goes BACK to that tab after borrowing a separate window; with the tab's
   * own path here both were refused as "has been destroyed" and the context stayed where it was
   * (issue 1720; row F3 of tests/headless/test_close_other_window_1720.tcl holds the way back).
   * A tab that is not in front is refused as before: nothing shows it. */
  if(n == 0 || !strcmp(window_path[n], main_window_ctx_path()))
    my_snprintf(my_win_path, S(my_win_path), ".drw");
  /* else my_snprintf(my_win_path, S(my_win_path), ".x%d.drw", n); */
  else my_snprintf(my_win_path, S(my_win_path), "%s", window_path[n]);
  if(*window_count) {
    /* build my_win_path since win_path can also be a filename */
    dbg(1, "new_schematic(\"switch\"...): %s\n", my_win_path);
    if(has_x) {
      tkwin =  Tk_NameToWindow(interp, my_win_path, mainwindow); /* NULL if win_path not existing */
      if(!tkwin) {
        dbg(0, "new_schematic(\"switch\",...): Warning: %s has been destroyed\n", win_path);
        return 1;
      }
    }
    /* if window was closed then tkwin == 0 --> do nothing */
    if((!has_x || (tkwin && has_x)) && n >= 0 && n < MAX_NEW_WINDOWS) {

      if(tcl_ctx) tclvareval("save_ctx ", xctx->current_win_path, NULL);
      xctx = save_xctx[n];
      if(tcl_ctx) xctx->click_cycle.on = 0; /* issue 2420: the window changed */
      if(tcl_ctx) {
        tclvareval("restore_ctx ", win_path, NULL);
        tclvareval("housekeeping_ctx", NULL);
      }
      if(tcl_ctx && has_x) tclvareval("reconfigure_layers_button {}", NULL);
      set_modify(-1); /* sets window title */
      note_drw_front(); /* issue 0073: track the tab now shown on .drw */
      return 0;
    } else return 1;
  }
  dbg(0, "No additional windows are present\n");
  return 0;
}

/* THE FULL-SCREEN STATE AND THE BARS BELONG TO A FRAME (issue 2347). Three things say how a
 * frame stands: the Tcl variables `fullscreen` (the step) and `toolbar_visible`, kept per
 * context, and xctx->menu_removed (the bars the step took off). The main window's frame is
 * shared by its tabs; a window of its own (a second window, a detached tab, a Waveforms
 * window, an ASE-L session window) has its own. For the context that is current the three
 * are the variables and xctx->menu_removed. For the main window while a window of its own
 * is current they are those of the tab in front, as that tab was saved when it was left:
 * this gives them (1), or answers 0 where the main window shows no tab that is saved (then
 * nothing is handed). Asked BEFORE the context changes. */
static int main_frame_state(int *menu_removed, int *fullscreen, int *toolbar_visible)
{
  int f = get_tab_or_window_number(main_window_ctx_path());

  if(f < 0 || f >= MAX_NEW_WINDOWS || !save_xctx[f] || save_xctx[f] == xctx ||
     (save_xctx[f]->top_path && save_xctx[f]->top_path[0])) return 0;
  tclvareval("info exists tctx::", window_path[f], "(fullscreen)", NULL);
  if(tclresult()[0] != '1') return 0;
  *menu_removed = save_xctx[f]->menu_removed;
  tclvareval("set tctx::", window_path[f], "(fullscreen)", NULL);
  *fullscreen = atoi(tclresult());
  tclvareval("expr {[info exists tctx::", window_path[f], "(toolbar_visible)] ? [set tctx::",
             window_path[f], "(toolbar_visible)] : 1}", NULL);
  *toolbar_visible = atoi(tclresult());
  return 1;
}

/* A frame that is made (a new window, a detached tab) begins with its bars and at its own
 * size (issue 2347): this gives the toolbar it is to have, asked while the context it is
 * made from is current. That context's toolbar where it shows one; and where a full-screen
 * step took the bars off there (bit 1 of menu_removed), the toolbar the step took off. */
static int new_frame_toolbar(void)
{
  if(xctx->menu_removed & 2) return 1;
  return tclgetboolvar("toolbar_visible") ? 1 : 0;
}

/* win_path: .drw for main (first) tab, .x1.drw, ... for additional tabs */
static int switch_tab(int *window_count, const char *win_path, int dr)
{
  int n;
  int save_menu_removed = 0, save_fullscreen = 0, save_toolbar_visible = 0, hand_on = 1;
  char new_path[200];
  my_strncpy(new_path, win_path, sizeof(new_path));
  dbg(1, "switch_tab(): win_path=%s\n", win_path);
  if(xctx->semaphore) return 1; /* some editing operation ongoing. do nothing */
  if(!win_path) {
    dbg(0, "switch_tab(): no filename or window path given\n");
    return 1;
  }

  if(win_path && !strcmp(win_path, "previous")) {
    my_strncpy(new_path, tcleval("tab_queue PREVIOUS"), sizeof(new_path));
  }

  if(!strcmp(new_path, xctx->current_win_path)) return 0; /* already there */
  n = get_tab_or_window_number(new_path);
  if(n == -1) {
    dbg(0, "new_schematic(\"switch_tab\"...): no tab to switch to found: %s\n", new_path);
    return 1;
  }
  if(*window_count) {
    dbg(1, "new_schematic() switch_tab: %s\n", new_path);
    /* if no matching tab found --> do nothing */
    if(n >= 0 && n < MAX_NEW_WINDOWS) {
      /* a switch that does not draw, made from a separate window, begins a visit: keep the
       * record of the tab the canvas shows (drw_front_before_visit) */
      if(!dr && xctx->top_path && xctx->top_path[0] && !drw_front_before_visit[0])
        my_strncpy(drw_front_before_visit, drw_front_win, S(drw_front_before_visit));
      tclvareval("save_ctx ", xctx->current_win_path, NULL);
      /* xctx->menu_removed should be unique for all tabs in tabbed interface */
      /* same for tcl vars fullscreen and toolbar_visible */
      /* THE TAB TAKES THE MAIN WINDOW'S STATE, NOT THAT OF THE WINDOW THAT IS LEFT (issue
       * 2347). The three were handed on from whatever context was left. Left from a window
       * of its own (the pointer coming back onto the main window, a Waveforms window, a
       * second window at full screen) the tab was given THAT window's: a main window that
       * showed its drawing area alone read `fullscreen` 0 with its bars off and wanted three
       * presses of the key for its bars, and a main window at its own size read the other
       * window's step and went straight to the drawing area alone. Left from a tab, the
       * three are handed on as they were. Left from a window of its own, they are those of
       * the tab in front (main_frame_state()); where the tab gone to IS the tab in front its
       * own are what restore_ctx brings back, and nothing is handed. */
      if(xctx->top_path && xctx->top_path[0]) {
        hand_on = main_frame_state(&save_menu_removed, &save_fullscreen, &save_toolbar_visible);
        if(hand_on && get_tab_or_window_number(main_window_ctx_path()) == n) hand_on = 0;
      } else {
        save_menu_removed =  xctx->menu_removed;
        save_fullscreen = tclgetintvar("fullscreen");
        save_toolbar_visible = tclgetintvar("toolbar_visible");
      }

      xctx = save_xctx[n];
      xctx->click_cycle.on = 0; /* issue 2420: the tab changed */
      tclvareval("restore_ctx ", new_path, NULL);
      tclvareval("housekeeping_ctx", NULL);

      if(hand_on) {
        xctx->menu_removed = save_menu_removed;
        tclsetintvar("fullscreen", save_fullscreen);
        tclsetintvar("toolbar_visible", save_toolbar_visible);
      }

      if(has_x) tclvareval("reconfigure_layers_button {}", NULL);
      /* tabs share the main canvas; a detached window (non-empty top_path) keeps
       * its own X window (doc/claude/specs/multi_window_detach.md) */
      if(!xctx->top_path || !xctx->top_path[0]) xctx->window = save_xctx[0]->window;
      if(dr) resetwin(1, 1, 1, 0, 0);
      set_modify(-1); /* sets window title */
      if(dr) draw();
      /* A user-visible tab switch (dr!=0) changed the active context; log the activation
       * to the CIW. Internal reshuffles (swap_tabs passes dr==0) are excluded so they do
       * not spam the log. Window activation is logged Tcl-side in the switch_window proc
       * (doc/claude/specs/window_numbering.md). */
      if(dr && has_x) {
        char nwcmd[64];
        my_snprintf(nwcmd, S(nwcmd), "notify_window_active %d", xctx->window_number);
        tcleval(nwcmd);
      }
      tcleval("tab_queue STORE");
      /* issue 0073: track the tab now shown on .drw. A switch that draws ends a visit. */
      if(dr) note_drw_front_drawn(); else note_drw_front();
      if(dr) statusmsg_front_paint(); /* issue 2079: the label shows this tab's own line */
      if(dr) statusmsg_owed_show(); /* issue 2011: a line this tab was given while not in view */
      return 0;
    } else return 1;
  }
  dbg(0, "No tabs are present\n");
  return 0;
}

/* issue 2000: 1 when every place for a window or a tab is taken (the first sheet's place and
 * the MAX_NEW_WINDOWS - 1 beside it), else 0. With `say` set the refusal is said as well, by
 * newwin_no_place (xschem.tcl): the sentence in the Command window and its short form, the
 * way out first, in the status line. A door that would make a new window or tab asks here
 * BEFORE it asks a question, writes an autosave file or drops the selection:
 * create_new_window() and create_new_tab() below (so the ` + ` of the tab row, Ctrl-t, File >
 * Open and the typed `xschem new_schematic create` say it), schematic_in_new_window() and
 * symbol_in_new_window() (actions.c), which then answer that nothing was opened. What needs
 * no place is looked at first and is as it was: a window or tab that already shows the
 * sheet asked for (the question `Already open`, and the way to that tab), and a selection
 * the door opens nothing for. */
int no_place_left(int say)
{
  if(window_count + 1 < MAX_NEW_WINDOWS) return 0;
  if(say) tcleval("catch {newwin_no_place}");
  return 1;
}

/* non NULL and not empty win_path is used to avoid warning for duplicated filenames */
/* dr: 1 : draw
       2 : draw without doing a fullzoom
*/
/* issue 2363: a tab or window made while Tools > `Replay action log...` runs a file is told to
 * the replay with the name and the number the engine gave it (replay_made_note, xschem.tcl):
 * the log's next line may say which name that one had in the session. The number is the
 * window's own (assign_window_number()), which no later tab or window is given again. */
static void replay_made_tell(const char *path)
{
  const char *live = Tcl_GetVar(interp, "replay_quit(live)", TCL_GLOBAL_ONLY);
  char num[32];
  if(!live || !atoi(live) || !path || !path[0]) return;
  my_snprintf(num, S(num), "%d", xctx->window_number);
  tclvareval("catch {replay_made_note {", path, "} ", num, "}", NULL);
}

static void create_new_window(int *window_count, const char *win_path, const char *fname, int dr)
{
  double save_lw = xctx->lw;
  Window win_id = 0LU;
  char toppath[WINDOW_PATH_SIZE];
  char prev_window[WINDOW_PATH_SIZE];
  int i, n, loaded = 0, confirm = 1;

  dbg(1, "new_schematic() create: fname=%s *window_count = %d\n", fname, *window_count);

  if(win_path && win_path[0]) confirm = 0;
  my_strncpy(prev_window,  xctx->current_win_path, S(prev_window));
  if(fname && fname[0] && check_loaded(fname, toppath)) {
    loaded = 1;
    if(confirm) {
      /* issue 2075: with every place taken `Already open` is not asked: its OK could only be
       * refused. The sentence is said (as it was after the box) and nothing else happens. */
      if(no_place_left(1)) {
        dbg(0, "new_schematic(\"create\"...): no more free slots\n");
        return;
      }
      if(has_x) {
        if(!already_open_box(fname)) return; /* issue 1954: asked as before, with the one text */
      }
      else {
        dbg(0, "create_new_window: %s already open: %s\n", fname, toppath);
        return;
      }
    }
  }
  /* issue 2000: the places are counted here: after the look for a window that shows the sheet
   * (that road needs no place and is as it was), before anything else is asked */
  if(no_place_left(1)) {
    dbg(0, "new_schematic(\"create\"...): no more free slots\n");
    return; /* no more free slots */
  }
  /* issue 1954, the new case: no window SHOWS it, but one went down from it (a hand's door only) */
  if(!loaded && confirm && fname && fname[0] && !already_open_ask(fname, 1)) return;
  if(*window_count == 0) {
    for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
      save_xctx[i] = NULL;
      my_strncpy(window_path[i], "", S(window_path[i]));
    }
    save_xctx[0] = xctx; /* save current schematic */
    /* window_path[0] = Tk_NameToWindow(interp, ".drw", mainwindow); */
    my_strncpy(window_path[0], xctx->current_win_path, S(window_path[0]));
  }
  tclvareval("save_ctx ", xctx->current_win_path, NULL);
  (*window_count)++;
  if(has_x) {
    tclvareval("catch {[xschem get top_path].menubar entryconfigure Simulate -background $simulate_bg}", NULL);
    tcleval(".menubar.view entryconfigure {Tabbed interface} -state disabled");
  }
  n = -1;
  for(i = 1; i < MAX_NEW_WINDOWS; ++i) { /* search 1st free slot */
    if(save_xctx[i] == NULL) {
      last_created_window = n = i;
      break;
    }
  }
  if(n == -1) {
    dbg(0, "new_schematic(\"create\"...): no more free slots\n");
    return;
  }
  if(win_path && win_path[0] == '.') {
    my_snprintf(window_path[n], S(window_path[n]), "%s.drw", win_path);
    my_snprintf(toppath, S(toppath), "%s", win_path);
  } else {
    my_snprintf(window_path[n], S(window_path[n]), ".x%d.drw", n);
    my_snprintf(toppath, S(toppath), ".x%d", n);
  }
  /* A NEW WINDOW BEGINS WITH ITS BARS AND AT ITS OWN SIZE (issue 2347). It was given the
   * main window's menu_removed and, through the variables that stood when it was made, the
   * step and the toolbar of the window it was made from: made while that window showed its
   * drawing area alone it read `fullscreen` 2 with its bars on and no toolbar, its first
   * press of the key showed nothing, and set_geom gave it no place of its own. The context
   * it is made from is saved above; from here on the variables are the new window's. */
  if(has_x) {
    tclsetintvar("toolbar_visible", new_frame_toolbar());
    tclsetvar("fullscreen", "0");
    tclvareval("toplevel ", toppath, " -bg {} -width 400 -height 400 -takefocus 0", NULL);
    tclvareval("build_widgets ", toppath, NULL);
    tclvareval("pack_widgets ", toppath, NULL);
    Tk_MakeWindowExist(Tk_NameToWindow(interp, window_path[n], mainwindow));
    win_id = Tk_WindowId(Tk_NameToWindow(interp, window_path[n], mainwindow));
    Tk_ChangeWindowAttributes(Tk_NameToWindow(interp, window_path[n], mainwindow), CWBackingStore, &winattr);
  }
  old_xctx = xctx;
  xctx = NULL;
  alloc_xschem_data(toppath, window_path[n]); /* alloc data into xctx */
  assign_window_number(); /* new editor window: next Cadence-style number */
  xctx->netlist_type = CAD_SPICE_NETLIST; /* for new windows start with spice netlist mode */
  tclsetvar("netlist_type","spice");
  init_pixdata();/* populate xctx->fill_type array that is used in create_gc() to set fill styles */
  save_xctx[n] = xctx;
  dbg(1, "new_schematic() draw, load schematic\n");
  if(has_x) xctx->window = win_id;
  xctx->menu_removed = 0; /* its own frame, its bars on: see above */
  xctx->lw = save_lw; /* preserve line width on new tabs*/
  set_snap(0); /* set default value specified in xschemrc as 'snap' else CADSNAP */
  set_grid(0); /* set default value specified in xschemrc as 'grid' else CADGRID */
  if(has_x) create_gc();
  enable_layers();
  build_colors(0.0, 0.0);
  resetwin(1, 0, 1, 0, 0);  /* resetwin(create_pixmap, clear_pixmap, force, w, h) */
  if(!loaded && !(dr & 2)) {
    xctx->zoom = CADINITIALZOOM;
    xctx->mooz = 1 / CADINITIALZOOM;
    xctx->xorigin = CADINITIALX;
    xctx->yorigin = CADINITIALY;
  } else {
    xctx->zoom = old_xctx->zoom;
    xctx->mooz =old_xctx->mooz;
    xctx->xorigin =old_xctx->xorigin;
    xctx->yorigin =old_xctx->yorigin;
  }
  load_schematic(1, fname, 1, confirm);
  if(!loaded && (dr & 1) && !(dr & 2) ) xctx->pending_fullzoom=1;
  tclvareval("set_bindings ", window_path[n], NULL);
  /* carry the user's custom .drw bindings (e.g. cadence_style_rc) into this new
   * window so its key/mouse shortcuts behave like the main window */
  tclvareval("clone_canvas_bindings .drw ", window_path[n], NULL);
  if(has_x) {
    /* the last word asks set_geom for a place the window keeps: it is not shown at a
     * remembered size that fills the screen and made smaller after (issue 2345) */
    tclvareval("set_geom ", toppath, " [xschem get current_name] 1", NULL);
    tclvareval("size_new_window ", toppath, NULL); /* tame fullscreen new windows */
  }
  tclvareval("set_replace_key_binding ", window_path[n], NULL);
  tclvareval("save_ctx ", window_path[n], NULL);
  tcleval("eval_user_startup_commands");
  /* restore previous context,
   * because the Expose event after new window creation does a context switch prev win -> new win
   *
   * tclvareval("restore_ctx ", prev_window, NULL);
   * new_schematic("switch", prev_window, "", 1);
   */
  tclvareval("housekeeping_ctx", NULL);
  if(has_x) {
    windowid(toppath);
    /* bring the new window to the front so it is not lost behind the launcher /
     * on another monitor (doc/claude/specs/multi_window_detach.md) */
    tclvareval("wm deiconify ", toppath, "; raise ", toppath, NULL);
    /* paint now rather than waiting for an Expose event — some window managers
     * (e.g. WSLg) drop the first Expose, leaving the window blank until the mouse
     * moves over it. Mirror create_new_tab's draw. */
    if(dr & 1) {
      if(xctx->pending_fullzoom) {
        zoom_full(1, 0, 1 + 2 * tclgetboolvar("zoom_full_center"), 0.97);
        xctx->pending_fullzoom = 0;
      } else {
        draw();
      }
    }
    /* focus the CANVAS (.xN.drw), not the toplevel frame — the key bindings live on
     * the canvas, so focusing the frame would swallow CTRL-W/CTRL-Q/f etc. */
    tclvareval("focus -force ", window_path[n], NULL);
  }
  replay_made_tell(window_path[n]); /* issue 2363 */
}

/* non NULL and not empty noconfirm is used to avoid warning for duplicated filenames */
/* dr: 1 : draw
       2 : draw without doing a fullzoom
*/
static void create_new_tab(int *window_count, const char *noconfirm, const char *fname, int dr)
{
  char open_path[WINDOW_PATH_SIZE];
  char nn[WINDOW_PATH_SIZE];
  char win_path[WINDOW_PATH_SIZE];
  double save_lw = xctx->lw;
  int i, loaded = 0, confirm = 1;

  dbg(1, "new_schematic() new_tab, creating...\n");
  if(noconfirm && noconfirm[0]) confirm = 0;
  if(fname && fname[0] && check_loaded(fname, open_path)) {
    loaded = 1;
    if(confirm) {
      /* issue 2075: with every place taken `Already open` is not asked: its OK could only be
       * refused. Where ANOTHER tab shows the sheet the door goes to that tab, as its Cancel
       * did; where only the tab in front shows it, the sentence is said (as it was after the
       * box). Nothing else happens. */
      if(no_place_left(0)) {
        char wp[WINDOW_PATH_SIZE];
        const char *sh;
        int level, shown, same;
        if(sheet_open_where(fname, wp, &level, &shown, &same, &sh) && shown && !same) {
          switch_tab(window_count, wp, 1);
        } else {
          no_place_left(1);
          dbg(0, "new_schematic(\"new_tab\"...): no more free slots\n");
        }
        return;
      }
      if(has_x) {
        if(!already_open_box(fname)) { /* issue 1954: asked as before, with the one text */
          switch_tab(window_count, open_path, 1);
          return;
        }
      }
      else {
        dbg(0, "create_new_tab: %s already open: %s\n", fname, open_path);
        switch_tab(window_count, open_path, 1);
        return;
      }
    }
  }
  /* issue 2000: the places are counted here: after the look for a tab that shows the sheet
   * (going to that tab needs no place and is as it was), before anything else is asked */
  if(no_place_left(1)) {
    dbg(0, "new_schematic(\"new_tab\"...): no more free slots\n");
    return; /* no more free slots */
  }
  /* issue 1954, the new case: no window SHOWS it, but one went down from it (a hand's door only) */
  if(!loaded && confirm && fname && fname[0] && !already_open_ask(fname, 1)) return;
  if(*window_count == 0) {
    for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
      save_xctx[i] = NULL;
      my_strncpy(window_path[i], "", S(window_path[i]));
    }
    save_xctx[0] = xctx; /* save current schematic */
    my_strncpy(window_path[0], xctx->current_win_path, S(window_path[0]));
  }
  tclvareval("save_ctx ", xctx->current_win_path, NULL);
  (*window_count)++;
  if(has_x) {
    tclvareval("[xschem get top_path].menubar entryconfigure Simulate -background $simulate_bg", NULL);
    tcleval(".menubar.view entryconfigure {Tabbed interface} -state disabled");
  }
  for(i = 1; i < MAX_NEW_WINDOWS; ++i) { /* search 1st free slot */
    if(save_xctx[i] == NULL) {
      break;
    }
  }
  if(i >= MAX_NEW_WINDOWS) {
    dbg(0, "new_schematic(\"newtab\"...): no more free slots\n");
    return;
  }
  last_created_window = i;
  /* tcl code to create the tab button */
  my_snprintf(nn, S(nn), "%d", i);
  if(has_x) {
    tclvareval(
      "button ", ".tabs.x", nn, " -padx 2 -pady 0 -takefocus 0 -anchor nw -text Tab2 "
      "-command \"tab_by_hand new_schematic switch .x", nn, ".drw\"", NULL); /* issue 2171: a hand's change of tab is logged */
    tclvareval("bind .tabs.x",nn," <ButtonPress-1> {swap_tabs %X %Y press}", NULL);
    tclvareval("bind .tabs.x",nn," <ButtonRelease-1> {swap_tabs %X %Y release}", NULL);
    tclvareval("bind .tabs.x",nn," <ButtonPress-3> {tab_context_menu %W}", NULL);
    tclvareval(
      "if {![info exists tctx::tab_bg] } {set tctx::tab_bg [",
      ".tabs.x", nn, " cget -bg]}", NULL);
    tclvareval("pack ", ".tabs.x", nn,
      " -before ", ".tabs.add -side left", NULL);
  }
  /*                                   */

  my_snprintf(win_path, S(win_path), ".x%d.drw", i);
  my_strncpy(window_path[i], win_path, S(window_path[i]));
  old_xctx = xctx;
  xctx = NULL;
  alloc_xschem_data("", win_path); /* alloc data into xctx */
  assign_window_number(); /* new editor tab: next Cadence-style number */
  xctx->netlist_type = CAD_SPICE_NETLIST; /* for new windows start with spice netlist mode */
  tclsetvar("netlist_type","spice");
  init_pixdata();/* populate xctx->fill_type array that is used in create_gc() to set fill styles */
  save_xctx[i] = xctx;
  dbg(1, "new_schematic() draw, load schematic\n");
  xctx->window = save_xctx[0]->window;
  /* A NEW TAB IS SHOWN IN THE MAIN WINDOW'S FRAME AND TAKES THAT FRAME'S STATE (issue 2347).
   * It was given the FIRST tab's menu_removed, which is the frame's only while the first
   * tab is the one in front: made from another tab that showed the drawing area alone it
   * read the bars as on, and the step back did not put them back. Made from a tab, the
   * state is that tab's (the variables stand). Made while a window of its own is current,
   * it is that of the tab in front (main_frame_state()), not of that window. */
  if(old_xctx->top_path && old_xctx->top_path[0]) {
    int mr, fs, tv;
    xctx->menu_removed = save_xctx[0]->menu_removed;
    if(main_frame_state(&mr, &fs, &tv)) {
      xctx->menu_removed = mr;
      tclsetintvar("fullscreen", fs);
      tclsetintvar("toolbar_visible", tv);
    }
  } else xctx->menu_removed = old_xctx->menu_removed;
  xctx->lw = save_lw; /* preserve line width on new tabs*/
  set_snap(0); /* set default value specified in xschemrc as 'snap' else CADSNAP */
  set_grid(0); /* set default value specified in xschemrc as 'grid' else CADGRID */
  if(has_x) create_gc();
  enable_layers();
  build_colors(0.0, 0.0);
  resetwin(1, 0, 1, 0, 0);  /* resetwin(create_pixmap, clear_pixmap, force, w, h) */
  tclvareval("housekeeping_ctx", NULL);
  if(!loaded && !(dr & 2)) {
    xctx->zoom = CADINITIALZOOM;
    xctx->mooz = 1 / CADINITIALZOOM;
    xctx->xorigin = CADINITIALX;
    xctx->yorigin = CADINITIALY;
  } else {
    xctx->zoom = old_xctx->zoom;
    xctx->mooz =old_xctx->mooz;
    xctx->xorigin =old_xctx->xorigin;
    xctx->yorigin =old_xctx->yorigin;
  }
  load_schematic(1,fname, 1, confirm);
  if(dr & 1) {
    note_drw_front_drawn(); /* issue 0073: this new tab now owns the shared .drw canvas */
    if(!loaded && !(dr & 2) ) zoom_full(1, 0, 1 + 2 * tclgetboolvar("zoom_full_center"), 0.97); /* draw */
    else draw();
    statusmsg_front_paint(); /* issue 2079: the label shows the new tab's own line */
  }
  tcleval("tab_queue STORE");
  /* xctx->pending_fullzoom=1; */
  replay_made_tell(win_path); /* issue 2363 */
}

/* Detach an existing TAB into its own top-level window. The context (schematic
 * data) is kept and re-homed: a fresh toplevel + canvas widget is built, the
 * context's X window is repointed to it, its GCs and pixmap are recreated against
 * it, and the tab button + tab-queue entry are dropped. Done in the background
 * (operating on the detached context, restoring the active one) so the active tab
 * and the main strip are left untouched. doc/claude/specs/multi_window_detach.md. */
static void detach_tab(int *window_count, const char *win_path)
{
  int n, d_fullscreen, d_toolbar, d_menu_removed;
  int front, m_fullscreen, m_toolbar, m_menu_removed; /* the main frame's, where its front tab goes */
  Window win_id = 0LU;
  char toppath[WINDOW_PATH_SIZE];
  Xschem_ctx *cur, **save_xctx = get_save_xctx();
  char *p;

  if(!win_path || !win_path[0]) { dbg(0, "detach_tab(): no window path given\n"); return; }
  if(!has_x) { dbg(0, "detach_tab(): needs X\n"); return; }
  if(*window_count == 0) { dbg(0, "detach_tab(): no tabs to detach\n"); return; }
  n = get_tab_or_window_number(win_path);
  if(n <= 0) {
    dbg(0, "detach_tab(): main window or unknown tab cannot be detached: %s\n", win_path);
    return;
  }
  if(!save_xctx[n]) { dbg(0, "detach_tab(): empty slot %d\n", n); return; }
  if(save_xctx[n]->top_path && save_xctx[n]->top_path[0]) {
    dbg(0, "detach_tab(): %s is already a window\n", win_path);
    return;
  }
  /* ".x2.drw" -> ".x2" */
  my_strncpy(toppath, win_path, S(toppath));
  if((p = strstr(toppath, ".drw"))) *p = '\0';

  /* is the tab detached the one the main window shows? Asked before the tab strip changes */
  front = (xctx == save_xctx[n]) || !strcmp(main_window_ctx_path(), win_path);
  /* drop the tab button + main-strip queue entry; the context itself is kept */
  tclvareval("delete_tab ", win_path, NULL);
  tclvareval("tab_queue REMOVE ", win_path, NULL);

  /* THE DETACHED TAB IS A WINDOW OF ITS OWN FROM HERE ON: ITS BARS, ITS OWN SIZE (issue
   * 2347). Its bars were built and its settings saved with the variables of the context
   * that is current: detached while the main window showed the drawing area alone it had no
   * toolbar and read `fullscreen` 2 with its bars on. For the making, the variables say
   * what the new frame is to have; they are put back below for the context that stays.
   * WHERE THE TAB DETACHED IS THE ONE IN FRONT, what it carries (the step, the bars taken
   * off, the toolbar) is the MAIN frame's: that goes to the tab the main window shows from
   * here on. Where that tab is itself the current context the variables are the main
   * frame's, and they stay the new window's afterwards. Where a window of its own is current
   * the main frame's three are in that tab's saved record (main_frame_state()), read here
   * before save_ctx writes the new window's over them, and the variables are that window's
   * and are put back for it. It was the other way round: the detached window read the main
   * window's step at its own size with its bars on, and the main window read step 0 behind
   * a frame at full screen with its bars off (three steps to have them back). */
  d_fullscreen = tclgetintvar("fullscreen");
  d_toolbar = tclgetintvar("toolbar_visible");
  d_menu_removed = xctx->menu_removed;
  m_fullscreen = d_fullscreen; m_toolbar = d_toolbar; m_menu_removed = d_menu_removed;
  if(front && xctx != save_xctx[n] && !main_frame_state(&m_menu_removed, &m_fullscreen, &m_toolbar)) front = 0;
  tclsetintvar("toolbar_visible", new_frame_toolbar());
  tclsetvar("fullscreen", "0");

  /* re-home the detached context without disturbing the active tab */
  cur = xctx;
  xctx = save_xctx[n];
  xctx->menu_removed = 0;

  tclvareval("toplevel ", toppath, " -bg {} -width 400 -height 400 -takefocus 0", NULL);
  tclvareval("build_widgets ", toppath, NULL);
  tclvareval("pack_widgets ", toppath, NULL);
  Tk_MakeWindowExist(Tk_NameToWindow(interp, win_path, mainwindow));
  win_id = Tk_WindowId(Tk_NameToWindow(interp, win_path, mainwindow));
  Tk_ChangeWindowAttributes(Tk_NameToWindow(interp, win_path, mainwindow), CWBackingStore, &winattr);

  free_gc();                 /* old GCs were bound to the main window */
  xctx->window = win_id;
  my_strdup(_ALLOC_ID_, &xctx->top_path, toppath);  /* now its own group */
  create_gc();
  enable_layers();
  build_colors(0.0, 0.0);
  resetwin(1, 1, 1, 0, 0);   /* recreate pixmap against the new window */

  tclvareval("set_bindings ", win_path, NULL);
  tclvareval("set_replace_key_binding ", win_path, NULL);
  /* carry the user's custom .drw bindings into the detached window too */
  tclvareval("clone_canvas_bindings .drw ", win_path, NULL);
  /* as in create_new_window(): a place the window keeps */
  tclvareval("set_geom ", toppath, " [xschem get current_name] 1", NULL);
  tclvareval("size_new_window ", toppath, NULL); /* tame fullscreen detached windows */
  set_modify(-1);            /* set the new window's title */
  tclvareval("save_ctx ", win_path, NULL);
  windowid(toppath);
  draw();
  /* map + raise, then focus the CANVAS (not the toplevel frame) so keys reach it */
  tclvareval("wm deiconify ", toppath, "; raise ", toppath, NULL);
  tclvareval("focus -force ", win_path, NULL);

  xctx = cur;                /* restore the active context */
  if(front) {
    /* the tab in front went: the main frame's state to the tab the main window shows now
     * (its saved settings are read when it is made current: switch_tab()) */
    int f = get_tab_or_window_number(main_window_ctx_path());
    if(f >= 0 && f < MAX_NEW_WINDOWS && f != n && save_xctx[f] && save_xctx[f] != cur &&
       !(save_xctx[f]->top_path && save_xctx[f]->top_path[0])) {
      char v[32];
      save_xctx[f]->menu_removed = m_menu_removed;
      my_snprintf(v, S(v), "%d", m_fullscreen);
      tclvareval("if {[array exists tctx::", window_path[f], "]} {set tctx::", window_path[f],
                 "(fullscreen) ", v, "}", NULL);
      my_snprintf(v, S(v), "%d", m_toolbar);
      tclvareval("if {[array exists tctx::", window_path[f], "]} {set tctx::", window_path[f],
                 "(toolbar_visible) ", v, "}", NULL);
    }
  }
  if(cur != save_xctx[n]) { /* the context that stays current has its own two back */
    tclsetintvar("fullscreen", d_fullscreen);
    tclsetintvar("toolbar_visible", d_toolbar);
  }
}

/* THE MARK OF A WALK (issue 1924, the repair of the close pass).
 * The close pass refused a close whenever the window's count (xctx->semaphore) was up. The
 * count is up under every dialog and every foreground wait as well: a simulation started in
 * the foreground, an ASE-L run that is waited for, a file dialog, the text dialog. There the
 * user could always quit or close, and could not any more, and was told of a dialog that
 * was not there. What must not be closed is a window a walk of the hierarchy will come back
 * to. That is this mark, xctx->walk_hold, raised by nothing else: by window_hold()
 * (scheduler.c) for the netlist, hier_psprint, list_hierarchy and hier_instances arms, and
 * around the current-level netlist of the Shift-N key (callback.c), which calls the drivers
 * itself, and by load_schematic() (save.c) while its notice of a file that cannot be opened
 * stands (issue 2400): the load comes back to its window as a walk does.
 * window_walk_end() lowers it on the context window_walk_begin() raised it on,
 * whatever is current by then, if that context is still there: the walks nest, so the
 * contexts are kept in the order they began. */
#define WALK_NEST 32
static Xschem_ctx *walk_ctx[WALK_NEST];
static int walk_depth = 0;

void window_walk_begin(void)
{
  if(walk_depth >= 0 && walk_depth < WALK_NEST) {
    walk_ctx[walk_depth] = xctx;
    if(xctx) xctx->walk_hold++;
  }
  walk_depth++;
}

void window_walk_end(void)
{
  int i;
  Xschem_ctx *c;

  if(walk_depth <= 0) return;
  walk_depth--;
  if(walk_depth >= WALK_NEST) return;
  c = walk_ctx[walk_depth];
  walk_ctx[walk_depth] = NULL;
  if(!c) return;
  if(c != xctx) {
    for(i = 0; i < MAX_NEW_WINDOWS; ++i) if(save_xctx[i] == c) break;
    if(i == MAX_NEW_WINDOWS) return; /* closed meanwhile */
  }
  if(c->walk_hold > 0) c->walk_hold--;
}

/* how many windows are inside a walk: Quit asks before it closes anything (quit_xschem) */
int windows_in_walk(void)
{
  int i, n = 0, seen = 0;

  for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
    if(!save_xctx[i]) continue;
    if(save_xctx[i] == xctx) seen = 1;
    if(save_xctx[i]->walk_hold > 0) n++;
  }
  if(xctx && !seen && xctx->walk_hold > 0) n++;
  return n;
}

/* A WINDOW THAT IS BUSY IS NOT CLOSED (issue 1924).
 * What a user did: Netlist, the alert about a missing schematic is up, and the close button of
 * that same window is pressed, then OK: every xschem window was gone (`free(): invalid
 * pointer`), from the menu and from the `n` key alike. The window's count was up (a command
 * was under way in it and its dialog was waiting), the close took the window from under the
 * command, and the command came back into another one. A raised count never stopped a close.
 * Answers 1, with one line in the session window that says what to do, when `ctx` is inside
 * a walk (walk_hold, above; NOT the count); the caller then closes nothing. Any other window
 * closes as it always did, whatever its count. The line names a dialog only when one is up
 * (the alert of the walk, a box that holds the grab); a walk can also be waiting with none
 * (the conversion of a hierarchical print to pdf), and then the line says to wait.
 * Asked at the very top of destroy_window() and destroy_tab(), and by the `exit` arm of the
 * dispatcher (scheduler.c) before it moves anything: every close of a window or a tab passes
 * one of the three. Rows C of tests/headless/test_netlist_holds_window_1924.tcl. */
int window_close_refused(Xschem_ctx *ctx)
{
  const char *msg = "Close: this window is busy, a dialog of the command under way in it "
                    "is waiting for its answer. Answer the dialog first, then close the window.";

  if(!ctx || !ctx->walk_hold) return 0;
  dbg(1, "window_close_refused(): %s: walk_hold=%d\n", ctx->current_win_path, ctx->walk_hold);
  if(!has_x || tcleval("expr {[winfo exists .alert] || [grab current] ne {}}")[0] != '1')
    msg = "Close: this window is busy, a netlist, a print or a list of its hierarchy is "
          "under way in it. Close the window when that has ended.";
  if(has_x) tclvareval("if {[info procs ciw_echo] ne {}} {ciw_echo {", msg, "} error}", NULL);
  else dbg(0, "%s\n", msg);
  return 1;
}

/* the context a window path names, or NULL */
static Xschem_ctx *window_path_ctx(const char *win_path)
{
  int n;

  if(!win_path) return NULL;
  if(xctx && !strcmp(win_path, xctx->current_win_path)) return xctx;
  n = get_tab_or_window_number(win_path);
  return (n >= 0 && n < MAX_NEW_WINDOWS) ? save_xctx[n] : NULL;
}

/* WHAT A BUSY WINDOW REFUSED IS MADE GOOD WHEN IT IS FREE AGAIN (issue 1924).
 * While a window is held (its count is up) switch_window() refuses the redraw-only visit an
 * Expose of ANOTHER window asks for, and that window keeps what was drawn over it: after a
 * netlist from the menu with its alert, a window that had been covered and uncovered meanwhile
 * stayed unpainted, also after the alert was answered and after the pointer entered it.
 * Each window noted by switch_window() gets one Expose of its whole canvas here, through
 * callback(), which is the engine's own redraw-only visit: there, the saved picture copied to
 * the window, and back. Nothing else is done to it.
 * Not while the current window is still busy (the visit would be refused again and noted
 * again), and not while the current context has no drawing area to come back to.
 * Called by window_release() (scheduler.c). A walk started by a key is still inside callback()
 * when it ends, with that window's count up: its debts stay noted until the next call. */
void windows_redraw_owed(void)
{
  int i, n;
  Xschem_ctx *c;

  if(!has_x || !xctx) {
    memset(redraw_owed, 0, sizeof(redraw_owed));
    return;
  }
  if(xctx->semaphore) return;
  n = get_tab_or_window_number(xctx->current_win_path);
  if(!(xctx->top_path && xctx->top_path[0]) && n > 0 &&
     strcmp(window_path[n], main_window_ctx_path())) return; /* a tab that is not in front */
  for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
    if(!redraw_owed[i]) continue;
    redraw_owed[i] = 0;
    c = save_xctx[i];
    if(!c || c == xctx) continue;
    /* a tab that is not in front has no picture on the screen */
    if(!(c->top_path && c->top_path[0]) && strcmp(window_path[i], main_window_ctx_path())) continue;
    callback(window_path[i], Expose, 0, 0, 0, c->xrect[0].width, c->xrect[0].height, 0);
  }
}

/* ISSUE 2358: whether a Waveforms window took a place in this xschem (it may be closed
 * since). Windows are named by their place, and no line of the session log opens a Waveforms
 * window: from the first of them on, a schematic window or a tab made later has another name
 * when the log is given again in a fresh xschem. The two writers of a window's line
 * (log_front_due(), util.c; tab_line_log, xschem.tcl) end the line with the word `sheet`
 * from then on, and only then: a session that never had a Waveforms window writes its lines
 * as it did. Set where a context is made a Waveforms window (`xschem set wave_viewer 1`). */
static int viewer_took_a_place = 0;
int wave_viewer_was_open(int now) { if(now) viewer_took_a_place = 1; return viewer_took_a_place; }

static void destroy_window(int *window_count, const char *win_path, int dr)
{
  int i, n;
  Xschem_ctx *savectx;
  Xschem_ctx *closectx = NULL; /* issue 1720: the context of the window being closed */
  int other = 0;               /* issue 1720: 1 when that window is not the current one */
  int slot = -1;               /* issue 1720: that window's place in save_xctx[] */
  /* issue 1720: 1 while the UNSAVED prompt of the window in that place is up -- see the guard below */
  static char asking[MAX_NEW_WINDOWS];
  Tk_Window tkwin=NULL;
  if(window_close_refused(window_path_ctx(win_path))) return; /* issue 1924 */
  savectx = xctx;
  if(*window_count) {
    int close = 0;
    dbg(1, "new_schematic() destroy {%s}\n", win_path);
    if(!win_path) {
      dbg(0, "destroy_window(): no window path given\n");
      return;
    }
    /* ISSUE 1720: ask about the window being CLOSED, not about the current one. A window's close
     * button (build_widgets, xschem.tcl) runs `xschem new_schematic destroy <window>` whichever
     * context is current, and the current context follows the pointer onto a CANVAS: from the main
     * window's canvas straight to another window's title bar leaves the main window current. The
     * check below used to read the current context, so that window's own unsaved edit was dropped
     * with no prompt, a clean window was held back by a prompt naming the main window's cell, and a
     * drag still live in it was lost.
     * So the window's own context is made current here, C side and Tcl side, as switch_window()
     * does (the drag's END reads per-window Tcl settings); the tail of this function puts the
     * context that was current back. The current context's Tcl side is saved first: the tail's
     * restore_ctx would otherwise bring back what it held when it was last left (row U1).
     * A path that names no window is refused HERE, before anything is asked: the prompt used to be
     * about the current window, for a close that then found nothing to close (row X1).
     * Bands T, U and X of tests/headless/test_close_other_window_1720.tcl. */
    for(i = 1; i < MAX_NEW_WINDOWS; ++i) {
      if(save_xctx[i] && !strcmp(win_path, window_path[i])) {
        closectx = save_xctx[i];
        slot = i;
        break;
      }
    }
    if(!closectx) {
      /* the refusal says what to type instead (rows X5a, X5b) */
      if(!strcmp(win_path, window_path[0]))
        dbg(0, "new_schematic(\"destroy\", \"%s\"): this is the main window, which this command does not "
               "close; nothing was closed. To close the main window type:  "
               "xschem new_schematic switch %s ; xschem exit closewindow\n", win_path, win_path);
      else
        dbg(0, "new_schematic(\"destroy\", \"%s\"): no open window has this path; nothing was closed. "
               "To list the open windows type:  xschem windows  (the path is the first word of each "
               "entry)\n", win_path);
      return;
    }
    /* issue 1720: this window's UNSAVED prompt is ALREADY UP and its close button was pressed again
     * (a window manager's delete request is not a pointer or key event, so the dialog's grab does
     * not hold it back). The prompt that is up is the answer: nothing is asked twice and nothing is
     * closed from inside it. Without this the nested call closed the window and freed its context,
     * and the call that was waiting on the dialog came back and wrote into the freed context.
     * Band N of tests/headless/test_close_other_window_1720.tcl. */
    if(asking[slot]) return;
    if(sweep_asking) return; /* a question of Quit's sweep is up: see sweep_asking */
    if(closectx != xctx) {
      other = 1;
      if(xctx->current_win_path) tclvareval("save_ctx ", xctx->current_win_path, NULL);
      xctx = closectx;
      tclvareval("restore_ctx ", win_path, " ; housekeeping_ctx", NULL);
    }
    /* issue 1716 G1: closing the window whose fluid drag is live ends the drag first, so the prompt
     * below sees it -- see end_live_fluid_drag() (callback.c). Since issue 1720 that window is the
     * current context here whichever one was current when its close button was pressed. */
    end_live_fluid_drag();
    if(hierarchy_modified() && has_x) { /* this window's level OR a dirty ancestor (deep-close guard) */
      /* issue 1720: as destroy_all_windows() does, no context switch while the dialog is shown:
       * xctx must still be this window when it answers (row X2); a window that stays takes input
       * again afterwards (row X3) */
      closectx->semaphore++;
      asking[slot] = 1;
      ask_drop_unsaved();
      asking[slot] = 0;
      /* ANOTHER door closed this window while its prompt was up (no pointer or key gets through
       * the dialog's grab, a script does: `xschem new_schematic destroy_all force`). Its context is
       * freed and that door left a live context current: nothing more is read or written here.
       * Row N3 of tests/headless/test_close_other_window_1720.tcl. */
      if(save_xctx[slot] != closectx) {
        Tcl_ResetResult(interp);
        return;
      }
      /* THE CONTEXT THIS CALL GOES BACK TO was closed while the prompt was up: a third window, the
       * current one when this window's close button was pressed, closed by its own close button (a
       * window manager's delete request passes the dialog's grab). savectx then pointed at a freed
       * context and the tail below made it current: xschem died on either answer. The window the
       * question was about takes its place, as if it had been the current one all along: after
       * Cancel it stays current, and after OK the tail goes where a close of the current window
       * goes (the tab last visited, else the main window). Going to the main window's first slot
       * instead left the main window on its first tab whichever tab was in front.
       * Row N6 of tests/headless/test_close_other_window_1720.tcl. */
      for(i = 0; i < MAX_NEW_WINDOWS; ++i) if(save_xctx[i] == savectx) break;
      if(i == MAX_NEW_WINDOWS) {
        savectx = closectx;
        other = 0;
      }
      closectx->semaphore--;
      if(strcmp(tclresult(),"ok")==0) close = 1;
    }
    else close = 1;
    Tcl_ResetResult(interp);
    /* issue 1720: a window that stays keeps its Tcl side as it is now: what the drag's end reset
     * (row T5) and whatever was changed in it since it was entered (row U2). The tail's restore_ctx
     * used to bring back what the window held when it was last left, the current window included. */
    if(!close) tclvareval("save_ctx ", win_path, NULL);
    if(close) {
      if(has_x) {
        tkwin =  Tk_NameToWindow(interp, win_path, mainwindow); /* NULL if win_path not existing */
        if(!tkwin) dbg(0, "new_schematic(\"destroy\", ...): Warning: %s has been destroyed\n", win_path);
      }
      n = -1;
      if(!has_x || tkwin) for(i = 1; i < MAX_NEW_WINDOWS; ++i) {
        if(!strcmp(win_path, window_path[i])) {
          n = i;
          break;
        }
      }
      if(n == -1) {
        dbg(0, "new_schematic(\"destroy\"...): no window to destroy found: %s\n", win_path);
        if(!other) return;
        close = 0; /* issue 1720: nothing is closed; the tail puts the context that was current back */
      }
      if(close && tkwin && n >= 1 && n < MAX_NEW_WINDOWS) {
        char *toplevel = NULL;
        /* record the close in the action log / CIW (replays the window close) */
        /* issue 2313: where the window that is closed is not the one in front, this line is
         * written with the context lent to it (above); the session log is told which window
         * is in front, so that its window's line, where one is due, names that one and not
         * the window that goes (log_front_loan(), util.c) */
        /* issue 2358: a Waveforms window's close is no line of the engine. Its place is one no
         * line of the log opens, so in a fresh xschem that name is another window's or
         * nobody's: the line closed a schematic window the session had kept, or stopped the
         * replay. Whatever road closed it, the viewer's own line is written here, which names
         * the window by its session (wviewer::close_line, wave_viewer.tcl). */
        if(!xctx->wave_viewer) {
          log_front_loan(other ? savectx : NULL);
          log_action("xschem new_schematic destroy %s", win_path);
          log_front_loan(NULL);
        } else tclvareval("catch {wviewer::close_line ", win_path, "}", NULL);
        /* delete Tcl context of deleted schematic window */
        tclvareval("delete_ctx ", win_path, NULL);
        xctx = save_xctx[n];
        /* If we are closing the CURRENT window, return to the most-recently-active
         * tab the user came from (tab_queue GET), not unconditionally the main window
         * (issue 0025). Real windows are never stored in tab_queue, so GET is the last
         * tab visited; fall back to main when there is none / it is invalid. Closing a
         * NON-current window leaves savectx (the still-current context) untouched. */
        if(savectx == xctx) {
          char prev_path[WINDOW_PATH_SIZE];
          int prev;
          my_strncpy(prev_path, tcleval("tab_queue GET"), S(prev_path));
          prev = get_tab_or_window_number(prev_path);
          savectx = (prev >= 1 && prev != n && save_xctx[prev]) ? save_xctx[prev] : save_xctx[0];
        }
        if(has_x) {
          tclvareval("winfo toplevel ", win_path, NULL);
          my_strdup2(_ALLOC_ID_, &toplevel, tclresult());
        }
        replay_window_closing(); /* issue 2380: the sheet of a window that goes, for a replay's stop */
        text_unworked_forget(-2); /* issue 1972: the record of a window that closes is let go */
        delete_schematic_data(1);
        save_xctx[n] = NULL;
        if(has_x) {
          Tk_DestroyWindow(Tk_NameToWindow(interp, window_path[n], mainwindow));
          tclvareval("destroy ", toplevel, NULL);
          my_free(_ALLOC_ID_, &toplevel);
        }
        my_strncpy(window_path[n], "", S(window_path[n]));
        (*window_count)--;
        if(has_x && *window_count == 0)
          tcleval(".menubar.view entryconfigure {Tabbed interface} -state normal");
      }
    }
    /* following 3 lines must be done also if window not closed */
    xctx = savectx; /* restore previous schematic or main window if previous destroyed */
    if(xctx->current_win_path)
      tclvareval("restore_ctx ", xctx->current_win_path, " ; housekeeping_ctx", NULL);
    set_modify(-1); /* sets window title */
    /* Redraw the surviving window when the caller asked for it (dr). destroy_tab() always
     * draws at its tail, but destroy_window() historically dropped the dr flag, so closing
     * the main .drw while a detached force-window was open (swap_tabs() then this destroy)
     * left the absorbed schematic's title correct but the canvas stale until a manual
     * resize/zoom/pan — issue 0049 follow-up. The non-tabbed close path passes dr=0 and
     * issues its own draw(), so it is unaffected. */
    if(dr && close) draw();
  } else {
    dbg(0, "new_schematic() destroy_window: there are no additional windows\n");
  }
}

static void destroy_tab(int *window_count, const char *win_path)
{
  int i, n, prev;
  int h_menu_removed = 0, h_fullscreen = 0, h_toolbar_visible = 0;
  if(window_close_refused(window_path_ctx(win_path))) return; /* issue 1924 */
  if(*window_count) {
    int close = 0;
    dbg(1, "new_schematic() destroy_tab\n");

    if(!win_path) {
      dbg(0, "destroy_tab(): no window path given\n");
      return;
    }
    if(strcmp(win_path, xctx->current_win_path)) {
      dbg(0, "new_schematic(\"destroy_tab\", %s): must be in this tab to destroy\n", win_path);
      return;
    }
    if(sweep_asking) return; /* a question of Quit's sweep is up: see sweep_asking */
    /* issue 1783: the tab is looked up BEFORE anything is asked. `xschem new_schematic destroy .drw`
     * with the main window's first tab current used to put the UNSAVED question and, after OK, find
     * no tab to close: the sheet stayed, and since OK removes the "~" (ask_drop_unsaved(), save.c)
     * its backup was gone. A path that names no closable tab is refused here, with what to type
     * instead. Row X7 of tests/headless/test_close_other_window_1720.tcl. */
    n = -1;
    for(i = 1; i < MAX_NEW_WINDOWS; ++i) {
      if(!strcmp(win_path, window_path[i])) {
        n = i;
        break;
      }
    }
    if(n == -1) {
      if(!strcmp(win_path, window_path[0]))
        dbg(0, "new_schematic(\"destroy\", \"%s\"): this is the main window's first tab, which this command "
               "does not close; nothing was closed. To close it type:  xschem exit closewindow\n", win_path);
      else
        dbg(0, "new_schematic(\"destroy_tab\"...): no tab to destroy found: %s\n", win_path);
      return;
    }
    end_live_fluid_drag(); /* issue 1716 G1: see end_live_fluid_drag() (callback.c) and destroy_window() */
    if(hierarchy_modified() && has_x) { /* current level OR a dirty ancestor (deep-close guard) */
      ask_drop_unsaved();
      if(strcmp(tclresult(),"ok")==0) close = 1;
    }
    else close = 1;
    Tcl_ResetResult(interp);
    if(close) {
      char new_path[200];
      n = -1;
      for(i = 1; i < MAX_NEW_WINDOWS; ++i) {
        if(!strcmp(win_path, window_path[i])) {
          n = i;
          break;
        }
      }
      if(n == -1) {
        dbg(0, "new_schematic(\"destroy_tab\"...): no tab to destroy found: %s\n", win_path);
        return;
      }

      /* THE TAB THAT STAYS TAKES THE MAIN WINDOW'S STATE FROM THE TAB THAT CLOSES (issue
       * 2347). The tab that closes is the one in front and current: the three it has are
       * the frame's. The tab that stays was brought back with those it had when it was last
       * left: closed at the drawing area alone, it read `fullscreen` 0 with the bars off. */
      h_menu_removed = xctx->menu_removed;
      h_fullscreen = tclgetintvar("fullscreen");
      h_toolbar_visible = tclgetintvar("toolbar_visible");
      my_strncpy(new_path, tcleval("tab_queue PREVIOUS"), S(new_path));
      tcleval("tab_queue REMOVE"); /* clear current tab from queue */
      if(n >= 1 && n < MAX_NEW_WINDOWS) {
        /* issue 2292: THE TAB'S OWN LINE STANDS BEFORE THE CLOSE'S, WHICHEVER DOOR CLOSES. The
         * close's line closes the tab of its name only where that tab is in front, and a tab
         * comes in front by roads that write no line (the product's own switch, a script's):
         * the log held the close's line alone and, given again, closed nothing. The line of
         * the tab that is closed, with its sheet, is written here, the one place every close
         * of a tab but the main window's passes (tab_line_log, xschem.tcl; the main window's
         * own sheet: the `exit` branch of the dispatcher, scheduler.c). Below the tab's top
         * level the line names the place alone. Where the close wrote a way up, the tab's
         * line stands before it and none is written here (tab_line_way_up, xschem.tcl). */
        tcleval(xctx->currsch > 0 ? "catch {tab_line_log 1}" : "catch {tab_line_log}");
        /* record the close in the action log / CIW (replays the tab close) */
        log_action("xschem new_schematic destroy %s", win_path);
        tclvareval("delete_ctx ", win_path, NULL);
        tclvareval("delete_tab ", win_path, NULL);
        xctx = save_xctx[n];
        replay_window_closing(); /* issue 2380: the sheet of a tab that goes, for a replay's stop */
        text_unworked_forget(-2); /* issue 1972: the record of a tab that closes is let go */
        delete_schematic_data(1);
        save_xctx[n] = NULL;
        my_strncpy(window_path[n], "", S(window_path[n]));
        /* delete Tcl context of deleted schematic window */
        (*window_count)--;
        if(*window_count == 0) tcleval(".menubar.view entryconfigure {Tabbed interface} -state normal");
      }

      
      prev = get_tab_or_window_number(new_path);
      if(prev == -1) prev = 0;
      xctx = save_xctx[prev]; /* restore previous or main (.drw) schematic */


      /* seems unnecessary; previous tab save_pixmap was not deleted */
      /* resetwin(1, 0, 0, 0, 0); */ /* create pixmap.  resetwin(create_pixmap, clear_pixmap, force, w, h) */

      if(xctx->current_win_path)
         tclvareval("restore_ctx ", xctx->current_win_path, " ; housekeeping_ctx", NULL);
      if(!xctx->top_path || !xctx->top_path[0]) { /* a tab of the main window: see above */
        xctx->menu_removed = h_menu_removed;
        tclsetintvar("fullscreen", h_fullscreen);
        tclsetintvar("toolbar_visible", h_toolbar_visible);
      }
      resetwin(1, 1, 1, 0, 0);
      set_modify(-1); /* sets window title */
      tcleval("tab_queue STORE");
      note_drw_front_drawn(); /* issue 0073: the surviving tab now owns the shared .drw canvas */
      draw();
      statusmsg_front_paint(); /* issue 2079: the label shows the line of the tab now in front */
      statusmsg_owed_show(); /* issue 2011: a line the tab now in front was given while not in view */
    }
  } else {
    dbg(0, "new_schematic() destroy_tab: there are no additional tabs\n");
  }
}

/* keep: NULL, or the path of one window that is neither asked about nor closed (made for Quit,
 * issue 1783; since issue 1978 Quit asks about every sheet first, quit_ask_all in xschem.tcl,
 * and comes here forced, with no window kept) */
static void destroy_all_windows(int *window_count, int force, const char *keep)
{
  int i;
  Xschem_ctx *savectx;
  Tk_Window tkwin=NULL;
  savectx = xctx;
  if(*window_count) {
    int close;
    dbg(1, "new_schematic() destroy_all\n");
    /* issue 1720: the context left current keeps its Tcl side. The restore_ctx at the tail used to
     * bring back what it held when it was last LEFT, so a per-window setting changed since then was
     * lost by a Quit that was cancelled -- see destroy_window(). Row U3.off of
     * tests/headless/test_close_other_window_1720.tcl. */
    if(xctx->current_win_path) tclvareval("save_ctx ", xctx->current_win_path, NULL);
    for(i = 1; i < MAX_NEW_WINDOWS; ++i) {
      if(keep && !strcmp(window_path[i], keep)) continue;
      if(window_path[i][0]) {
        if(has_x) {
          tkwin = Tk_NameToWindow(interp, window_path[i], mainwindow); /* NULL if win_path not existing */
        }
        if(has_x && !tkwin) dbg(0, "new_schematic(\"switch\",...): Warning: %s has been destroyed\n", window_path[i]);
        else {
          xctx = save_xctx[i];
          close = 0;
          /* issue 1716 G1: a window whose fluid drag was left LIVE (an 'm' move, then a click into
           * another window and a Quit there) reads clean while its shapes are moved on screen; end
           * the drag as its release would, so the prompt below asks about it (end_live_fluid_drag(),
           * callback.c). Not when forced: the caller has answered already. */
          if(!force) end_live_fluid_drag();
          xctx->semaphore++; /* to avoid context switches when dialog below is shown */
          /* reset old focused window so callback() will force repaint on expose events */
          dbg(1, "destroy_all_windows(): top_path=%s\n", xctx->top_path);
          if(!force && hierarchy_modified() && has_x) { /* current level OR a dirty ancestor */
            sweep_asking++;
            ask_drop_unsaved();
            sweep_asking--;
            if(strcmp(tclresult(),"ok")==0) close = 1;
          }
          else close = 1;
          xctx->semaphore--;
          Tcl_ResetResult(interp);
          if(close) {
            char *toplevel = NULL;
            if(has_x) {
              tclvareval("winfo toplevel ", window_path[i], NULL);
              my_strdup2(_ALLOC_ID_, &toplevel, tclresult());
              dbg(1, "toplevel=%s\n", toplevel);
              tclvareval("store_geom ", toplevel, " [xschem get current_name]", NULL);
            }
            /* set saved ctx to main window if previous is about to be destroyed */
            if(savectx == save_xctx[i]) {
              savectx = save_xctx[0];
              dbg(1, "setting savectx to xctx[0]: current saved context=%s, i=%d\n", savectx->current_win_path, i);
            }
            text_unworked_forget(-2); /* issue 1972: the record of a window that closes is let go */
            delete_schematic_data(1);
            save_xctx[i] = NULL;
            if(has_x) {
              Tk_DestroyWindow(Tk_NameToWindow(interp, window_path[i], mainwindow));
              tclvareval("destroy ", toplevel, NULL);
              my_free(_ALLOC_ID_, &toplevel);
            }
            /* delete Tcl context of deleted schematic window */
            tclvareval("delete_ctx ", window_path[i], NULL);
            my_strncpy(window_path[i], "", S(window_path[i]));
            (*window_count)--;
            if(has_x && *window_count == 0)
               tcleval(".menubar.view entryconfigure {Tabbed interface} -state normal");
          }
        }
      }
    }
    /* following 3 lines must be done also if windows not closed */
    xctx = savectx; /* restore previous schematic or main if old is destroyed */
    if(xctx->current_win_path)
      tclvareval("restore_ctx ", xctx->current_win_path, " ; housekeeping_ctx", NULL);
    set_modify(-1); /* sets window title */
  }
}

static void destroy_all_tabs(int *window_count, int force, const char *keep) /* keep: see destroy_all_windows() */
{
  int i;
  Xschem_ctx *savectx;
  savectx = xctx;
  if(*window_count) {
    int close;
    dbg(1, "new_schematic() destroy_all_tabs\n");
    /* issue 1720: the tab left current keeps its Tcl side -- see destroy_all_windows() (row U3.on) */
    if(xctx->current_win_path) tclvareval("save_ctx ", xctx->current_win_path, NULL);
    for(i = 1; i < MAX_NEW_WINDOWS; ++i) {
      if(keep && !strcmp(window_path[i], keep)) continue;
      if(window_path[i][0]) {
        xctx = save_xctx[i];
        close = 0;
        /* issue 1716 G1: a tab left with its fluid drag LIVE (an 'm' move, a click on another tab,
         * Quit there): see destroy_all_windows() */
        if(!force) end_live_fluid_drag();
        /* reset old focused window so callback() will force repaint on expose events */
        if(!force && hierarchy_modified() && has_x) { /* current level OR a dirty ancestor */
          sweep_asking++;
          ask_drop_unsaved();
          sweep_asking--;
          if(strcmp(tclresult(),"ok")==0) close = 1;
        }
        else close = 1;
        Tcl_ResetResult(interp);
        if(close) {
          /* delete Tcl context of deleted schematic window */
          tclvareval("delete_ctx ", window_path[i], NULL);
          if(has_x) tclvareval("delete_tab ", window_path[i], NULL);
          /* set saved ctx to main window if previous is about to be destroyed */
          if(savectx == save_xctx[i]) savectx = save_xctx[0];
          text_unworked_forget(-2); /* issue 1972: the record of a tab that closes is let go */
          delete_schematic_data(1);
          save_xctx[i] = NULL;
          my_strncpy(window_path[i], "", S(window_path[i]));
          (*window_count)--;
          if(has_x && *window_count == 0) tcleval(".menubar.view entryconfigure {Tabbed interface} -state normal");
        }
      }
    }
    /* following 3 lines must be done also if windows not closed */
    xctx = savectx; /* restore previous schematic or main if old is destroyed */
    if(xctx->current_win_path)
      tclvareval("restore_ctx ", xctx->current_win_path, " ; housekeeping_ctx", NULL);
    set_modify(-1); /* sets window title */
    draw();
  }
}

/* True if win_path resolves to a context that owns its own top-level window
 * (non-empty top_path), as opposed to a tab that shares the main canvas. Tabs and
 * windows now coexist regardless of the global tabbed_interface flag (Phase 0 +
 * detach), so destroy/switch must route by the TARGET context's kind, not by the
 * global flag — else a real window gets handled by the tab path (which deletes the
 * context but never destroys the toplevel → a zombie window).
 * doc/claude/specs/multi_window_detach.md. */
static int is_window_context(const char *win_path)
{
  int n;
  Xschem_ctx **save_xctx = get_save_xctx();
  if(!win_path || !win_path[0]) return 0;
  n = get_tab_or_window_number(win_path);
  if(n <= 0) return 0;  /* slot 0 is the main window, handled by the normal paths */
  return (save_xctx[n] && save_xctx[n]->top_path && save_xctx[n]->top_path[0]) ? 1 : 0;
}

/* top_path is the path prefix of win_path:
 *
 *  win_path    top_path
 *    ".drw"       ""
 *    ".x1.drw"    ".x1"
 */
int new_schematic(const char *what, const char *win_path, const char *fname, int dr)
{
  int tabbed_interface;
  tabbed_interface = tclgetboolvar("tabbed_interface");
  dbg(1, "new_schematic(): current_win_path=%s, what=%s, win_path=%s\n", xctx->current_win_path, what, win_path);
  /* issue 2400: WHILE A NOTICE HOLDS A WINDOW NO NEW TAB OR WINDOW IS MADE, whoever asks
   * (notice_refuses_new, xschem.tcl, says why and the one sentence) */
  if((!strcmp(what, "create") || !strcmp(what, "create_window")) && has_x &&
     tcleval("notice_refuses_new")[0] == '1') return window_count;
  if(!strcmp(what, "ntabs")) {
    return window_count;
  } else if(!strcmp(what, "create")) {
    if(!tabbed_interface) {
      create_new_window(&window_count, win_path, fname, dr);
    } else {
      create_new_tab(&window_count, win_path, fname, dr);
    }
  } else if(!strcmp(what, "create_window")) {
    /* force a real top-level window regardless of tabbed_interface, so a tab and a
     * detached window can coexist (doc/claude/specs/multi_window_detach.md, Phase 0) */
    create_new_window(&window_count, win_path, fname, dr);
  } else if(!strcmp(what, "detach")) {
    /* tear an existing tab off into its own top-level window
     * (doc/claude/specs/multi_window_detach.md, detach-first reorder) */
    detach_tab(&window_count, win_path);
  } else if(!strcmp(what, "destroy")) {
    /* a real window is always closed by destroy_window (which destroys the
     * toplevel); only true tabs go to destroy_tab — even in tabbed mode */
    if(!tabbed_interface || is_window_context(win_path)) {
      destroy_window(&window_count, win_path, dr);
    } else {
      destroy_tab(&window_count, win_path);
    }
  } else if(!strcmp(what, "destroy_all")) {
    /* win_path: empty asks about each window, `keep:<path>` asks about each but <path>, which is
     * left alone, anything else closes them all unasked (force) */
    const char *keep = (win_path && !strncmp(win_path, "keep:", 5)) ? win_path + 5 : NULL;
    int force = (!keep && win_path && win_path[0]) ? 1 : 0;
    if(!tabbed_interface) {
      destroy_all_windows(&window_count, force, keep);
    } else {
      destroy_all_tabs(&window_count, force, keep);
    }
  } else if(!strcmp(what, "switch")) {
    /* a real window switches like windowed mode (keeps its own X canvas); only pure
     * tabs use switch_tab (shared canvas). Holds even in tabbed mode so windows and
     * tabs can coexist (doc/claude/specs/multi_window_detach.md) */
    int ret;
    if(is_window_context(win_path)) {
      ret = switch_window(&window_count, win_path, 1);
      /* Back in a separate window after a visit to a tab that was not shown: no tab was
       * drawn meanwhile (that would have ended the visit), so the main canvas still shows
       * what it showed before, and the record is put back (drw_front_before_visit, above). */
      if(!ret && drw_front_before_visit[0]) {
        my_strncpy(drw_front_win, drw_front_before_visit, S(drw_front_win));
        drw_front_before_visit[0] = '\0';
      }
    }
    else if(tabbed_interface) ret = switch_tab(&window_count, win_path, dr);
    else ret = switch_window(&window_count, win_path, 1);
    /* Pass 2a: the now-front schematic may (or may not) have blinking highlights; (re)start
     * or cancel its animation tick. The background tab's tick self-terminates on its next
     * fire (its net_hilight_animated query reflects this new front context). */
    net_hilight_anim_update();
    return ret;
  } else if(!strcmp(what, "switch_no_tcl_ctx")) {
    /* ⚠ issue 0848: NO GATE HERE. This used to read
     *     if(!tabbed_interface || is_window_context(win_path)) switch_window(...);
     * with no else, so under the tabbed interface a redraw-only switch to the MAIN
     * window silently did nothing -- is_window_context() returns 0 for slot 0 by
     * design ("slot 0 is the main window, handled by the normal paths"), and there
     * were no normal paths on this arm. The sibling "switch" arm above has the
     * three-way fallback this one was never given.
     *
     * The caller is callback()'s Expose handling: "a temporary switch just to redraw
     * obscured window parts". When it no-ops, callback() carries on believing the
     * switch happened and repaints the WRONG context -- measured with a detached
     * window current and the main window uncovered:
     *     switching window context for redraw ONLY: .x1.drw --> .drw
     *     handle_expose: ctx=.x1.drw ... win=4195017      <- .x1, not .drw
     * so the main window's canvas kept whatever had been drawn over it and was never
     * repainted until something forced a full redraw. That is the "double-click
     * corrupts the schematic window with waveforms" report: the viewer opens over the
     * design window, paints, is stepped aside, and the design window's Expose for the
     * vacated area is serviced against the viewer's context.
     *
     * switch_window(..., tcl_ctx=0) already handles n == 0 (it maps slot 0 to ".drw")
     * and is exactly the tcl-context-free swap this path wants, for tabs and windows
     * alike -- a genuine tab shares the .drw X window, so pointing xctx at it and
     * repainting is correct there too. */
    switch_window(&window_count, win_path, 0);
  } else if(!strcmp(what, "switch_visit")) {
    /* A visit that carries the visited window's own Tcl settings, there and back, for a
     * tab and for a window alike, and nothing of a change of tab (no bar is packed, no
     * tab is raised): the size event of a window that owes a full-screen step its zoom is
     * drawn with that window's settings (handle_window_switching() and callback(),
     * callback.c; issue 2351). Refused, as every switch, while the current window is busy. */
    switch_window(&window_count, win_path, 1);
  }
  return window_count;
}

/* The half of change_linewidth() that computes nothing: the GCs, the selection GCs, the
 * drawing area and the cairo contexts are set for xctx->lw, with xctx->min_lw as it stands. */
static void linewidth_apply(void)
{
  int i, linew;

  linew = XLINEWIDTH(xctx->lw);
  if(has_x) {
    dbg(1, "Line width = %d\n", linew);
    for(i=0;i<cadlayers; ++i) {
      XSetLineAttributes(display, xctx->gc[i], linew, LineSolid, LINECAP , LINEJOIN);
    }
    XSetLineAttributes (display, xctx->gctiled, linew, LineSolid, LINECAP , LINEJOIN);
  }
  sel_style_sync(); /* the selection GCs' widths ride the line width (gc_selhalo = lw + 2 band) */
  if(!xctx->only_probes) {
    xctx->areax1 = -2*INT_LINE_W(xctx->lw);
    xctx->areay1 = -2*INT_LINE_W(xctx->lw);
    xctx->areax2 = xctx->xrect[0].width+2*INT_LINE_W(xctx->lw);
    xctx->areay2 = xctx->xrect[0].height+2*INT_LINE_W(xctx->lw);
    xctx->areaw = xctx->areax2-xctx->areax1;
    xctx->areah = xctx->areay2 - xctx->areay1;
  }
  #if HAS_CAIRO==1
  if(has_x) {
    cairo_set_line_width(xctx->cairo_ctx, linew);
    cairo_set_line_width(xctx->cairo_save_ctx, linew);
  }
  #endif
}

void change_linewidth(double w)
{
  /* choose line width automatically based on zoom */
  dbg(1, "change_linewidth(): w = %g, win_path=%s lw=%g\n", w, xctx->current_win_path, xctx->lw);
  if(w<0. || xctx->lw == -1.0) {
    /* NOT the live cadsnap: the reference length is fixed at the startup snap unless
     * `linewidth_follows_snap` is set, so changing the snap does not restyle the
     * drawing (linewidth_ref_snap, actions.c). */
    double cs = linewidth_ref_snap();
    if(xctx->change_lw)  {
      xctx->lw=xctx->mooz * 0.09 * cs * (1.0 + MAJOR(xctx->min_lw, 1.0) / 4.0);
      if(xctx->lw > 100.) xctx->lw = 100.;
      set_dotsize_from_snap();
    }
  /* explicitly set line width */
  } else {
    xctx->min_lw = (int)w;
    xctx->lw=w;
  }
  linewidth_apply();
}

/* Issue 1916. Give the window a line width and its floor back exactly as they were kept
 * (double lw = xctx->lw; int min_lw = xctx->min_lw; before the thing that moved them).
 * Nothing is computed from the zoom and the floor is not written from the width, which is
 * what change_linewidth(lw) does with a width given by its figure: after a print of one sheet
 * (the dispatcher's `print` branch, create_ps() for a whole sheet) and after a hierarchical
 * print the floor was the width the window had drawn with, and every later zoom computed a
 * thicker line from it, until the session ended. For a caller that changed the line width
 * for its own picture and owes the window the one it had: hier_win_back() (spice_netlist.c),
 * create_ps() and ps_embedded_graph() (psprint.c), the `print` branch (scheduler.c). */
void linewidth_back(double lw, int min_lw)
{
  xctx->min_lw = min_lw;
  xctx->lw = lw;
  linewidth_apply();
}

/* try to create a cairo context so we get better font metric calculation (text bbox)
 * what = 1: create
 * what = 0 : clear */
void create_memory_cairo_ctx(int what)
{
#if HAS_CAIRO==1
  enum { w = 200, h = 150};

  if(what && !xctx->cairo_ctx) {
    xctx->cairo_sfc = cairo_image_surface_create(CAIRO_FORMAT_RGB24, w, h);
    xctx->cairo_ctx = cairo_create(xctx->cairo_sfc);
  }

  if(!what && xctx->cairo_ctx ) {
    cairo_destroy(xctx->cairo_ctx);
    cairo_surface_destroy(xctx->cairo_sfc);
    xctx->cairo_ctx = NULL;
    xctx->cairo_sfc = NULL;
  }
#endif
}

/* clears and creates cairo_sfc, cairo_ctx, cairo_save_sfc, cairo_save_ctx
 * and sets some graphical attributes */
static void resetcairo(int create, int clear, int force_or_resize)
{
  #if HAS_CAIRO==1
  dbg(1, "resetcairo() %d, %d, %d\n", create, clear, force_or_resize);
  if(clear && force_or_resize) {
    /* xctx->cairo_save_sfc is based on pixmap and pixmaps are not resizeable, so on resize
     * we must destroy & recreate everything. xctx->cairo_sfc can be resized using cairo_*_surface_set_size
     * being based on window */
    cairo_destroy(xctx->cairo_save_ctx);
    cairo_surface_destroy(xctx->cairo_save_sfc);
    cairo_destroy(xctx->cairo_ctx);
    cairo_surface_destroy(xctx->cairo_sfc);
    xctx->cairo_save_ctx = NULL;
    xctx->cairo_ctx = NULL;
    xctx->cairo_save_sfc = NULL;
    xctx->cairo_sfc = NULL;
  }
  if(create && force_or_resize) {
    cairo_font_options_t *options;
    options = cairo_font_options_create();
    cairo_font_options_set_antialias(options, CAIRO_ANTIALIAS_FAST);
    cairo_font_options_set_hint_style(options, CAIRO_HINT_STYLE_SLIGHT);
    /***** Create Cairo save buffer drawing area *****/
    #ifdef __unix__
    xctx->cairo_save_sfc = cairo_xlib_surface_create(display, xctx->save_pixmap,
         visual, xctx->xrect[0].width, xctx->xrect[0].height);
    dbg(1, "resetcairo: create cairo_save_sfc: %d %d\n", xctx->xrect[0].width, xctx->xrect[0].height);
    #else
    xctx->cairo_save_sfc = cairo_win32_surface_create_with_dib(CAIRO_FORMAT_RGB24,
         xctx->xrect[0].width, xctx->xrect[0].height);
    #endif
    if(cairo_surface_status(xctx->cairo_save_sfc)!=CAIRO_STATUS_SUCCESS) {
      fprintf(errfp, "ERROR: invalid cairo xcb surface\n");
    }
    xctx->cairo_font =
       cairo_toy_font_face_create(tclgetvar("cairo_font_name"), CAIRO_FONT_SLANT_NORMAL, CAIRO_FONT_WEIGHT_NORMAL);
    /* dbg(0, "1 refcount=%d\n", cairo_font_face_get_reference_count(xctx->cairo_font)); */
    xctx->cairo_save_ctx = cairo_create(xctx->cairo_save_sfc);
    cairo_set_antialias (xctx->cairo_save_ctx, CAIRO_ANTIALIAS_NONE);
    cairo_set_font_face(xctx->cairo_save_ctx, xctx->cairo_font);
    cairo_set_font_size(xctx->cairo_save_ctx, 20);

    cairo_set_font_options(xctx->cairo_save_ctx, options);

    cairo_set_line_join(xctx->cairo_save_ctx, CAIRO_LINE_JOIN_ROUND);
    cairo_set_line_cap(xctx->cairo_save_ctx, CAIRO_LINE_CAP_ROUND);
    /***** Create Cairo main drawing window structures *****/
    #ifdef __unix__
    xctx->cairo_sfc = cairo_xlib_surface_create(display, xctx->window, visual,
        xctx->xrect[0].width, xctx->xrect[0].height);
    #else
    xctx->cairo_sfc = cairo_win32_surface_create_with_dib(CAIRO_FORMAT_RGB24,
        xctx->xrect[0].width, xctx->xrect[0].height);
    #endif
    if(cairo_surface_status(xctx->cairo_sfc)!=CAIRO_STATUS_SUCCESS) {
      fprintf(errfp, "ERROR: invalid cairo surface\n");
    }
    xctx->cairo_ctx = cairo_create(xctx->cairo_sfc);
    cairo_set_antialias (xctx->cairo_ctx, CAIRO_ANTIALIAS_NONE);
    cairo_set_font_face(xctx->cairo_ctx, xctx->cairo_font);
    cairo_set_font_size(xctx->cairo_ctx, 20);
    cairo_set_font_options(xctx->cairo_ctx, options);
    cairo_set_line_join(xctx->cairo_ctx, CAIRO_LINE_JOIN_ROUND);
    cairo_set_line_cap(xctx->cairo_ctx, CAIRO_LINE_CAP_ROUND);
    cairo_font_face_destroy(xctx->cairo_font);
    xctx->cairo_font = NULL;
    cairo_font_options_destroy(options);
    options = NULL;
  }
  #endif /* HAS_CAIRO */
}

/* w and h (if > 0 ) parameters force reset pixmap to w x h, regardless of window size */
void resetwin(int create_pixmap, int clear_pixmap, int force, int w, int h)
{
  unsigned int width = 0, height = 0;
  int status;
  if(has_x) {
    #ifndef __unix__
    HWND hwnd = Tk_GetHWND(xctx->window);
    RECT rct;
    #else
    XWindowAttributes wattr;
    #endif
    dbg(1, "\nresetwin(): %s create=%d, clear=%d, force=%d, w=%d, h=%d\n",
            xctx->current_win_path, create_pixmap, clear_pixmap, force, w, h);
    if(w && h) {
      width = w;
      height = h;
      status = 1;
    } else {
      #ifdef __unix__
      status = XGetWindowAttributes(display, xctx->window, &wattr);
      if(status) {
        width = wattr.width;
        height = wattr.height;
      }
      #else
      status = GetWindowRect(hwnd, &rct);
      if(status) {
        width = rct.right - rct.left;
        height = rct.bottom - rct.top;
      }
      #endif
    }
    if(status) {
       dbg(1, "resetwin(): win_path=%s\n", xctx->current_win_path);
       dbg(1, "resetwin(): create_pixmap=%d, clear_pixmap=%d, force=%d, width=%d, height=%d, pending_fullzoom=%d\n",
           create_pixmap, clear_pixmap, force, width, height, xctx->pending_fullzoom);
      /* if(wattr.map_state==IsUnmapped) return; */
      xctx->areax2 = width + 2 * INT_LINE_W(xctx->lw);
      xctx->areay2 = height + 2 * INT_LINE_W(xctx->lw);
      xctx->areax1 = -2 * INT_LINE_W(xctx->lw);
      xctx->areay1 = -2 * INT_LINE_W(xctx->lw);
      xctx->areaw = xctx->areax2 - xctx->areax1;
      xctx->areah = xctx->areay2 - xctx->areay1;
      /* if no force avoid unnecessary work if no resize */
      if( force || width != xctx->xrect[0].width || height != xctx->xrect[0].height) {
        dbg(1, "resetwin(): create: %d, clear: %d, force: %d, w=%d h=%d\n",
                create_pixmap, clear_pixmap, force, width, height);
        dbg(1, "resetwin(): changing size\n\n");
        xctx->xrect[0].x = 0;
        xctx->xrect[0].y = 0;
        xctx->xrect[0].width = (unsigned short) width;
        xctx->xrect[0].height = (unsigned short) height;
        if(clear_pixmap) {
          resetcairo(0, 1, 1); /* create, clear, force */
          #ifdef __unix__
          XFreePixmap(display,xctx->save_pixmap);
          #else
          Tk_FreePixmap(display, xctx->save_pixmap);
          #endif
          xctx->save_pixmap = 0;
          XFreeGC(display,xctx->gctiled);
        }
        if(create_pixmap) {
          XGCValues gcv;
          unsigned long gcvm;

          #ifdef __unix__
          xctx->save_pixmap = XCreatePixmap(display, xctx->window,
             xctx->xrect[0].width, xctx->xrect[0].height, screendepth);
          #else
          xctx->save_pixmap = Tk_GetPixmap(display, xctx->window,
             xctx->xrect[0].width, xctx->xrect[0].height, screendepth);
          #endif

          if(fix_broken_tiled_fill || !_unix) {
            gcv.function = GXnoop; /* disable all graphic operations with gctiled */
            gcvm = GCFunction;
            xctx->gctiled = XCreateGC(display,xctx->window, gcvm, &gcv); /* noop for gctiled */
            XSetFillStyle(display,xctx->gctiled,FillSolid);
          } else {
            xctx->gctiled = XCreateGC(display,xctx->window,0L, NULL);
            XSetTile(display,xctx->gctiled, xctx->save_pixmap);
            XSetFillStyle(display,xctx->gctiled,FillTiled);
          }

          /* whenever a pixmap is recreated all GC attributes must be reissued */
          resetcairo(1, 0, 1); /* create, clear, force */
          change_linewidth(-1.0);
        }
      }
    }
    /* a full zoom is owed by a window that is being opened (pending_fullzoom) or by a
     * full-screen step (step_fullzoom, issue 2351: see toggle_fullscreen()); one zoom pays
     * what both owe at this size event */
    if((xctx->pending_fullzoom > 0 || xctx->step_fullzoom) && create_pixmap) {
      tcleval("winfo ismapped .");
      /* if window unmapped or size has not been set by wm (width == 1 // height == 1) do not
       * perform the pending full_zoom */
      if(tclresult()[0] == '1' && (width > 1 || height > 1) ) {
        dbg(1, "resetwin(): window mapped, pending_fulzoom: doing zoom_full()\n");
        zoom_full(1, 0, 1 + 2 * tclgetboolvar("zoom_full_center"), 0.97);
        if(xctx->pending_fullzoom > 0) xctx->pending_fullzoom--;
        xctx->step_fullzoom = 0;
      }
    }
    dbg(1, "resetwin(): Window reset\n");
  } /* end if(has_x) */
  else {
    /* in memory cairo_ctx if not already created. For text_bbox() when no X */
    /* does something only if HAS_CAIRO is defined */
    if(clear_pixmap) create_memory_cairo_ctx(0);
    if(create_pixmap) create_memory_cairo_ctx(1);
  }
}

void tclmainloop(void)
{
  while(1) Tcl_DoOneEvent(TCL_ALL_EVENTS);
}

/* ---------------------------------------------------------------------------
 * issue 0663: a failed `source` of xschem.tcl must not walk on into unset
 * variables.
 *
 * THE CLASS. src/xschem.tcl sources fifteen helpers with a BARE `source`
 * (:14568 action_registry ... :14815 alt2_toggle_view) plus one guarded by
 * issue 0658 (:14854 ciw.tcl), and it also makes bare top-level CALLS into
 * helper namespaces (:14569 load_action_table, :16873 wviewer::rawhist_load).
 * A Tcl error anywhere in that file propagates OUT of xschem.tcl, so the REST
 * of the file -- the statusbar widgets, build_widgets, ciw_create, the colour
 * and layer setup -- never runs. source_tcl_file() below then merely PRINTS the
 * error and returns TCL_ERROR, and until this fix Tcl_AppInit DISCARDED that
 * return and walked on into tclgetdoublevar("cairo_font_line_spacing") and its
 * siblings against variables that were never set, then into
 * alloc_xschem_data(), whose strcmp(tclgetvar("undo_type"), "disk") was handed
 * a NULL. SIGSEGV -- and main.c's handler then derefs xctx->sch[xctx->currsch]
 * on a half-initialised xctx and double-faults, which is why the code was 139
 * and not the handler's own exit(1).
 *
 * This is the root cause of issue 0424 (op_annot.tcl lost from the install
 * list: 275 in-tree checks green, the INSTALLED binary dead on arrival), not a
 * relative of it -- 0424 put the file back on the list and left the mechanism
 * alone.
 *
 * THE ANSWER IS (b) ANNOUNCE AND ABORT, not announce-and-continue, and it is a
 * measurement not a preference: src/xschem.tcl sets line_width, undo_type,
 * cairo_font_scale, cairo_font_line_spacing and cadlayers AFTER the bare-source
 * block, and src/xschemrc ships `set undo_type`/`set cadlayers` commented out.
 * So "stop crashing and continue" is a session with cadlayers=0, line_width=0,
 * undo_type NULL, no colour lists, no menus and no bindings -- that can still
 * be told to load and SAVE a schematic, with issue 0619 (ps_colors[cadlayers]
 * over-read) already open in exactly that state. A subtly wrong tool is worse
 * than a refusal. Continuing is also unreachable from C: only running the REST
 * of xschem.tcl sets those defaults, and C cannot resume an aborted
 * Tcl_EvalFile.
 *
 * WHICHEVER OPTION, IT ANNOUNCES (issue 0423's standing objection: a caught
 * failure that is not announced is worse than the crash). The announcement
 * names the FAILING FILE, on stderr and in the durable action log, in ONE line,
 * once. It deliberately calls no Tcl proc: seven of the fifteen helpers are
 * sourced BEFORE ::xschem::notify_log exists, so a Tcl-routed announcement
 * would be silent for exactly the earliest failures.
 *
 * Scope: ONLY the xschem.tcl call site is guarded. The six xschemrc-side
 * source_tcl_file() callers keep their measured, survivable behaviour (a broken
 * xschemrc still exits 0 -- doc/claude/specs/op_annotation.md documents that for
 * PDK procs files), and source_tcl_file() itself is unchanged so its
 * `Tcl_AppInit() error:` block, which tests/headless/full_audit.sh classify()
 * anchors on, stays byte-for-byte.
 *
 * Tests: tests/headless/test_startup_guard_0663.tcl (rows SG0-SG21).
 * --------------------------------------------------------------------------- */

/* Copy s up to (but not including) its first newline into dest[n].
 * THE SEAM that keeps one failure to ONE durable line: log_output()
 * (src/util.c) prefixes EVERY physical line with "#! ", so an announcement
 * carrying a multi-line ::errorInfo would write six-plus durable lines from one
 * failure -- issue 0665's exact shape, which 0663 R5 forbids. */
static void xschem_first_line(const char *s, char *dest, int n)
{
  int i = 0;
  if(n <= 0) return;
  if(s) {
    while(s[i] && s[i] != '\n' && i < n - 1) {
      dest[i] = s[i];
      ++i;
    }
  }
  dest[i] = '\0';
  if(i > 0 && dest[i - 1] == '\r') dest[i - 1] = '\0'; /* a CRLF-terminated helper */
}

/* Write the INNERMOST `(file "F" line N)` frame of ::errorInfo into dest as
 * `F line N`. Measured with tclsh: a helper that RAISES puts the HELPER in that
 * first frame; a helper that is ABSENT never opens, so the first frame is the
 * OUTER file and the helper is named in the error RESULT instead. Carrying both
 * this and the first line of tclresult() is what makes both shapes name the
 * failing file. Falls back to `fallback` plus the interpreter's error line when
 * ::errorInfo carries no file frame at all. */
static void xschem_failed_source_origin(char *dest, int n, const char *fallback)
{
  const char *info, *p, *eol, *q;
  char num[64];
  int flen;

  if(n <= 0) return;
  dest[0] = '\0';
  info = Tcl_GetVar(interp, "errorInfo", TCL_GLOBAL_ONLY);
  p = info ? strstr(info, "(file \"") : NULL;
  if(p) {
    p += 7;                                    /* first char of the file name */
    eol = strchr(p, '\n');
    if(!eol) eol = p + strlen(p);
    q = p;
    while(q < eol && *q != '"') ++q;           /* closing quote of the name */
    if(q < eol) {
      const char *ln = q + 1;                  /* what is left is ` line N)` */
      int k = 0;
      num[0] = '\0';
      while(ln < eol && *ln == ' ') ++ln;
      if(eol - ln > 5 && !strncmp(ln, "line ", 5)) {
        ln += 5;
        while(ln < eol && *ln != ')' && k < (int)sizeof(num) - 1) num[k++] = *ln++;
      }
      num[k] = '\0';
      flen = (int)(q - p);
      if(flen > n - 1) flen = n - 1;
      memcpy(dest, p, (size_t)flen);
      dest[flen] = '\0';
      if(num[0]) {
        char joined[PATH_MAX + 128];
        my_snprintf(joined, S(joined), "%s line %s", dest, num);
        my_strncpy(dest, joined, (size_t)n);
      }
      return;
    }
  }
  #if TCL_MAJOR_VERSION > 8 || (TCL_MAJOR_VERSION == 8 && TCL_MINOR_VERSION >= 6)
  my_snprintf(dest, (size_t)n, "%s line %d", fallback ? fallback : "?",
              Tcl_GetErrorLine(interp));
  #else
  my_snprintf(dest, (size_t)n, "%s", fallback ? fallback : "?");
  #endif
}

/* ONE line, to BOTH sinks: stderr and the durable action log. The log is
 * already open here -- init_action_log() runs from main() BEFORE Tcl_AppInit,
 * and even the segfaulting runs wrote its header. The literal deliberately does
 * NOT begin with "Tcl_AppInit() error" or "FATAL: signal": full_audit.sh's
 * classify() scores a whole suite CRASH on those two line anchors. */
static void xschem_startup_announce(const char *sourced)
{
  char origin[PATH_MAX + 128];
  char cause[512];
  char line[2 * PATH_MAX + 900];

  xschem_failed_source_origin(origin, (int)S(origin), sourced);
  xschem_first_line(tclresult(), cause, (int)S(cause));
  my_snprintf(line, S(line),
    "STARTUP ABORTED: %s did not finish. Failing file: %s. Cause: %s. "
    "The rest of it -- layers, colours, menus, key bindings, undo, the "
    "statusbar -- was never set up, so xschem is exiting instead of running "
    "structurally invalid. See doc/claude/issues/0663.",
    sourced ? sourced : "?", origin, cause);
  fprintf(errfp, "xschem: %s\n", line);
  log_output(1, line);
}

/* Announce, then leave. EXIT_FAILURE matches the sibling interactive-GUI path
 * inside source_tcl_file(), so both halves of the same failure agree. Tcl_Exit
 * runs the exit handler registered in Tcl_AppInit, which no-ops because
 * init_done is still 0, so nothing touches the half-built context. Returning
 * TCL_ERROR from Tcl_AppInit would NOT do: Tcl_MainEx prints
 * "application-specific initialization failed" and walks on into the script
 * with xctx unallocated, and the detach path in main.c discards it entirely. */
static void xschem_startup_abort(const char *sourced)
{
  xschem_startup_announce(sourced);
  fflush(NULL);
  Tcl_Exit(EXIT_FAILURE);
}

/* issue 2190: xschem started off the foreground of a terminal (from a makefile, with its
 * output sent to a file) sends its standard error to nowhere (main()). The start line's print
 * says its lines where the standard error went: on = 1 before the print, 0 after it, and the
 * rest of the session is as it was. Nothing to do where main() kept nothing. */
static int start_line_print_code = 0; /* issue 2190: the start line's print wrote nothing: 1 */
static void start_line_stderr(int on)
{
  #ifdef __unix__
  static int nowhere = -1;
  if(cli_opt_print_stderr < 0) return;
  fflush(stderr);
  if(on) {
    /* issue 2238: as the kept descriptor (main()), this one is never 0, 1 or 2: on a start
     * whose standard input or output is closed a plain dup() takes that number */
    if(nowhere < 0) nowhere = fcntl(STDERR_FILENO, F_DUPFD, 3);
    dup2(cli_opt_print_stderr, STDERR_FILENO);
  } else {
    if(nowhere >= 0) {
      dup2(nowhere, STDERR_FILENO);
      close(nowhere);
      nowhere = -1;
    }
    close(cli_opt_print_stderr);
    cli_opt_print_stderr = -1;
  }
  #endif
}

int Tcl_AppInit(Tcl_Interp *inter)
{
 char fname[PATH_MAX];
 const char *tmp_ptr;
 char *xschem_sharedir=NULL;
 char name[PATH_MAX]; /* overflow safe 20161122 */
 char tmp[2*PATH_MAX+100]; /* 20161122 overflow safe */
#ifndef __unix__
 char install_dir[PATH_MAX] = "";
#endif
 int i;
 double l_width;
 int change_lw;
 struct stat buf;
 int running_in_src_dir;
 int fs;

 char xschemtcl[PATH_MAX];
 char systemlib[PATH_MAX];
 char xschemexec[PATH_MAX];
#ifdef __unix__
 const char* home_buff;
 int found_sharedir = 0;
 char exe_path[PATH_MAX];
#endif
 eval_expr_init_table();
 /* get PWD and HOME */
 if(!getcwd(pwd_dir, PATH_MAX)) {
   fprintf(errfp, "Tcl_AppInit(): getcwd() failed\n");
 }
#ifdef __unix__
 if ((home_buff = getenv("HOME")) == NULL) {
   home_buff = getpwuid(getuid())->pw_dir;
 }
 my_strncpy(home_dir, home_buff, S(home_dir));
#else
  change_to_unix_fn(pwd_dir);
  char *home_buff = getenv("USERPROFILE");
  change_to_unix_fn(home_buff);
  my_strncpy(home_dir, home_buff, S(home_dir));
#endif
 /* set error and exit handlers */
 if(!interp) interp=inter;
 Tcl_Init(interp);
 if(has_x) {
   XSetErrorHandler(err);
   Tk_Init(interp);
   tclsetvar("has_x","1");
 }
 /* mirror --nolog so xschem.tcl can skip the CIW auto-open (issue 0002) */
 tclsetvar("cli_opt_nolog", cli_opt_nolog ? "1" : "0");
 /* mirror --pipe: a session a script is driving through stdin, not a person. Read by
  * startup_quiz::automation (src/startup_quiz.tcl), which must NOT use no_recent_files for
  * this: that one is also set by --norecent, an option a person passes (the PDK launcher
  * has a checkbox for it). */
 tclsetvar("cli_opt_pipe", cli_opt_pipe ? "1" : "0");
 /* mirror --script so a CIW hint can name the rc this launch read (issue 1663's
  * ruling): run in-tree, xschem sources neither ./xschemrc nor ~/.xschem/xschemrc,
  * so for the PDK launcher (--script <pdk>/cadence_style_rc) that file is the rc.
  * Read by xschem::rc_name in xschem.tcl. */
 tclsetvar("cli_opt_script", cli_opt_tcl_script);
 Tcl_CreateExitHandler(tclexit, 0);
#ifdef __unix__
 /* ROBUST XSCHEM_SHAREDIR DETECTION */

 /* Priority 1: XSCHEM_SHAREDIR environment variable */
 if((xschem_sharedir=getenv("XSCHEM_SHAREDIR")) != NULL && !stat(xschem_sharedir, &buf)) {
   tclsetvar("XSCHEM_SHAREDIR", xschem_sharedir);
   found_sharedir = 1;
   dbg(1, "Using environment XSCHEM_SHAREDIR = %s\n", xschem_sharedir);
 }

 /* Priority 2: Executable-relative detection using argv[0] */
 if(!found_sharedir && xschem_executable) {
   /* Use argv[0] for C89 compatibility - more portable than /proc/self/exe */
   if(strchr(xschem_executable, '/')) {
     /* argv[0] contains a path */
     char *last_slash;
     if(xschem_executable[0] == '.' && xschem_executable[1] == '/') { /* './path/to/xschem' was called */
       my_strncpy(exe_path, xschem_executable + 2, sizeof(exe_path)); /* remove ./ */
     } else {
       my_strncpy(exe_path, xschem_executable, sizeof(exe_path));
     }
     last_slash = strrchr(exe_path, '/');
     if(last_slash) {
       *last_slash = '\0'; /* exe_path now contains directory */

       /* Convert relative path to absolute if needed */
       if(exe_path[0] != '/') { /* 'path/to/xschem' was called */
         char abs_path[PATH_MAX];
         my_snprintf(abs_path, sizeof(abs_path), "%s/%s", pwd_dir, exe_path);
         my_strncpy(exe_path, abs_path, sizeof(exe_path));
       }

       /* Check if running from source directory */
       my_snprintf(tmp, S(tmp), "%s/xschem.tcl", exe_path);
       if(!stat(tmp, &buf)) {
         my_snprintf(tmp, S(tmp), "%s/systemlib", exe_path);
         if(!stat(tmp, &buf)) {
           tclsetvar("XSCHEM_SHAREDIR", exe_path);
           found_sharedir = 1;
           dbg(1, "Detected source XSCHEM_SHAREDIR = %s\n", exe_path);
         }
       }

       /* Check installed location (bin/../share/xschem) */
       if(!found_sharedir) {
         last_slash = strrchr(exe_path, '/');
         if(last_slash) {
           *last_slash = '\0'; /* go up one more level (path/to/bin -> path/to) */
         }
         my_snprintf(tmp, S(tmp), "%s/share/xschem/xschem.tcl", exe_path);
         if(!stat(tmp, &buf)) {
           my_snprintf(tmp, S(tmp), "%s/share/xschem/systemlib", exe_path);
           if(!stat(tmp, &buf)) {
             my_snprintf(tmp, S(tmp), "%s/share/xschem", exe_path);
             tclsetvar("XSCHEM_SHAREDIR", tmp);
             found_sharedir = 1;
             dbg(1, "Detected installed XSCHEM_SHAREDIR = %s\n", tmp);
           }
         }
       }
     }
   }
 }

 /* Priority 3: Legacy current directory check */
 if(!found_sharedir && !stat("./xschem.tcl", &buf) && !stat("./systemlib", &buf) && !stat("./xschem", &buf)) {
    tclsetvar("XSCHEM_SHAREDIR",pwd_dir);
    found_sharedir = 1;
    dbg(1, "Using current directory XSCHEM_SHAREDIR = %s\n", pwd_dir);
 }

 /* Priority 4: Compile-time fallback */
 if(!found_sharedir) {
   tclsetvar("XSCHEM_SHAREDIR", XSCHEM_SHAREDIR);
   dbg(1, "Using compile-time XSCHEM_SHAREDIR = %s\n", XSCHEM_SHAREDIR);
 }

 /* build TCL XSCHEM_LIBRARY_PATH from const array of strings xschem_library_path */
 tcleval("set XSCHEM_LIBRARY_PATH {}");
 for(i = 0;; i++) {
   if(!xschem_library_path[i]) break;
   if(i) tcleval("append XSCHEM_LIBRARY_PATH :");
   tclvareval("append XSCHEM_LIBRARY_PATH ", xschem_library_path[i], NULL);
 }

 /* create user conf dir , remove ~ if present */
 my_snprintf(tmp, S(tmp),"regsub {^~/} {%s} {%s/}", USER_CONF_DIR, home_dir);
 tcleval(tmp);
 my_snprintf(user_conf_dir, S(user_conf_dir), "%s", tclresult());
 tclsetvar("USER_CONF_DIR", user_conf_dir);

 /* test if running xschem in src/ dir (usually for testing) */
 my_snprintf(xschemtcl, S(xschemtcl), "%s/%s", tclgetvar("XSCHEM_SHAREDIR"), "xschem.tcl");
 my_snprintf(systemlib, S(systemlib), "%s/%s", tclgetvar("XSCHEM_SHAREDIR"), "systemlib");
 my_snprintf(xschemexec, S(xschemexec), "%s/%s", tclgetvar("XSCHEM_SHAREDIR"), "xschem");
 running_in_src_dir = 0;
 if( !stat(xschemtcl, &buf) && !stat(systemlib, &buf) && !stat(xschemexec, &buf)) {
   running_in_src_dir = 1;

   /* set builtin library path if running in src/ */
   my_snprintf(tmp, S(tmp),
      "set XSCHEM_LIBRARY_PATH %s/xschem_library", user_conf_dir);
   tcleval(tmp);
   my_snprintf(tmp, S(tmp),
      "append XSCHEM_LIBRARY_PATH : [file dirname \"%s\"]/xschem_library/devices",
       tclgetvar("XSCHEM_SHAREDIR"));
   tcleval(tmp);
   my_snprintf(tmp, S(tmp),
      "append XSCHEM_LIBRARY_PATH : [file dirname \"%s\"]/xschem_library/examples",
       tclgetvar("XSCHEM_SHAREDIR"));
   tcleval(tmp);
   my_snprintf(tmp, S(tmp),
      "append XSCHEM_LIBRARY_PATH : [file dirname \"%s\"]/xschem_library/ngspice",
       tclgetvar("XSCHEM_SHAREDIR"));
   tcleval(tmp);
   my_snprintf(tmp, S(tmp),
      "append XSCHEM_LIBRARY_PATH : [file dirname \"%s\"]/xschem_library/ngspice_verilog_cosim",
       tclgetvar("XSCHEM_SHAREDIR"));
   tcleval(tmp);
   my_snprintf(tmp, S(tmp),
      "append XSCHEM_LIBRARY_PATH : [file dirname \"%s\"]/xschem_library/logic",
       tclgetvar("XSCHEM_SHAREDIR"));
   tcleval(tmp);
   my_snprintf(tmp, S(tmp),
      "append XSCHEM_LIBRARY_PATH : [file dirname \"%s\"]/xschem_library/xschem_simulator",
       tclgetvar("XSCHEM_SHAREDIR"));
   tcleval(tmp);
   my_snprintf(tmp, S(tmp),
      "append XSCHEM_LIBRARY_PATH : [file dirname \"%s\"]/xschem_library/generators",
       tclgetvar("XSCHEM_SHAREDIR"));
   tcleval(tmp);
   my_snprintf(tmp, S(tmp),
      "append XSCHEM_LIBRARY_PATH : [file dirname \"%s\"]/xschem_library/inst_sch_select",
       tclgetvar("XSCHEM_SHAREDIR"));
   tcleval(tmp);
   my_snprintf(tmp, S(tmp),
      "append XSCHEM_LIBRARY_PATH : [file dirname \"%s\"]/xschem_library/binto7seg",
       tclgetvar("XSCHEM_SHAREDIR"));
   tcleval(tmp);
   my_snprintf(tmp, S(tmp),
      "append XSCHEM_LIBRARY_PATH : [file dirname \"%s\"]/xschem_library/pcb",
       tclgetvar("XSCHEM_SHAREDIR"));
   tcleval(tmp);
   my_snprintf(tmp, S(tmp),
      "append XSCHEM_LIBRARY_PATH : [file dirname \"%s\"]/xschem_library/rom8k",
       tclgetvar("XSCHEM_SHAREDIR"));
   tcleval(tmp);
   my_snprintf(tmp, S(tmp),
      "append XSCHEM_LIBRARY_PATH : [file dirname \"%s\"]/xschem_library/analyses",
       tclgetvar("XSCHEM_SHAREDIR"));
   tcleval(tmp);
 }
 tclsetintvar("running_in_src_dir", running_in_src_dir);
#else /* windows */
 char *up_hier=NULL, *win_xschem_library_path=NULL;
 #define WIN_XSCHEM_LIBRARY_PATH_NUM 12
 const char *WIN_XSCHEM_LIBRARY_PATH[WIN_XSCHEM_LIBRARY_PATH_NUM] = {
   /*1*/  "xschem_library",
   /*2*/  "xschem_library/devices",
   /*3*/  "examples",  /* See i==2 with WIN_XSCHEM_LIBRARY_PATH_NUM below */
   /*4*/  "ngspice",
   /*5*/  "ngspice_verilog_cosim",
   /*6*/  "logic",
   /*7*/  "xschem_simulator",
   /*8*/  "generators",
   /*9*/  "inst_sch_select",
   /*10*/  "binto7seg",
   /*11*/ "pcb",
   /*12*/ "rom8k" };
 GetModuleFileNameA(NULL, install_dir, MAX_PATH);
 change_to_unix_fn(install_dir);
 size_t dir_len=strlen(install_dir);
 if (dir_len>11)
   install_dir[dir_len-11] = '\0'; /* 11 = remove /xschem.exe */
 /* debugging in Visual Studio will not have bin */
 my_snprintf(tmp, S(tmp), "regexp {bin$} \"%s\"", install_dir);
 tcleval(tmp);
 running_in_src_dir = 0;
 if (atoi(tclresult()) == 0)
 {
   running_in_src_dir = 1; /* no bin, so it's running in Visual studio source directory*/
   my_strdup(_ALLOC_ID_, &up_hier, "../../..");
 }
 else my_strdup(_ALLOC_ID_, &up_hier, "../share/xschem");
 tclsetintvar("running_in_src_dir", running_in_src_dir);
 /* my_strcat(_ALLOC_ID_, &win_xschem_library_path, "."); */
 for (i = 0; i < WIN_XSCHEM_LIBRARY_PATH_NUM; ++i) {
   if (i==2)
   {
     my_free(_ALLOC_ID_, &up_hier);
     if (running_in_src_dir==0)
       my_strdup(_ALLOC_ID_, &up_hier, "../share/doc/xschem");
     else
       my_strdup(_ALLOC_ID_, &up_hier, "../../../xschem_library");
   }
   my_snprintf(tmp, S(tmp),"%s/%s/%s", install_dir, up_hier, WIN_XSCHEM_LIBRARY_PATH[i]);
   if (i > 0) my_strcat(_ALLOC_ID_, &win_xschem_library_path, "\;");
   my_strcat(_ALLOC_ID_, &win_xschem_library_path, tmp);
 }
 my_snprintf(tmp, S(tmp), "set tmp2 {%s}; "
   "while {[regsub {([^/]*\\.*[^./]+[^/]*)/\\.\\./?} $tmp2 {} tmp2]} {}; ", win_xschem_library_path);
 const char *result2 = tcleval(tmp);
 const char *win_xschem_library_path_clean = tclgetvar("tmp2");
 tclsetvar("XSCHEM_LIBRARY_PATH", win_xschem_library_path_clean);
 my_free(_ALLOC_ID_, &win_xschem_library_path);
 my_free(_ALLOC_ID_, &up_hier);
 if ((xschem_sharedir=getenv("XSCHEM_SHAREDIR")) != NULL) {
   if (!stat(xschem_sharedir, &buf)) {
     tclsetvar("XSCHEM_SHAREDIR", xschem_sharedir);
   }
 }
 else {
   if (running_in_src_dir==1) {
     /* pwd_dir can be working directory specified as "Working Directory" in settings */
     my_snprintf(tmp, S(tmp), "%s/../../../src", install_dir);
   }
   else {
     my_snprintf(tmp, S(tmp), "%s/../share/xschem", install_dir);
   }
   tclsetvar("XSCHEM_SHAREDIR", tmp);
 }
 /* create user conf dir */
 my_snprintf(user_conf_dir, S(user_conf_dir), "%s/xschem", home_dir); /* create user_conf root directory first */
 if (stat(user_conf_dir, &buf)) {
   if (!mkdir(user_conf_dir, 0700)) {
     dbg(1, "Tcl_AppInit(): created root directory to setup and create for user conf dir: %s\n", user_conf_dir);
   }
   else {
     fprintf(errfp, "Tcl_AppInit(): failure creating %s\n", user_conf_dir);
     Tcl_Exit(EXIT_FAILURE);
   }
 }
 my_snprintf(user_conf_dir, S(user_conf_dir), "%s/xschem/%s", home_dir, USER_CONF_DIR);
 tclsetvar("USER_CONF_DIR", user_conf_dir);
#endif

 /* create USER_CONF_DIR if it was not installed, also populate it with template xschemrc */
 if(stat(user_conf_dir, &buf)) {
   if(!mkdir(user_conf_dir, 0700)) {
     char srcfile[PATH_MAX];
     char dstfile[PATH_MAX];
     my_snprintf(dstfile, S(dstfile), "%s/xschemrc", user_conf_dir);
     my_snprintf(srcfile, S(srcfile), "%s/xschemrc", tclgetvar("XSCHEM_SHAREDIR"));
     tclvareval("file copy {", srcfile, "} {", dstfile, "}", NULL);
     fprintf(stderr, "Created %s dir with template xschemrc\n", user_conf_dir);
   } else {
    fprintf(errfp, "Tcl_AppInit(): failure creating %s\n", user_conf_dir);
    Tcl_Exit(EXIT_FAILURE);
   }

 }
 fprintf(errfp, "Using run time directory XSCHEM_SHAREDIR = %s\n", tclgetvar("XSCHEM_SHAREDIR"));

 /* ISSUE 1606 -- THE ev_precision WRITE GUARD, AND WHY IT IS INSTALLED HERE AND NOT IN
  * xschem.tcl.
  *
  * Issue 1602 gave the precision DIALOG a validator, `set_ev_precision` in src/xschem.tcl,
  * which accepts 1..71 and refuses anything else with an alert. But the dialog is not the only
  * writer: a user's ~/.xschem/xschemrc line, a `--preinit` script and any later Tcl all write
  * the variable directly, and none of them passed a check. Before issue 1606 bounded the C
  * side, a value of 73 or more killed the editor with unsaved work in it; after 1606 it cannot
  * crash, and the question of what should happen INSTEAD was the user's, recorded as
  * `rule/1606`. THE RULING: clamp to the largest usable value and say so once.
  *
  * WHY A WRITE TRACE RATHER THAN A CHECK AT EACH WRITER. There is no list of writers to fix --
  * anyone's rc file is one. A trace on the variable catches every one of them through a single
  * mechanism, and because it corrects THE VARIABLE ITSELF rather than each reader's copy, the
  * C half and the Tcl half can no longer disagree about the user's number. That disagreement
  * was real: the C side clamps (clamp_prec_g in editprop.c) while src/xschem.tcl's `to_eng`
  * does `format %.${pr}g` on the raw value.
  *
  * WHY HERE. `xschem.tcl` is sourced further down this function, AFTER --preinit and after both
  * xschemrc files, and its default is `set_ne ev_precision 4` -- set-if-not-exists. So a trace
  * defined in xschem.tcl can never see an rc file's write; it would already have happened. This
  * is the last point before the first writer runs, which is why the guard is a self-contained
  * Tcl snippet here instead of a proc in the Tcl layer.
  *
  * THE BOUNDARIES ARE MEASURED, NOT ASSUMED, and two of them are not what "outside 1..71"
  * suggests. Driven on this binary through `to_eng 1234.5`:
  *   ev_precision=0   -> "1k"      -- WORKS, and 0 is DOCUMENTED on the C side as eval_expr's
  *                                    "engineering off" (see clamp_prec_g, which returns any
  *                                    prec <= 0 untouched). So 0 IS LEFT ALONE. Clamping it to
  *                                    1 would silently destroy a working, documented setting.
  *   ev_precision=-1  -> raises `bad field specifier "-"` inside to_eng
  *   ev_precision=abc -> raises `bad field specifier "a"` inside to_eng
  *   ev_precision=71, 72 and 200 all print the same string for that value, because a double's
  *                                    exact decimal expansion is already exhausted by 71 -- so
  *                                    the C/Tcl disagreement above is real but INVISIBLE for
  *                                    many values, which is precisely why it survived.
  * Hence: > 71 clamps to 71; 0 passes; anything to_eng cannot use at all falls back to 4, the
  * shipped default, because there may be no previous good value to keep at startup.
  *
  * IT TELLS ONCE. The message names the value and what was used instead, and goes to stderr,
  * which is the only channel that exists when an rc file is read -- the GUI does not exist yet.
  * A repeat of the SAME offending value says nothing further, so a script writing it in a loop
  * cannot flood the console.
  *
  * Re-entrancy needs no flag: the correcting write re-fires the trace, the corrected value is
  * in range, and the second pass writes nothing. Fenced by section T of
  * tests/headless/test_ev_precision_bound_1606.tcl.
  * Ruling and options: doc/claude/issues/1606-an-unbounded-sprintf-on-ev-precision-aborts-xschem-and-a-config-file-can-set-it.md */
 tcleval(
   "proc ev_precision_guard {args} {\n"
   "  global ev_precision ev_precision_guard_said\n"
   "  set v $ev_precision\n"
   "  set t [string trim $v]\n"
   "  set fix {}\n"
   "  set why {}\n"
   /* ⚠ `[0-9]+`, NOT `[0-9]{1,3}`. set_ev_precision's own regexp bounds the digit run to three
    * to keep a long literal out of `expr` as a bignum, and copying that here was a BUG caught by
    * row B3: a four-digit value like 4000 failed the match, fell into the not-a-number arm and
    * became 4 instead of being clamped to 71. The length test below is what replaces the bound --
    * more than three significant digits is certainly above 71, so it clamps without ever handing
    * the string to scan, and only a run of three or fewer reaches scan, where 999 is the most it
    * can see. `0*` strips leading zeros first, so "0000" is the integer 0 and passes untouched. */
   "  if {[regexp {^0*([0-9]+)$} $t -> d]} {\n"
   "    if {[string length $d] > 3 || [scan $d %d] > 71} {\n"
   "      set fix 71 ; set why \"exceeds the maximum 71\"\n"
   "    }\n"
   "  } else {\n"
   "    set fix 4\n"
   "    set why \"is not a whole number 1-71\"\n"
   "  }\n"
   "  if {$fix eq {}} return\n"
   "  if {![info exists ev_precision_guard_said] || $ev_precision_guard_said ne $v} {\n"
   "    set ev_precision_guard_said $v\n"
   "    puts stderr \"xschem: ev_precision \\\"$v\\\" $why -- using $fix.\"\n"
   "  }\n"
   "  set ev_precision $fix\n"
   "}\n"
   "trace add variable ev_precision write ev_precision_guard\n");

 /* Execute tcl script given on command line with --preinit, before sourcing xschemrc */
 if(cli_opt_preinit_command) {
   tcleval(cli_opt_preinit_command);
 }

 /*                         */
 /*    SOURCE xschemrc file */
 /*                         */
 if(cli_opt_load_initfile) {
   /* get systemwide xschemrc ... */
   if(tclgetvar("XSCHEM_SHAREDIR")) {
     #ifndef __unix__
     if (running_in_src_dir == 1) {
       my_snprintf(name, S(name), "%s/../../XSchemWix/xschemrc", install_dir);
       if (!stat(name, &buf)) {
         fprintf(errfp, "Sourcing %s init file\n", name);
         source_tcl_file(name);
       }
     }
     else {
       my_snprintf(name, S(name), "%s/xschemrc", tclgetvar("XSCHEM_SHAREDIR"));
       if (!stat(name, &buf)) {
         fprintf(errfp, "Tcl_AppInit(): sourcing %s\n", name);
         source_tcl_file(name);
       }
     }
     #else
     my_snprintf(name, S(name), "%s/xschemrc",tclgetvar("XSCHEM_SHAREDIR"));
     if(!stat(name, &buf)) {
       fprintf(errfp, "Sourcing %s init file\n", name);
       source_tcl_file(name);
     }
     #endif
   }
   /* get xschemrc given om cmdline */
   if(cli_opt_rcfile[0]) {
     /* ISSUE 1608: this was `my_snprintf(name, S(name), cli_opt_rcfile)` -- the --rcfile
      * command-line argument AS THE FORMAT STRING, reached before the GUI exists. Driven
      * at 91bb1bd7: `--rcfile '%s'` -> rc 139 SIGSEGV (the %s arm va_arg's a char * nobody
      * pushed, then strlen's it); `--rcfile '%-2000d'` -> "*** buffer overflow detected
      * ***", rc 134; `--rcfile '%nd'` -> "*** %n in writable segments detected ***", rc
      * 134. The twin of the four svgdraw.c sites -- see the comment at svg_font_family's
      * declaration there for why the bound in my_snprintf() does not close this door and
      * "%s" does. Fenced by rows F6, F7 and F8 of
      * tests/headless/test_snprintf_fmt_1608.tcl, which drive `%-2000d`, `%nd` and `%s`
      * through this option and require the name to come back VERBATIM in the `cannot find`
      * message; F9 is their control, a --rcfile naming a file that exists. (An earlier version
      * of this comment cited F3/F4/F6, which are svgdraw.c's rows.) */
     my_snprintf(name, S(name), "%s", cli_opt_rcfile);
     if(stat(name, &buf) ) {
       /* cli_opt_rcfile given on cmdline is not existing */
       fprintf(errfp, "Tcl_AppInit() err 2: cannot find %s\n", name);
       Tcl_ResetResult(interp);
       Tcl_Exit(EXIT_FAILURE);
       return TCL_ERROR;
     }
     else {
       fprintf(errfp, "Sourcing %s init file\n", name);
       source_tcl_file(name);
     }
   }
   else {
     /* source xschemrc in present directory if existing ... */
     if(!running_in_src_dir) {
       my_snprintf(name, S(name), "%s/xschemrc",pwd_dir);
       if(!stat(name, &buf)) {
         fprintf(errfp, "Sourcing %s init file\n", name);
         source_tcl_file(name);
       } else {
         /* ... or look for (user_conf_dir)/xschemrc */
         my_snprintf(name, S(name), "%s/xschemrc", user_conf_dir);
         if(!stat(name, &buf)) {
           fprintf(errfp, "Sourcing %s init file\n", name);
           source_tcl_file(name);
         }
       }
     }
   }
 }
 /* END SOURCING xschemrc */


 /* test again if running xschem in src/ dir after xschemrc settings */
 my_snprintf(xschemtcl, S(xschemtcl), "%s/%s", tclgetvar("XSCHEM_SHAREDIR"), "xschem.tcl");
 my_snprintf(systemlib, S(systemlib), "%s/%s", tclgetvar("XSCHEM_SHAREDIR"), "systemlib");
 my_snprintf(xschemexec, S(xschemexec), "%s/%s", tclgetvar("XSCHEM_SHAREDIR"), "xschem");
 running_in_src_dir = 0;
 if( !stat(xschemtcl, &buf) && !stat(systemlib, &buf) && !stat(xschemexec, &buf)) {
   running_in_src_dir = 1;
 }
 tclsetintvar("running_in_src_dir", running_in_src_dir);
 /* recent-files protection: the recent-views list ($USER_CONF_DIR/recent_files) belongs to the
  * USER; a scripted/automation session must never create/rewrite it. HARD-gated for the whole
  * session by:
  *   --nogui / --pipe  (the headless test harnesses),
  *   --norecent        (explicit opt-out).
  * A --script <file> startup file is NOT hard-gated here: a shipped config/keybinding rc such as
  * cadence_style_rc is routinely launched with `--script` and performs NO programmatic loads, so
  * gating the whole session would freeze the user's recent list for every interactive open that
  * follows (the bug: reopen-last / File>Open Recent stuck on a stale file). Instead recents are
  * suppressed only for the DURATION of the --script body -- where a verify/repro run does its
  * programmatic `xschem load`s -- and restored before the event loop, so loads the human performs
  * afterward record normally. See the source_tcl_file() call below,
  * doc/claude/issues/0119-recent-files-script-leak.md and tests/headless/test_recent_launchlog.sh.
  * xschem.tcl reads this flag when setting update_recent_files, and update_recent_file /
  * update_recent_dir / write_recent_file are all gated on that variable. */
 tclsetintvar("no_recent_files",
   (cli_opt_nogui || cli_opt_pipe || cli_opt_norecent) ? 1 : 0);

 if(!sel_file[0]) {
   my_snprintf(sel_file, S(sel_file), "%s/%s", user_conf_dir, ".selection.sch");
 }

 if(!clip_file[0]) {
   my_snprintf(clip_file, S(clip_file), "%s/%s", user_conf_dir, ".clipboard.sch");
 }

 if(rainbow_colors) tclsetvar("rainbow_colors","1");

 /*                               */
 /*  START LOOKING FOR xschem.tcl */
 /*                               */
 if(!tclgetvar("XSCHEM_SHAREDIR")) {
   fprintf(errfp, "Tcl_AppInit() err 3: cannot find xschem.tcl\n");
   if(has_x) {
     tcleval( "wm withdraw .");
     tcleval(
       "tk_messageBox -icon error -type ok -message \"Tcl_AppInit() err 3: xschem.tcl not found, "
       "you are probably missing XSCHEM_SHAREDIR\"");
   }
   Tcl_ResetResult(interp);
   Tcl_AppendResult(interp, "Tcl_AppInit() err 3: xschem.tcl not found, "
                            "you are probably missing XSCHEM_SHAREDIR",NULL);
   Tcl_Exit(EXIT_FAILURE);
   return TCL_ERROR;
 }
 /*  END LOOKING FOR xschem.tcl   */

 dbg(1, "Tcl_AppInit(): XSCHEM_SHAREDIR=%s  XSCHEM_LIBRARY_PATH=%s\n",
       tclgetvar("XSCHEM_SHAREDIR"),
       tclgetvar("XSCHEM_LIBRARY_PATH") ? tclgetvar("XSCHEM_LIBRARY_PATH") : "<NULL>"
 );
 dbg(1, "Tcl_AppInit(): done step a of xinit()\n");

 /*                                */
 /* CREATE XSCHEM 'xschem' COMMAND */
 /*                                */
 Tcl_CreateCommand(interp, "xschem",   (myproc *) xschem, NULL, NULL);

 dbg(1, "Tcl_AppInit(): done step a1 of xinit()\n");


 /* Execute tcl script given on command line with --tcl */
 if(cli_opt_tcl_command) {
   tcleval(cli_opt_tcl_command);
 }
 /* set tcp port given in cmdline if any */
 if(tcp_port > 0) {
   if(tcp_port < 1024) fprintf(errfp, "please use port numbers >=1024 on command line\n");
   else {
     my_snprintf(name, S(name), "set xschem_listen_port %d", tcp_port);
     tcleval(name);
   }
 }

 if(debug_var==-10) debug_var=0;
 /*                                */
 /*  EXECUTE xschem.tcl            */
 /*                                */
 my_snprintf(name, S(name), "%s/%s", tclgetvar("XSCHEM_SHAREDIR"), "xschem.tcl");
 if(stat(name, &buf) ) {
   fprintf(errfp, "Tcl_AppInit() err 4: cannot find %s\n", name);
   if(has_x) {
     tcleval( "wm withdraw .");
     tcleval(
       "tk_messageBox -icon error -type ok -message \"Tcl_AppInit() err 4: xschem.tcl not found, "
         "installation problem or undefined  XSCHEM_SHAREDIR\"");
   }
   Tcl_ResetResult(interp);
   Tcl_AppendResult(interp, "Tcl_AppInit() err 4: xschem.tcl not found, "
                            "you are probably missing XSCHEM_SHAREDIR\n",NULL);
   Tcl_Exit(EXIT_FAILURE);
   return TCL_ERROR;
 }
 dbg(1, "Tcl_AppInit(): sourcing %s\n", name);
 /* issue 0663: a failed source of xschem.tcl leaves every config variable this
  * function is about to read UNSET. Never walk on -- announce, naming the file
  * that failed, and leave. xschem_startup_abort() does not return. */
 if(source_tcl_file(name) != TCL_OK) xschem_startup_abort(name);
 dbg(1, "Tcl_AppInit(): done executing xschem.tcl\n");
 /*                                */
 /*  END EXECUTE xschem.tcl        */
 /*                                */

 /* resolve absolute pathname of xschem (argv[0]) for future usage */
 my_strdup(_ALLOC_ID_, &xschem_executable, get_file_path(xschem_executable));
 dbg(1, "Tcl_AppInit(): resolved xschem_executable=%s\n", xschem_executable);

 /* get xschem globals from tcl variables set in xschemrc/xschem.tcl */
 cairo_font_line_spacing = tclgetdoublevar("cairo_font_line_spacing");

 if(color_ps==-1)
   color_ps=tclgetboolvar("color_ps");
 else  {
   tclsetboolvar("color_ps", color_ps);
 }
 l_width=tclgetdoublevar("line_width");
 change_lw=tclgetboolvar("change_lw");
 cadlayers=tclgetintvar("cadlayers");
 fix_broken_tiled_fill = tclgetboolvar("fix_broken_tiled_fill");
 fix_mouse_coord = tclgetboolvar("fix_mouse_coord");
 my_snprintf(tmp, S(tmp), "%.16g",CADGRID);
 tclvareval("set_ne cadgrid ", tmp, NULL);
 my_snprintf(tmp, S(tmp), "%.16g",CADSNAP);
 tclvareval("set_ne cadsnap ", tmp, NULL);
 cairo_vert_correct = tclgetdoublevar("cairo_vert_correct");
 nocairo_vert_correct = tclgetdoublevar("nocairo_vert_correct");
 cairo_font_scale = tclgetdoublevar("cairo_font_scale");

 /*                             */
 /*  [m]allocate dynamic memory */
 /*                             */
 alloc_xschem_data("", ".drw");
 assign_window_number(); /* startup main context: the launch untitled.sch is window 3 */

 /* create /tmp/xschem_web_xxx directory for remote objects */
 tmp_ptr = create_tmpdir("xschem_web_");
 if(!tmp_ptr) {
   dbg(0, "xinit(): problems creating /tmp/xschem_web_xxxx dir\n");
 } else {
   my_strncpy(xschem_web_dirname, tmp_ptr, S(xschem_web_dirname));
 }

 /* initialize current schematic name to empty string to avoid gazillion checks in the code for NULL */
 my_strdup2(_ALLOC_ID_, &xctx->sch[xctx->currsch], "");

 xctx->crosshair_layer = tclgetintvar("crosshair_layer");
 if(xctx->crosshair_layer < 0 ) xctx->crosshair_layer = 2;
 if(xctx->crosshair_layer >= cadlayers ) xctx->crosshair_layer = 2;

 /* global context / graphic preferences/settings */
 pixdata=my_calloc(_ALLOC_ID_, cadlayers, sizeof(char*));
 for(i=0;i<cadlayers; ++i)
 {
   pixdata[i]=my_calloc(_ALLOC_ID_, 32, sizeof(char));
 }
 if(has_x) pixmap=my_calloc(_ALLOC_ID_, cadlayers, sizeof(Pixmap));

 my_strncpy(xctx->plotfile, cli_opt_plotfile, S(xctx->plotfile));
 xctx->draw_window = tclgetintvar("draw_window");
 xctx->only_probes = tclgetintvar("only_probes");
 xctx->intuitive_interface = tclgetboolvar("intuitive_interface");

 /* set global variables fetching data from tcl code */

 /* if lvs_netlist is set also use lvs_format for devices netlisting rule if existing */
 if(tclgetboolvar("lvs_netlist"))  my_strdup(_ALLOC_ID_, &xctx->format, "lvs_format");
 else my_strdup(_ALLOC_ID_, &xctx->format, NULL);

 if(cli_opt_netlist_type) {
   xctx->netlist_type = cli_opt_netlist_type;
   set_tcl_netlist_type();
 } else {
   const char *n;
   n = tclgetvar("netlist_type");
   if(!strcmp(n, "spice")) xctx->netlist_type = CAD_SPICE_NETLIST;
   else if(!strcmp(n, "vhdl")) xctx->netlist_type = CAD_VHDL_NETLIST;
   else if(!strcmp(n, "verilog")) xctx->netlist_type = CAD_VERILOG_NETLIST;
   else if(!strcmp(n, "spectre")) xctx->netlist_type = CAD_SPECTRE_NETLIST;
   else if(!strcmp(n, "tedax")) xctx->netlist_type = CAD_TEDAX_NETLIST;
   else if(!strcmp(n, "symbol")) xctx->netlist_type = CAD_SYMBOL_ATTRS;
 }
 init_pixdata();/* populate xctx->fill_type array that is used in create_gc() to set fill styles */
 init_color_array(0.0, 0.0);
 my_snprintf(tmp, S(tmp), "%d",debug_var);
 tclsetvar("debug_var",tmp );
 tclsetvar("menu_debug_var",debug_var ? "1" : "0" );
 if(cli_opt_flat_netlist) {
   tclsetvar("flat_netlist","1");
 }
 /* clip area extends 1 pixel beyond physical xctx->window area */
 /* to avoid drawing clipped rectangle borders at xctx->window edges */
 xctx->areaw = (short unsigned int) tclgetintvar("canvas_width") + 4 * INT_LINE_W(xctx->lw);
 xctx->areah = (short unsigned int) tclgetintvar("canvas_height") + 4 * INT_LINE_W(xctx->lw);
 xctx->areax1 = -2*INT_LINE_W(xctx->lw);
 xctx->areay1 = -2*INT_LINE_W(xctx->lw);
 xctx->areax2 = xctx->areaw-2*INT_LINE_W(xctx->lw);
 xctx->areay2 = xctx->areah-2*INT_LINE_W(xctx->lw);
 xctx->xrect[0].x = 0;
 xctx->xrect[0].y = 0;
 xctx->xrect[0].width = (short unsigned int) tclgetintvar("canvas_width");
 xctx->xrect[0].height = (short unsigned int) tclgetintvar("canvas_height");


 my_strncpy(xctx->file_version, XSCHEM_FILE_VERSION, S(xctx->file_version));
 /* compile_font() needs enabled layers, these are set after xschem.tcl loading completed
  * so we temporarily enable all them here */
 for(i = 0; i < cadlayers; ++i) xctx->enable_layer[i] = 1;
 compile_font();
 /* restore current dir after loading font */
 if(getenv("PWD")) {
   /* $env(PWD) better than pwd_dir as it does not dereference symlinks */
   my_strncpy(xctx->current_dirname, getenv("PWD"), S(xctx->current_dirname));
 } else {
   my_strncpy(xctx->current_dirname, pwd_dir, S(xctx->current_dirname));
 }


 /*                      */
 /*  X INITIALIZATION    */
 /*                      */
 if( has_x ) {
    mainwindow=Tk_MainWindow(interp);
    if(!mainwindow) {
       fprintf(errfp, "Tcl_AppInit() err 6: Tk_MainWindow returned NULL...\n");
       return TCL_ERROR;
    }
    display = Tk_Display(mainwindow);

    #if 0
    #ifdef HAS_XCB
    xcb_conn = XGetXCBConnection(display);
    #endif
    #endif

    tkwindow = Tk_NameToWindow(interp, ".drw", mainwindow);
    Tk_MakeWindowExist(tkwindow);
    xctx->window = Tk_WindowId(tkwindow);
    topwindow = Tk_WindowId(mainwindow);

    dbg(1, "Tcl_AppInit(): drawing window ID=0x%lx\n",xctx->window);
    dbg(1, "Tcl_AppInit(): top window ID=0x%lx\n",topwindow);
    dbg(1, "Tcl_AppInit(): done tkinit()\n");

    screen_number = Tk_ScreenNumber(mainwindow);
    colormap = Tk_Colormap(mainwindow);
    screendepth = Tk_Depth(mainwindow);
    dbg(1, "Tcl_AppInit(): screen depth: %d\n",screendepth);
    visual = Tk_Visual(mainwindow);

    /*
    if (!XMatchVisualInfo(
        display, XDefaultScreen(display), 24, TrueColor, &vinfo)
    ) return fprintf(errfp, "no 32 bit visual\n");
    visual = vinfo.visual;
    */
    dbg(1, "Tcl_AppInit(): done step b of xinit()\n");

    create_gc();

    dbg(1, "Tcl_AppInit(): done step c of xinit()\n");
    if(build_colors(0.0, 0.0)) exit(1);
    dbg(1, "Tcl_AppInit(): done step e of xinit()\n");
    /* xctx->save_pixmap must be created as resetwin() frees it before recreating with new size. */
  }
  resetwin(1, 0, 1, 0, 0);
  if(has_x) {
    #if HAS_CAIRO==1
    /* load font from tcl 20171112 */
    tclsetvar("has_cairo","1");
    #endif
    xctx->min_lw = (int)l_width;
    xctx->change_lw = change_lw;
    if(xctx->change_lw) l_width = -1.0;
    change_linewidth(l_width);
    dbg(1, "Tcl_AppInit(): done xinit()\n");
    /* The drawing window's backing-store attribute. See
     * doc/claude/issues/0413-backing-store-on-the-drawing-window-kills-vcxsrv.md.
     *
     * ⚠⚠ NotUseful, NOT WhenMapped, AND THE DEFAULT IS THE WHOLE FIX. Asking a
     * server for backing store on this window lets a CLIENT KILL THE SERVER:
     * under VcXsrv (21.1.16, -multiwindow, the usual Windows/WSL setup) moving
     * this window inside its toplevel — which is what packing ANY widget to its
     * left or above it does, e.g. the waveform viewer's Ctrl-B Signal Browser —
     * makes VcXsrv's own internal window manager issue a ConfigureWindow that
     * comes back BadMatch, and winMultiWindowWMProc treats that as fatal:
     *
     *   winMultiWindowWMProc - Error code: 8 (Match), Major opcode: 12 (ConfigureWindow)
     *
     * The X server then exits, taking every other client with it. Measured A/B
     * on one binary: WhenMapped kills it every time, NotUseful survives every
     * time, same gesture, same server. Packing to the RIGHT of the window (a
     * resize with no move) and `wm geometry` on the toplevel are both harmless,
     * which is what makes it a *move* bug.
     *
     * ⚠ IT COSTS US NOTHING, which is why this is a fix and not a workaround.
     * XSCHEM double-buffers into xctx->save_pixmap and handle_expose()
     * (callback.c) repaints from it with MyXCopyArea on every Expose — the
     * comment there has said "needed if no backing store available on the
     * server" since 2017. Server-side backing store was only ever a redundant
     * second copy of a buffer we already keep.
     *
     * XSCHEM_BACKING_STORE=1 restores the old request for anyone who wants to
     * measure it; there is deliberately no Tcl preference, because the only
     * thing the old value buys is the crash. */
    winattr.backing_store = NotUseful;
    {
      const char *bs_env = getenv("XSCHEM_BACKING_STORE");
      if(bs_env && bs_env[0] == '1') winattr.backing_store = WhenMapped;
    }
    Tk_ChangeWindowAttributes(tkwindow, CWBackingStore, &winattr);

    dbg(1, "Tcl_AppInit(): sizeof xInstance=%lu , sizeof xSymbol=%lu\n",
             (unsigned long) sizeof(xInstance),(unsigned long) sizeof(xSymbol));

#ifdef __unix__
    dbg(1, "Tcl_AppInit(): xserver max request size: %d\n",
                             (int)XMaxRequestSize(display));
#else
    dbg(1, "Tcl_AppInit(): xserver max request size:\n");
#endif

    set_snap(0); /* set default value specified in xschemrc as 'snap' else CADSNAP */
    set_grid(0); /* set default value specified in xschemrc as 'grid' else CADGRID */
 } /* if(has_x) */
 dbg(1, "Tcl_AppInit(): done X init\n");

/* pass to tcl values of Alt, Shift, COntrol key masks so bind Alt-KeyPress events will work for windows */
#ifndef __unix__
 my_snprintf(tmp, S(tmp), "%d", Mod4Mask);
 tclsetvar("Mod4Mask", tmp);
 my_snprintf(tmp, S(tmp), "%d", Mod1Mask);
 tclsetvar("Mod1Mask", tmp);
 my_snprintf(tmp, S(tmp), "%d", ShiftMask);
 tclsetvar("ShiftMask", tmp);
 my_snprintf(tmp, S(tmp), "%d", ControlMask);
 tclsetvar("ControlMask", tmp);
#endif

 /*  END X INITIALIZATION */
 init_done=1;  /* 20171008 moved before option processing, otherwise xwin_exit will not be invoked */
               /* leaving undo buffer and other garbage around. */
 /*                                                                                  */
 /* Completing tk windows creation (see xschem.tcl, pack_widgets) and event binding */
 /* *AFTER* X initialization done                                                    */
 /*                                                                                  */
 if(has_x) {
   tclsetintvar("tctx::max_new_windows", MAX_NEW_WINDOWS);
   tcleval("pack_widgets");
 }

 fs=tclgetintvar("fullscreen");
 if(fs) {
   tclsetvar("fullscreen", "0");
   tcleval("update");
   toggle_fullscreen(".drw");
 }

 if(tclgetboolvar("case_insensitive")) {
   xctx->case_insensitive = 1;
   xctx->x_strcmp = my_strcasecmp;
 }

 if(tclgetboolvar("show_hidden_texts")) {
   xctx->show_hidden_texts = 1;
 }
 /* S7: honor an `set annot_show ...` done in xschemrc before the first draw. */
 annot_show_sync_cache();

 /*                                */
 /*  START PROCESSING USER OPTIONS */
 /*                                */

 /* set netlist filename. Set also netlist_dir if a path is given */
 if(cli_opt_initial_netlist_name[0]) {
   my_strncpy(xctx->netlist_name, cli_opt_initial_netlist_name, S(cli_opt_initial_netlist_name));
   #ifdef __unix__
   if(strchr(xctx->netlist_name, '/')) {
     char ndir[PATH_MAX + 100];
     my_strncpy(ndir, tcl_call("file dirname", xctx->netlist_name, NULL, NULL), S(ndir));
     tclsetvar("netlist_dir", ndir);
   }
   #endif
 }
 /* set tcl netlist_dir if netlist_dir given on cmdline */
 if(cli_opt_netlist_dir[0]) tclsetvar("netlist_dir", cli_opt_netlist_dir);
 enable_layers();
 /* prefer using env(PWD) if existing since it does not dereference symlinks */
 if(tcleval("info exists env(PWD)")[0] == '1') {
   my_snprintf(pwd_dir, S(pwd_dir), "%s", tclgetvar("env(PWD)"));
 }

 if(cli_opt_diff[0]) {
   my_strncpy(xctx->sch_to_compare, abs_sym_path(cli_opt_diff, ""), S(xctx->sch_to_compare));
   tclsetvar("compare_sch", "1");
 }

 /* must be before source_user_tcl_files, so event bindings defined there
  * will be correctly appended to default bindings */
 tcleval("set_bindings .drw");

 /*                                    */
 /* SOURCE XSCHEMRC SUPPLIED TCL FILES */
 /*                                    */
 tcleval("source_user_tcl_files");

 /*                                                                          */
 /* Execute tcl commands given in tcl variable postinit_commands if existing */
 /*                                                                          */
 tcleval("eval_postinit_commands");

 if(cli_opt_lastclosed) {
    my_strncpy(cli_opt_filename, tcleval("get_lastclosed"), S(cli_opt_filename));
 }

 if(cli_opt_lastopened) {
    my_strncpy(cli_opt_filename, tcleval("get_lastopened"), S(cli_opt_filename));
 }

 /* mirror for an rc run with --script, which runs AFTER this step: the sheet this launch
  * read by itself (named on the command line, or the one --lastopened / --lastclosed gave),
  * as loaded; empty when the window holds the start sheet. Read by
  * cadence::open_launch_sheet (src/cadence_style_rc), issue 1900. */
 tclsetvar("cli_opt_filename", "");
 if(cli_opt_filename[0]) {
    int file_loaded = 1;
    int start_line_batch; /* issue 2238 */
   /* check if local_netlist_dir is set and set netlist_dir accordingly
    * following call is needed since load_schematic() may be called with
    * reset_undo=0 and will not call set_netlist_dir */
   set_netlist_dir(2, NULL);
   #ifdef __unix__
   if(is_from_web(cli_opt_filename)) {
     my_snprintf(fname, S(fname), "%s", cli_opt_filename);
   } else if(cli_opt_filename[0] == '~' && cli_opt_filename[1] == '/') {
     my_snprintf(fname, S(fname), "%s%s", home_dir, cli_opt_filename + 1);
   } else if(cli_opt_filename[0] == '.' && cli_opt_filename[1] == '/') {
     my_snprintf(fname, S(fname), "%s%s", pwd_dir, cli_opt_filename + 1);
   } else {
     my_snprintf(fname, S(fname), "%s", abs_sym_path(cli_opt_filename, ""));
   }
   #else
   my_strncpy(fname, abs_sym_path(cli_opt_filename, ""), S(fname));
   #endif
   dbg(1, "Tcl_AppInit(): cli_opt_filename %s given, removing symbols\n", cli_opt_filename);
   remove_symbols();
   /* if cli_opt_do_netlist=1 call load_schematic with 'reset_undo=0' avoiding call
      to tcl is_xschem_file that could change xctx->netlist_type to symbol */
   /* issue 2190: a start line that asks a print and names a sheet the load cannot open (not
    * there, not to be read): with a window the start stood at the box `Unable to open file`
    * for a hand, and without a display it printed an empty sheet and ended with 0. The answer
    * is the load's own: where a print is asked the load is told to put up no box (its `alert`
    * argument), and when it answers 0 the start says one line where the standard error went
    * and ends with 1. Every name the load takes (a name with a blank after it, a sheet a
    * generator makes, one from the web) is loaded and printed as it always was */
   /* issue 2238: a start line that asks no print, with -n, or with -q and nothing that runs
    * after the load (no --script, no --command, no simulation, no waves), is a makefile's too:
    * with a window it stood at the same box, and without a display it ended with no word (0
    * with -q alone, 1 with -n). The load is told to put up no box there either, and when it
    * answers 0 the start says one line where the standard error went and ends with 1. A start
    * line whose script or command runs after the load is as it was: the script works on the
    * empty sheet of that name */
   start_line_batch = !cli_opt_do_print && (cli_opt_do_netlist ||
       (cli_opt_quit && !cli_opt_tcl_script[0] && !cli_opt_tcl_post_command &&
        !cli_opt_do_simulation && !cli_opt_do_waves));
   file_loaded = load_schematic(1, fname, !cli_opt_do_netlist, !(cli_opt_do_print || start_line_batch));
   if(cli_opt_do_print && !file_loaded) {
     start_line_stderr(1);
     fprintf(stderr, "Nothing was written: the sheet %s is not there or cannot be read. "
             "Check its name and the folder xschem is started in (export)\n", fname);
     tcleval("exit 1");
   }
   if(start_line_batch && !file_loaded) {
     start_line_stderr(1);
     fprintf(stderr, "%s: the sheet %s is not there or cannot be read. "
             "Check its name and the folder xschem is started in (start line)\n",
             cli_opt_do_netlist ? "No netlist was written" : "Nothing was done", fname);
     tcleval("exit 1");
   }
   if(cli_opt_do_netlist) if(!file_loaded) tcleval("exit 1");
   if(cli_opt_do_netlist) set_modify(-1); /* set tab/window title */
   tcl_call("update_recent_file", fname, NULL, NULL);
   tclsetvar("cli_opt_filename", fname);
 } else /* if(!cli_opt_filename[0]) */
 {
   char *tmp;
   int file_loaded = 1;
   tmp = (char *) tclgetvar("XSCHEM_START_WINDOW");
   #ifndef __unix__
   change_to_unix_fn(tmp);
   #endif
   dbg(1, "Tcl_AppInit(): tmp=%s\n", tmp? tmp: "<NULL>");
   my_strncpy(fname, abs_sym_path(tmp, ""), S(fname));
    /* if cli_opt_do_netlist=1 call load_schematic with 'reset_undo=0' avoiding call
       to tcl is_xschem_file that could change xctx->netlist_type to symbol */
   file_loaded = load_schematic(1, fname, !cli_opt_do_netlist, 1);
   if(!file_loaded) tcleval("exit 1");
   if(cli_opt_do_netlist) set_modify(-1); /* set tab/window title */
 }
 xctx->pending_fullzoom=1;
 if(has_x) tclvareval("set_geom . [xschem get current_name]", NULL);

 #ifdef __unix__
 /* issue 2238: main() keeps where the standard error went for a start line with -q or -n too
  * (the line of a sheet that is not there, above). Past the load only a print has lines to
  * say there: without one the kept descriptor is closed, so that a session that stays holds
  * nothing of the terminal or the pipe it was started from */
 if(!cli_opt_do_print && cli_opt_print_stderr >= 0) {
   close(cli_opt_print_stderr);
   cli_opt_print_stderr = -1;
 }
 #endif

 if(cli_opt_do_netlist) {
   if(!cli_opt_filename[0]) {
     fprintf(errfp, "xschem: cant do a netlist without a filename\n");
     tcleval("exit 1");
   }
   if(set_netlist_dir(0, NULL)) { /* necessary to create netlist dir if not existing */
     if(debug_var>=1) {
       if(tclgetboolvar("flat_netlist"))
         fprintf(errfp, "xschem: flat netlist requested\n");
     }
     netlist_unworked_begin(0); /* issue 1989: as the `netlist` command does (scheduler.c) */
     if(xctx->netlist_type == CAD_SPICE_NETLIST)
       global_spice_netlist(1, 1);                  /* 1 means global netlist */
     else if(xctx->netlist_type == CAD_VHDL_NETLIST)
       global_vhdl_netlist(1, 1);                   /* 1 means global netlist */
     else if(xctx->netlist_type == CAD_VERILOG_NETLIST)
       global_verilog_netlist(1, 1);                /* 1 means global netlist */
     else if(xctx->netlist_type == CAD_SPECTRE_NETLIST)
       global_spectre_netlist(1, 1);                /* 1 means global netlist */
     else if(xctx->netlist_type == CAD_TEDAX_NETLIST)
       global_tedax_netlist(1, 1);                  /* 1 means global netlist */
     netlist_unworked_end(); /* issue 1989 */
   } else {
    fprintf(errfp, "xschem: please set netlist_dir in xschemrc\n");
   }
 }
 if(cli_opt_do_print) {
   int graphs_left_out = 0; /* issue 2238 */
   start_line_stderr(1); /* issue 2190 */
   if(!cli_opt_filename[0]) {
     dbg(0, "xschem: can't do a print without a filename\n");
     tcleval("exit 1");
   }
   /* P6: batch PS/PDF/SVG export calls ps_draw()/svg_draw() directly (not via draw() or the
    * `xschem print` handler), so the show_pin_names visibility cache is never refreshed here;
    * sync it so a show_pin_names on/off set in xschemrc is honored (png uses the draw() path). */
   pin_names_sync_cache();
   annot_show_sync_cache(); /* S7: same, for the annotation-class mask */
   /* issue 2157: a print of the start line that writes nothing says its sentence on the
    * terminal also with a window (export_refused, src/action_registry.tcl reads the mark):
    * -q closes the window, and the Command window that holds the sentence, at once */
   tclsetvar("export_start_line", "1");
   if(cli_opt_do_print==1) {

     xctx->xrect[0].x = 0;
     xctx->xrect[0].y = 0;
     xctx->xrect[0].width = 842;
     xctx->xrect[0].height = 595;
     xctx->areax2 = 842+2;
     xctx->areay2 = 595+2;
     xctx->areax1 = -2;
     xctx->areay1 = -2;
     xctx->areaw = xctx->areax2-xctx->areax1;
     xctx->areah = xctx->areay2-xctx->areay1;
     zoom_full(0, 0, 2 * tclgetboolvar("zoom_full_center"), 0.97);
     ps_draw(7, 0, 0);
   } else if(cli_opt_do_print == 2) {
     if(!has_x) {
       dbg(0, "xschem: can not do a png export if no X11 present / Xserver running (check if DISPLAY set).\n");
       tclsetvar("export_start_line", "said"); /* issue 2190: this arm has said its line */
     } else {
       /* issue 2189: the wait is for a drawing that is not yet in view. One that already is
        * gets no second visibility event: the wait never ended and no picture was written */
       /* issue 2238: with no --plotfile the picture is plot.png in the folder xschem was
        * started in, as --svg and --pdf write theirs without a display: the wait is the same,
        * no dialog is asked from a start line, and with -q the start ends */
       if(!cli_opt_plotfile[0]) my_snprintf(xctx->plotfile, S(xctx->plotfile), "%s/plot.png", pwd_dir);
       tcleval("if {![winfo viewable .drw]} {tkwait visibility .drw}");
       print_image();
     }
   }
   else {
     /* issue 2189: as for the picture. Without a display there is no drawing to wait for: the
      * wait was asked there too, raised, and said two lines of its own on every such print
      * (issue 2190 keeps the standard error of a makefile's start: they would be in its log) */
     if(has_x) {
       /* issue 2238: as for the picture: with no --plotfile, plot.svg in the start folder */
       if(!cli_opt_plotfile[0]) my_snprintf(xctx->plotfile, S(xctx->plotfile), "%s/plot.svg", pwd_dir);
       tcleval("if {![winfo viewable .drw]} {tkwait visibility .drw}");
     }
     /* issue 2189: without a display nothing had set the drawing's area and its zoom (the PDF
      * arm above sets both; a window does it when it comes up): the file held the background
      * rectangle alone, for every sheet. The area is the one the engine has there */
     else {
       int i;
       zoom_full(0, 0, 1 + 2 * tclgetboolvar("zoom_full_center"), 0.97);
       /* issue 2238: without a display the SVG writer leaves the sheet's graphs out (a graph
        * is drawn into a picture of the display: svg_embedded_graph(), draw.c). Counted here,
        * said below when the file was written */
       for(i = 0; i < xctx->rects[GRIDLAYER]; ++i) if(xctx->rect[GRIDLAYER][i].flags & 1) ++graphs_left_out;
     }
     svg_draw();
   }
   /* issue 2190: a print of the start line that wrote nothing ends with 1 (-q; a netlist's
    * own code stays). The writers say when the file is there (export_wrote,
    * src/action_registry.tcl, sets the mark to `wrote`). A picture written without cairo
    * goes through a converter that answers nothing: that one road keeps its code */
   #if HAS_CAIRO != 1
   if(cli_opt_do_print != 2 || !has_x)
   #endif
   {
     const char *mark = tclgetvar("export_start_line");
     int silent = !mark || !strcmp(mark, "1");
     if(!exit_code && (!mark || strcmp(mark, "wrote"))) exit_code = 1;
     /* held apart too: a netlist run by --command or --script after the print starts from 0
      * and took the print's 1 away. Joined at the -q exit below */
     if(!mark || strcmp(mark, "wrote")) start_line_print_code = 1;
     /* issue 2238: the SVG was written without its graphs: one sentence, the code stays 0 */
     else if(graphs_left_out) fprintf(stderr, "%s was written without the sheet's %d graph%s: a graph is "
         "drawn only where there is a display. Print it again from a start with a display "
         "(no --nogui, no -x) to have %s in the picture (export)\n",
         cli_opt_plotfile[0] ? cli_opt_plotfile : "plot.svg", graphs_left_out,
         graphs_left_out == 1 ? "" : "s", graphs_left_out == 1 ? "it" : "them");
     /* a writer that wrote nothing and said nothing (a device that is full, a converter that
      * failed, a dialog that was closed): one line, so that the code does not come alone.
      * export_not_written and the picture's arm above set the mark to `said` */
     if(silent) {
       if(cli_opt_plotfile[0]) fprintf(stderr, "Nothing was written: the write into %s did not end well. "
           "Check that the folder is there, that it can be written and that the device has room, "
           "then export again (export)\n", cli_opt_plotfile);
       else fprintf(stderr, "Nothing was written: the print did not end well. "
           "Check that the folder is there, that it can be written and that the device has room, "
           "then export again (export)\n");
     }
   }
   tcleval("unset -nocomplain export_start_line"); /* issue 2157 */
   start_line_stderr(0); /* issue 2190 */
 }

 if(cli_opt_do_simulation) {
   if(!cli_opt_filename[0]) {
     fprintf(errfp, "xschem: can't do a simulation without a filename\n");
     tcleval("exit 1");
   }
   tcleval( "simulate");
 }

 if(cli_opt_do_waves) {
   if(!cli_opt_filename[0]) {
     fprintf(errfp, "xschem: can't show simulation waves without a filename\n");
     tcleval("exit 1");
   }
   tcleval( "waves [file tail \"[xschem get schname]\"]");
 }

 /*                                    */
 /* SOURCE SUPPLIED TCL FILES          */
 /* to be executed on any new window   */
 /* creation                           */
 /*                                    */
 tcleval("update; eval_user_startup_commands");

 /* set icon */
 if(has_x) windowid(".");

 /* source tcl file given on command line with --script */
 if(cli_opt_tcl_script[0]) {
   /* can not use tclvareval() here because if script contains 'exit'
    * program terminates before tclvareval() has a chance to cleanup
    * its dynamically allocated string
    */
   dbg(1, "executing --script file : %s\n",  cli_opt_tcl_script);
   tcleval("update");
   /* Recent-files (0119): the --script body may perform programmatic `xschem load`s (verify/repro
    * runs) that must NOT pollute the USER's recent list -- but a config/keybinding rc sourced via
    * --script (e.g. cadence_style_rc) performs no loads and must not freeze the list for the
    * interactive session that follows. So suppress recents only for the duration of the script,
    * then restore: loads the human performs afterward (File>Open, Library Manager, reopen-last)
    * record normally. Save/restore the prior value so an already-gated session
    * (--nogui/--pipe/--norecent -> update_recent_files 0) stays gated. */
   tcleval("set ::_saved_uref [expr {[info exists update_recent_files]?$update_recent_files:1}];"
           " set update_recent_files 0");
   source_tcl_file(cli_opt_tcl_script);
   tcleval("set update_recent_files $::_saved_uref; unset ::_saved_uref");
   /* issue 1981: a --script rc may have given keys another job (bind .drw ...): the menus
    * show the key the form has for each entry, or none (menukeys::follow_all,
    * action_registry.tcl). With no such binding nothing changes. */
   if(has_x) tcleval("catch {menukeys::follow_all}");
 }
 /* issue 2003: with no --script the user's files (a keybindings.csv, an xschemrc and the Tcl
  * files it names) may still have moved keys in the engine's key table (`xschem bind`): the
  * menus show the keys the table has now. With nothing moved nothing changes. */
 else if(has_x) tcleval("catch {menukeys::follow_all}");

 /* autostart the Library Manager if the rc / --script asked for it (after the
  * main window and any --script exist). See doc/claude/specs/library_manager_launch.md. */
 if(has_x && !cli_opt_quit && tclgetboolvar("launch_library_manager")) {
   tcleval("xschem library_manager");
 }

 /* load additional files */
 if(cli_opt_lastopened || cli_opt_lastclosed) i = 1;
 else i = 2;
 for(; i < cli_opt_argc; ++i) {
   /* one file per argument: the name is DATA. Before this it was spliced
    * UNBRACED, so a command-line path containing a space became several
    * arguments and opened nothing (issue 0817 Z.2 / 0829 decision L3). */
   tcl_call("xschem load_new_window", cli_opt_argv[i], NULL, NULL);
 }

 /* Execute tcl script given on command line with --command */
 if(cli_opt_tcl_post_command) {
   /* issue 1954: --command is script text; no door's mark counts while it is evaluated */
   tcleval("script_text_in");
   tcleval(cli_opt_tcl_post_command);
   tcleval("script_text_out");
 }

 if(cli_opt_quit) {
   char s[40];
   /* issue 2190: the start line's print that wrote nothing, where nothing later gave a code of
    * its own (a netlist of --command or --script after the print sets exit_code anew) */
   if(!exit_code) exit_code = start_line_print_code;
   my_snprintf(s, S(s), "exit %d", exit_code);
   tcleval(s);
 }

 /* Tip of the day, asked as a quiz (doc/claude/specs/startup_quiz.md). Asked HERE, after the
  * rc files, the --script file and --command have all run, so a `set startup_quiz 0` in any of
  * them decides for this launch; and after the -q exit above, so only a session that stays
  * open gets this far. The Tcl side decides the rest (a --pipe or --nolog launch, the saved
  * on/off choice) and only schedules the window, it never waits on it. Guarded because
  * xschem.tcl's `source` of startup_quiz.tcl is caught: after a failed one (no file, or one
  * that fails partway) the failure branch deletes the namespace, so there is no proc. */
 if(has_x) {
   tcleval("if {[info commands ::startup_quiz::at_launch] ne {}} {catch {startup_quiz::at_launch}}");
 }
 /* issue 1959: the sheet of the start line with a newer autosave file of an earlier session
  * beside it: the offer is made once the window is up (backup_offer_at_launch, xschem.tcl; it
  * only schedules, never waits, and declines in a session a script drives or with no display).
  * Here for the reason the quiz is: after the rc, the --script file (the user's start line opens
  * its sheet in one: cadence::open_launch_sheet) and --command, and after the -q exit. */
 if(has_x) {
   /* a start line with --command is a script's: the proc declines (the user's ruling) */
   tclsetvar("backup_offer_launch_command", cli_opt_tcl_post_command ? "1" : "0");
   tcleval("if {[info procs backup_offer_at_launch] ne {}} "
           "{catch {backup_offer_at_launch $backup_offer_launch_command}}");
 }


 /* */
 /*  END PROCESSING USER OPTIONS */
 /* */


 if(tclgetboolvar("use_tclreadline") && !cli_opt_detach && !cli_opt_no_readline) {
   tcleval( "if {![catch {package require tclreadline}] && [info exists tcl_interactive] && $tcl_interactive} "
    "{"
      "::tclreadline::readline builtincompleter 0; "
      "::tclreadline::readline customcompleter completer; "
      "::tclreadline::Loop"
    "}"
   );
 }
 /* set up a tcl event handler to serve events (tcp connections) if no other
  * event queue is running (no tk event queue, no tclreadline event loop)
  * otherwise you have to manually call a vwait or update command to let
  * tcp callbacks respond */
 if(!has_x) Tcl_SetMainLoop(tclmainloop);
 dbg(1, "Tcl_AppInit(): returning TCL_OK\n");
 return TCL_OK;
}



