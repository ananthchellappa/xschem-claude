/* File: editprop.c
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

#include <stdarg.h>
#include "xschem.h"

double mylog10(double x)
{
  if(x > 0) return log10(x);
  else return -35;
}

double mylog(double x)
{
  if(x > 0) return log(x);
  else return -35;
}





/* if s is an double return double value
 * else if s == ( 1 | true | on | yes) return -1.0
 * else if s == (false | off | no) return 0.0
 * else return 0.0
 */
double get_attr_val(const char *str)
{
  double s = 0.0;
  char *endptr;

  if(!str) return 0.0;
  else if(!my_strcasecmp(str, "true") ||
     !my_strcasecmp(str, "1") ||
     !my_strcasecmp(str, "on") ||
     !my_strcasecmp(str, "yes")) s = -1.0;
  else if(!my_strcasecmp(str, "false") ||
     !my_strcasecmp(str, "off") ||
     !my_strcasecmp(str, "no")) s = 0.0;
  else if((strtod(str, &endptr), endptr) > str) { /* NUMBER */
    s = atof(str);
  }

  return s;
}













/* recognizes spice suffixes: 12p --> 1.2e11, 3MEG --> 3e6 */
double atof_spice(const char *s)
{
  int n;
  double a = 0.0, mul=1.0;
  char lower_s[100];
  char suffix[100]={0};
  const char *p;

  if(!s) return 0.0;
  my_strncpy(lower_s, s, S(lower_s));
  strtolower(lower_s);
  n = sscanf(lower_s, "%lf%s", &a, suffix);
  if(n == 0) {
    return 0.0;
  } else if(n == 1) {
    mul = 1.0;
  } else {
    p = strpbrk(suffix, "tgmxkunpfa");
    if(p != suffix ) mul = 1.0;
    else if(*p == 't') mul=1e12;
    else if(*p == 'g') mul=1e9;
    else if(*p == 'x') mul=1e6; /* Xyce extension */
    else if(*p == 'm') {
      if(strstr(p, "meg") == p) mul=1e6;
      else if(strstr(p, "mil") == p) mul=25.4e-6;
      else mul=1e-3;
    }
    else if(*p == 'k') mul=1e3;
    else if(*p == 'u') mul=1e-6;
    else if(*p == 'n') mul=1e-9;
    else if(*p == 'p') mul=1e-12;
    else if(*p == 'f') mul=1e-15;
    else if(*p == 'a') mul=1e-18;
    else mul = 1.0;
    a *= mul;
  }
  return a;
}


/* same as atof_spice, but recognizes 'M' as Mega, and 'm' as Milli
 * as long as not 'MEG' or 'meg' which is always Mega
 *
 * issue 2416: the text behind the number is read with a bound, the array's own. It was
 * read with a bare %s whatever its length, and this function is handed texts of a sheet
 * as they are written: a graph's x1, x2, y1, y2, ypos1, ypos2 and its cursors. A graph
 * whose x1 was a number and some hundreds of letters ended the program at the draw (the
 * stack was written over). Only the first characters of the suffix are looked at below,
 * so what is cut never changed an answer. atof_spice() above copies its text into an
 * array of its own first and needs no bound.
 * See doc/claude/issues/2416-a-text-read-into-a-block-of-fixed-size.md */
#define ATOF_ENG_SUFFIX 99
#define ATOF_ENG_STR_(x) #x
#define ATOF_ENG_STR(x) ATOF_ENG_STR_(x)
double atof_eng(const char *s)
{
  int n;
  double a = 0.0, mul=1.0;
  char suffix[ATOF_ENG_SUFFIX + 1]={0, 0, 0, 0, 0};
  const char *p;

  if(!s) return 0.0;
  n = sscanf(s, "%lf%" ATOF_ENG_STR(ATOF_ENG_SUFFIX) "s", &a, suffix);
  if(n == 0) {
    return 0.0;
  } else if(n == 1) {
    mul = 1.0;
  } else {
    p = strpbrk(suffix, "TGMXKUNPFAtgmxkunpfa");
    if(p != suffix ) mul = 1.0;
    else if(tolower(*p) == 't') mul=1e12;
    else if(tolower(*p) == 'g') mul=1e9;
    else if(tolower(*p) == 'x') mul=1e6; /* Xyce extension */
    else if(tolower(p[0]) == 'm' && tolower(p[1]) == 'e' && tolower(p[2]) == 'g') mul=1e6;
    else if(*p == 'M') mul=1e6;
    else if(*p == 'm') mul=1e-3;
    else if(tolower(*p) == 'k') mul=1e3;
    else if(tolower(*p) == 'u') mul=1e-6;
    else if(tolower(*p) == 'n') mul=1e-9;
    else if(tolower(*p) == 'p') mul=1e-12;
    else if(tolower(*p) == 'f') mul=1e-15;
    else if(tolower(*p) == 'a') mul=1e-18;
    else mul = 1.0;
    a *= mul;
  }
  return a;
}




/* Bound an indirect ("%.*g") precision to what `avail` bytes can hold -- see the
 * contract on the declaration in xschem.h, which is where the arithmetic is
 * written down. Issue 1606: thirteen sprintf() statements in this tree take
 * their precision indirectly and none of them bounded it, so a precision from a
 * .sch/.sym `tcleval(...)`, an rc file or the Tcl var overran the destination and
 * the fortified sprintf aborted with SIGABRT (rc 134, no emergency save --
 * main.c's sig_handler does not trap SIGABRT).
 *
 * NOT a size_t return and not a size_t parameter for `prec`: printf's `*` takes
 * an int, and a negative prec is a legal "use the default" request that must
 * survive unchanged. */
int clamp_prec_g(int prec, size_t avail)
{
  size_t cap;
  if(prec <= 0) return prec;      /* 0 = eval_expr's "engineering off"; <0 = printf default */
  /* AN UNDERFLOW GUARD, NOT A SAFETY FLOOR, and that distinction is the whole of
   * what this line buys. `cap = avail - 9` below is size_t arithmetic, so an
   * avail under 9 would WRAP to a huge cap and the clamp after it would become a
   * silent no-op -- i.e. removing this line does not merely lose a floor, it
   * disables the helper for a small buffer. That is all it does.
   * THE RETURNED 1 IS NOT ITSELF SAFE: clamp_prec_g(200, 8) returns 1, and
   * "%.*g%c" at precision 1 on a three-digit-exponent value is "1e+287T" --
   * 7 chars + NUL = 8 bytes, 9 with a sign -- so for an avail of 2..9 an overflow
   * is still possible and this function does not prevent it.
   * UNREACHABLE TODAY. All FOURTEEN call sites, rather than a claim about "every
   * other caller": 78 at dtoa_eng's "%.*gMEG" arm (sizeof(s) - 2, the smallest in
   * the tree and the newest -- see the comment on that line); 80 at dtoa_eng's
   * clamp above the branch, at the three writers (draw(), draw_graph(), kklex(),
   * all DTOA_ENG_BUFSIZE) and at graph_marker_fmt(), whose four callers all pass
   * S() of a char[80]; 98 at draw_hcursor()/draw_hcursor_difference()
   * (S(tmpstr) - 2); 100 at draw_cursor(), draw_cursor_difference(),
   * waves_callback()'s sx and sy, and nd_view_set(); 1024 at
   * show_node_measures(). A future caller with a smaller buffer needs more than
   * this line. Fenced by row H2b of
   * tests/headless/test_ev_precision_bound_1606.tcl. */
  if(avail <= 9) return 1;
  cap = avail - 9;
  if((size_t)prec > cap) return (int)cap;
  return prec;
}

char *dtoa_eng(double i, int precision)
{
  static char s[DTOA_ENG_BUFSIZE];
  size_t n;
  int suffix = 0;
  double absi = fabs(i);
  dbg(1,  "dtoa_eng(): i=%.17g, absi=%.17g, precision=%d\n", i, absi, precision);
  /* ONE clamp, ABOVE the branch, so this function is correct by construction for
   * all 24 callers -- including graph_marker_text_rec(), whose prec comes from
   * its own tclgetintvar() and which no writer clamp reaches. The widest shape
   * below is "%.*g%c", and this clamp is sized for it (cap = sizeof(s) - 9 == 71,
   * which is the 1..71 ceiling issue 1602's dialog publishes). The "%.*gMEG" arm
   * is TWO format bytes wider than that and takes a second, tighter clamp of its
   * own on the line itself -- see the comment there; the value range makes the
   * two indistinguishable, but the static bound is not the value range.
   * Without this, a precision of 73 aborted here: `xschem eval_expr
   * {expr_eng(1e300*1.0)}` -> *** buffer overflow detected ***, rc 134.
   * (On a build WITHOUT _FORTIFY_SOURCE -- e.g. `./configure --debug`, which
   * appends -O0 -- the same write instead runs off the end of `s` and the
   * oversized `n` below lands in xctx->tok_size, which five token.c sites use as
   * a memcpy length. Derived from the code and the build flags, not driven: this
   * build fortifies and aborts at the write, so tok_size is never reached.) */
  precision = clamp_prec_g(precision, sizeof(s));
  if     (absi == 0.0)        {            suffix =  0 ;}
  else if(absi < 0.999999e-23) { i  = 0.0 ; suffix =  0 ;}
  else if(absi > 0.999999e12)  { i /= 1e12; suffix = 'T';}
  else if(absi > 0.999999e9)   { i /= 1e9 ; suffix = 'G';}
  else if(absi > 0.999999e6)   { i /= 1e6 ; suffix = 'M';}
  else if(absi > 0.999999e3)   { i /= 1e3 ; suffix = 'k';}
  else if(absi > 0.999999e-1)  {            suffix = 0;  }
  else if(absi > 0.999999e-3)  { i *= 1e3 ; suffix = 'm';}
  else if(absi > 0.999999e-6)  { i *= 1e6 ; suffix = 'u';}
  else if(absi > 0.999999e-9)  { i *= 1e9 ; suffix = 'n';}
  else if(absi > 0.999999e-12) { i *= 1e12; suffix = 'p';}
  else if(absi > 0.999999e-15) { i *= 1e15; suffix = 'f';}
  else                        { i *= 1e18; suffix = 'a';}
  if(suffix) {
    /* can not use my_snprintf() here due to indirect precision */
    if(suffix == 'M')
      /* "MEG" IS THREE FORMAT BYTES WHERE "%c" IS ONE, so this arm's static
       * worst case is prec+10 chars (prec+7 for "%.*g" plus "MEG") and prec+11
       * bytes with the NUL -- two more than the clamp above is sized for. At the
       * 71 that clamp yields, 71+11 == 82 > 80: THE BOUND REALLY IS VIOLATED, and
       * gcc is the one that found it ("output between 5 and 82 bytes into a
       * destination of size 80", -Wformat-overflow=, glibc's
       * __builtin___sprintf_chk). No sweep found it because this arm has already
       * divided by 1e6, so |i| is in (0.999999, 999.999] and a double in that
       * range has at most ~55 exact significant decimal digits -- %g strips the
       * rest, which pins the output near 59 characters at ANY precision (measured
       * 2026-09-25: driven to 4000 at both signs, longest 58 chars through the
       * product and 59 in a standalone sweep of the arm's own post-/1e6 range, and
       * every one of the 192 strings byte-identical at cap 71 and cap 69). The clamp
       * below
       * therefore changes no output; it makes the arithmetic true.
       * `sizeof(s) - 2` is the same accounting as draw_hcursor()'s
       * `S(tmpstr) - 2` for its two literal spaces: `avail` is the room left for
       * the CONVERSION, and the two extra literal format bytes are not it.
       * Fenced by rows K3, Y1a and Y1b of
       * tests/headless/test_ev_precision_bound_1606.tcl -- there is no row "Y1";
       * Y1a and Y1b assert the compiler itself reports no
       * -Wformat-overflow/-Wformat-truncation here, and Y1c asserts that compile can
       * still emit one. */
      n = sprintf(s, "%.*gMEG", clamp_prec_g(precision, sizeof(s) - 2), i);
    else
      n = sprintf(s, "%.*g%c", precision, i, suffix);
  } else {
    n = sprintf(s, "%.*g", precision, i);
  }
  if(xctx) xctx->tok_size = n;
  return s;
}

char *dtoa_prec(double i)
{
  static char s[70];
  size_t n;
  n = my_snprintf(s, S(s), "%.10e", i);
  if(xctx) xctx->tok_size = n;
  return s;
}













/* caller should do hash_names() (once) before (repeatedly) using this function */
void set_inst_prop(int i)
{
  char *ptr;
  char *tmp = NULL;
  if(xctx->inst[i].ptr == -1) return;
  ptr = (xctx->inst[i].ptr+ xctx->sym)->templ;
  dbg(1, "set_inst_prop(): i=%d, name=%s, prop_ptr = %s, template=%s\n",
     i, xctx->inst[i].name, xctx->inst[i].prop_ptr, ptr);
  my_strdup(_ALLOC_ID_, &xctx->inst[i].prop_ptr, ptr);
  if(get_tok_value(ptr, "name",0)[0]) {
    my_strdup(_ALLOC_ID_, &tmp, xctx->inst[i].prop_ptr);
    new_prop_string(i, tmp, tclgetboolvar("disable_unique_names")); /* sets also inst[].instname */
    my_free(_ALLOC_ID_, &tmp);
  }
}

/* super fast count # of newlines (and bytes) in a file */
int count_lines_bytes(int fd, size_t *lines, size_t *bytes)
{
  enum {BUFFER_SIZE=16384};
  size_t nread;
  size_t nls, nbytes;
  char buf[BUFFER_SIZE];

  if(!lines || !bytes) return 0;
  nls = nbytes = 0;
  while((nread = read(fd, buf, BUFFER_SIZE)) > 0) {
    char *p;
    char *last;

    if(nread == -1) return 0;
    nbytes += nread;
    p = buf;
    last = buf + nread;
    while((p = memchr(p, '\n', last - p))) {
      ++p;
      ++nls;
    }
  }
  *bytes = nbytes;
  *lines = nls;
  return 1;
}

/* What a form or the editor left in tctx::rcode, "" where the variable is not there (issue 2078,
 * later lines). tclgetvar() answers NULL for a variable that does not exist, and every return
 * of a form compared that answer with strcmp(): a script or a suite that replaces a form proc
 * (edit_vi_prop, text_line, the property form, attach_labels_to_inst) and sets nothing ended
 * xschem there, in a session that had shown no form yet. A variable that is not there reads as
 * a form given up: nothing is changed. Read with no error message left behind: tclgetvar()
 * leaves "can't read ..." as the interpreter's result, and the instance road takes that result
 * for what the editor returned (edit_symbol_property(): it wrote the text into the instance).
 * tclgetvar() itself is as it was; other callers test its NULL. */
const char *form_rcode(void)
{
  const char *r = Tcl_GetVar(interp, "tctx::rcode", TCL_GLOBAL_ONLY);
  return r ? r : "";
}

/* 1 where tctx::rcode is there at all. edit_symbol_property() asks it: the instance's editor
 * road takes what the proc ANSWERED, and a proc that left the variable not there gave no
 * answer to take. */
static int form_rcode_there(void)
{
  return Tcl_GetVar(interp, "tctx::rcode", TCL_GLOBAL_ONLY) != NULL;
}

/* The text a form or the editor left in tctx::retval, "" where the variable is not there
 * (issue 2078, later lines): the returns of the forms compare it with strcmp() and copy it.
 * Read like form_rcode(), with no error message left behind. The calls that hand the text to
 * set_different_token() keep tclgetvar(): that function takes a NULL as "nothing changed". */
static const char *form_retval(void)
{
  const char *r = Tcl_GetVar(interp, "tctx::retval", TCL_GLOBAL_ONLY);
  return r ? r : "";
}

static int edit_rect_property(int x)
{
  int i, c, n;
  int drw = 0;
  int pin_full_redraw = 0; /* a pin's name view is a separate object -> full redraw */
  char olddir[40];         /* pin direction before the edit (to detect re-orient) */
  int oldob = 0;           /* issue 2389: the pin's Overbar tick before the edit */
  const char *attr;
  int preserve, modified = 0;
  char *oldprop=NULL;
  double bus = 0.0, oldbus = 0.0;
  double width;
  Xschem_ctx *own = xctx; /* issue 2078: the window the form is opened in */
  int own_n = xctx->window_number;
  if(x < 0 || x > 2) {
    fprintf(errfp, "edit_rect_property() : unknown parameter x=%d\n",x);
    return 0;
  }
  my_strdup(_ALLOC_ID_, &oldprop, xctx->rect[xctx->sel_array[0].col][xctx->sel_array[0].n].prop_ptr);
  if(oldprop && oldprop[0]) {
    tclsetvar("tctx::retval",oldprop);
  } else {
    tclsetvar("tctx::retval","");
  }
  if(x==0) {
    own->semaphore++; /* issue 2078: the form's mark comes off the window that got it */
    tcleval("text_line {Input property:} 0 normal");
    window_mark_lower(own);
  }
  else if(x==2) tcleval("viewdata $tctx::retval");
  else tcleval("edit_vi_prop {Text:}"); /* x == 1 */
  /* issue 2078: a form (or the editor) answered after another tab came in front changes nothing */
  if(window_form_elsewhere(own_n, strcmp(form_rcode(),"") != 0, "Edit properties")) {
    my_free(_ALLOC_ID_, &oldprop);
    return 0;
  }
  preserve = tclgetboolvar("preserve_unchanged_attrs");
  if(strcmp(form_rcode(),"") )
  {
    xctx->push_undo();
    for(i=0; i<xctx->lastsel; ++i) {
      if(xctx->sel_array[i].type != xRECT) continue;
      c = xctx->sel_array[i].col;
      n = xctx->sel_array[i].n;
      olddir[0] = '\0';
      if(c == PINLAYER) { /* capture old dir (own prop) before it is overwritten below */
        oldob = pin_name_overbar(xctx->rect[c][n].prop_ptr);
        my_snprintf(olddir, S(olddir), "%s", get_tok_value(xctx->rect[c][n].prop_ptr, "dir", 0));
      }
      oldbus = xctx->rect[c][n].bus;
      if(oldprop && preserve == 1) {
        set_different_token(&xctx->rect[c][n].prop_ptr, (char *) tclgetvar("tctx::retval"), oldprop);
      } else {
        my_strdup(_ALLOC_ID_, &xctx->rect[c][n].prop_ptr,
               (char *) form_retval());
      }
      bus = xctx->rect[c][n].bus = get_attr_val(get_tok_value(xctx->rect[c][n].prop_ptr,"bus",0));

      if(bus > 0.0) width = XLINEWIDTH(bus) / 2.0;
      else width = INT_BUS_WIDTH(xctx->lw) / 2.0;
      if(oldbus / 2.0 > width) width = XLINEWIDTH(oldbus) / 2.0;

      set_rect_flags(&xctx->rect[c][n]); /* set cached .flags bitmask from attributes */

      /* Pin edit write-through: if the direction changed, re-orient the name label to
       * the conventional side; then sync the name view (content/pos/size) from tokens. */
      if(c == PINLAYER) {
        if(strcmp(olddir, get_tok_value(xctx->rect[c][n].prop_ptr, "dir", 0))) pin_reorient(n);
        pin_view_apply(n); /* create/delete the view per show_pinname, then sync it */
        pin_overbar_to_text(n, oldob); /* issue 2389: a pin whose name is a text of the symbol */
        pin_full_redraw = 1;
      }

      set_rect_extraptr(0, &xctx->rect[c][n]);

      attr = get_tok_value(xctx->rect[c][n].prop_ptr,"dash",0);
      if( strcmp(attr, "") ) {
        int d = atoi(attr);
        xctx->rect[c][n].dash = (short)(d >= 0? d : 0);
      } else
        xctx->rect[c][n].dash = 0;

      attr = get_tok_value(xctx->rect[c][n].prop_ptr,"ellipse", 0);
      if( strcmp(attr, "") ) {
        int a;
        int b;
        if(sscanf(attr, "%d%*[ ,]%d", &a, &b) != 2) {
          a = 0;
          b = 360;
        }
        xctx->rect[c][n].ellipse_a = a;
        xctx->rect[c][n].ellipse_b = b;
      } else {
        xctx->rect[c][n].ellipse_a = -1;
        xctx->rect[c][n].ellipse_b = -1;
      }

      attr = get_tok_value(xctx->rect[c][n].prop_ptr,"fill", 0);
      if(!strcmp(attr, "full")) xctx->rect[c][n].fill = 2;
      else if(!strboolcmp(attr, "false")) xctx->rect[c][n].fill = 0;
      else xctx->rect[c][n].fill = 1;

      if( (oldprop &&  xctx->rect[c][n].prop_ptr && strcmp(oldprop, xctx->rect[c][n].prop_ptr)) ||
          (!oldprop && xctx->rect[c][n].prop_ptr) || (oldprop && !xctx->rect[c][n].prop_ptr)) {
         modified = 1;
         /* pins full-redraw (their name view is a separate object); other rects use the
          * partial-bbox path below */
         if(c != PINLAYER) {
           if(!drw) {
             bbox(START, 0.0 , 0.0 , 0.0 , 0.0);
           }
           drw = 1;
           if( xctx->rect[c][n].flags & 1024) {
             draw_image(0, &xctx->rect[c][n], &xctx->rect[c][n].x1, &xctx->rect[c][n].y1,
                           &xctx->rect[c][n].x2, &xctx->rect[c][n].y2, 0, 0);
           }
           bbox(ADD, xctx->rect[c][n].x1 - width, xctx->rect[c][n].y1 - width,
                     xctx->rect[c][n].x2 + width, xctx->rect[c][n].y2 + width);
         }
      }
    }
    if(drw) {
      bbox(SET , 0.0 , 0.0 , 0.0 , 0.0);
      draw();
      bbox(END , 0.0 , 0.0 , 0.0 , 0.0);
    } else if(pin_full_redraw) {
      draw(); /* repaint the moved/renamed pin name view (separate object, not in a bbox) */
    }
  }
  my_free(_ALLOC_ID_, &oldprop);
  return modified;
}

static int edit_line_property(void)
{
  int i, c, n;
  const char *dash;
  int preserve, modified = 0;
  char *oldprop=NULL;
  double bus = 0.0, oldbus = 0.0;
  double width;

  my_strdup(_ALLOC_ID_, &oldprop, xctx->line[xctx->sel_array[0].col][xctx->sel_array[0].n].prop_ptr);
  if(oldprop && oldprop[0]) {
    tclsetvar("tctx::retval", oldprop);
  } else {
    tclsetvar("tctx::retval","");
  }
  {
    Xschem_ctx *own = xctx; /* issue 2078: the form's mark comes off the window that got it */
    int own_n = own->window_number;
    own->semaphore++;
    tcleval("text_line {Input property:} 0 normal");
    window_mark_lower(own);
    /* and a form answered after another tab came in front changes nothing (window_form_elsewhere()) */
    if(window_form_elsewhere(own_n, strcmp(form_rcode(),"") != 0, "Edit properties")) {
      my_free(_ALLOC_ID_, &oldprop);
      return 0;
    }
  }
  preserve = tclgetboolvar("preserve_unchanged_attrs");
  if(strcmp(form_rcode(),"") )
  {
    double y1, y2;
    xctx->push_undo();
    bbox(START, 0.0 , 0.0 , 0.0 , 0.0);
    for(i=0; i<xctx->lastsel; ++i) {
      if(xctx->sel_array[i].type != LINE) continue;
      c = xctx->sel_array[i].col;
      n = xctx->sel_array[i].n;
      oldbus = xctx->line[c][n].bus;
      if(oldprop && preserve == 1) {
        set_different_token(&xctx->line[c][n].prop_ptr, (char *) tclgetvar("tctx::retval"), oldprop);
      } else {
        my_strdup(_ALLOC_ID_, &xctx->line[c][n].prop_ptr,
               (char *) form_retval());
      }
      bus = xctx->line[c][n].bus = get_attr_val(get_tok_value(xctx->line[c][n].prop_ptr,"bus",0));

      if(bus > 0.0) width = XLINEWIDTH(bus) / 2.0;
      else width = INT_BUS_WIDTH(xctx->lw) / 2.0;
      if(oldbus / 2.0 > width) width = XLINEWIDTH(oldbus) / 2.0;

      dash = get_tok_value(xctx->line[c][n].prop_ptr,"dash",0);
      if( strcmp(dash, "") ) {
        int d = atoi(dash);
        xctx->line[c][n].dash = (short)(d >= 0? d : 0);
      } else
        xctx->line[c][n].dash = 0;
      if(xctx->line[c][n].y1 < xctx->line[c][n].y2) {
        y1 = xctx->line[c][n].y1 - width; y2 = xctx->line[c][n].y2 + width;
      } else {
        y1 = xctx->line[c][n].y1 + width; y2 = xctx->line[c][n].y2 - width;
      }
      bbox(ADD, xctx->line[c][n].x1 - width, y1, xctx->line[c][n].x2 + width, y2);
    }
    bbox(SET , 0.0 , 0.0 , 0.0 , 0.0);
    draw();
    bbox(END , 0.0 , 0.0 , 0.0 , 0.0);
    modified = 1;
  }
  my_free(_ALLOC_ID_, &oldprop);
  return modified;
}


static int edit_wire_property(void)
{
  int i, modified = 0;
  int preserve;
  char *oldprop=NULL;
  double bus = 0.0, oldbus = 0.0;
  double width;

  my_strdup(_ALLOC_ID_, &oldprop, xctx->wire[xctx->sel_array[0].n].prop_ptr);
  if(oldprop && oldprop[0]) {
    tclsetvar("tctx::retval", oldprop);
  } else {
    tclsetvar("tctx::retval","");
  }
  {
    Xschem_ctx *own = xctx; /* issue 2078: the form's mark comes off the window that got it */
    int own_n = own->window_number;
    own->semaphore++;
    tcleval("text_line {Input property:} 0 normal");
    window_mark_lower(own);
    /* and a form answered after another tab came in front changes nothing (window_form_elsewhere()) */
    if(window_form_elsewhere(own_n, strcmp(form_rcode(),"") != 0, "Edit properties")) {
      my_free(_ALLOC_ID_, &oldprop);
      return 0;
    }
  }
  preserve = tclgetboolvar("preserve_unchanged_attrs");
  if(strcmp(form_rcode(),"") )
  {
    xctx->push_undo();
    bbox(START, 0.0 , 0.0 , 0.0 , 0.0);
    for(i=0; i<xctx->lastsel; ++i) {
      double ov, y1, y2;
      int k = xctx->sel_array[i].n;
      if(xctx->sel_array[i].type != WIRE) continue;
      /* does not seem to be necessary */
     /*  xctx->prep_hash_wires=0;
      *  xctx->prep_net_structs=0;
      *  xctx->prep_hi_structs=0; */
      oldbus = xctx->wire[k].bus;
      if(oldprop && preserve == 1) {
        set_different_token(&xctx->wire[k].prop_ptr, (char *) tclgetvar("tctx::retval"), oldprop);
      } else {
        my_strdup(_ALLOC_ID_, &xctx->wire[k].prop_ptr,(char *) form_retval());
      }
      xctx->wire[k].bus = bus = get_attr_val(get_tok_value(xctx->wire[k].prop_ptr,"bus",0));
      set_wire_flags(&xctx->wire[k]);
      if(bus > 0.0) width = XLINEWIDTH(bus) / 2.0;
      else width = INT_BUS_WIDTH(xctx->lw) / 2.0;
      if(oldbus / 2.0 > width) width = XLINEWIDTH(oldbus) / 2.0;

      ov = width > xctx->cadhalfdotsize ? width : xctx->cadhalfdotsize;
      if(xctx->wire[k].y1 < xctx->wire[k].y2) { y1 = xctx->wire[k].y1-ov; y2 = xctx->wire[k].y2+ov; }
      else { y1 = xctx->wire[k].y1+ov; y2 = xctx->wire[k].y2-ov; }
      bbox(ADD, xctx->wire[k].x1-ov, y1 , xctx->wire[k].x2+ov , y2 );
    }
    bbox(SET , 0.0 , 0.0 , 0.0 , 0.0);
    draw();
    bbox(END , 0.0 , 0.0 , 0.0 , 0.0);
    modified = 1;
  }
  my_free(_ALLOC_ID_, &oldprop);
  return modified;
}

static int edit_arc_property(void)
{
  int old_fill;
  double x1, y1, x2, y2;
  int c, i, ii, old_dash, drw = 0;
  char *oldprop = NULL;
  const char *dash, *fill_ptr;
  int preserve, modified = 0;
  double bus = 0.0, oldbus = 0.0;
  double width;

  my_strdup(_ALLOC_ID_, &oldprop, xctx->arc[xctx->sel_array[0].col][xctx->sel_array[0].n].prop_ptr);
  if(oldprop && oldprop[0]) {
    tclsetvar("tctx::retval", oldprop);
  } else {
    tclsetvar("tctx::retval","");
  }
  {
    Xschem_ctx *own = xctx; /* issue 2078: the form's mark comes off the window that got it */
    int own_n = own->window_number;
    own->semaphore++;
    tcleval("text_line {Input property:} 0 normal");
    window_mark_lower(own);
    /* and a form answered after another tab came in front changes nothing (window_form_elsewhere()) */
    if(window_form_elsewhere(own_n, strcmp(form_rcode(),"") != 0, "Edit properties")) {
      my_free(_ALLOC_ID_, &oldprop);
      return 0;
    }
  }
  preserve = tclgetboolvar("preserve_unchanged_attrs");
  if(strcmp(form_rcode(),"") )
  {
   xctx->push_undo();
   for(ii=0; ii<xctx->lastsel; ii++) {
     if(xctx->sel_array[ii].type != ARC) continue;

     i = xctx->sel_array[ii].n;
     c = xctx->sel_array[ii].col;
     oldbus = xctx->arc[c][i].bus;
     if(oldprop && preserve == 1) {
        set_different_token(&xctx->arc[c][i].prop_ptr, (char *) tclgetvar("tctx::retval"), oldprop);

     } else {
        my_strdup(_ALLOC_ID_, &xctx->arc[c][i].prop_ptr, (char *) form_retval());
     }
     old_fill = xctx->arc[c][i].fill;
     fill_ptr = get_tok_value(xctx->arc[c][i].prop_ptr,"fill",0);
     if( !strcmp(fill_ptr,"full") )
       xctx->arc[c][i].fill = 2; /* bit 1: solid fill (not stippled) */
     else if( !strboolcmp(fill_ptr,"true") )
       xctx->arc[c][i].fill = 1;
     else
       xctx->arc[c][i].fill = 0;
     old_dash = xctx->arc[c][i].dash;
     dash = get_tok_value(xctx->arc[c][i].prop_ptr,"dash",0);
     if( strcmp(dash, "") ) {
       int d = atoi(dash);
       xctx->arc[c][i].dash = (short)(d >= 0 ? d : 0);
     } else
       xctx->arc[c][i].dash = 0;

     bus = xctx->arc[c][i].bus = get_attr_val(get_tok_value(xctx->arc[c][i].prop_ptr,"bus",0));
     if(bus > 0.0) width = XLINEWIDTH(bus) / 2.0;
     else width = INT_BUS_WIDTH(xctx->lw) / 2.0;
     if(oldbus / 2.0 > width) width = XLINEWIDTH(oldbus) / 2.0;

     if(oldbus != bus || old_fill != xctx->arc[c][i].fill || old_dash != xctx->arc[c][i].dash) {
       if(!drw) {
         bbox(START,0.0,0.0,0.0,0.0);
         drw = 1;
       }
       arc_bbox(xctx->arc[c][i].x, xctx->arc[c][i].y, xctx->arc[c][i].r, 0, 360, &x1,&y1,&x2,&y2);
       bbox(ADD, x1 - width, y1 - width, x2 + width, y2 + width);
     }
   }
   if(drw) {
     bbox(SET , 0.0 , 0.0 , 0.0 , 0.0);
     draw();
     bbox(END , 0.0 , 0.0 , 0.0 , 0.0);
   }
   modified = 1;
  }
  return modified;
}

static int edit_polygon_property(void)
{
  const char *fill_ptr;
  int old_fill;
  int oldbezier, bezier;
  int k;
  double x1=0., y1=0., x2=0., y2=0., oldbus = 0.0, bus = 0.0;
  int c, i, ii, old_dash;
  int drw = 0;
  char *oldprop = NULL;
  const char *dash;
  int preserve, modified = 0;
  double width;

  dbg(1, "edit_property(): input property:\n");
  my_strdup(_ALLOC_ID_, &oldprop, xctx->poly[xctx->sel_array[0].col][xctx->sel_array[0].n].prop_ptr);
  if(oldprop && oldprop[0]) {
    tclsetvar("tctx::retval", oldprop);
  } else {
    tclsetvar("tctx::retval","");
  }
  {
    Xschem_ctx *own = xctx; /* issue 2078: the form's mark comes off the window that got it */
    int own_n = own->window_number;
    own->semaphore++;
    tcleval("text_line {Input property:} 0 normal");
    window_mark_lower(own);
    /* and a form answered after another tab came in front changes nothing (window_form_elsewhere()) */
    if(window_form_elsewhere(own_n, strcmp(form_rcode(),"") != 0, "Edit properties")) {
      my_free(_ALLOC_ID_, &oldprop);
      return 0;
    }
  }
  preserve = tclgetboolvar("preserve_unchanged_attrs");
  if(strcmp(form_rcode(),"") )
  {
   xctx->push_undo();
   for(ii=0; ii<xctx->lastsel; ii++) {
     if(xctx->sel_array[ii].type != POLYGON) continue;

     i = xctx->sel_array[ii].n;
     c = xctx->sel_array[ii].col;

     oldbezier = !strboolcmp(get_tok_value(xctx->poly[c][i].prop_ptr,"bezier",0),"true") ;
     oldbus = xctx->poly[c][i].bus;
     if(oldprop && preserve == 1) {
        set_different_token(&xctx->poly[c][i].prop_ptr, (char *) tclgetvar("tctx::retval"), oldprop);
     } else {
        my_strdup(_ALLOC_ID_, &xctx->poly[c][i].prop_ptr, (char *) form_retval());
     }
     old_fill = xctx->poly[c][i].fill;
     old_dash = xctx->poly[c][i].dash;
     bezier = !strboolcmp(get_tok_value(xctx->poly[c][i].prop_ptr,"bezier",0),"true") ;
     xctx->poly[c][i].bus = bus = get_attr_val(get_tok_value(xctx->poly[c][i].prop_ptr,"bus",0));

     if(bus > 0.0) width = XLINEWIDTH(bus) / 2.0;
     else width = MAJOR(INT_BUS_WIDTH(xctx->lw) / 2.0, xctx->cadhalfdotsize);
     if(oldbus / 2.0 > width) width = XLINEWIDTH(oldbus) / 2.0;

     fill_ptr = get_tok_value(xctx->poly[c][i].prop_ptr,"fill",0);
     if( !strcmp(fill_ptr,"full") )
       xctx->poly[c][i].fill = 2; /* bit 1: solid fill (not stippled) */
     else if( !strboolcmp(fill_ptr,"true") )
       xctx->poly[c][i].fill = 1;
     else
       xctx->poly[c][i].fill = 0;
     dash = get_tok_value(xctx->poly[c][i].prop_ptr,"dash",0);
     if( strcmp(dash, "") ) {
       int d = atoi(dash);
       xctx->poly[c][i].dash = (short)(d >= 0 ? d : 0);
     } else
       xctx->poly[c][i].dash = 0;
     if(old_fill != xctx->poly[c][i].fill || old_dash != xctx->poly[c][i].dash ||
        oldbezier != bezier || oldbus != bus) {
       if(!drw) {
         bbox(START,0.0,0.0,0.0,0.0);
         drw = 1;
       }
       for(k=0; k<xctx->poly[c][i].points; ++k) {
         if(k==0 || xctx->poly[c][i].x[k] < x1) x1 = xctx->poly[c][i].x[k];
         if(k==0 || xctx->poly[c][i].y[k] < y1) y1 = xctx->poly[c][i].y[k];
         if(k==0 || xctx->poly[c][i].x[k] > x2) x2 = xctx->poly[c][i].x[k];
         if(k==0 || xctx->poly[c][i].y[k] > y2) y2 = xctx->poly[c][i].y[k];
       }
       bbox(ADD, x1-width, y1-width, x2+width, y2+width);
     }
   }
   if(drw) {
     bbox(SET , 0.0 , 0.0 , 0.0 , 0.0);
     draw();
     bbox(END , 0.0 , 0.0 , 0.0 , 0.0);
   }
   modified = 1;
  }
  return modified;
}


/* x=0 use text widget   x=1 use vim editor */
static int edit_text_property(int x)
{
  int rot, flip, modified = 0;
  #if HAS_CAIRO==1
  int customfont;
  #endif
  int sel, k, text_changed = 0, props_changed = 0, size_changed = 0, tmp;
  int c,l, preserve;
  double hsize = 0.4, vsize = 0.4, dtmp;
  double xx1,yy1,xx2,yy2;
  double pcx,pcy;      /* pin center 20070317 */
  char property[100];/* used for float 2 string conv (xscale  and yscale) overflow safe */
  /* const char *str; */
  char *oldprop = NULL;
  Xschem_ctx *own = xctx; /* issue 2078: the window the form is opened in */
  int own_n = xctx->window_number;

  if(x < 0 || x > 2) {
    fprintf(errfp, "edit_text_property() : unknown parameter x=%d\n",x);
    return 0;
  }
  dbg(1, "edit_text_property(): entering\n");
  sel = xctx->sel_array[0].n;
  my_strdup(_ALLOC_ID_, &oldprop, xctx->text[sel].prop_ptr);
  if(oldprop && oldprop[0])
     tclsetvar("props", oldprop);
  else
     tclsetvar("props","");
  tclsetvar("tctx::retval",xctx->text[sel].txt_ptr);
  my_snprintf(property, S(property), "%.16g",xctx->text[sel].yscale);
  tclsetvar("tctx::vsize",property);
  my_snprintf(property, S(property), "%.16g",xctx->text[sel].xscale);
  tclsetvar("tctx::hsize",property);
  if(x==0) {
    const char *props;
    own->semaphore++; /* issue 2078: the form's mark comes off the window that got it */
    tcleval("enter_text {text:} normal");
    window_mark_lower(own);
    /* issue 2078: THE FORM WAS LEFT WITH ANOTHER TAB IN FRONT. `sel` is a text of the window
     * the form was opened in; the tab in front may hold no text at all (xschem ended with
     * signal 11 here, at Cancel and at the corner too). Nothing of xctx->text[] is read or
     * written from here on: the answer is dropped (window_form_elsewhere(), xinit.c). */
    if(window_form_elsewhere(own_n, strcmp(form_rcode(),"") != 0, "Edit text")) {
      my_free(_ALLOC_ID_, &oldprop);
      return 0;
    }
    hsize =atof(tclgetvar("tctx::hsize"));
    vsize =atof(tclgetvar("tctx::vsize"));
    props = tclgetvar("props");
    if(xctx->text[sel].xscale != hsize || xctx->text[sel].yscale != vsize) {
      size_changed = 1;
    }
    if( (oldprop && strcmp(oldprop, tclgetvar("props"))) || (!oldprop && props[0]) ) props_changed = 1;
  }
  else if(x==2) tcleval("viewdata $tctx::retval");
  else tcleval("edit_vi_prop {Text:}"); /* x == 1 */
  /* issue 2078: the same after the editor, before xctx->text[sel] is read again */
  if(x != 0 && window_form_elsewhere(own_n, strcmp(form_rcode(),"") != 0, "Edit text")) {
    my_free(_ALLOC_ID_, &oldprop);
    return 0;
  }
  preserve = tclgetboolvar("preserve_unchanged_attrs");
  if(x == 0 || x == 1) {
    if(strcmp(xctx->text[sel].txt_ptr, form_retval() ) ) {
      dbg(1, "edit_text_property(): x=%d, text_changed=1\n", x);
      text_changed=1;
    }
  }
  if(strcmp(form_rcode(),"") )
  {
    char *estr = NULL;
    dbg(1, "edit_text_property(): tctx::rcode !=\"\"\n");
    if(text_changed || size_changed || props_changed) {
      modified = 1;
      xctx->push_undo();
    }
    /* set_modify(-2); */ /* ? Not needed, overkill... clear text floater caches */
    for(k=0;k<xctx->lastsel; ++k)
    {
      if(xctx->sel_array[k].type!=xTEXT) continue;
      sel=xctx->sel_array[k].n;
      rot = xctx->text[sel].rot; /* calculate bbox, some cleanup needed here */
      flip = xctx->text[sel].flip;
      #if HAS_CAIRO==1
      customfont = set_text_custom_font(&xctx->text[sel]);
      #endif
      estr = my_expand(get_text_floater(sel), tclgetintvar("tabstop"));
      text_bbox(estr, xctx->text[sel].xscale,
                xctx->text[sel].yscale, (short)rot, (short)flip, xctx->text[sel].hcenter,
                xctx->text[sel].vcenter, xctx->text[sel].x0, xctx->text[sel].y0,
                &xx1,&yy1,&xx2,&yy2, &tmp, &dtmp);
      my_free(_ALLOC_ID_, &estr);
      #if HAS_CAIRO==1
      if(customfont) {
        cairo_restore(xctx->cairo_ctx);
      }
      #endif
      /* dbg(1, "edit_property(): text props=%s text=%s\n", tclgetvar("props"), tclgetvar("tctx::retval")); */
      if(text_changed) {
        my_free(_ALLOC_ID_, &xctx->text[sel].floater_ptr);
        /* Owned pin-name view (Option B): renaming the label renames its pin via the
         * robust owner_pin_id link (handled after txt_ptr is updated, below). For an
         * ordinary text keep the legacy name-match+proximity pin-rename heuristic. */
        if(!xctx->text[sel].owner_pin_id) {
          double cg = tclgetdoublevar("cadgrid");
          c = xctx->rects[PINLAYER];
          for(l=0;l<c; ++l) {
            if(xctx->text[sel].txt_ptr &&
                !strcmp( (get_tok_value(xctx->rect[PINLAYER][l].prop_ptr, "name",0)), xctx->text[sel].txt_ptr) ) {
              pcx = (xctx->rect[PINLAYER][l].x1+xctx->rect[PINLAYER][l].x2)/2.0;
              pcy = (xctx->rect[PINLAYER][l].y1+xctx->rect[PINLAYER][l].y2)/2.0;
              if(
                  /* 20171206 20171221 */
                  (fabs( (yy1+yy2)/2 - pcy) < cg/2 &&
                  (fabs(xx1 - pcx) < cg*3 || fabs(xx2 - pcx) < cg*3) )
                  ||
                  (fabs( (xx1+xx2)/2 - pcx) < cg/2 &&
                  (fabs(yy1 - pcy) < cg*3 || fabs(yy2 - pcy) < cg*3) )
              ) {
                my_strdup(_ALLOC_ID_, &xctx->rect[PINLAYER][l].prop_ptr,
                  subst_token(xctx->rect[PINLAYER][l].prop_ptr, "name",
                  (char *) form_retval()) );
              }
            }
          }
        }
        my_strdup2(_ALLOC_ID_, &xctx->text[sel].txt_ptr, (char *) form_retval());
      }
      if(props_changed) {
        if(oldprop && preserve)
          set_different_token(&xctx->text[sel].prop_ptr, (char *) tclgetvar("props"), oldprop);
        else
          my_strdup(_ALLOC_ID_, &xctx->text[sel].prop_ptr,(char *) tclgetvar("props"));

        my_free(_ALLOC_ID_, &xctx->text[sel].floater_ptr);
        set_text_flags(&xctx->text[sel]);
      }
      /* 0614: THE CLASS IS NOW A FUNCTION OF THE CONTENT, NOT ONLY OF prop_ptr.
       * txt_ptr is replaced above under `text_changed` while set_text_flags() runs
       * under `props_changed`, so a CONTENT-ONLY edit through this dialog used to
       * leave the implicit annotation class computed from the OLD string -- a text
       * the user just turned into `@spice_get_voltage` would not follow the mask
       * until the file was reloaded. `xschem setprop text n txt_ptr`
       * (scheduler.c) already re-runs it; this is the same repair for the one path
       * a script cannot drive (it reads its new text out of a Tk widget). */
      if(text_changed && !props_changed) {
        set_text_flags(&xctx->text[sel]);
      }
      if(text_changed || props_changed) {
        get_text_floater(sel); /* update xctx->text[sel].floater_ptr cache */
      }
      if(size_changed) {
        xctx->text[sel].xscale=hsize;
        xctx->text[sel].yscale=vsize;
      }
      /* P3 write-through: if this text is an owned pin-name view, fold edits back into
       * the pin tokens (content -> name=, size -> name_size). */
      if(xctx->text[sel].owner_pin_id) {
        if(text_changed) pin_rename_from_view(sel);
        if(size_changed) pin_view_writeback(sel);
      }
    } /* for(k=0;k<xctx->lastsel; ++k) */
    draw();
  }
  my_free(_ALLOC_ID_, &oldprop);
  return modified;
}

/* The findings of the PDK's drc= checkers for instance <i> of the current sheet, or for
 * all of them (i < 0): one warning line each in the CIW, stderr without a window. With
 * <cell> every line names it in front, which is how a netlister reports a finding in a
 * subcircuit (drc_check_cell()). The lines of the call are left in the Tcl list
 * devlim::drc_lines. Nothing on the sheet is changed. */
static int drc_check_as(int i, const char *cell)
{
  int j, ret = 0;
  char *drc = NULL, *res = NULL;
  char *check_result = NULL;
  int start = 0;
  int end = xctx->instances;

  /* Each symbol names its own checker in drc= (the bundled workareas' are
   * sky130_fet_drc / sg13g2_fet_drc); a symbol whose checker is not loaded is skipped
   * below. The old gate -- run only when a proc called `fet_drc` existed -- never
   * opened in this tree, where no PDK defines that name, so every check was dead. */
  if(i >= 0 && i < xctx->instances) {
    start = i;
    end = i + 1;
  }
  for(j = start; j < end; j++) {
    if(xctx->inst[j].ptr < 0) continue;
    my_strdup(_ALLOC_ID_, &drc, get_tok_value(xctx->sym[xctx->inst[j].ptr].prop_ptr, "drc", 2));
    if(drc && drc[0]) {
      char proc[200];
      if(sscanf(drc, " %199[^ \t\n{}]", proc) != 1) continue;
      tclsetvar("devlim::a_proc", proc);
      if(!tcleval("info procs [list $devlim::a_proc]")[0]) continue;
      my_strdup(_ALLOC_ID_, &res, translate3(drc, 1,
                xctx->inst[j].prop_ptr, xctx->sym[xctx->inst[j].ptr].templ, NULL, NULL));
      dbg(1, "drc_check(): res = |%s|, drc=|%s|\n", res, drc);
      if(res) {
        const char *result;
        const char *replace_res;

        replace_res = str_replace(res, "@symname", xctx->sym[xctx->inst[j].ptr].name, '\\', -1);
        result = tcleval(replace_res);
        if(result && result[0]) {
          ret = 1;
          my_mstrcat(_ALLOC_ID_, &check_result,  result, NULL);
        }
      }
    }
  }
  if(drc) my_free(_ALLOC_ID_, &drc);
  if(res) my_free(_ALLOC_ID_, &res);
  tcleval("set devlim::drc_lines {}");
  if(check_result) {
    tclsetvar("devlim::a_drc", check_result);
    tclsetvar("devlim::a_cell", cell ? cell : "");
    tcleval("foreach l [split $devlim::a_drc \\n] {"
            " if {[string trim $l] eq {}} continue ;"
            " if {$devlim::a_cell ne {}} { set l \"$devlim::a_cell: $l\" } ;"
            " lappend devlim::drc_lines $l }");
    /* issue 2153: no flood. More than three devices that break the same rule keep three
     * lines and get one closing line with the count of the rest (devlim::drc_group,
     * src/property_form.tcl) */
    tcleval("if {[llength [info procs ::devlim::drc_group]]} {"
            " catch {set devlim::drc_lines [devlim::drc_group $devlim::drc_lines]} }");
    if(has_x) {
      /* to the CIW, one warning line per finding: a popup at every load of a design
       * that carries an old violation would be noise (user request 2026-11-12) */
      tcleval("foreach l $devlim::drc_lines { catch {ciw_echo \"warning: $l\" note} }");
    } else {
      dbg(0, "%s\n", tcleval("join $devlim::drc_lines \\n"));
    }
    my_free(_ALLOC_ID_, &check_result);
  }
  return ret;
}

int drc_check(int i)
{
  return drc_check_as(i, NULL);
}

/* The same check for the sheet a netlister is writing (issue 1788): the simulation
 * netlisters call it for the top cell and for every subcircuit they descend into, so an
 * instance outside what its device allows is named, with its cell, when the netlist is
 * made, and not only on the sheet that happens to be open. The findings of one netlist
 * run are collected in the Tcl list devlim::netlist_drc, which the netlister empties
 * first (drc_check_netlist_begin()). Netlisting goes on: this is a warning. */
int drc_check_cell(void)
{
  int ret;
  char cell[PATH_MAX];
  my_strncpy(cell, get_cell(xctx->sch[xctx->currsch], 0), S(cell));
  ret = drc_check_as(-1, cell);
  if(ret) tcleval("lappend devlim::netlist_drc {*}$devlim::drc_lines");
  return ret;
}

void drc_check_netlist_begin(void)
{
  tcleval("set devlim::netlist_drc {}");
}

/* Core apply: fan the change set (new_prop vs old_prop) out to the instances
 * named by <scope> relative to <displayed_inst>. Reads symbol / no_change_attrs
 * / user_wants_copy_cell globals. Changed-fields-only is the unconditional
 * contract; one undo is pushed for the whole call. Returns 1 if modified.
 * Shared by update_symbol() (the post-close path for the vim/legacy editor) and
 * apply_instance_properties() (the mid-session `xschem apply_properties`
 * command driving the slick form's Apply / OK).
 *   scope: "current"  -> only <displayed_inst>
 *          "selected" -> every selected ELEMENT (the multi-edit set)
 *          "all"      -> every instance of <displayed_inst>'s master this sheet */
/* Resolve <scope> (current|selected|all) relative to the displayed instance into
 * a list of instance indices written into the caller-provided targets[] (sized
 * at least xctx->instances+1); returns the count. The single source of truth for
 * "what an Apply/OK touches", shared by apply_symbol_prop() and the
 * `xschem highlight_scope` overlay so the outlined set == the applied set
 * (decision doc D3). Per D7 the displayed instance's MASTER defines the edited
 * kind: both 'selected' and 'all' are filtered to instances of that master, so a
 * mixed-master selection only fans the edit to the same-master instances. The
 * master is read at call time (callers that may reassign inst[].ptr must resolve
 * before mutating). */
int scope_targets(int displayed_inst, const char *scope, int *targets)
{
  int i, k, n = 0;
  int master = xctx->inst[displayed_inst].ptr;
  if(!strcmp(scope, "all")) {
    for(i = 0; i < xctx->instances; ++i) {
      if(xctx->inst[i].ptr == master) targets[n++] = i;
    }
  } else if(!strcmp(scope, "selected")) {
    /* issue 2226 (the second reading, F2): the selection as it is NOW. A device selected by
     * `xschem select instance` (a script; the lines a Cancel's restore leaves in the session
     * log, given again at a replay) is in the list only once the list is built again; the
     * write met the list as it stood before, and wrote nothing. */
    rebuild_selected_array();
    for(k = 0; k < xctx->lastsel; ++k) {
      if(xctx->sel_array[k].type == ELEMENT &&
         xctx->inst[xctx->sel_array[k].n].ptr == master) targets[n++] = xctx->sel_array[k].n;
    }
  } else { /* current */
    targets[n++] = displayed_inst;
  }
  return n;
}

/* Pin analog of scope_targets(): resolve <scope> (current|selected|all) for the
 * SYMBOL editor's pins (rects on PINLAYER) into a list of rect[PINLAYER][] indices
 * written into targets[] (sized at least xctx->rects[PINLAYER]+1); returns the count.
 * The single source of truth for "what a pin Apply/OK touches", used by the
 * apply_pin_prop command (and, once SP3 lands, the highlight_pin_scope overlay, so the
 * outlined set == the applied set); spec doc/claude/specs/symbol_editor_apply_scope.md §5.1.
 *   current  -> { primary_n }  (the pin the form displayed; sel_array[0])
 *   selected -> every selected xRECT on PINLAYER (sel_array order)
 *   all      -> every PINLAYER rect of this symbol
 * A pin has no instance-master, so 'all' == all pins of the current symbol. */
int pin_scope_targets(int primary_n, const char *scope, int *targets)
{
  int i, k, n = 0;
  if(!strcmp(scope, "all")) {
    for(i = 0; i < xctx->rects[PINLAYER]; ++i) targets[n++] = i;
  } else if(!strcmp(scope, "selected")) {
    for(k = 0; k < xctx->lastsel; ++k) {
      if(xctx->sel_array[k].type == xRECT && xctx->sel_array[k].col == PINLAYER)
        targets[n++] = xctx->sel_array[k].n;
    }
  } else { /* current */
    if(primary_n >= 0 && primary_n < xctx->rects[PINLAYER]) targets[n++] = primary_n;
  }
  return n;
}

/* ===== Cadence-style pin-rename label propagation ==========================
 * doc/claude/specs/pin_rename_propagation.md
 *
 * Renaming an interface PIN rewrites every NET LABEL on the same sheet that
 * carried the old name, so the connectivity the user drew survives the rename.
 * Without it the rename silently disconnects: the pin joins a new net, the
 * labels stay on the old one, and nothing on the canvas says so.
 *
 * Split into a PURE decision (pin_rename_targets) and a thin mutation shell
 * (propagate_pin_rename) so every rule is inspectable without mutating, and so
 * the rule that decides and the rule that acts cannot drift apart.
 *
 * Every ambiguity REFUSES the whole propagation and warns, rather than
 * propagating part of it. A partial rewrite leaves the sheet looking
 * self-consistent while the netlist is wrong -- and it erases the very ERC
 * evidence (sym_vs_sch_pins orphan-label errors) that would otherwise report
 * the damage. Refusing restores the loud pre-feature failure. */

const char *pin_rename_status_str(int status)
{
  switch(status) {
    case PRR_OK:         return "ok";
    case PRR_MERGE:      return "merge";
    case PRR_NOT_PIN:    return "not a pin";
    case PRR_SAME:       return "unchanged";
    case PRR_EMPTY_OLD:  return "no previous name";
    case PRR_EMPTY_NEW:  return "no new name";
    case PRR_AMBIGUOUS:  return "another pin still has that name";
    case PRR_GLOBAL_OLD: return "old name is a global net";
    case PRR_GLOBAL_NEW: return "new name is a global net";
    case PRR_BUSOVERLAP: return "a bus label overlaps that name";
    case PRR_SELECTED:   return "a matching label is selected";
    default:             return "not applicable";
  }
}

/* Is <name> a global net on this sheet? "0" is ground by definition (netlist.c),
 * otherwise a name is global when some label instance carrying it declares
 * global=true|ground -- looked up on the instance first, then on its symbol, the
 * same two-step the netlister uses (netlist.c: the tok_size test tells the two
 * apart, an absent token leaving tok_size 0). */
static int pin_rename_is_global_name(const char *name)
{
  int i;
  if(!name || !name[0]) return 0;
  if(!strcmp(name, "0")) return 1;
  for(i = 0; i < xctx->instances; ++i) {
    const char *g;
    char *t;
    if(xctx->inst[i].ptr < 0) continue;
    t = xctx->sym[xctx->inst[i].ptr].type;
    if(!t || strcmp(t, "label")) continue;
    if(strcmp(get_tok_value(xctx->inst[i].prop_ptr, "lab", 0), name)) continue;
    g = get_tok_value(xctx->inst[i].prop_ptr, "global", 0);
    if(!xctx->tok_size) g = get_tok_value(xctx->sym[xctx->inst[i].ptr].prop_ptr, "global", 0);
    if(!strcmp(g, "ground") || !strboolcmp(g, "true")) return 1;
  }
  return 0;
}

int pin_rename_targets(int src_inst, const char *oldlab, const char *newlab,
                       int *targets, int *status)
{
  int i, n = 0, merge = 0;
  char *type;
  char *cand = NULL;   /* private copy: get_tok_value's buffer is reused below */

  *status = PRR_BAD_INST;
  if(src_inst < 0 || src_inst >= xctx->instances || xctx->inst[src_inst].ptr < 0) return 0;
  type = xctx->sym[xctx->inst[src_inst].ptr].type;
  if(!type || !IS_PIN(type))            { *status = PRR_NOT_PIN;   return 0; }
  if(!oldlab || !oldlab[0])             { *status = PRR_EMPTY_OLD; return 0; }
  if(!newlab || !newlab[0])             { *status = PRR_EMPTY_NEW; return 0; }
  if(!strcmp(newlab, oldlab))           { *status = PRR_SAME;      return 0; }
  /* Globals span the hierarchy while this rewrite is sheet-local: moving the vdd
   * instances on one sheet would split the power net from the rest of the design,
   * and dragging a signal net onto ground is a design-wide short no ERC reports. */
  if(pin_rename_is_global_name(oldlab)) { *status = PRR_GLOBAL_OLD; return 0; }
  if(pin_rename_is_global_name(newlab)) { *status = PRR_GLOBAL_NEW; return 0; }

  for(i = 0; i < xctx->instances; ++i) {
    char *t;
    int is_pin, is_label;
    if(i == src_inst || xctx->inst[i].ptr < 0) continue;
    t = xctx->sym[xctx->inst[i].ptr].type;
    if(!t) continue;
    is_pin = IS_PIN(t);
    is_label = !strcmp(t, "label");
    if(!is_pin && !is_label) continue;
    my_strdup2(_ALLOC_ID_, &cand, get_tok_value(xctx->inst[i].prop_ptr, "lab", 0));
    if(!strcmp(cand, oldlab)) {
      /* another PORT still declares this net: the labels belong to both, and
       * following one of them silently disconnects the other */
      if(is_pin)                        { *status = PRR_AMBIGUOUS; n = 0; goto done; }
      /* a selected label is one the user is editing directly; skipping just that
       * one would split the net (xschem connects by name across disjoint
       * geometry), so refuse the lot -- this is also what keeps change_index.tcl's
       * +/- keys from bumping the same label twice */
      if(xctx->inst[i].sel == SELECTED)  { *status = PRR_SELECTED;  n = 0; goto done; }
      targets[n++] = i;
      continue;
    }
    if(!strcmp(cand, newlab)) merge = 1;
    /* a bus label that shares bits with OLD but is not OLD (A[2] vs A[3:0]) has no
     * defined partial rename: renaming the exact label alone would strand it */
    if(is_label && flyline_same_net(cand, oldlab)) { *status = PRR_BUSOVERLAP; n = 0; goto done; }
  }
  *status = merge ? PRR_MERGE : PRR_OK;
  done:
  my_free(_ALLOC_ID_, &cand);
  return n;
}

int propagate_pin_rename(int src_inst, const char *oldlab)
{
  int i, n, status = PRR_BAD_INST;
  int *targets = NULL;
  char *newlab_cmp = NULL;  /* evaluated: the net identity, what we MATCH on   */
  char *newlab_raw = NULL;  /* raw text: what we WRITE, so expressions track   */
  char *newprop = NULL;
  char msg[512];

  if(src_inst < 0 || src_inst >= xctx->instances) return 0;
  if(!tclgetboolvar("pin_rename_propagate")) return 0;
  /* with_quotes 0 = the value the netlister sees (tcl_hook2 applied), 3 = the
   * literal text with backslashes/quotes kept and no evaluation. Writing the
   * evaluated form into the labels would freeze them to a snapshot of an
   * expression-valued pin name and let the two diverge later. */
  my_strdup2(_ALLOC_ID_, &newlab_cmp, get_tok_value(xctx->inst[src_inst].prop_ptr, "lab", 0));
  my_strdup2(_ALLOC_ID_, &newlab_raw, get_tok_value(xctx->inst[src_inst].prop_ptr, "lab", 3));

  targets = my_malloc(_ALLOC_ID_, (xctx->instances + 1) * sizeof(int));
  n = pin_rename_targets(src_inst, oldlab, newlab_cmp, targets, &status);

  /* Warn on everything a user would notice; stay silent on the no-ops that every
   * property Apply passes through. Both channels: the status bar is what a GUI
   * user sees, the info buffer is what a headless test can read back. */
  if(status == PRR_AMBIGUOUS || status == PRR_GLOBAL_OLD || status == PRR_GLOBAL_NEW ||
     status == PRR_BUSOVERLAP || status == PRR_SELECTED) {
    my_snprintf(msg, S(msg), "pin rename %s -> %s: net labels NOT renamed (%s)",
                oldlab, newlab_cmp, pin_rename_status_str(status));
    statusmsg(msg, 1);
    statusmsg(msg, 2);
  } else if(status == PRR_MERGE && n > 0) {
    my_snprintf(msg, S(msg), "pin rename %s -> %s: %d net label(s) renamed onto the existing net %s",
                oldlab, newlab_cmp, n, newlab_cmp);
    statusmsg(msg, 1);
    statusmsg(msg, 2);
  }
  if(n > 0) {
    for(i = 0; i < n; ++i) {
      int t = targets[i];
      my_strdup(_ALLOC_ID_, &newprop, subst_token(xctx->inst[t].prop_ptr, "lab", newlab_raw));
      my_strdup(_ALLOC_ID_, &xctx->inst[t].prop_ptr, newprop);
      set_inst_flags(&xctx->inst[t]);
      symbol_bbox(t, &xctx->inst[t].x1, &xctx->inst[t].y1, &xctx->inst[t].x2, &xctx->inst[t].y2);
    }
    xctx->prep_hash_inst = 0;
    xctx->prep_net_structs = 0;
    xctx->prep_hi_structs = 0;
    dbg(1, "propagate_pin_rename(): %s -> %s on %d label(s)\n", oldlab, newlab_raw, n);
  }
  my_free(_ALLOC_ID_, &newprop);
  my_free(_ALLOC_ID_, &newlab_cmp);
  my_free(_ALLOC_ID_, &newlab_raw);
  my_free(_ALLOC_ID_, &targets);
  return n;
}

/* keep_name: when nonzero, do NOT rewrite the instance name's first character to the
 * new symbol's template prefix on a symbol change (the slick Edit Properties form treats
 * the dedicated Name field as authoritative -- an instance name is arbitrary and a source
 * change must not re-prefix it; issue 0058). All other behavior (re-point master, name
 * uniqueness, bbox) is unchanged. */
/* Device geometry limits (user request 2026-11-12): after an edit has written instance
 * <i>'s property string, let the PDK's registered limits correct a W/L the edit took
 * below its minimum or above its maximum, with a CIW warning (devlim::clamp_edit,
 * src/property_form.tcl). <new_prop>/<old_prop> are the form's after/before strings,
 * which tell the clamp what this edit changed. No provider registered: a no-op.
 * Also called by `xschem setprop instance` (scheduler.c), so a scripted edit is
 * clamped the same way. */
/* issue 2201: <own_prop> is instance <i>'s OWN property string as it was before this edit.
 * With `Apply to` on several devices <old_prop> is the SHOWN device's text, and a word typed
 * as a count was put back to the shown device's count on every one of them (3, 5000, 7 and
 * 1000 all became 2). The limits put a count that is no number back to what THIS device held
 * (devlim::corrections reads it from the last word it is given). For `xschem setprop
 * instance` the two are the same string. */
static void devlim_clamp_own(int i, const char *new_prop, const char *old_prop, const char *own_prop)
{
  char *cell = NULL, *model = NULL, *dot;
  const char *base, *res;
  if(!tcleval("info procs ::devlim::clamp_edit")[0]) return;
  if(!xctx->inst[i].name || xctx->inst[i].ptr < 0) return;
  base = strrchr(xctx->inst[i].name, '/');
  my_strdup2(_ALLOC_ID_, &cell, base ? base + 1 : xctx->inst[i].name);
  dot = strstr(cell, ".sym");
  if(dot && !dot[4]) *dot = '\0';
  my_strdup2(_ALLOC_ID_, &model, get_tok_value(xctx->inst[i].prop_ptr, "model", 0));
  if(!model[0])
    my_strdup2(_ALLOC_ID_, &model, get_tok_value(xctx->sym[xctx->inst[i].ptr].templ, "model", 0));
  tclsetvar("devlim::a_inst", xctx->inst[i].instname ? xctx->inst[i].instname : "");
  tclsetvar("devlim::a_cell", cell);
  tclsetvar("devlim::a_model", model);
  tclsetvar("devlim::a_old", old_prop ? old_prop : "");
  tclsetvar("devlim::a_new", new_prop ? new_prop : "");
  tclsetvar("devlim::a_prop", xctx->inst[i].prop_ptr ? xctx->inst[i].prop_ptr : "");
  tclsetvar("devlim::a_own", own_prop ? own_prop : "");
  res = tcleval("devlim::clamp_edit $devlim::a_inst $devlim::a_cell $devlim::a_model"
                " $devlim::a_old $devlim::a_new $devlim::a_prop $devlim::a_own");
  if(res && res[0]) my_strdup(_ALLOC_ID_, &xctx->inst[i].prop_ptr, res);
  my_free(_ALLOC_ID_, &cell);
  my_free(_ALLOC_ID_, &model);
}
void devlim_clamp(int i, const char *new_prop, const char *old_prop)
{
  devlim_clamp_own(i, new_prop, old_prop, old_prop);
}

/* issue 2062: is <val> a value the limits would not take for <tok> of instance <i>: no number,
 * for a token the limits keep a count (devlim::not_taken, src/property_form.tcl)? Asked by
 * `xschem setprop instance` before it pushes an undo step or writes anything. Answers 1 with
 * the sentence in *why (the caller frees it), 0 when the value is taken or corrected as
 * before; no provider registered: 0. Reads only. */
int devlim_not_taken(int i, const char *tok, const char *val, char **why)
{
  char *cell = NULL, *model = NULL, *new_prop = NULL, *dot;
  const char *base, *res;
  int not_taken = 0;
  if(!tcleval("info procs ::devlim::not_taken")[0]) return 0;
  if(!xctx->inst[i].name || xctx->inst[i].ptr < 0) return 0;
  base = strrchr(xctx->inst[i].name, '/');
  my_strdup2(_ALLOC_ID_, &cell, base ? base + 1 : xctx->inst[i].name);
  dot = strstr(cell, ".sym");
  if(dot && !dot[4]) *dot = '\0';
  my_strdup2(_ALLOC_ID_, &model, get_tok_value(xctx->inst[i].prop_ptr, "model", 0));
  if(!model[0])
    my_strdup2(_ALLOC_ID_, &model, get_tok_value(xctx->sym[xctx->inst[i].ptr].templ, "model", 0));
  my_strdup2(_ALLOC_ID_, &new_prop, subst_token(xctx->inst[i].prop_ptr, tok, val));
  tclsetvar("devlim::a_inst", xctx->inst[i].instname ? xctx->inst[i].instname : "");
  tclsetvar("devlim::a_cell", cell);
  tclsetvar("devlim::a_model", model);
  tclsetvar("devlim::a_old", xctx->inst[i].prop_ptr ? xctx->inst[i].prop_ptr : "");
  tclsetvar("devlim::a_new", new_prop);
  tclsetvar("devlim::a_tok", tok);
  /* a rule that fails must not stop the command: an error here is "taken" */
  res = tcleval("if {[catch {devlim::not_taken $devlim::a_inst $devlim::a_cell $devlim::a_model"
                " $devlim::a_old $devlim::a_new $devlim::a_tok} devlim::a_why]} {set devlim::a_why {}}"
                " ; set devlim::a_why");
  if(res && res[0]) {
    my_strdup2(_ALLOC_ID_, why, res);
    not_taken = 1;
  }
  my_free(_ALLOC_ID_, &cell);
  my_free(_ALLOC_ID_, &model);
  my_free(_ALLOC_ID_, &new_prop);
  return not_taken;
}

/* issue 2168: <cell> is the cell the edit names. NULL: the caller has no cell of its own to
 * say (update_symbol(), the editor that waits for its form: edit_symbol_property() set the Tcl
 * variable `symbol` for it a moment before) and the variables `symbol` and `no_change_attrs`
 * are read, as ever. The command `xschem apply_properties` never comes here with NULL
 * (apply_instance_properties()), and reads neither. */
static int apply_symbol_prop(const char *new_prop, const char *old_prop,
                             int displayed_inst, const char *scope, int keep_name,
                             const char *cell)
{
  int k, sym_number;
  int no_change_props=0;
  int only_different=1; /* changed-fields-only: the unconditional contract */
  int copy_cell=0;
  int prefix=0, old_prefix = 0;
  char *name = NULL, *ptr = NULL;
  char symbol[PATH_MAX], *translated_sym = NULL, *old_translated_sym = NULL;
  int changed_symbol = 0;
  int pushed=0;
  int *targets = NULL;       /* the instances this Apply touches (the scope) */
  int ntargets = 0;
  int *ii = &xctx->edit_sym_i; /* static var */
  int modified = 0;
  char *old_lab = NULL;      /* pin `lab` before this target's edit (propagation) */

  dbg(1, "apply_symbol_prop(): displayed_inst=%d scope=%s\n", displayed_inst, scope);
  *ii = displayed_inst;
  my_strncpy(symbol, cell ? cell : (char *) tclgetvar("symbol") , S(symbol));
  /* issue 2168: the box `No change properties` is the form's, like the cell: the command is
   * not held by a box that an earlier form left ticked (the form hands over the old text as
   * the new one when its box is ticked, slickprop::do_apply) */
  no_change_props = cell ? 0 : tclgetboolvar("no_change_attrs");
  copy_cell=tclgetboolvar("user_wants_copy_cell");
  /* 20191227 necessary? --> Yes since a symbol copy has already been done
     in edit_symbol_property() -> tcl edit_prop, this ensures new symbol is loaded from disk.
     if for some reason a symbol with matching name is loaded in xschem this
     may be out of sync wrt disk version */
  if(copy_cell) {
   move_back_drop(); /* issue 2428 */
   remove_symbols();
   link_symbols_to_instances(-1);
  }
  /* User edited the Symbol textbox */
  if(strcmp(symbol, xctx->inst[*ii].name)) {
    changed_symbol = 1;
  }

  /* Build the target instance list from <scope> via the shared resolver (the
   * single source of truth, also used by the `xschem highlight_scope` overlay so
   * the outlined set == the applied set by construction — decision doc D3/D7). */
  targets = my_malloc(_ALLOC_ID_, (xctx->instances + 1) * sizeof(int));
  ntargets = scope_targets(displayed_inst, scope, targets);

  for(k=0;k<ntargets; ++k) {
    dbg(1, "apply_symbol_prop(): for k loop: k=%d\n", k);
    *ii=targets[k];
    /* the pin name BEFORE this edit -- propagate_pin_rename() compares against it
     * after the property write below (get_tok_value's buffer is rotating, so copy) */
    my_strdup2(_ALLOC_ID_, &old_lab, get_tok_value(xctx->inst[*ii].prop_ptr, "lab", 0));
    old_prefix=(get_tok_value(xctx->sym[xctx->inst[*ii].ptr].templ, "name",0))[0];
    /* 20171220 calculate bbox before changes to correctly redraw areas */
    /* must be recalculated as cairo text extents vary with zoom factor. */
    symbol_bbox(*ii, &xctx->inst[*ii].x1, &xctx->inst[*ii].y1, &xctx->inst[*ii].x2, &xctx->inst[*ii].y2);
    my_strdup2(_ALLOC_ID_, &old_translated_sym, translate(*ii, xctx->inst[*ii].name));
    /* update property string from tcl dialog */
    if(!no_change_props)
    {
      if(only_different) {
        char * ss=NULL;
        my_strdup(_ALLOC_ID_, &ss, xctx->inst[*ii].prop_ptr);
        if( set_different_token(&ss, new_prop, old_prop) ) {
          char *own = NULL; /* issue 2201: this instance's own text before the edit */
          my_strdup2(_ALLOC_ID_, &own, xctx->inst[*ii].prop_ptr ? xctx->inst[*ii].prop_ptr : "");
          if(!pushed) { xctx->push_undo(); pushed=1;}
          my_strdup(_ALLOC_ID_, &xctx->inst[*ii].prop_ptr, ss);
          devlim_clamp_own(*ii, new_prop, old_prop, own); /* same undo slot as the edit */
          my_free(_ALLOC_ID_, &own);
        }
        my_free(_ALLOC_ID_, &ss);
      }
      else {
        if(new_prop) {
          if(!xctx->inst[*ii].prop_ptr || strcmp(xctx->inst[*ii].prop_ptr, new_prop)) {
            dbg(1, "apply_symbol_prop(): changing prop: |%s| -> |%s|\n",
                xctx->inst[*ii].prop_ptr, new_prop);
            if(!pushed) { xctx->push_undo(); pushed=1;}
            my_strdup(_ALLOC_ID_, &xctx->inst[*ii].prop_ptr, new_prop);
          }
        }  else {
          if(!pushed) { xctx->push_undo(); pushed=1;}
          my_strdup(_ALLOC_ID_, &xctx->inst[*ii].prop_ptr, "");
        }
      }
    }

    /* symbol reference changed? --> sym_number >=0, set prefix to 1st char
     * to use for inst name (from symbol template) */
    prefix = 0;
    sym_number = -1;
    my_strdup2(_ALLOC_ID_, &translated_sym, translate(*ii, symbol));
    dbg(1, "apply_symbol_prop: %s -- %s\n", translated_sym, old_translated_sym);
    if(changed_symbol ||
        ( !strcmp(symbol, xctx->inst[*ii].name) &&  strcmp(translated_sym, old_translated_sym) ) ) {
      sym_number=match_symbol(translated_sym); /* check if exist */
      if(sym_number>=0) {
        prefix=(get_tok_value(xctx->sym[sym_number].templ, "name",0))[0]; /* get new symbol prefix  */
      }
    }

    if(sym_number>=0) /* changing symbol ! */
    {
      if(!pushed) { xctx->push_undo(); pushed=1;}
      delete_inst_node(*ii); /* 20180208 fix crashing bug: delete node info if changing symbol */
                        /* if number of pins is different we must delete these data *before* */
                        /* changing ysmbol, otherwise *ii might end up deleting non allocated data. */
      my_strdup2(_ALLOC_ID_, &xctx->inst[*ii].name, rel_sym_path(symbol));
      xctx->inst[*ii].ptr=sym_number; /* update instance to point to new symbol */
    }
    my_free(_ALLOC_ID_, &translated_sym);
    my_free(_ALLOC_ID_, &old_translated_sym);

    /* if symbol changed ensure instance name (with new prefix char) is unique */
    /* preserve backslashes in name ---------0---------------------------------->. */
    my_strdup(_ALLOC_ID_, &name, get_tok_value(xctx->inst[*ii].prop_ptr, "name", 1));
    if(name && name[0] ) {
      char *old_name = NULL;
      dbg(1, "apply_symbol_prop(): prefix!='\\0', name=%s\n", name);
      /* change prefix if changing symbol type (unless the caller asked to keep the
       * instance name verbatim -- slick form, issue 0058) */
      if(!keep_name && prefix && old_prefix && old_prefix != prefix) {
        name[0]=(char)prefix;
        my_strdup(_ALLOC_ID_, &ptr, subst_token(xctx->inst[*ii].prop_ptr, "name", name) );
      } else {
        my_strdup(_ALLOC_ID_, &ptr, xctx->inst[*ii].prop_ptr);
      }
      /* set unique name of current inst */

      my_strdup2(_ALLOC_ID_, &old_name, xctx->inst[*ii].instname);



      if(strcmp(old_name, name)) {
        if(!pushed) { xctx->push_undo(); pushed=1;}
        if(!k) hash_names(-1, XINSERT);
        hash_names(*ii, XDELETE);
        dbg(1, "apply_symbol_prop(): delete %s\n", xctx->inst[*ii].instname);
        new_prop_string(*ii, ptr,               /* sets also inst[].instname */
           tclgetboolvar("disable_unique_names")); /* set new prop_ptr */
        hash_names(*ii, XINSERT);
        update_attached_floaters(old_name, *ii, 1);
        dbg(1, "apply_symbol_prop(): insert %s\n", xctx->inst[*ii].instname);
      }
      my_free(_ALLOC_ID_, &old_name);
    }
    set_inst_flags(&xctx->inst[*ii]);
    text_unworked_forget(*ii); /* issue 1972: its attributes were applied: a stray brace typed again is said again */
    /* A renamed interface pin drags its net labels along, in this same undo slot
     * (doc/claude/specs/pin_rename_propagation.md). No-op unless the edit really
     * renamed a pin, so it is safe on every Apply.
     *
     * ONLY for a single target. A fan-out Apply (scope=selected/all, and Shift+Q
     * which hardcodes "selected") gives every pin in the set the SAME new name:
     * pins A,B,C each with a label, set to Z, would propagate three times and
     * merge three distinct nets sheet-wide -- and the propagation then erases the
     * evidence, because sym_vs_sch_pins no longer sees orphan labels and
     * signal_short never fires on two nets that merely share a name. */
    if(ntargets == 1) propagate_pin_rename(*ii, old_lab);
  }  /* end for(k=0;k<ntargets; ++k) */

  if(pushed) modified = 1;
  /* new symbol bbox after prop changes (may change due to text length) */
  if(modified) {
    xctx->prep_hash_inst=0;
    xctx->prep_net_structs=0;
    xctx->prep_hi_structs=0;
    symbol_bbox(*ii, &xctx->inst[*ii].x1, &xctx->inst[*ii].y1, &xctx->inst[*ii].x2, &xctx->inst[*ii].y2);
    if(xctx->hilight_nets) {
      propagate_hilights(1, 1, XINSERT_NOREPLACE);
    }
    /* DRC check */
    drc_check(*ii);
  }
  /* redraw symbol with new props */
  set_modify(-2); /* reset floaters caches */
  draw();
  my_free(_ALLOC_ID_, &name);
  my_free(_ALLOC_ID_, &ptr);
  my_free(_ALLOC_ID_, &targets);
  my_free(_ALLOC_ID_, &old_lab);
  return modified;
}

/* Mid-session apply for the slick form's Apply / OK (P2): resolve the displayed
 * instance by its session-stable id (so it survives any reindexing between
 * applies) and fan the change set to <scope>. Exposed as the Tcl command
 * `xschem apply_properties <scope> <displayed_id> <new_prop> <old_prop> [keep_name]`.
 * keep_name (default 0): preserve the instance name across a source change (issue 0058).
 * Returns 1 if anything changed, 0 for a legit no-op, -1 if the displayed instance no
 * longer exists (regenerated/undone since the form opened -- issue 0042).
 * issue 2168: THE CELL IS THE INSTANCE'S OWN UNLESS THE CALL NAMES ANOTHER. <cell> is the
 * command's last word, the form's Symbol field (the form hands it over at OK and Apply, and
 * the line it writes into the session log names it when it is not the instance's own). With
 * no such word (NULL: a line of the log, a script) the instance keeps its cell. Before, the
 * cell was read here from the Tcl variable `symbol`, which holds whatever form was opened
 * last: a line of the log given again in a fresh xschem left the instance with no symbol, or
 * made it the cell of that other form. */
int apply_instance_properties(const char *scope, unsigned int displayed_id,
                              const char *new_prop, const char *old_prop, int keep_name,
                              const char *cell)
{
  int idx = inst_index_from_id(displayed_id);
  int modified;
  char *own = NULL;
  /* Target vanished/regenerated between form-open and Apply (intervening undo, symbol
   * reload, regenerate-abstract): return a DISTINCT code (-1) so the caller can surface
   * the dropped edit instead of mistaking it for a legit 0 no-op (issue 0042). */
  if(idx < 0) return -1;
  if(!cell) { /* a copy: the apply may give the instance another name string */
    my_strdup2(_ALLOC_ID_, &own, xctx->inst[idx].name ? xctx->inst[idx].name : "");
    cell = own;
  }
  modified = apply_symbol_prop(new_prop, old_prop, idx, scope, keep_name, cell);
  my_free(_ALLOC_ID_, &own);
  if(modified) set_modify(1);
  return modified;
}

/* The post-close apply path for the vim/legacy editor (x!=0). The slick form
 * (x==0) applies mid-session via apply_instance_properties instead and does not
 * route through here. x=0 use text widget   x=1 use vim editor */
static int update_symbol(const char *result, int x, int selected_inst)
{
  char *new_prop = NULL;
  int *netl_com = &xctx->netlist_commands; /* static var */
  int modified;

  dbg(1, "update_symbol(): entering, selected_inst = %d\n", selected_inst);
  if(!result) {
   dbg(1, "update_symbol(): edit symbol prop aborted\n");
   my_free(_ALLOC_ID_, &xctx->old_prop);
   return 0;
  }
  /* create new_prop updated attribute string */
  if(*netl_com && x==1) {
    my_strdup(_ALLOC_ID_,  &new_prop,
      subst_token(xctx->old_prop, "value", (char *) form_retval() )
    );
  }
  else {
    my_strdup(_ALLOC_ID_, &new_prop, (char *) form_retval());
  }
  /* legacy/vim path keeps the prior "all selected" semantics, which combined
   * with changed-fields-only reproduces the old behavior. */
  modified = apply_symbol_prop(new_prop, xctx->old_prop, selected_inst, "selected", 0, NULL);
  my_free(_ALLOC_ID_, &new_prop);
  my_free(_ALLOC_ID_, &xctx->old_prop);
  return modified;
}

/* x=0 use text widget   x=1 use vim editor */
static int edit_symbol_property(int x, int first_sel)
{
   char *result=NULL;
   int *ii = &xctx->edit_sym_i; /* static var */
   int *netl_com = &xctx->netlist_commands; /* static var */
   int modified = 0;

   *ii=xctx->sel_array[first_sel].n;
   *netl_com = 0;
   if ((xctx->inst[*ii].ptr + xctx->sym)->type!=NULL)
     *netl_com =
       !strcmp( (xctx->inst[*ii].ptr+ xctx->sym)->type, "netlist_commands");
   if(xctx->inst[*ii].prop_ptr!=NULL) {
     if(*netl_com && x==1) {
       tclsetvar("tctx::retval",get_tok_value( xctx->inst[*ii].prop_ptr,"value",2));
     } else {
       tclsetvar("tctx::retval",xctx->inst[*ii].prop_ptr);
     }
   }
   else {
     tclsetvar("tctx::retval","");
   }
   my_strdup(_ALLOC_ID_, &xctx->old_prop, xctx->inst[*ii].prop_ptr);
   tclsetvar("symbol",xctx->inst[*ii].name);

   if(x==0) {
     /* Hand the slick form the displayed instance + the selected ELEMENT set
      * by session-stable id (P2 Next/Prev navigation + the mid-session
      * `xschem apply_properties` command). The form applies WHILE open (Apply
      * button) and on OK via that command, reporting back through tctx::applied,
      * so the post-close update_symbol path is NOT used for x==0. */
     char idbuf[30];
     char *sel_ids = NULL;
     int s;
     my_snprintf(idbuf, S(idbuf), "%u", xctx->inst[*ii].id);
     tclsetvar("tctx::edit_inst_id", idbuf);
     for(s=0; s<xctx->lastsel; ++s) {
       if(xctx->sel_array[s].type != ELEMENT) continue;
       my_snprintf(idbuf, S(idbuf), "%s%u",
         sel_ids ? " " : "", xctx->inst[xctx->sel_array[s].n].id);
       my_strcat(_ALLOC_ID_, &sel_ids, idbuf);
     }
     tclsetvar("tctx::edit_sel_ids", sel_ids ? sel_ids : "");
     my_free(_ALLOC_ID_, &sel_ids);
     tclsetvar("tctx::applied", "0");
     tcleval("edit_prop {Input property:}");
     modified = tclgetboolvar("tctx::applied");
     my_free(_ALLOC_ID_, &xctx->old_prop);
   }
   else {
     Xschem_ctx *own = xctx; /* issue 2078: the window the editor is started for */
     int own_n = xctx->window_number;
     /* edit_vi_netlist_prop will replace \" with " before editing,
        replace back " with \" when done and wrap the resulting text with quotes
        ("text") when done */
     if(*netl_com && x==1)    tcleval("edit_vi_netlist_prop {Input property:}");
     else if(x==1)    tcleval("edit_vi_prop {Input property:}");
     else if(x==2)    tcleval("viewdata $tctx::retval");
     /* issue 2078: the editor was left with another tab in front: `*ii` is an instance of the
      * window it was started for, so nothing is written (update_symbol() below would write into
      * the tab in front). What that window noted for the form is given up if it is still there;
      * `ii` points into it and is not written through after its window may be gone. */
     if(window_form_elsewhere(own_n, strcmp(form_rcode(),"") != 0, "Edit properties")) {
       if(window_ctx_alive(own)) { own->edit_sym_i = -1; my_free(_ALLOC_ID_, &own->old_prop); }
       return 0;
     }
     /* issue 2078, later lines: a proc that left tctx::rcode not there gave no answer; what
      * its last command happened to return is dropped and nothing is written (update_symbol()
      * gives the edit up on a NULL). The editors of the tree always set the variable. */
     my_strdup(_ALLOC_ID_, &result, form_rcode_there() ? tclresult() : NULL);
     dbg(1, "edit_symbol_property(): before update_symbol, modified=%d\n", xctx->modified);
     modified = update_symbol(result, x, *ii);
     my_free(_ALLOC_ID_, &result);
     dbg(1, "edit_symbol_property(): done update_symbol, modified=%d\n", modified);
   }
   *ii=-1;
   return modified;
}

void change_elem_order(int n)
{
  xInstance tmpinst;
  xRect tmpbox;
  xWire tmpwire;
  xText tmptext;
  char tmp_txt[50]; /* overflow safe */
  int c, new_n, modified = 0;

  rebuild_selected_array();
  if(xctx->lastsel==1)
  {
    if(n < 0) {
      my_snprintf(tmp_txt, S(tmp_txt), "%d",xctx->sel_array[0].n);
      tclsetvar("tctx::retval",tmp_txt);
      {
        Xschem_ctx *own = xctx; /* issue 2078: the form's mark comes off the window that got it */
        int own_n = own->window_number;
        own->semaphore++;
        tclvareval("input_line {Object Sequence number} {} ", tmp_txt, NULL);
        window_mark_lower(own);
        /* and a form answered after another tab came in front changes nothing: xctx->sel_array[0]
         * below would be the selection of that other tab (window_form_elsewhere(), xinit.c) */
        {
          const char *ok = tclgetvar("input_line_ok"); /* 1: the form was left by its OK, not by its corner */
          if(window_form_elsewhere(own_n, ok && ok[0] == '1' && strcmp(form_retval(),"") != 0,
                                   "Change order")) return;
        }
      }
      if(strcmp(form_retval(),"") )
      {
        int c = 0;
        xctx->push_undo();
        modified = 1;
        xctx->prep_hash_inst=0;
        xctx->prep_net_structs=0;
        xctx->prep_hi_structs=0;
        xctx->prep_hash_wires=0;
        c = sscanf(form_retval(), "%d",&new_n);
        if(c != 1 ) return;
        if(new_n < 0) new_n = 0;
      } else {
        return; /* no data or Cancel */
      }
    } else {
      new_n = n;
      xctx->push_undo();
      modified = 1;
      xctx->prep_hash_inst=0;
      xctx->prep_net_structs=0;
      xctx->prep_hi_structs=0;
      xctx->prep_hash_wires=0;
    }

    if(xctx->sel_array[0].type==ELEMENT)
    {
      if(new_n>=xctx->instances) new_n=xctx->instances-1;
      tmpinst=xctx->inst[new_n];
      xctx->inst[new_n]=xctx->inst[xctx->sel_array[0].n];
      xctx->inst[xctx->sel_array[0].n]=tmpinst;
      dbg(1, "change_elem_order(): selected element %d\n", xctx->sel_array[0].n);
    }
    else if(xctx->sel_array[0].type==xRECT)
    {
      c=xctx->sel_array[0].col;
      if(new_n>=xctx->rects[c]) new_n=xctx->rects[c]-1;
      tmpbox=xctx->rect[c][new_n];
      xctx->rect[c][new_n]=xctx->rect[c][xctx->sel_array[0].n];
      xctx->rect[c][xctx->sel_array[0].n]=tmpbox;
      dbg(1, "change_elem_order(): selected rect %d\n", xctx->sel_array[0].n);
      if(c == GRIDLAYER) {
        if(xctx->graph_lastsel == new_n) xctx->graph_lastsel = xctx->sel_array[0].n;
        else if(xctx->graph_lastsel ==  xctx->sel_array[0].n) xctx->graph_lastsel = new_n;
      }
    }
    else if(xctx->sel_array[0].type==WIRE)
    {
      if(new_n>=xctx->wires) new_n=xctx->wires-1;
      tmpwire=xctx->wire[new_n];
      xctx->wire[new_n]=xctx->wire[xctx->sel_array[0].n];
      xctx->wire[xctx->sel_array[0].n]=tmpwire;
      dbg(1, "change_elem_order(): selected wire %d\n", xctx->sel_array[0].n);
    }
    else if(xctx->sel_array[0].type==xTEXT)
    {
      if(new_n>=xctx->texts) new_n=xctx->texts-1;
      tmptext=xctx->text[new_n];
      xctx->text[new_n]=xctx->text[xctx->sel_array[0].n];
      xctx->text[xctx->sel_array[0].n]=tmptext;
      dbg(1, "change_elem_order(): selected text %d\n", xctx->sel_array[0].n);
    }
    xctx->need_reb_sel_arr = 1;
    if(modified) set_modify(1);
  }
}


/* caller should free returned string */
char *str_chars_replace(const char *str, const char *replace_set, const char with)
{
  char *res = NULL;
  char *s;
  my_strdup(_ALLOC_ID_, &res, str);
  s = res;
  dbg(1, "*str_chars_replace(): %s\n", res);
  while( *s) {
    if(strchr(replace_set, *s)) {
      *s = with;
    }
    ++s;
  }
  return res;
}

/* 0063 atom 10: a property-dialog commit edits the whole prop string of the
 * *selected* object(s). It now records a REPLAYABLE line per selected object,
 * superseding the old property-edit audit marker (which a replayed session
 * silently skipped). Two data-model facts make this faithful:
 *
 *   - The setprop `allprops` arms (scheduler.c) set the whole prop string; the
 *     shape arms line/arc/polygon were added by this atom (they had no setprop
 *     case at all). One `xschem setprop <type> <ref> allprops {prop}` per object.
 *   - We READ EACH OBJECT'S COMMITTED prop_ptr back (not the dialog's single
 *     tctx::retval): a multi-object edit forces preserve_unchanged_attrs, so each
 *     object keeps its own distinct tokens (set_different_token) -- logging the raw
 *     retval would clobber them on replay.
 *
 * Reference form: an INSTANCE is addressed by its persistent name (survives
 * reload, resolved by get_instance); a SHAPE by type + layer(col) + array index.
 * Stable ids are deliberately NOT used: ids are session-only and re-minted on
 * reload, so an id recorded before a reload never resolves after one; the array
 * index is deterministic under a fixture load + ordered replay (the replay model).
 * The scheduler shape arms are the replay form and do NOT self-log (bypass), so a
 * replayed line is not re-logged (the instance arm self-logs identically, slice-5).
 *
 * TEXT carries three independent facets -- string (txt_ptr), size (independent
 * xscale/yscale), attributes (prop_ptr) -- that no single prop string holds, so it
 * emits a small bundle of setprop lines (txt_ptr / size / allprops).
 *
 * The slick INSTANCE form (edit_prop, x==0) already logs a real replayable
 * `xschem apply_properties`, so that path is excluded by the caller. */
static void log_prop_edit_one(int type, int n, int c, const char *elem_name)
{
  char cbuf[32], nbuf[32], hbuf[64], vbuf[64];
  const char *av[8];
  const char *p;
  av[0] = "xschem"; av[1] = "setprop";
  my_snprintf(nbuf, S(nbuf), "%d", n);
  my_snprintf(cbuf, S(cbuf), "%d", c);
  switch(type) {
    case WIRE:
      p = xctx->wire[n].prop_ptr;
      av[2] = "wire"; av[3] = nbuf; av[4] = "allprops"; av[5] = p ? p : "";
      log_action_argv(6, av);
      break;
    case ELEMENT:
      /* Address by the PRE-EDIT name: an instance edit via the external editor can
       * RENAME the instance (new_prop_string from the new name= token), so the
       * post-edit instname would not resolve against the reloaded fixture on replay.
       * The old name resolves, and the setprop-instance arm re-applies the rename
       * from the new prop's name= token. (Falls back to the live name if none was
       * captured.) 0063 atom 10 / adversarial review. */
      p = xctx->inst[n].prop_ptr;
      av[2] = "instance";
      av[3] = elem_name ? elem_name : (xctx->inst[n].instname ? xctx->inst[n].instname : "");
      av[4] = "allprops"; av[5] = p ? p : "";
      log_action_argv(6, av);
      break;
    case xRECT:  case LINE:  case ARC:  case POLYGON: {
      const char *tn;
      if(type == xRECT)      { p = xctx->rect[c][n].prop_ptr; tn = "rect"; }
      else if(type == LINE)  { p = xctx->line[c][n].prop_ptr; tn = "line"; }
      else if(type == ARC)   { p = xctx->arc[c][n].prop_ptr;  tn = "arc"; }
      else                   { p = xctx->poly[c][n].prop_ptr; tn = "poly"; }
      av[2] = tn; av[3] = cbuf; av[4] = nbuf; av[5] = "allprops"; av[6] = p ? p : "";
      log_action_argv(7, av);
      break;
    }
    case xTEXT: {
      const char *t = xctx->text[n].txt_ptr;
      p = xctx->text[n].prop_ptr;
      av[2] = "text"; av[3] = nbuf;
      av[4] = "txt_ptr"; av[5] = t ? t : "";              log_action_argv(6, av);
      my_snprintf(hbuf, S(hbuf), "%.16g", xctx->text[n].xscale);
      my_snprintf(vbuf, S(vbuf), "%.16g", xctx->text[n].yscale);
      av[4] = "size"; av[5] = hbuf; av[6] = vbuf;          log_action_argv(7, av);
      av[4] = "allprops"; av[5] = p ? p : "";              log_action_argv(6, av);
      break;
    }
  }
}

/* Emit one replayable line (bundle for text) per selected object of the dispatched
 * type -- the property edit fanned out only over that type (the edit_* loops skip
 * other types), and prop edits never reindex, so xctx->sel_array is still valid.
 * elem_names (if non-NULL) holds each selected object's PRE-EDIT instname, aligned
 * with sel_array, used to address ELEMENT lines (see log_prop_edit_one). */
static void log_prop_edit_replayable(int type, char **elem_names)
{
  int i;
  for(i = 0; i < xctx->lastsel; ++i) {
    if(xctx->sel_array[i].type != type) continue;
    log_prop_edit_one(type, xctx->sel_array[i].n, xctx->sel_array[i].col,
                      (type == ELEMENT && elem_names) ? elem_names[i] : NULL);
  }
}

/* THE ONE QUESTION OF THE DOORS INTO THE PROPERTIES: 1 when the door `x` (0 the form, 1 the
 * editor, 2 the view) does nothing because a form is up; the line is then said (form_up_say,
 * xschem.tcl) and the caller touches nothing. Asked by edit_property() first thing, and by
 * the command `xschem edit_prop <scope>` before it sets the `Apply to` (issue 2264).
 * issue 2166: a second door does nothing while a form is up. Asked before anything is
 * set: the variables edit_property() writes (tctx::retval, props, tctx::hsize, tctx::vsize)
 * are the ones the form that is up is bound to. With the instance's own form up, which
 * floats, the answer is 0. The door is named: the text's form stops all three, any other
 * form only the door `edit` (the view doors and the editor are as they were there).
 * issue 2263: the instance's form floats and follows its devices, so with it up the door
 * `edit` is the form's own only while a device is among what is selected. For a text, a
 * wire, a shape or the sheet's own property (nothing selected) the door would ask for
 * another form, which is the same window and cannot come: nothing came, nothing was said,
 * and the terminal got the line of a script that failed. Now the same line is said there
 * (the second word of form_up_say) and no form is asked for. A pin of a device opens a
 * viewer in a window of its own: not stopped. Reads the selection; changes nothing. */
int edit_property_refused(int x)
{
 if(!has_x) return 0;
 if(tcleval(x == 2 ? "form_up_say view" : x == 1 ? "form_up_say editor" : "form_up_say edit")[0] == '1') return 1;
 if(x != 0) return 0;
 rebuild_selected_array();
 if(xctx->lastsel == 1 && xctx->sel_array[0].type == INST_PIN) return 0;
 if(xctx->lastsel > 0 && xctx->sel_array[set_first_sel(0, -2, 0)].type == ELEMENT) return 0;
 return tcleval("form_up_say edit 1")[0] == '1';
}

/* Issue 2372: the sheet's own property written on the external editor's road reaches the
 * session log as the form's road writes it (sheet_prop_write, xschem.tcl): the undo point,
 * the mark of a changed sheet, the property of the sheet's kind. The property's line alone
 * left a log that, given again, held the property on a sheet that read unchanged (the
 * engine's command for the property writes the field and nothing else), and an `xschem
 * undo` line after it took back another step than the session's. */
static void log_sheet_prop_write(const char *val)
{
  const char *av[4];

  log_action("xschem push_undo");
  log_action("xschem set_modify 1");
  av[0] = "xschem"; av[1] = "set";
  av[2] = xctx->netlist_type == CAD_SYMBOL_ATTRS    ? "schsymbolprop"  :
          xctx->netlist_type == CAD_VHDL_NETLIST    ? "schvhdlprop"    :
          xctx->netlist_type == CAD_VERILOG_NETLIST ? "schverilogprop" :
          xctx->netlist_type == CAD_SPECTRE_NETLIST ? "schspectreprop" :
          xctx->netlist_type == CAD_TEDAX_NETLIST   ? "schtedaxprop"   :
                                                      "schprop";
  av[3] = val ? val : "";
  log_action_argv(4, av);
}

/* x=0 use tcl text widget  x=1 use vim editor  x=2 only view data */
void edit_property(int x)
{
 int type, j, modified = 0;
 char **presel_names = NULL; /* pre-edit instnames (ELEMENT emit addresses the OLD name) */
 int presel_n = 0;           /* count captured (lastsel may change in the x==0 slick loop) */

 if(!has_x) return;
 /* issues 2166 and 2263: a door that would do nothing, or fail, while a form is up says
  * its line and touches nothing (edit_property_refused(), above) */
 if(edit_property_refused(x)) return;
 /* x==1 hands the text to an external editor and commits whatever comes back, with no
  * viewer mode; on a read-only sheet refuse it here, so every door (Q, the context
  * menu, `xschem edit_vi_prop`) is covered. x==0 opens the form as a viewer. */
 if(x == 1 && begin_edit("edit properties in editor")) return;
 rebuild_selected_array(); /* from the .sel field in objects build */
 /* D-split (cadence_pin_name_text.md): default to the pin-IDENTITY editor; the name-text
  * retarget below flips this so gfxform::selected_type picks the pin-NAME-TEXT editor. */
 tclsetvar("gfxform_via_name", "0");
 if(xctx->lastsel==0 )      /* the array of selected objs */
 {
   char *new_prop = NULL;
   Xschem_ctx *own = xctx; /* issue 2078: the window the form is opened in */
   int own_n = xctx->window_number;

   if(x == 1) {
     if(xctx->netlist_type==CAD_SYMBOL_ATTRS) {
      if(xctx->schsymbolprop!=NULL)
        tclsetvar("tctx::retval",xctx->schsymbolprop);
      else
        tclsetvar("tctx::retval","");
     }
     else if(xctx->netlist_type==CAD_VHDL_NETLIST) {
      if(xctx->schvhdlprop!=NULL)
        tclsetvar("tctx::retval",xctx->schvhdlprop);
      else
        tclsetvar("tctx::retval","");
     }
     else if(xctx->netlist_type==CAD_VERILOG_NETLIST) {
      if(xctx->schverilogprop!=NULL)
        tclsetvar("tctx::retval",xctx->schverilogprop);
      else
        tclsetvar("tctx::retval","");
     }
     else if(xctx->netlist_type==CAD_SPECTRE_NETLIST) {
      if(xctx->schspectreprop!=NULL)
        tclsetvar("tctx::retval",xctx->schspectreprop);
      else
        tclsetvar("tctx::retval","");
     }
     else if(xctx->netlist_type==CAD_SPICE_NETLIST) {
      if(xctx->schprop!=NULL)
        tclsetvar("tctx::retval",xctx->schprop);
      else
        tclsetvar("tctx::retval","");
     }
     else if(xctx->netlist_type==CAD_TEDAX_NETLIST) {
      if(xctx->schtedaxprop!=NULL)
        tclsetvar("tctx::retval",xctx->schtedaxprop);
      else
        tclsetvar("tctx::retval","");
     }
   }

   if(x==0) {
     own->semaphore++; /* issue 2078: the form's mark comes off the window that got it */
     tcleval("text_line {Global schematic property:} 0");
     window_mark_lower(own);
   }
   else if(x==1) {
      dbg(1, "edit_property(): executing edit_vi_prop\n");
      tcleval("edit_vi_prop {Global schematic property:}");
   }
   else if(x==2)    tcleval("viewdata $tctx::retval");
   /* issue 2078: the form (or the editor) was answered after another tab came in front: the
    * property typed for this sheet is not written into that tab's (window_form_elsewhere(),
    * xinit.c; the form's own write is held back the same way in text_line_legacy, xschem.tcl) */
   if(window_form_elsewhere(own_n, strcmp(form_rcode(),"") != 0, "Edit properties")) return;
   dbg(1, "edit_property(): done executing edit_vi_prop, result=%s\n",tclresult());
   dbg(1, "edit_property(): tctx::rcode=%s\n",form_rcode() );

   my_strdup(_ALLOC_ID_, &new_prop, (char *) form_retval());
   tclsetvar("tctx::retval", new_prop);
   my_free(_ALLOC_ID_, &new_prop);


   if(x == 1 && strcmp(form_rcode(),"") )
   {
     if(xctx->netlist_type==CAD_SYMBOL_ATTRS &&
        (!xctx->schsymbolprop || strcmp(xctx->schsymbolprop, form_retval() ) ) ) {
        xctx->push_undo();
        modified = 1;
        my_strdup(_ALLOC_ID_, &xctx->schsymbolprop, (char *) form_retval());

     } else if(xctx->netlist_type==CAD_VERILOG_NETLIST &&
        (!xctx->schverilogprop || strcmp(xctx->schverilogprop, form_retval() ) ) ) {
        modified = 1;
        xctx->push_undo();
        my_strdup(_ALLOC_ID_, &xctx->schverilogprop, (char *) form_retval());

     } else if(xctx->netlist_type==CAD_SPECTRE_NETLIST &&
        (!xctx->schspectreprop || strcmp(xctx->schspectreprop, form_retval() ) ) ) {
        modified = 1;
        xctx->push_undo();
        my_strdup(_ALLOC_ID_, &xctx->schspectreprop, (char *) form_retval());

     } else if(xctx->netlist_type==CAD_SPICE_NETLIST &&
        (!xctx->schprop || strcmp(xctx->schprop, form_retval() ) ) ) {
        modified = 1;
        xctx->push_undo();
        my_strdup(_ALLOC_ID_, &xctx->schprop, (char *) form_retval());

     } else if(xctx->netlist_type==CAD_TEDAX_NETLIST &&
        (!xctx->schtedaxprop || strcmp(xctx->schtedaxprop, form_retval() ) ) ) {
        modified = 1;
        xctx->push_undo();
        my_strdup(_ALLOC_ID_, &xctx->schtedaxprop, (char *) form_retval());

     } else if(xctx->netlist_type==CAD_VHDL_NETLIST &&
        (!xctx->schvhdlprop || strcmp(xctx->schvhdlprop, form_retval() ) ) ) {
        modified = 1;
        xctx->push_undo();
        my_strdup(_ALLOC_ID_, &xctx->schvhdlprop, (char *) form_retval());
     }
   }

   /* update the bounding box of vhdl "architecture" instances that embed */
   /* the xctx->schvhdlprop string. 04102001 */
   for(j=0;j<xctx->instances; ++j)
   {
    if( xctx->inst[j].ptr !=-1 &&
        (xctx->inst[j].ptr+ xctx->sym)->type &&
        !strcmp( (xctx->inst[j].ptr+ xctx->sym)->type, "architecture") )
    {
      dbg(1, "edit_property(): updating vhdl architecture\n");
      symbol_bbox(j, &xctx->inst[j].x1, &xctx->inst[j].y1,
                        &xctx->inst[j].x2, &xctx->inst[j].y2);
    }
   } /* end for(j...) */
   if(modified) set_modify(1);
   /* 0063 atom 10: the global schematic/symbol attribute edit has a faithful
    * replay form -- the `xschem set sch<X>prop {str}` command that sets the same
    * per-netlist-type field (scheduler.c). Record it (superseding the old
    * property-edit-global marker). No double-log: those `set` arms do not
    * self-log; on replay the command re-sets the field and records nothing extra. */
   if(modified) log_sheet_prop_write(form_retval()); /* issue 2372: with its undo point and its mark */
   return;
 } /* if((xctx->lastsel==0 ) */

 /* Single instance pin selected: open a READ-ONLY viewer of its name, direction and
  * connected net (a pin on an instance is not editable). pin_selection.md D5 */
 if(xctx->lastsel == 1 && xctx->sel_array[0].type == INST_PIN) {
   int n = xctx->sel_array[0].n, p = xctx->sel_array[0].col;
   if(n >= 0 && n < xctx->instances && xctx->inst[n].ptr >= 0) {
     xSymbol *sym = xctx->inst[n].ptr + xctx->sym;
     if(p >= 0 && p < sym->rects[PINLAYER]) {
       const char *t;
       const char *net;
       /* get_tok_value() returns a SINGLE shared static buffer, and
        * prepare_netlist_structs() calls it many times, so do the heavy work FIRST,
        * then read name/dir one at a time, copying each into Tcl (tclsetvar) before
        * the next get_tok_value() call clobbers the buffer. net is the instance's own
        * node[] heap string, not the shared buffer, so it is read after prepare. */
       prepare_netlist_structs(0);
       net = (xctx->inst[n].node && xctx->inst[n].node[p]) ? xctx->inst[n].node[p] : "";
       tclsetvar("pin_view(inst)", xctx->inst[n].instname ? xctx->inst[n].instname : "");
       tclsetvar("pin_view(net)",  net[0] ? net : "(unconnected)");
       t = get_tok_value(sym->rect[PINLAYER][p].prop_ptr, "name", 0);
       tclsetvar("pin_view(name)", t[0] ? t : "(unnamed)");
       t = get_tok_value(sym->rect[PINLAYER][p].prop_ptr, "dir", 0);
       tclsetvar("pin_view(dir)",  t[0] ? t : "inout");
       tcleval("pin_property_viewer");
     }
   }
   return;
 }

 /* The old "force preserve_unchanged_attrs when multi-selected" default is gone:
  * selecting N instances no longer implies editing N. Changed-fields-only is now
  * the unconditional contract (forced in update_symbol) and the slick form's
  * sticky "Apply to" scope (::slickprop_apply_scope, default Only Current) is the
  * sole authority over which instances an Apply/OK touches. */

 j = set_first_sel(0, -2, 0);
 type = xctx->sel_array[j].type;

 /* Q on an owned pin-name view edits the pin's NAME TEXT (size/font/offset/rot/flip): the
  * name lives in the pin rect's tokens, so retarget the selection to the owning pin rect,
  * and flag it so gfxform picks the `pinname` editor (not the pin-identity `pin` editor).
  * D-split, doc/claude/specs/cadence_pin_name_text.md. */
 if(type == xTEXT && xctx->text[xctx->sel_array[j].n].owner_pin_id) {
   int pi = pin_idx_by_id(xctx->text[xctx->sel_array[j].n].owner_pin_id);
   if(pi >= 0) {
     unselect_all(0);
     select_box(PINLAYER, pi, SELECTED, 0, 0);
     xctx->ui_state |= SELECTION;
     rebuild_selected_array();
     j = set_first_sel(0, -2, 0);
     type = xctx->sel_array[j].type;
     tclsetvar("gfxform_via_name", "1");
   }
 }

 /* Master forced preserve_unchanged_attrs=1 for any multi-selection so a shared property edit
  * does not overwrite each object's distinct attributes with the first object's string. That
  * force was intentionally dropped for INSTANCE edits (the slick form's "Apply to" scope +
  * changed-fields-only in update_symbol govern those), but the wire/rect/line/arc/poly/text
  * dialogs have no such scope and still honor this flag -- their apply loops fall back to a
  * whole-string overwrite when preserve != 1. Re-force it for a multi-selected NON-instance
  * edit to avoid clobbering per-object props (data-loss regression vs master, code review). */
 if(xctx->lastsel > 1 && type != ELEMENT) {
   tclsetvar("preserve_unchanged_attrs", "1");
 }

 /* 0063 atom 10: snapshot the selected instances' PRE-EDIT names now -- the commit
  * below may RENAME them (name= token via the external editor), and the replay line
  * must address the name present in the reloaded fixture, i.e. the old one. */
 if(type == ELEMENT) {
   int s;
   presel_n = xctx->lastsel;
   presel_names = my_malloc(_ALLOC_ID_, presel_n * sizeof(char *));
   for(s = 0; s < presel_n; ++s) {
     presel_names[s] = NULL;
     if(xctx->sel_array[s].type == ELEMENT) {
       char *nm = xctx->inst[xctx->sel_array[s].n].instname;
       my_strdup(_ALLOC_ID_, &presel_names[s], nm ? nm : "");
     }
   }
 }

 switch(type)
 {
  case ELEMENT:
   modified |= edit_symbol_property(x, j);
   while( x == 0 && tclgetvar("edit_symbol_prop_new_sel")[0] == '1') {
     unselect_all(1);
     select_object(xctx->mousex, xctx->mousey, SELECTED, 0, NULL);
     rebuild_selected_array();

     type = xctx->sel_array[0].type;
     for(j=0; j < xctx->lastsel; j++) {
       if(xctx->sel_array[j].type == ELEMENT) {
         type = ELEMENT;
         break;
       }
     }

     if(xctx->lastsel && type == ELEMENT) {
       modified |= edit_symbol_property(0, j);
     } else {
       break;
     }
   }
   tclsetvar("edit_symbol_prop_new_sel", "");
   break;
  case ARC:
   modified |= edit_arc_property();
   break;
  case xRECT:
   modified |= edit_rect_property(x);
   break;
  case WIRE:
   modified |= edit_wire_property();
   break;
  case POLYGON:
   modified |= edit_polygon_property();
   break;
  case LINE:
   modified |= edit_line_property();
   break;
  case xTEXT:
   modified |= edit_text_property(x);
   break;
 }
 if(modified) set_modify(1);
 /* 0063 atom 10: record a REPLAYABLE line per selected object (was a `#` marker).
  * Exclude x==2 (view-only, no commit) and the instance slick form (ELEMENT && x==0),
  * which self-logs `xschem apply_properties` (logging both would double). Every other
  * path (wire/rect/line/arc/poly/text + instance-via-external-editor) records its
  * `xschem setprop <type> <ref> allprops {..}` line(s) here. */
 if(modified && x != 2 && !(type == ELEMENT && x == 0)) {
   log_prop_edit_replayable(type, presel_names);
 }
 if(presel_names) {
   int s;
   for(s = 0; s < presel_n; ++s) my_free(_ALLOC_ID_, &presel_names[s]);
   my_free(_ALLOC_ID_, &presel_names);
 }
}


