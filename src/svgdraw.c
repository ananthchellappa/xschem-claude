/* File: svgdraw.c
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

static FILE *fd;


typedef struct {
 int red;
 int green;
 int blue;
} Svg_color;

static Svg_color *svg_colors;
static char svg_font_weight[80] = "normal"; /* normal, bold, bolder, lighter */
/* ISSUE 1608 -- THE `font=` ATTRIBUTE WAS THE FORMAT STRING HERE TOO, AND THIS IS THE
 * UN-FIXED TWIN OF ISSUE 1351.
 *
 * Four sites in this file wrote `my_snprintf(svg_font_family, S(svg_font_family), v)`
 * with `v` a value, not a format: twice `textfont` (a text object's `font=` attribute,
 * out of a .sch or .sym FILE) and twice `tclgetvar("svg_font_name")`. `xschem print svg`
 * on a stranger's schematic was therefore enough, headless, with no display and no Tcl
 * evaluation of any kind. Driven at 91bb1bd7, verbatim:
 *   font=%-2000d -> "*** buffer overflow detected ***: terminated", rc 134
 *   font=%nd     -> "*** %n in writable segments detected ***",     rc 134
 * The second one is the sharp end: `%n` alone survives the scanner in my_snprintf()
 * because `n` is not a conversion terminator, but `%n` followed by any handled letter IS
 * a spec, so it is strncpy'd into a WRITABLE stack array and handed to sprintf(). The
 * only thing standing between a .sch file and an arbitrary write is glibc's
 * PRINTF_FORTIFY refusal of %n in a non-read-only format -- libc hardening on one
 * platform, not a property of this code, in a tree that also targets Windows.
 * Bounding my_snprintf() does NOT close this: `%nd` is three characters producing no
 * output, so it passes every arithmetic bound. Only the "%s" form below closes it.
 *
 * WHY ONLY "%s" HERE, AND NOT psprint.c's ps_font_token(). 1351 fixed two defects at one
 * site: the format string (same as this one) AND the fact that a PostScript name token
 * ends at the first delimiter, so `font="courier new"` emitted `/courier new-Bold FF` and
 * gs EXECUTED `new-Bold`. That second half is PostScript's problem, not SVG's, and
 * ps_font_token()'s cure would be a REGRESSION here: it maps the generic CSS/Cairo
 * families onto the base-14 PostScript names (monospace->Courier, serif->Times,
 * sans-serif->Helvetica) precisely because PostScript has never heard of them -- whereas
 * SVG's font-family IS that namespace, and a space inside it is legal and meaningful
 * ("courier new"), not a token terminator. Mapping them would discard the user's stated
 * family instead of honouring it. So the SVG side needs the "%s" and nothing else.
 * Carried forward, NOT fixed here and NOT this issue's class: the value still lands
 * unescaped inside a double-quoted XML attribute at svg_draw_string(), so a `"` in a
 * font= name can still break the attribute. That is an output-escaping defect, not a
 * memory write, and it needs its own issue.
 * THE ONE READER of this array is svg_draw_string_line(), and it carries its own 1608 comment:
 * the `"%s"` form makes a value too long for char[80] arrive EMPTY instead of truncated, and an
 * empty family must emit no attribute rather than the invalid `font-family:;`. That guard is
 * what keeps this whole change output-neutral for every `%`-free value; read it before changing
 * the emission.
 * Fenced behaviourally by tests/headless/test_snprintf_fmt_1608.tcl, ONE ROW PER SITE -- and the
 * reason is ATTRIBUTION, not reachability. ⚠ An earlier version of this sentence said "no one
 * fixture reaches two of them", and that is measured FALSE: a .sch carrying its own text AND an
 * instance whose .sym carries a text executes BOTH `textfont` sites in one export. What no
 * fixture can do is let a row say WHICH site produced the output unless the others are
 * neutralised, which is exactly what each row's fixture does and what F4b's own comment explains
 * at length. Rows F1, F2, F3, F4, F4b and F5. svg_draw()'s `textfont`
 * is F1 and F2, svg_draw_symbol()'s `textfont` is F3, svg_draw()'s `svg_font_name` is F4,
 * svg_draw_symbol()'s `svg_font_name` is F4b, and F5 is the control that says an ordinary
 * family name still arrives. The --rcfile twin in xinit.c is F6, F7 and F8 -- not in that list,
 * because an earlier version of this comment cited F1-F6 and F6 is that twin's row.
 * See doc/claude/issues/1608-my-snprintf-writes-into-two-fixed-50-byte-buffers-and-checks-the-bound-afterwards.md */
static char svg_font_family[80] = "Sans-Serif"; /* Serif, Monospace, Helvetica, Arial */
static char svg_font_style[80] = "normal"; /* normal, italic, oblique */
static double svg_linew;      /* current width of lines / rectangles */

static void svg_restore_lw(void)
{
   svg_linew = (xctx->lw <= 0.01 ? 0.2 : xctx->lw) * 1.2;
}

/* Custom-RGB hilight color override for export (issue 0044). SVG colors every element by its CSS
 * layer class (.lN), and get_color() collapses a custom-RGB hilight style to a fallback layer, so a
 * custom-colored highlighted net/symbol would export in the wrong (fallback) color. While svg_hi_on is
 * set, the wire / junction-dot / symbol emitters add an inline style="stroke:#rrggbb;fill:#rrggbb" that
 * overrides the class color (inline style beats an author-stylesheet class), so the export matches the
 * on-screen custom color. svg_set_hilight(value) turns it on iff 'value' is a custom-RGB hilight style;
 * svg_clr_hilight() turns it off; both are no-ops for layer-index styles. */
static int svg_hi_on = 0;
static unsigned char svg_hi_r, svg_hi_g, svg_hi_b;

/* the inline color DECLARATIONS (trailing ';'), for emitters that build their own style="..." */
static const char *svg_hi_decl(void)
{
  static char buf[48];
  if(!svg_hi_on) return "";
  my_snprintf(buf, S(buf), "stroke:#%02x%02x%02x;fill:#%02x%02x%02x;",
              svg_hi_r, svg_hi_g, svg_hi_b, svg_hi_r, svg_hi_g, svg_hi_b);
  return buf;
}

/* a complete style="..." ATTRIBUTE (trailing space), for emitters that have no style of their own */
static const char *svg_hi_attr(void)
{
  static char buf[64];
  if(!svg_hi_on) return "";
  my_snprintf(buf, S(buf), "style=\"stroke:#%02x%02x%02x;fill:#%02x%02x%02x\" ",
              svg_hi_r, svg_hi_g, svg_hi_b, svg_hi_r, svg_hi_g, svg_hi_b);
  return buf;
}

static int svg_set_hilight(int value)
{
  if(value >= 0 && hilight_custom_rgb8(value, &svg_hi_r, &svg_hi_g, &svg_hi_b)) { svg_hi_on = 1; return 1; }
  svg_hi_on = 0;
  return 0;
}
static void svg_clr_hilight(void) { svg_hi_on = 0; }

static void svg_xdrawline(int layer, double bus, double x1, double y1, double x2, double y2, int dash)
{
 double width;
 const char *hi = svg_hi_decl();

 if(bus == -1.0) width = BUS_WIDTH * svg_linew;
 else if(bus > 0.0) width = bus * xctx->mooz;
 else width = -1.0;

 fprintf(fd,"<path class=\"l%d\" ", layer);
 if(dash) fprintf(fd, "stroke-dasharray=\"%g,%g\" ", 0.8*dash/xctx->zoom, 0.8*dash/xctx->zoom);
  if(width >= 0.0 || hi[0]) {
    fprintf(fd, "style=\"%s", hi);
    if(width > 0) fprintf(fd, "stroke-width:%g; ", width);
    if(bus > 0.0) {
      fprintf(fd, " stroke-linecap:square;\n");
      fprintf(fd, " stroke-linejoin:miter;\n");
    }
    fprintf(fd, "\" ");
  }
 fprintf(fd,"d=\"M%g %gL%g %g\"/>\n", x1, y1, x2, y2);
}

static void svg_xdrawpoint(int layer, double x1, double y1)
{
 fprintf(fd,"<path class=\"l%d\" d=\"", layer);
 fprintf(fd,"M%g %gL%g %gL%g%gL%g %gL%g %gz\"/>\n", x1, y1, x1+1.0, y1, x1+1.0, y1+1.0, x1, y1+1.0, x1, y1);
}

static void svg_xfillrectangle(int layer, double x1, double y1, double x2, double y2,
                               double bus, int dash, int fill)
{
  double width;

  if(bus == -1.0) width = BUS_WIDTH * svg_linew;
  else if(bus > 0.0) width = bus * xctx->mooz;
  else width = -1.0;

  fprintf(fd,"<path class=\"l%d\" ", layer);
  if(dash) fprintf(fd, "stroke-dasharray=\"%g,%g\" ", 0.8*dash/xctx->zoom, 0.8*dash/xctx->zoom);


  if(width >= 0.0 || fill == 0 || fill == 2) {
    if(width > 0) fprintf(fd, "style=\"stroke-width:%g; ", width);
    else          fprintf(fd, "style=\"");
    if(bus > 0.0) {
      fprintf(fd, " stroke-linecap:square;\n");
      fprintf(fd, " stroke-linejoin:miter;\n");
    }
    if(fill == 0) {
      fprintf(fd,"fill:none;\" ");
    } else if(fill == 2) {
      fprintf(fd, "fill-opacity:1.0;\" ");
    } else {
      fprintf(fd, "\" ");
    }
  }
  fprintf(fd,"d=\"M%g %gL%g %gL%g %gL%g %gL%g %gz\"/>\n", x1, y1, x2, y1, x2, y2, x1, y2, x1, y1);
}

static void svg_drawbezier(double *x, double *y, int points)
{
  const double bez_steps = 1.0/32.0; /* divide the t = [0,1] interval into 32 steps */
  int b, i;
  double t;
  double xp, yp;
  double x0, x1, x2, y0, y1, y2;

  i = 0;
  fprintf(fd, "d=\"");
  for(b = 0; b < points - 2; b++) {
    if(points == 3) { /* 3 points: only one bezier */
      x0 = x[0];
      y0 = y[0];
      x1 = x[1];
      y1 = y[1];
      x2 = x[2];
      y2 = y[2];
    } else if(b == points - 3) { /* last bezier */
      x0 = (x[points - 3] + x[points - 2]) / 2.0;
      y0 = (y[points - 3] + y[points - 2]) / 2.0;
      x1 =  x[points - 2];
      y1 =  y[points - 2];
      x2 =  x[points - 1];
      y2 =  y[points - 1];
    } else if(b == 0) { /* first bezier */
      x0 =  x[0];
      y0 =  y[0];
      x1 =  x[1];
      y1 =  y[1];
      x2 = (x[1] + x[2]) / 2.0;
      y2 = (y[1] + y[2]) / 2.0;
    } else { /* beziers in the middle */
      x0 = (x[b] + x[b + 1]) / 2.0;
      y0 = (y[b] + y[b + 1]) / 2.0;
      x1 =  x[b + 1];
      y1 =  y[b + 1];
      x2 = (x[b + 1] + x[b + 2]) / 2.0;
      y2 = (y[b + 1] + y[b + 2]) / 2.0;
    }
    for(t = 0; t <= 1.0; t += bez_steps) {
      xp = (1 - t) * (1 - t) * x0 + 2 * (1 - t) * t * x1 + t * t * x2;
      yp = (1 - t) * (1 - t) * y0 + 2 * (1 - t) * t * y1 + t * t * y2;
      if(i==0) fprintf(fd, "M%g %g", X_TO_SCREEN(xp), Y_TO_SCREEN(yp));
      else fprintf(fd, "L%g %g", X_TO_SCREEN(xp), Y_TO_SCREEN(yp));
      i++;
    }
  }
}

static void svg_drawpolygon(int c, int what, double *x, double *y, int points,
                            int fill, int dash, int flags, double bus)
{
  double x1,y1,x2,y2;
  double xx, yy;
  int bezier, i;
  double width;

  if(bus == -1.0) width = BUS_WIDTH * svg_linew;
  else if(bus > 0.0) width = bus * xctx->mooz;
  else width = -1.0;

  polygon_bbox(x, y, points, &x1,&y1,&x2,&y2);
  x1=X_TO_SCREEN(x1);
  y1=Y_TO_SCREEN(y1);
  x2=X_TO_SCREEN(x2);
  y2=Y_TO_SCREEN(y2);
  if( !rectclip(xctx->areax1,xctx->areay1,xctx->areax2,xctx->areay2,&x1,&y1,&x2,&y2) ) {
    return;
  }
  {
  const char *hi = svg_hi_decl();
  fprintf(fd, "<path class=\"l%d\" ", c);
  if(dash) fprintf(fd, "stroke-dasharray=\"%g,%g\" ", 0.8*dash/xctx->zoom, 0.8*dash/xctx->zoom);
  if(width >= 0.0 || fill == 0 || fill == 2 || hi[0]) {
    fprintf(fd, "style=\"%s", hi);
    if(width > 0) fprintf(fd, "stroke-width:%g; ", width);
    if(bus > 0.0) {
      fprintf(fd, " stroke-linecap:square;\n");
      fprintf(fd, " stroke-linejoin:miter;\n");
    }
    if(fill == 0) {
      fprintf(fd,"fill:none;\" ");
    } else if(fill == 2) {
      fprintf(fd, "fill-opacity:1.0;\" ");
    } else {
      fprintf(fd, "\" ");
    }
  }
  }
  bezier = flags && (points > 2);
  if(bezier) {
    svg_drawbezier(x, y, points);
  } else {
    fprintf(fd, "d=\"");
    for(i=0;i<points; ++i) {
      xx = X_TO_SCREEN(x[i]);
      yy = Y_TO_SCREEN(y[i]);
      if(i==0) fprintf(fd, "M%g %g", xx, yy);
      else fprintf(fd, "L%g %g", xx, yy);
    }
  }
  /* fprintf(fd, "z\"/>\n"); */
  fprintf(fd, "\"/>\n");
}

static void svg_filledrect(int gc, double rectx1,double recty1,double rectx2,double recty2,
                           double bus, int dash, int fill, int e_a, int e_b)
{
  double x1,y1,x2,y2;
  double width;

  if(bus == -1.0) width = BUS_WIDTH * svg_linew;
  else if(bus > 0.0) width = bus * xctx->mooz;
  else width = -1.0;

  x1=X_TO_SCREEN(rectx1);
  y1=Y_TO_SCREEN(recty1);
  x2=X_TO_SCREEN(rectx2);
  y2=Y_TO_SCREEN(recty2);
  if( rectclip(xctx->areax1,xctx->areay1,xctx->areax2,xctx->areay2,&x1,&y1,&x2,&y2) )
  {
    if(e_a != -1) {
      double rx = (x2 - x1) / 2.0;
      double ry = (y2 - y1) / 2.0;
      double cx = (x2 + x1) / 2.0;
      double cy = (y2 + y1) / 2.0;

      if(e_b == 360.) {
        fprintf(fd, "<ellipse class=\"l%d\" cx=\"%g\" cy=\"%g\" rx=\"%g\" ry=\"%g\" ", gc, cx, cy, rx, ry);
        if(dash) fprintf(fd, "stroke-dasharray=\"%g,%g\" ", 0.8*dash/xctx->zoom, 0.8*dash/xctx->zoom);
        if(fill == 0) fprintf(fd, "style=\"fill:none;\" ");
        else if(fill == 2) fprintf(fd, "style=\"fill-opacity:1.0;\" ");
        fprintf(fd, "/>\n");
      } else {
        double xx1 = rx * cos(e_a * XSCH_PI / 180.) + cx;
        double yy1 = -ry * sin(e_a * XSCH_PI / 180.) + cy;
        double xx2 = rx * cos((e_a + e_b) * XSCH_PI / 180.) + cx;
        double yy2 = -ry * sin((e_a + e_b) * XSCH_PI / 180.) + cy;
        int fa = e_b > 180 ? 1 : 0;
        int fs = e_b > 0 ? 0 : 1;

        fprintf(fd,"<path class=\"l%d\" ", gc);
        if(dash) fprintf(fd, "stroke-dasharray=\"%g,%g\" ", 0.8*dash/xctx->zoom, 0.8*dash/xctx->zoom);


        if(width >= 0.0 || fill == 0 || fill == 2) {
          if(width > 0) fprintf(fd, "style=\"stroke-width:%g; ", width);
          else          fprintf(fd, "style=\"");
          if(bus > 0.0) {
            fprintf(fd, " stroke-linecap:square;\n");
            fprintf(fd, " stroke-linejoin:miter;\n");
          }
          if(fill == 0) {
            fprintf(fd,"fill:none;\" ");
            fprintf(fd, "d=\"M%g %g A%g %g 0 %d %d %g %g\"/>\n", xx1, yy1, rx, ry, fa, fs, xx2, yy2);
          } else if(fill == 2) {
            fprintf(fd, "fill-opacity:1.0;\" ");
            fprintf(fd, "d=\"M%g %g A%g %g 0 %d %d %g %gL%g %gz\"/>\n", xx1, yy1, rx, ry, fa, fs, xx2, yy2, cx, cy);
          } else {
            fprintf(fd, "\" ");
            fprintf(fd, "d=\"M%g %g A%g %g 0 %d %d %g %gL%g %gz\"/>\n", xx1, yy1, rx, ry, fa, fs, xx2, yy2, cx, cy);
          }
        }
      }
    } else {
      svg_xfillrectangle(gc, x1,y1,x2,y2, bus, dash, fill);
    }
  }
}

static void svg_drawcircle(int gc, int fillarc, double x,double y,double r,double a, double b)
{
 double xx,yy,rr;
 double x1, y1, x2, y2;

  xx=X_TO_SCREEN(x);
  yy=Y_TO_SCREEN(y);
  rr=r*xctx->mooz;
  arc_bbox(x, y, r, a, b, &x1,&y1,&x2,&y2);
  x1=X_TO_SCREEN(x1);
  y1=Y_TO_SCREEN(y1);
  x2=X_TO_SCREEN(x2);
  y2=Y_TO_SCREEN(y2);

  if( rectclip(xctx->areax1,xctx->areay1,xctx->areax2,xctx->areay2,&x1,&y1,&x2,&y2) )
  {
    fprintf(fd, "<circle class=\"l%d\" %scx=\"%g\" cy=\"%g\" r=\"%g\"/>\n", gc, svg_hi_attr(), xx, yy, rr);
  }
}

static void svg_drawarc(int gc, int fillarc, double x,double y,double r,double a, double b, double bus, int dash)
{
 double xx,yy,rr;
 double x1, y1, x2, y2;
 double xx1, yy1, xx2, yy2;
 int fs, fa;
 double width;

 if(bus == -1.0) width = BUS_WIDTH * svg_linew;
 else if(bus > 0.0) width = bus * xctx->mooz;
 else width = -1.0;

  if(b < 0.0) {
    a = a + b;
    b = -b;
  }
  xx=X_TO_SCREEN(x);
  yy=Y_TO_SCREEN(y);
  rr=r*xctx->mooz;
  arc_bbox(x, y, r, a, b, &x1,&y1,&x2,&y2);
  x1=X_TO_SCREEN(x1);
  y1=Y_TO_SCREEN(y1);
  x2=X_TO_SCREEN(x2);
  y2=Y_TO_SCREEN(y2);

  if( rectclip(xctx->areax1,xctx->areay1,xctx->areax2,xctx->areay2,&x1,&y1,&x2,&y2) )
  {
    if(b == 360.) {
      fprintf(fd, "<circle class=\"l%d\" cx=\"%g\" cy=\"%g\" r=\"%g\" ", gc, xx, yy, rr);
      if(dash) fprintf(fd, "stroke-dasharray=\"%g,%g\" ", 0.8*dash/xctx->zoom, 0.8*dash/xctx->zoom);
      if(fillarc == 0) fprintf(fd, "style=\"fill:none;\" ");
      else if(fillarc == 2) fprintf(fd, "style=\"fill-opacity:1.0;\" ");

      fprintf(fd, "/>\n");
    } else {
      xx1 = rr * cos(a * XSCH_PI / 180.) + xx;
      yy1 = -rr * sin(a * XSCH_PI / 180.) + yy;
      xx2 = rr * cos((a + b) * XSCH_PI / 180.) + xx;
      yy2 = -rr * sin((a + b) * XSCH_PI / 180.) + yy;
      fa = b > 180 ? 1 : 0;
      fs = b > 0 ? 0 : 1;

      fprintf(fd,"<path class=\"l%d\" ", gc);

      if(dash) fprintf(fd, "stroke-dasharray=\"%g,%g\" ", 0.8*dash/xctx->zoom, 0.8*dash/xctx->zoom);
      if(width >= 0.0 || fillarc == 0 || fillarc == 2) {
        if(width > 0) fprintf(fd, "style=\"stroke-width:%g; ", width);
        else          fprintf(fd, "style=\"");
        if(bus > 0.0) {
          fprintf(fd, " stroke-linecap:square;\n");
          fprintf(fd, " stroke-linejoin:miter;\n");
        }
        if(fillarc == 0) {
          fprintf(fd,"fill:none;\" ");
          fprintf(fd, "d=\"M%g %g A%g %g 0 %d %d %g %g\"/>\n", xx1, yy1, rr, rr, fa, fs, xx2, yy2);
        } else if(fillarc == 2) {
          fprintf(fd, "fill-opacity:1.0;\" ");
          fprintf(fd, "d=\"M%g %g A%g %g 0 %d %d %g %gL%g %gz\"/>\n", xx1, yy1, rr, rr, fa, fs, xx2, yy2, xx, yy);
        } else {
          fprintf(fd, "d=\"M%g %g A%g %g 0 %d %d %g %gL%g %gz\"/>\n", xx1, yy1, rr, rr, fa, fs, xx2, yy2, xx, yy);
        }
      }

    }
  }
}

static void svg_drawline(int gc, double bus, double linex1,double liney1,double linex2,double liney2, int dash)
{
 double x1,y1,x2,y2;

  x1=X_TO_SCREEN(linex1);
  y1=Y_TO_SCREEN(liney1);
  x2=X_TO_SCREEN(linex2);
  y2=Y_TO_SCREEN(liney2);
  if( clip(&x1,&y1,&x2,&y2) )
  {
   svg_xdrawline(gc, bus, x1, y1, x2, y2, dash);
  }
}

static void svg_draw_string_line(int layer, char *s, double x, double y, double size,
            short rot, short flip, int lineno, double fontheight, double fontascent,
            double fontdescent, int llength, int no_of_lines, double longest_line,
            const int *bars, int nbars, int off)
{
  double ix, iy;
  short rot1;
  double line_delta;
  double lines;
  char col[20];
  /* issue 2389: the bars of this line (byte places of the whole text, `off` this line's own
   * first byte), see overbar_split() in draw.c. Each bar is a path of the file's own, written
   * after the text and turned as the text is: see overbar_measure() in
   * draw.c for why it is not left to the showing program, and for the measure. A program
   * that shows the file in another font than the one measured here shows the bar a little
   * long or short; the text's own centring and right alignment have that fault already. */
  int bi;
  const char *line = s;
  double bx1, bx2, bup, blw;
  /* 1607: the only per-object read of svg_colors[], and it has NO local bounds test -- `layer`
   * is indexed raw. It is safe only because every caller clamps the layer it hands to
   * svg_draw_string() with `if(x < 0 || x >= cadlayers) x = <a real layer>`, all four of them:
   * svg_draw_symbol()'s symbol-text loop (textlayer) and its pin-name loop (plw),
   * svg_draw_annot_overlay(), and svg_draw()'s schematic-text loop. Remove any one of those
   * clamps and psprint.c's 1353/1607 defect lands in this file. svg_draw()'s
   * `svg_draw_symbol(c + 1, i, c + 1, ...)` text pass is create_ps()'s shape exactly, and only
   * the absence of a sink saves it: SVG colour is not sticky graphics state, so there is no
   * set_ps_colors() and no restore to hand cadlayers to -- colours are emitted ONCE into the
   * <style> block over i in [0, cadlayers) and elements carry only class="lN". Measured clean
   * here (valgrind, both display arms) -- but read the next paragraph before trusting that.
   *
   * WHAT FENCES THIS, and it is NOT the valgrind zero. With one clamp deleted and a symbol text
   * forced to a layer past cadlayers, the over-read is real and gives psprint's own signature
   * (3 contexts, "0 / 4 / 8 bytes after a block of size 264") -- yet its OBSERVABLE consequence
   * is decided by heap layout: one extra environment variable of ONE byte flipped the malformed
   * colour it emits on and off. And valgrind itself is only reliable when the index is exactly
   * cadlayers, where the address lands in the allocator redzone; at a far index it falls inside
   * unrelated live blocks and is silent 3 runs in 4. So no behavioural row can fence these
   * clamps. Row V27 of tests/headless/test_ps_valid_1350.tcl does it statically instead, by
   * asserting all four are present -- delete one and that row reddens in every environment.
   * V25 there is a well-formedness row over the exported SVG and a useful sampler, not a fence.
   * Receipts: doc/claude/issue_1607_batch/receipts/{A-svgdraw,D-sabotage}.md. */
  if(color_ps)
    my_snprintf(col, S(col), "#%02x%02x%02x",
      svg_colors[layer].red, svg_colors[layer].green, svg_colors[layer].blue);
  else if(tclgetboolvar("dark_colorscheme"))
    my_snprintf(col, S(col), "#%02x%02x%02x", 255, 255, 255);
  else
    my_snprintf(col, S(col), "#%02x%02x%02x", 0, 0, 0);
  if(s==NULL) return;
  if(llength==0) return;

  line_delta = lineno*fontheight;
  lines = (no_of_lines-1)*fontheight;

  ix=X_TO_SCREEN(x);
  iy=Y_TO_SCREEN(y);
  if(rot&1) {
    rot1=3;
  } else rot1=0;

  if(     rot==0 && flip==0) {iy+=line_delta+fontascent;}
  else if(rot==1 && flip==0) {iy+=longest_line;ix=ix-fontheight+fontascent-lines+line_delta;}
  else if(rot==2 && flip==0) {iy=iy-fontheight-lines+line_delta+fontascent; ix=ix-longest_line;}
  else if(rot==3 && flip==0) {ix+=line_delta+fontascent;}
  else if(rot==0 && flip==1) {ix=ix-longest_line;iy+=line_delta+fontascent;}
  else if(rot==1 && flip==1) {ix=ix-fontheight+line_delta-lines+fontascent;}
  else if(rot==2 && flip==1) {iy=iy-fontheight-lines+line_delta+fontascent;}
  else if(rot==3 && flip==1) {iy=iy+longest_line;ix+=line_delta+fontascent;}

  fprintf(fd,"<text fill=\"%s\"  xml:space=\"preserve\" font-size=\"%g\" ", col, size*xctx->mooz);
  if(strcmp(svg_font_weight, "normal")) fprintf(fd, "font-weight=\"%s\" ", svg_font_weight);
  if(strcmp(svg_font_style, "normal")) fprintf(fd, "font-style=\"%s\" ", svg_font_style);
  /* 1608 -- THE `svg_font_family[0]` HALF IS AN OUTPUT-NEUTRALITY GUARD, NOT A BOUNDS CHECK,
   * AND IT IS THE ONLY READER OF svg_font_family IN THIS FILE.
   * `font-family:;` IS NOT A VALID CSS DECLARATION -- an empty value is not a font name -- so a
   * value that did not fit char[80] must emit NO ATTRIBUTE, which correctly says nothing, rather
   * than an empty one, which asserts something false about the document. After the `"%s"` fix at
   * the writer sites, my_snprintf() returns 0 having written only a '\0' when the value does not
   * fit, so an EMPTY svg_font_family IS the "did not fit" signal and this is where it is read.
   * The decision lives here and not in my_snprintf(), which ~720 callers share and which must
   * not grow SVG-specific behaviour.
   * WHAT THIS MAKES TRUE, measured on a from-scratch build of 91bb1bd7 against this tree, both
   * the .sch door (svg_draw) and the .sym-via-instance door (svg_draw_symbol), with `font=` runs
   * of 78, 79, 80, 81 and 2000 characters: for every `font=` / svg_font_name value CONTAINING NO
   * `%` the exported SVG is now byte-identical to the pre-fix tree's. At 79 characters and below
   * both trees emit the value verbatim; at 80 and above the pre-fix tree emitted NO ATTRIBUTE --
   * because with no conversion in the format the tail copy is my_snprintf()'s only writer and it
   * skips a run that does not fit, leaving svg_font_family holding the svg_font_name it was
   * pre-loaded with two lines earlier, so the strcmp below matched -- and with this guard so does
   * this one. Values CONTAINING a `%` are not byte-identical and must not be: those are the
   * defect (the value WAS the format string), and one of them wrote out of bounds.
   * ⚠ ONE SITE IS NOT THE PRE-FIX OUTPUT, DELIBERATELY: the pin-name pass below
   * (svg_font_family from a PINLAYER rect's `name_font`) already used the `"%s"` form at
   * 91bb1bd7 and has no pre-load of svg_font_name before it, so an 80-character `name_font`
   * emitted `style="font-family:;"` in BOTH trees -- driven. This guard suppresses that too. It
   * is the same invalid declaration and the same cure; it is named here rather than left for
   * someone to find in a diff.
   * Rows F10, F10b and F11 of tests/headless/test_snprintf_fmt_1608.tcl: F10/F10b redden if the
   * attribute comes back for an over-long value, F11 is the boundary control that stops them
   * being satisfied by a binary that dropped the attribute always. F4 and F4b's fixtures had to
   * change for this guard -- their sabotage observable WAS the empty attribute; see the comment
   * above F4. */
  if(svg_font_family[0] && strcmp(svg_font_family, tclgetvar("svg_font_name")))
    fprintf(fd, "style=\"font-family:%s;\" ", svg_font_family);
  if(rot1) fprintf(fd, "transform=\"translate(%g, %g) rotate(%d)\" ", ix, iy, rot1*90);
  else fprintf(fd, "transform=\"translate(%g, %g)\" ", ix, iy);
  fprintf(fd, ">");
  while(*s) {
    switch(*s) {
      case '<':
        fputs("&lt;", fd);
        break;
      case '>':
        fputs("&gt;", fd);
        break;
      case '&':
        fputs("&amp;", fd);
        break;
      default:
       fputc(*s, fd);
    }
    ++s;
  }
  fprintf(fd, "</text>\n");
  for(bi = 0; bi < nbars; ++bi) {
    if(!overbar_measure(line, bars[2 * bi] - off, bars[2 * bi + 1] - off, size*xctx->mooz,
         svg_font_family, !strcmp(svg_font_weight, "bold"),
         !strcmp(svg_font_style, "italic") ? 1 : !strcmp(svg_font_style, "oblique") ? 2 : 0,
         &bx1, &bx2, &bup, &blw)) continue;
    /* Written as every other line of this file is: the layer's class and the page's own
     * coordinates, no transform (a text turned by a quarter reads up the page: a place x
     * along it and y above its baseline is ix - y, iy - x there). A program that draws only
     * what the style block names still draws it; one that reads the element's own style
     * gives it the text's colour and the bar's thickness. */
    fprintf(fd, "<path class=\"l%d\" style=\"stroke:%s;stroke-width:%g;stroke-linecap:butt;\" ",
            layer, col, blw);
    if(rot1) fprintf(fd, "d=\"M%g %gL%g %g\"/>\n", ix - bup, iy - bx1, ix - bup, iy - bx2);
    else fprintf(fd, "d=\"M%g %gL%g %g\"/>\n", ix + bx1, iy - bup, ix + bx2, iy - bup);
  }
}

static void svg_draw_string(int layer, const char *str, short rot, short flip, int hcenter, int vcenter,
                 double x,double y, double xscale, double yscale)
{
  char *tt, *ss, *sss=NULL;
  double textx1,textx2,texty1,texty2;
  char c;
  int lineno=0;
  double size, height, ascent, descent;
  int llength=0, no_of_lines;
  double longest_line;
  char *estr = NULL; /* expanded string: TABs replaced with spaces */
  int *bars = NULL;  /* issue 2389: the bars of a text that carries the tick, see overbar_split() */
  int nbars = 0, bi = 0, nb;

  if(str==NULL) return;
  estr = my_expand(str, tclgetintvar("tabstop"));
  /* issue 2389: with no font to measure the name stays as written, see overbar_can_measure() */
  if(overbar_can_measure()) estr = overbar_begin(estr, &bars, &nbars);
  size = xscale*52. * cairo_font_scale;
  height =  size*xctx->mooz * 1.147;
  ascent =  size*xctx->mooz * 0.908;
  descent = size*xctx->mooz * 0.219;
  text_bbox(estr, xscale, yscale, rot, flip, hcenter, vcenter, x,y,
            &textx1,&texty1,&textx2,&texty2, &no_of_lines, &longest_line);
  if(!textclip(xctx->areax1,xctx->areay1,xctx->areax2,xctx->areay2,textx1,texty1,textx2,texty2)) {
    my_free(_ALLOC_ID_, &estr);
    if(bars) my_free(_ALLOC_ID_, &bars);
    return;
  }
  if(hcenter) {
    if(rot == 0 && flip == 0 ) { x=textx1;}
    if(rot == 1 && flip == 0 ) { y=texty1;}
    if(rot == 2 && flip == 0 ) { x=textx2;}
    if(rot == 3 && flip == 0 ) { y=texty2;}
    if(rot == 0 && flip == 1 ) { x=textx2;}
    if(rot == 1 && flip == 1 ) { y=texty2;}
    if(rot == 2 && flip == 1 ) { x=textx1;}
    if(rot == 3 && flip == 1 ) { y=texty1;}
  }
  if(vcenter) {
    if(rot == 0 && flip == 0 ) { y=texty1;}
    if(rot == 1 && flip == 0 ) { x=textx2;}
    if(rot == 2 && flip == 0 ) { y=texty2;}
    if(rot == 3 && flip == 0 ) { x=textx1;}
    if(rot == 0 && flip == 1 ) { y=texty1;}
    if(rot == 1 && flip == 1 ) { x=textx2;}
    if(rot == 2 && flip == 1 ) { y=texty2;}
    if(rot == 3 && flip == 1 ) { x=textx1;}
  }
  llength=0;
  my_strdup2(_ALLOC_ID_, &sss, estr);
  tt=ss=sss;
  for(;;) {
    c=*ss;
    if(c=='\n' || c==0) {
      *ss='\0';
      nb = 0;                                      /* issue 2389: the bars that lie in this line */
      while(bi + nb < nbars && bars[2 * (bi + nb)] < (int)(ss - sss) + 1) ++nb;
      svg_draw_string_line(layer, tt, x, y, size, rot, flip, lineno, height,
               ascent, descent, llength, no_of_lines, longest_line,
               bars ? bars + 2 * bi : NULL, nb, (int)(tt - sss));
      bi += nb;
      ++lineno;
      if(c==0) break;
      *ss='\n';
      tt=ss+1;
      llength=0;
    } else {
      ++llength;
    }
    ++ss;
  }
  my_free(_ALLOC_ID_, &sss);
  my_free(_ALLOC_ID_, &estr);
  if(bars) my_free(_ALLOC_ID_, &bars);
}



static void old_svg_draw_string(int layer, const char *str,
                 short rot, short flip, int hcenter, int vcenter,
                 double x,double y,
                 double xscale, double yscale)
{
 double a,yy,curr_x1,curr_y1,curr_x2,curr_y2,rx1,rx2,ry1,ry2;
 int pos=0,cc,pos2=0;
 int i, no_of_lines;
 double longest_line;
 char *estr = NULL;
 int *bars = NULL;  /* issue 2389: the bars of a text that carries the tick, see overbar_split() */
 int nbars = 0, bi = 0, bar_c1 = 0;

 if(str==NULL) return;
 estr = my_expand(str, tclgetintvar("tabstop"));
 estr = overbar_begin(estr, &bars, &nbars);
 #if HAS_CAIRO==1
 text_bbox_nocairo(estr, xscale, yscale, rot, flip, hcenter, vcenter,
                   x,y, &rx1,&ry1,&rx2,&ry2, &no_of_lines, &longest_line);
 #else
 text_bbox(estr, xscale, yscale, rot, flip, hcenter, vcenter, x,y,
           &rx1,&ry1,&rx2,&ry2, &no_of_lines, &longest_line);
 #endif
 if(!textclip(xctx->areax1,xctx->areay1,xctx->areax2,xctx->areay2,rx1,ry1,rx2,ry2)) {
   my_free(_ALLOC_ID_, &estr);
   if(bars) my_free(_ALLOC_ID_, &bars);
   return;
 }
 xscale*=tclgetdoublevar("nocairo_font_xscale") * cairo_font_scale;
 yscale*=tclgetdoublevar("nocairo_font_yscale") * cairo_font_scale;
 x=rx1;y=ry1;
 if(rot&1) {y=ry2;rot=3;}
 else rot=0;
 flip = 0; yy=y;
 for(;;)
 {
  /* issue 2389: a bar begins at the column of its first byte and is drawn when the byte after
   * its last one is reached, as in the screen's vector font (draw_string(), draw.c) */
  if(bi < nbars && pos2 == bars[2 * bi]) bar_c1 = pos;
  if(bi < nbars && pos2 == bars[2 * bi + 1]) {
   overbar_vector_bar(bar_c1, pos, xscale, yscale, x, yy, &curr_x1, &curr_y1, &curr_x2, &curr_y2);
   ROTATION(rot, flip, x,y,curr_x1,curr_y1,rx1,ry1);
   ROTATION(rot, flip, x,y,curr_x2,curr_y2,rx2,ry2);
   ORDER(rx1,ry1,rx2,ry2);
   svg_drawline(layer, 0, rx1, ry1, rx2, ry2, 0);
   ++bi;
  }
  if(!estr[pos2]) break;
  cc = (unsigned char)estr[pos2++];
  if(cc>127) cc= '?';
  if(cc=='\n')
  {
   yy+=(FONTHEIGHT+FONTDESCENT+FONTWHITESPACE)* yscale;
   pos=0;
   continue;
  }
  a = pos*(FONTWIDTH+FONTWHITESPACE);
  for(i=0;i<character[cc][0]*4;i+=4)
  {
   curr_x1 = ( character[cc][i+1]+ a ) * xscale + x;
   curr_y1 = ( character[cc][i+2] ) * yscale+yy;
   curr_x2 = ( character[cc][i+3]+ a ) * xscale + x;
   curr_y2 = ( character[cc][i+4] ) * yscale+yy;
   ROTATION(rot, flip, x,y,curr_x1,curr_y1,rx1,ry1);
   ROTATION(rot, flip, x,y,curr_x2,curr_y2,rx2,ry2);
   ORDER(rx1,ry1,rx2,ry2);
   svg_drawline(layer, 0, rx1, ry1, rx2, ry2, 0);
  }
  ++pos;
 }
 my_free(_ALLOC_ID_, &estr);
 if(bars) my_free(_ALLOC_ID_, &bars);
}


static void svg_drawgrid()
{
 double x,y;
 double delta,tmp;
 if(!tclgetboolvar("draw_grid")) return;
 delta=tclgetdoublevar("cadgrid")* xctx->mooz;
 while(delta<CADGRIDTHRESHOLD) delta*=CADGRIDMULTIPLY;  /* <-- to be improved,but works */
 x = xctx->xorigin* xctx->mooz;y = xctx->yorigin* xctx->mooz;
 if(y>xctx->areay1 && y<xctx->areay2)
 {
  svg_xdrawline(GRIDLAYER, 0, xctx->areax1+1,(int)y, xctx->areax2-1, (int)y, 0);
 }
 if(x>xctx->areax1 && x<xctx->areax2)
 {
  svg_xdrawline(GRIDLAYER, 0, (int)x,xctx->areay1+1, (int)x, xctx->areay2-1, 0);
 }
 tmp = floor((xctx->areay1+1)/delta)*delta-fmod(-xctx->yorigin* xctx->mooz,delta);
 for(x=floor((xctx->areax1+1)/delta)*delta-fmod(-xctx->xorigin* xctx->mooz,delta);x<xctx->areax2;x+=delta)
 {
  for(y=tmp;y<xctx->areay2;y+=delta)
  {
   svg_xdrawpoint(GRIDLAYER, (int)(x), (int)(y));
  }
 }
}

static int svg_embedded_image(xRect *r, double rx1, double ry1, double rx2, double ry2, int rot, int flip)
{
  char *attr = NULL;
  const char *alpha_str, *filter;
  size_t attr_len;
  double x1, y1, x2, y2, w, h, scalex = 1.0, scaley = 1.0;
  int jpg = 0;
  char opacity[100];
  char transform[150];
  double alpha = 1.0;
  unsigned char *buffer = NULL;
  size_t buffer_size;
  double xorig, yorig; /* image anchor point, upper left corner in SVG */

  x1=X_TO_SCREEN(rx1);
  y1=Y_TO_SCREEN(ry1);
  x2=X_TO_SCREEN(rx2);
  y2=Y_TO_SCREEN(ry2);

  /* screen position */
  if(RECT_OUTSIDE(x1, y1, x2, y2,
                  xctx->areax1,xctx->areay1,xctx->areax2,xctx->areay2)) return 0;

  if(rot == 1 || rot == 3) {
    w = fabs(y2 - y1);
    h = fabs(x2 - x1);
  } else {
    h = fabs(y2 - y1);
    w = fabs(x2 - x1);
  }

  if(flip && (rot == 0 || rot == 2)) scalex = -1.0;
  else if(flip && (rot == 1 || rot == 3)) scalex = -1.0;

  alpha_str = get_tok_value(r->prop_ptr, "alpha", 0);
  if(alpha_str[0]) alpha = atof(alpha_str);
  attr_len = my_strdup2(_ALLOC_ID_, &attr, get_tok_value(r->prop_ptr, "image_data", 0));
  buffer = base64_decode(attr, attr_len, &buffer_size);
  filter = get_tok_value(r->prop_ptr, "filter", 0);
  if(attr_len > 5) {
    if(!strncmp(attr, "/9j/", 4)) jpg = 1;
    else if(!strncmp(attr, "iVBOR", 5)) jpg = 0;

    else if(my_memmem(buffer, buffer_size, "<svg", 4) &&
            my_memmem(buffer, buffer_size, "xmlns", 5)) {
      if(filter) {
        jpg = 2; /* svg */
      }
    }
    else jpg = -1; /* some invalid data */
  } else {
    jpg = -1;
  }
  if(jpg == -1) {
    my_free(_ALLOC_ID_, &buffer);
    my_free(_ALLOC_ID_, &attr);
    return 0;
  }

  xorig = x1;
  yorig = y1;
  if(rot == 0) {
    if(flip) xorig += w;
  } else if(rot == 1) {
    if(flip) {
      xorig += h;
      yorig += w;
    } else xorig += h;
  } else if(rot == 2) {
    if(flip) {
      yorig += h;
    } else {
      xorig += w;
      yorig += h;
    }
  } else if(rot == 3) {
    if(flip) {
    } else {
      yorig += w;
    }
  }

  my_snprintf(transform, S(transform),
    "transform=\"translate(%g,%g) rotate(%d) scale(%g,%g)\"", xorig, yorig, rot * 90, scalex, scaley);
  if(alpha == 1.0)  strcpy(opacity, "");
  else my_snprintf(opacity, S(opacity), "style=\"opacity:%g;\"", alpha);
  /*    png         jpg */
  if(jpg == 0 || jpg == 1)  {
    fprintf(fd, "<image x=\"%g\" y=\"%g\" width=\"%g\" height=\"%g\" %s %s "
                "xlink:href=\"data:image/%s;base64,%s\"/>\n",
                0.0, 0.0, w, h, transform, opacity, jpg ? "jpeg" : "png", attr);
  } else if(jpg == 2) { /* svg */
    fprintf(fd, "<image x=\"%g\" y=\"%g\" width=\"%g\" height=\"%g\" %s %s "
                "xlink:href=\"data:image/svg+xml;base64,%s\"/>\n",
                0.0, 0.0, w, h, transform, opacity, attr);
  }
  my_free(_ALLOC_ID_, &buffer);
  my_free(_ALLOC_ID_, &attr);
  return 1;
}

static void svg_draw_symbol(int c, int n,int layer,short tmp_flip, short rot,
        double xoffset, double yoffset)
                            /* draws current layer only, should be called within  */
{                           /* a "for(i=0;i<cadlayers; ++i)" loop */
  double ps = inst_pin_scale(n); /* issue 2284: 1.0 unless a pin instance carries pin_scale */
  int j, hide = 0, disabled = 0;
  double x0,y0,x1,y1,x2,y2;
  short flip;
  int textlayer;
  xLine line;
  xRect *rect;
  xText text;
  xArc arc;
  xPoly *polygon;
  xSymbol *symptr;
  char *type;
  int lvs_ignore = 0;
  char *textfont;
  int c_for_text;

  /* issue 0498: guard BEFORE the dereference, not after. The `ptr == -1` test that used to
   * sit below these lines was written to prevent exactly the xctx->sym[-1] read the next
   * line performs; upstream commit 40fd937d hoisted the `type =` assignment above it and
   * silently disarmed it. draw.c draw_temp_symbol() is the correct in-tree ordering. */
  if(INST_UNBOUND(n)) return;
  type = xctx->sym[xctx->inst[n].ptr].type;
  lvs_ignore=tclgetboolvar("lvs_ignore");
  if(layer == 0) {
    xctx->inst[n].flags &= ~IGNORE_INST; /* clear bit */
    if( type && strcmp(type, "launcher") && strcmp(type, "logo") &&
        strcmp(type, "probe") &&
        strcmp(type, "architecture") && strcmp(type, "noconn")) {
      if(skip_instance(n, 1, lvs_ignore)) {
        xctx->inst[n].flags |= IGNORE_INST;
      }
    }
  }

  if(shorted_instance(n, lvs_ignore)) {
    c = PINLAYER;
    disabled = 2;
  }
  else if(xctx->inst[n].flags & IGNORE_INST) {
    c = GRIDLAYER;
    disabled = 1;
  }
  if(xctx->inst[n].color != -10000) c = get_color(xctx->inst[n].color);

  if( (xctx->inst[n].flags & HIDE_INST) || ((xctx->inst[n].ptr + xctx->sym)->flags & HIDE_INST) ||
      ((xctx->hide_symbols==1 && (xctx->inst[n].ptr + xctx->sym)->type &&
      !strcmp( (xctx->inst[n].ptr+ xctx->sym)->type, "subcircuit") )) ||
      (xctx->hide_symbols == 2) ) {
    hide = 1;
  } else {
    hide = 0;
  }
  if(layer==0) {
    x1=X_TO_SCREEN(xctx->inst[n].x1);
    x2=X_TO_SCREEN(xctx->inst[n].x2);
    y1=Y_TO_SCREEN(xctx->inst[n].y1);
    y2=Y_TO_SCREEN(xctx->inst[n].y2);
    if(RECT_OUTSIDE(x1,y1,x2,y2,xctx->areax1,xctx->areay1,xctx->areax2,xctx->areay2)) {
      xctx->inst[n].flags|=1;
      return;
    }
    else if((xctx->inst[n].x2 - xctx->inst[n].x1) * xctx->mooz < 3 &&
                       (xctx->inst[n].y2 - xctx->inst[n].y1) * xctx->mooz < 3) {
      svg_filledrect(SYMLAYER, xctx->inst[n].xx1, xctx->inst[n].yy1, xctx->inst[n].xx2, xctx->inst[n].yy2,
      0.0, 0, 0, -1, -1);
      xctx->inst[n].flags|=1;
      return;
    }
    else {
      xctx->inst[n].flags&=~1;
    }
    if(hide) {
      int color = (disabled==1) ? GRIDLAYER : (disabled == 2) ? PINLAYER : SYMLAYER;
      svg_filledrect(color, xctx->inst[n].xx1, xctx->inst[n].yy1, xctx->inst[n].xx2, xctx->inst[n].yy2,
      0.0, 2, 0, -1, -1);
    }
  }
  else if(xctx->inst[n].flags&1) {
    return;
  }
  flip = xctx->inst[n].flip;
  if(tmp_flip) flip = !flip;
  rot = (xctx->inst[n].rot + rot ) & 0x3;

  x0=xctx->inst[n].x0 + xoffset;
  y0=xctx->inst[n].y0 + yoffset;
  symptr = (xctx->inst[n].ptr+ xctx->sym);

  if(layer == cadlayers) goto draw_texts;
  if( (layer != PINLAYER && !xctx->enable_layer[layer]) ) return;

  if(!hide) {
    for(j=0;j< symptr->lines[layer]; ++j) {
      int dash;
      line = (symptr->line[layer])[j];
      dash = (disabled == 1) ? 3 : line.dash;
      ROTATION_PS(ps, rot, flip, line.x1,line.y1,x1,y1);
      ROTATION_PS(ps, rot, flip, line.x2,line.y2,x2,y2);
      ORDER(x1,y1,x2,y2);
      svg_drawline(c, line.bus, x0+x1, y0+y1, x0+x2, y0+y2, dash);
    }
    for(j=0;j< symptr->polygons[layer]; ++j) {
      int dash;
      int bezier;
      polygon =&(symptr->poly[layer])[j];
      bezier = !strboolcmp(get_tok_value(polygon->prop_ptr, "bezier", 0), "true");
      dash = (disabled == 1) ? 3 : polygon->dash;
      { /* scope block so we declare some auxiliary arrays for coord transforms. 20171115 */
        int k;
        double *x = my_malloc(_ALLOC_ID_, sizeof(double) * polygon->points);
        double *y = my_malloc(_ALLOC_ID_, sizeof(double) * polygon->points);
        for(k=0;k<polygon->points; ++k) {
          ROTATION_PS(ps, rot, flip, polygon->x[k],polygon->y[k],x[k],y[k]);
          x[k]+= x0;
          y[k] += y0;
        }
        svg_drawpolygon(c, NOW, x, y, polygon->points, polygon->fill, dash, bezier, polygon->bus);
        my_free(_ALLOC_ID_, &x);
        my_free(_ALLOC_ID_, &y);
      }
    }
    for(j=0;j< symptr->arcs[layer]; ++j) {
      int dash;
      double angle;
      arc = (symptr->arc[layer])[j];
      dash = (disabled == 1) ? 3 : arc.dash;
      if(flip) {
        angle = 270.*rot+180.-arc.b-arc.a;
      } else {
        angle = arc.a+rot*270.;
      }
      angle = fmod(angle, 360.);
      if(angle<0.) angle+=360.;
      ROTATION_PS(ps, rot, flip, arc.x,arc.y,x1,y1);
      svg_drawarc(c, arc.fill, x0+x1, y0+y1, arc.r * ps, angle, arc.b, arc.bus, dash);
    }
  } /* if(!hide) */


  if( (!hide && xctx->enable_layer[layer]) ||
      (hide && layer == PINLAYER && xctx->enable_layer[layer]) ) {
    for(j=0;j< symptr->rects[layer]; ++j)
    {
      int dash;
      rect = &(symptr->rect[layer])[j];
      dash = (disabled == 1) ? 3 : rect->dash;
      ROTATION_PS(ps, rot, flip, rect->x1,rect->y1,x1,y1);
      ROTATION_PS(ps, rot, flip, rect->x2,rect->y2,x2,y2);
      RECTORDER(x1,y1,x2,y2);
      if(layer == GRIDLAYER && rect->flags & 1024) {
        double xx1 = x0 + x1;
        double yy1 = y0 + y1;
        double xx2 = x0 + x2;
        double yy2 = y0 + y2;
        svg_embedded_image(rect, xx1, yy1, xx2, yy2, rot, flip);
      } else {
        int ellipse_a = rect->ellipse_a;
        int ellipse_b = rect->ellipse_b;

        if(ellipse_a != -1 && ellipse_b != 360) {
          if(flip) {
            ellipse_a = 180 - ellipse_a - ellipse_b;
          }
          if(rot) {
            if(rot == 3) {
              ellipse_a += 90;
            } else if(rot == 2) {
              ellipse_a += 180;
            } else if(rot == 1) {
              ellipse_a += 270;
            }
            ellipse_a %= 360;
          }
        }
        svg_filledrect(c, x0+x1, y0+y1, x0+x2, y0+y2, rect->bus, dash, rect->fill, ellipse_a, ellipse_b);
      }
    }
  }

  draw_texts:
  if( xctx->sym_txt && !(xctx->inst[n].flags & HIDE_SYMBOL_TEXTS) && (layer == cadlayers)) {
    const char *txtptr;
    if(c != layer) c_for_text = c;
    else if(xctx->inst[n].flags & PIN_OR_LABEL) c_for_text = TEXTWIRELAYER;
    else c_for_text = TEXTLAYER;

    for(j=0;j< symptr->texts; ++j) {
      double xscale, yscale;

      get_sym_text_size(n, j, &xscale, &yscale); xscale *= ps; yscale *= ps; /* issue 2284 */
      text = symptr->text[j];
      /* if(xscale*FONTWIDTH* xctx->mooz<1) continue; */
      if(text_hidden_inst(symptr->text[j].flags, n)) continue;
      /* 1249: ONE keep-name predicate for all three back ends (invariant I1). The
       * three byte-identical strcmp pairs this replaces missed `@spiceprefix@name`,
       * so at hide_symbols=2 gf180's whole FET family lost its names. */
      if( hide && text.txt_ptr && !annot_name_token(text.txt_ptr) ) continue;
      txtptr= translate(n, text.txt_ptr);
      /* issue 1623 -- see sym_text_vstack() (src/draw.c). The transform must reach all three
       * back ends and both measurers or the schematic on screen and the exported SVG/PDF
       * disagree, which is the same partial-fix trap 0615 records two lines below. */
      txtptr= sym_text_vstack(n, text.txt_ptr, txtptr);
      ROTATION_PS(ps, rot, flip, text.x0,text.y0,x1,y1);
      textlayer = c_for_text;
      /* do not allow custom text color on hilighted instances */
      if(disabled == 1) textlayer = GRIDLAYER;
      else if(disabled == 2) textlayer = PINLAYER;
      else if( xctx->inst[n].color == -10000) {
        int lay, alay;
        get_sym_text_layer(n, j, &lay);
        /* 0615: see the identical site in draw.c -- the override must reach all three
         * back ends or screen and exported SVG/PDF disagree. */
        if(lay != -1) textlayer = lay;
        else if((alay = annot_text_layer(text.flags, TEXT_CTX_INSTANCE)) != -1) textlayer = alay;
        else textlayer = symptr->text[j].layer;
      }
      if(textlayer < 0 || textlayer >= cadlayers) textlayer = c_for_text;

      /* display PINLAYER colored instance texts even if PINLAYER disabled */
      if(xctx->inst[n].color == -PINLAYER ||  xctx->enable_layer[textlayer]) {
        /* 1608: "%s" -- see the comment at svg_font_family's declaration */
        my_snprintf(svg_font_family, S(svg_font_family), "%s", tclgetvar("svg_font_name"));
        my_snprintf(svg_font_style, S(svg_font_style), "normal");
        my_snprintf(svg_font_weight, S(svg_font_weight), "normal");
        textfont = symptr->text[j].font;
        if( (textfont && textfont[0])) {
          /* 1608: "%s" -- see the comment at svg_font_family's declaration */
          my_snprintf(svg_font_family, S(svg_font_family), "%s", textfont);
        }
        if( symptr->text[j].flags & TEXT_BOLD)
          my_snprintf(svg_font_weight, S(svg_font_weight), "bold");
        if( symptr->text[j].flags & TEXT_ITALIC)
          my_snprintf(svg_font_style, S(svg_font_style), "italic");
        if( symptr->text[j].flags & TEXT_OBLIQUE)
          my_snprintf(svg_font_style, S(svg_font_style), "oblique");
        overbar_arm(sym_text_overbar(n, &text)); /* issue 2389 */
        if(text_svg)
          svg_draw_string(textlayer, txtptr,
            (text.rot + ( (flip && (text.rot & 1) ) ? rot+2 : rot) ) & 0x3,
            flip^text.flip, text.hcenter, text.vcenter,
            x0+x1, y0+y1, xscale, yscale);
        else
          old_svg_draw_string(textlayer, txtptr,
            (text.rot + ( (flip && (text.rot & 1) ) ? rot+2 : rot) ) & 0x3,
            flip^text.flip, text.hcenter, text.vcenter,
            x0+x1, y0+y1, xscale, yscale);
        overbar_arm(0);
      }
    }

    /* P6 (doc/claude/specs/cadence_pin_name_text.md §4.2): pin names from the symbol's pin
     * tokens -- SVG export mirror of the draw.c draw_symbol pass. Same visibility gate and
     * position/rotation math; no zoom-cull (SVG exports at full detail).
     *
     * 1253 (item A5-b) / RULING D-1, in the user's own words: "even pin labels can be
     * hidden when user is hiding other things that are not @name. We are only
     * interested in name and annotation of OP info." The declutter's rung lives in
     * text_hidden(), which gates the loop over a SYMBOL's text[] records -- this pass
     * walks symptr->rect[PINLAYER] instead, so the rung never saw it and a symbol
     * spelling show_pinname=true kept its pin names on a fully decluttered device, in
     * all three back ends. Hence the guard below. It is the SHARED instance-aware
     * predicate, not a pin-specific one -- a fourth gate would be exactly the drift
     * invariant I1 forbids -- and flags 0 carries no annotation class and no explicit
     * hide= bit, so the call falls straight through to the declutter rung and returns 0
     * whenever the bit is clear. It sits immediately after pin_name_visible() and
     * BEFORE get_pin_name_layout(), so the pnm/pfont malloc/free pair is never reached
     * for a pin the declutter hides, and it is byte-identical in draw.c, svgdraw.c and
     * psprint.c. Rows A36..A39 of tests/headless/test_annot_declutter_1244.tcl. */
    if(!hide) for(j = 0; j < symptr->rects[PINLAYER]; ++j) {
      xRect *pin = &(symptr->rect[PINLAYER])[j];
      Pin_name_layout lay;
      char *pnm = NULL, *pfont = NULL;
      double pcx, pcy, tx, ty;
      int plw;
      if(!pin_name_visible(pin->prop_ptr)) continue;
      if(text_hidden_inst(0, n)) continue;    /* 1253 / D-1, see above */
      if(!get_pin_name_layout(pin->prop_ptr, &lay, &pnm, &pfont)) continue;
      plw = c_for_text;
      if(disabled == 1) plw = GRIDLAYER;
      else if(disabled == 2) plw = PINLAYER;
      if(plw < 0 || plw >= cadlayers) plw = c_for_text;
      if(xctx->inst[n].color == -PINLAYER || xctx->enable_layer[plw]) {
        pcx = (pin->x1 + pin->x2) / 2.0;
        pcy = (pin->y1 + pin->y2) / 2.0;
        tx = pcx + lay.dx; ty = pcy + lay.dy;
        ROTATION_PS(ps, rot, flip, tx, ty, x1, y1);
        my_snprintf(svg_font_family, S(svg_font_family), "%s",
          (pfont && pfont[0]) ? pfont : tclgetvar("svg_font_name"));
        my_snprintf(svg_font_style,  S(svg_font_style),  "normal");
        my_snprintf(svg_font_weight, S(svg_font_weight), "normal");
        overbar_arm(pin_name_overbar(pin->prop_ptr)); /* issue 2389 */
        if(text_svg)
          svg_draw_string(plw, pnm,
            ((short)lay.rot + ((flip && ((short)lay.rot & 1)) ? rot+2 : rot)) & 0x3,
            flip ^ (short)lay.flip, 0, 0, x0+x1, y0+y1, lay.size * ps, lay.size * ps);
        else
          old_svg_draw_string(plw, pnm,
            ((short)lay.rot + ((flip && ((short)lay.rot & 1)) ? rot+2 : rot)) & 0x3,
            flip ^ (short)lay.flip, 0, 0, x0+x1, y0+y1, lay.size * ps, lay.size * ps);
        overbar_arm(0);
      }
      my_free(_ALLOC_ID_, &pnm);
      my_free(_ALLOC_ID_, &pfont);
    }
  }
}


/* S9: the draw-time OP-annotation overlay, SVG back end -- the exact mirror of
 * draw.c draw_annot_overlay(), with every decision in the shared reader
 * get_annot_overlay() (actions.c). This is one of the two "call sites nobody
 * looks at"; it is a separate site from the screen one and has its own test row.
 *
 * Called from the export instance loop, NOT from svg_draw_symbol(): svgdraw.c's
 * text loop holds `txtptr = translate(n, ...)` LIVE (it does not copy, unlike
 * draw.c), and translate()'s result is one static buffer -- a Tcl call inserted
 * between those points would corrupt the symbol text being drawn. */
static void svg_draw_annot_overlay(int n)
{
  const char *txt = NULL;
  double x, y, size;
  int layer;
  if(!get_annot_overlay(n, &txt, &x, &y, &size, &layer)) return;
  if(layer < 0 || layer >= cadlayers) layer = TEXTLAYER;
  if(!xctx->enable_layer[layer]) return;
  my_snprintf(svg_font_family, S(svg_font_family), "%s", ANNOT_OVERLAY_FONT);
  my_snprintf(svg_font_style,  S(svg_font_style),  "normal");
  my_snprintf(svg_font_weight, S(svg_font_weight), "normal");
  /* upright, top-left anchored: rot 0, flip 0, hcenter 0, vcenter 0 (decision D7) */
  if(text_svg)
    svg_draw_string(layer, txt, 0, 0, 0, 0, x, y, size, size);
  else
    old_svg_draw_string(layer, txt, 0, 0, 0, 0, x, y, size, size);
}

static void fill_svg_colors()
{
 char s[200]; /* overflow safe 20161122 */
 int i;
 unsigned int c;
 /* if(debug_var>=1) {
  *   tcleval( "puts $svg_colors");
  * }
  */
 for(i=0;i<cadlayers; ++i) {
   if(color_ps) {
     my_snprintf(s, S(s), "lindex $svg_colors %d", i);
     tcleval( s);
     sscanf(tclresult(),"%x", &c);
     svg_colors[i].red   = (c & 0xff0000) >> 16;
     svg_colors[i].green = (c & 0x00ff00) >> 8;
     svg_colors[i].blue  = (c & 0x0000ff);
   } else if(tclgetboolvar("dark_colorscheme")) {
     if(i == 0) {
       svg_colors[i].red   = 0;
       svg_colors[i].green = 0;
       svg_colors[i].blue  = 0;
     } else {
       svg_colors[i].red   = 255;
       svg_colors[i].green = 255;
       svg_colors[i].blue  = 255;
     }
   } else {
     if(i == 0) {
       svg_colors[i].red   = 255;
       svg_colors[i].green = 255;
       svg_colors[i].blue  = 255;
     } else {
       svg_colors[i].red   = 0;
       svg_colors[i].green = 0;
       svg_colors[i].blue  = 0;
     }
   }
   if(debug_var>=1) {
     fprintf(errfp, "svg_colors: %d %d %d\n", svg_colors[i].red, svg_colors[i].green, svg_colors[i].blue);
   }
 }

}

void svg_draw(void)
{
  double dx, dy;
  int c,i, textlayer;
  int old_grid;
  static char lastdir[PATH_MAX] = "";
  const char *r, *textfont;
  int *unused_layer;
  int color;
  Hilight_hashentry *entry;

  /* S7/S9: svg_draw() is reached from `xschem print svg` (which syncs) but ALSO
   * straight from callback.c's print path (which does not), so both bulk
   * visibility caches are freshened at the callee -- every present and future
   * caller is then covered with no edit at the call sites. */
  annot_show_sync_cache();
  annot_overlay_sync();

  if(!lastdir[0]) my_strncpy(lastdir, pwd_dir, S(lastdir));
  if(has_x && !xctx->plotfile[0]) {
    /* tclvareval("tk_getSaveFile -title {Select destination file} -initialfile {",
     *   get_cell(xctx->sch[xctx->currsch], 0) , ".svg} -initialdir {", lastdir, "}", NULL); */
    tclvareval("save_file_dialog {Select destination file} *.svg INITIALLOADDIR {", pwd_dir, "/",
      get_cell(xctx->sch[xctx->currsch], 0), ".svg}", NULL);
    r = tclresult();
    if(r[0]) {
      my_strncpy(xctx->plotfile, r, S(xctx->plotfile));
      tclvareval("file dirname {", xctx->plotfile, "}", NULL);
      my_strncpy(lastdir, tclresult(), S(lastdir));
    }
    else return;
  }
  svg_restore_lw();
  svg_colors=my_calloc(_ALLOC_ID_, cadlayers, sizeof(Svg_color));
  if(svg_colors==NULL){
    fprintf(errfp, "svg_draw(): calloc error\n");
    return;
  }
  fill_svg_colors();
  dx=xctx->xrect[0].width;
  dy=xctx->xrect[0].height;
  dbg(1, "svg_draw(): dx=%g  dy=%g\n", dx, dy);

  /* ISSUE 1614 -- THE PLOT FILE IS OPENED BEFORE THE GRID IS TOUCHED, AND THAT ORDER IS THE
   * FIX. This function switches `draw_grid` off so the exported picture has no grid, and
   * restores the user's value in exactly ONE place, after fclose() at the end. The two failure
   * paths below used to sit BETWEEN those two points and `return` without restoring, so an
   * export that could not open its file SWITCHED THE USER'S GRID OFF AND LEFT IT OFF -- a
   * read-only directory, a full disk or a stale network mount was enough. Driven at 5d7380b2,
   * headless, into a directory with mode 500: draw_grid 1 before, 0 after, no file written, and
   * the verb still reported rc=0, so the only signal was one dbg(0, ...) line on stderr while
   * the visible consequence in the GUI was the grid vanishing from the canvas.
   *
   * Moving the open ABOVE the grid change means there is now NO `return` between
   * tclsetvar("draw_grid", "0") and its restore, which is the invariant worth keeping and is
   * cheaper to hold than three copies of a cleanup tail -- a fourth exit added later would
   * otherwise miss one again, which is how this happened. Row G1 of
   * tests/headless/test_svg_export_fail_1614.tcl asserts that invariant over the live text, and
   * row F1 drives the failed export end to end.
   *
   * svg_colors is still allocated ABOVE the open, deliberately: on a calloc failure no file has
   * been created, and moving the allocation below would start leaving a zero-length .svg behind
   * on that path. The two paths here free it instead.
   *
   * ⚠ The rc=0 is NOT fixed here. Whether `xschem print svg` should report failure is a separate
   * and larger question about that verb's contract, and changing it inside this fix would
   * smuggle a user-visible contract change into a bug fix. See
   * doc/claude/issues/1614-a-failed-svg-export-leaves-the-users-grid-switched-off-and-leaks-svg-colors.md */
  if(xctx->plotfile[0]) {
    fd=fopen(xctx->plotfile, "w");
    if(!fd) {
      /* issue 2238: a start line's print with no --plotfile (plot.svg in the start folder,
       * with a window) says the one sentence below alone, as its picture does */
      if(cli_opt_plotfile[0] || !tclgetvar("export_start_line"))
        dbg(0, "can not open file: %s\n", xctx->plotfile);
      /* issue 2004: it is said where a designer looks (export_not_written,
       * src/action_registry.tcl), and the destination is forgotten: left set, the next
       * export of any kind went to this name again without asking for a file */
      tcl_call("export_not_written", xctx->plotfile, NULL, NULL);
      my_strncpy(xctx->plotfile, "", S(xctx->plotfile));
      my_free(_ALLOC_ID_, &svg_colors);
      return;
    }
  } else {
    fd=fopen("plot.svg", "w");
    if(!fd) {
      dbg(0, "can not open file: %s\n", "plot.svg");
      my_free(_ALLOC_ID_, &svg_colors);
      return;
    }
  }
  my_strncpy(xctx->plotfile,"", S(xctx->plotfile));
  old_grid=tclgetboolvar("draw_grid");
  tclsetvar("draw_grid", "0");

  unused_layer = my_calloc(_ALLOC_ID_, cadlayers, sizeof(int));
  #if 0
  *     /* Determine used layers. Disabled since we want hilight colors */
  *     for(c=0;c<cadlayers; ++c) unused_layer[c] = 1;
  *     unused_layer[0] = 0; /* background */
  *     for(i=0;i<xctx->texts; ++i)
  *     {
  *       textlayer = xctx->text[i].layer;
  *       if(textlayer < 0 ||  textlayer >= cadlayers) textlayer = TEXTLAYER;
  *       unused_layer[textlayer] = 0;
  *     }
  *     for(c=0;c<cadlayers; ++c)
  *     {
  *       xSymbol symptr = (xctx->inst[i].ptr + xctx->sym);
  *       if(xctx->lines[c] || xctx->rects[c] || xctx->arcs[c] || xctx->polygons[c]) unused_layer[c] = 0;
  *       if(xctx->wires) unused_layer[WIRELAYER] = 0;
  *       for(i=0;i<xctx->instances; ++i) {
  *         if( (c == PINLAYER || xctx->enable_layer[c]) && symptr->lines[c] ) unused_layer[c] = 0;
  *         if( (c == PINLAYER || xctx->enable_layer[c]) && symptr->polygons[c] ) unused_layer[c] = 0;
  *         if( (c == PINLAYER || xctx->enable_layer[c]) && symptr->arcs[c] ) unused_layer[c] = 0;
  *         if( (c != PINLAYER || xctx->enable_layer[c]) && symptr->rects[c] ) unused_layer[c] = 0;
  *         if( (c==TEXTWIRELAYER  && (xctx->inst[i].flags & PIN_OR_LABEL) ) ||
  *             (xctx->sym_txt && (c==TEXTLAYER)   && !(xctx->inst[i].flags & PIN_OR_LABEL) ) )
  *         {
  *           int j;
  *           for(j=0;j< symptr->texts; ++j)
  *           {
  *             textlayer = c;
  *             if( !(xctx->inst[i].color == PINLAYER)) {
  *               textlayer = symptr->text[j].layer;
  *               if(textlayer < 0 || textlayer >= cadlayers) textlayer = c;
  *             }
  *             /* display PINLAYER colored instance texts even if PINLAYER disabled */
  *             if(xctx->inst[i].color == PINLAYER ||  xctx->enable_layer[textlayer]) {
  *               used_layer[textlayer] = 0;
  *             }
  *           }
  *         }
  *       }
  *       dbg(1, "used_layer[%d] = %d\n", c, used_layer[c]);
  *     }
  *     /* End determine used layer */
  #endif

  fprintf(fd, "<svg xmlns=\"http://www.w3.org/2000/svg\""
              " xmlns:xlink=\"http://www.w3.org/1999/xlink\""
              " width=\"%g\" height=\"%g\" version=\"1.1\">\n", dx, dy);

  fprintf(fd, "<style type=\"text/css\">\n");  /* use css stylesheet 20121119 */

  /* fill_pattern:
   * 0 : no fill
   * 1 : stippled fill
   * 2 : solid fill
   * fill_type[i]:
   * 0 : no fill
   * 1 : patterned (stippled) fill
   * 2 : solid fill
   */
  for(i=0;i<cadlayers; ++i){
    if(unused_layer[i]) continue;
    fprintf(fd, ".l%d{\n", i);
    if( xctx->fill_pattern == 0 || xctx->fill_type[i] == 0)
      fprintf(fd, "  fill: #%02x%02x%02x; fill-opacity: 0.2;\n",
         svg_colors[i].red, svg_colors[i].green, svg_colors[i].blue);
    else if( xctx->fill_pattern == 2 && xctx->fill_type[i])
      fprintf(fd, "  fill: #%02x%02x%02x;\n", svg_colors[i].red, svg_colors[i].green, svg_colors[i].blue);
    else if( xctx->fill_pattern && xctx->fill_type[i] == 2)
      fprintf(fd, "  fill: #%02x%02x%02x;\n", svg_colors[i].red, svg_colors[i].green, svg_colors[i].blue);
    else
      fprintf(fd, "  fill: #%02x%02x%02x; fill-opacity: 0.5;\n",
         svg_colors[i].red, svg_colors[i].green, svg_colors[i].blue);
    fprintf(fd, "  stroke: #%02x%02x%02x;\n", svg_colors[i].red, svg_colors[i].green, svg_colors[i].blue);
    fprintf(fd, "  stroke-linecap:round;\n");
    fprintf(fd, "  stroke-linejoin:round;\n");
    fprintf(fd, "  stroke-width: %g;\n", svg_linew);
    if(i == 0 && tclgetboolvar("transparent_svg")) {
      fprintf(fd, "  fill-opacity: 0;\n");
      fprintf(fd, "  stroke-opacity: 0;\n");
    }
    fprintf(fd, "}\n");
  }

  fprintf(fd, "text {font-family: %s;}\n", tclgetvar("svg_font_name"));
  fprintf(fd, "</style>\n");

  /* background */
  fprintf(fd, "<rect class=\"l0\" x=\"%g\" y=\"%g\" width=\"%g\" height=\"%g\"/>\n", 0.0, 0.0, dx, dy);
  svg_drawgrid();

  /* do first graphs as these require draw() which clobbers xctx->inst[n].flags bit 0 */
  for(c=0;c<cadlayers; ++c)
  {
   if(c == GRIDLAYER) for(i=0;i<xctx->rects[c]; ++i)
   {
     if(xctx->rect[c][i].flags & 1) { /* graph */
       xRect *r = &xctx->rect[c][i];
       svg_embedded_graph(fd, i, r->x1, r->y1, r->x2, r->y2);
     }
   }
  }
  for(c=0;c<cadlayers; ++c)
  {
   for(i=0;i<xctx->lines[c]; ++i)
    svg_drawline(c, xctx->line[c][i].bus, xctx->line[c][i].x1, xctx->line[c][i].y1,
                    xctx->line[c][i].x2, xctx->line[c][i].y2, xctx->line[c][i].dash);
   for(i=0;i<xctx->rects[c]; ++i)
   {
     if(c == GRIDLAYER && (xctx->rect[c][i].flags & 1) ) { /* graph */
       /* do nothing, done above */
     } else if(c == GRIDLAYER && (xctx->rect[c][i].flags & 1024) ) { /* image */
        xRect *r = &xctx->rect[c][i];
        svg_embedded_image(r, r->x1, r->y1, r->x2, r->y2, 0, 0);
     } else {
       svg_filledrect(c, xctx->rect[c][i].x1, xctx->rect[c][i].y1,
                         xctx->rect[c][i].x2, xctx->rect[c][i].y2,
                         xctx->rect[c][i].bus, xctx->rect[c][i].dash, xctx->rect[c][i].fill,
                         xctx->rect[c][i].ellipse_a, xctx->rect[c][i].ellipse_b);
     }
   }
   for(i=0;i<xctx->arcs[c]; ++i)
   {
     svg_drawarc(c, xctx->arc[c][i].fill, xctx->arc[c][i].x, xctx->arc[c][i].y, xctx->arc[c][i].r,
                  xctx->arc[c][i].a, xctx->arc[c][i].b, xctx->arc[c][i].bus, xctx->arc[c][i].dash);
   }
   for(i=0;i<xctx->polygons[c]; ++i) {
     int bezier = !strboolcmp(get_tok_value(xctx->poly[c][i].prop_ptr, "bezier", 0), "true");
     svg_drawpolygon(c, NOW, xctx->poly[c][i].x, xctx->poly[c][i].y, xctx->poly[c][i].points,
                     xctx->poly[c][i].fill, xctx->poly[c][i].dash, bezier, xctx->poly[c][i].bus);
   }
   for(i=0;i<xctx->instances; ++i) {
     /* a highlighted symbol (label/pin) drawn with a custom-RGB style takes the style's color, not
      * the fallback layer get_color() maps it to inside svg_draw_symbol (0044) */
     if(xctx->inst[i].color != -10000) svg_set_hilight(xctx->inst[i].color);
     svg_draw_symbol(c,i,c,0,0,0.0,0.0);
     if(c == cadlayers - 1) {
       /* 1607: create_ps()'s shape without create_ps()'s sink -- see svg_draw_string_line(). */
       svg_draw_symbol(c + 1 , i, c + 1, 0, 0, 0.0, 0.0); /* ... draw texts */
     }
     svg_clr_hilight();
     /* S9: the OP-annotation overlay, once per instance per export (decision D3) */
     if(c == cadlayers - 1) svg_draw_annot_overlay(i);
   }
  }
  prepare_netlist_structs(0); /* NEEDED: data was cleared by trim_wires() */
  for(i=0;i<xctx->wires; ++i)
  {
    color = WIRELAYER;
    if(xctx->hilight_nets && (entry=bus_hilight_hash_lookup( xctx->wire[i].node, 0, XLOOKUP))) {
      color = get_color(entry->value);
      svg_set_hilight(entry->value);   /* a custom-RGB hilight style overrides the class color (0044) */
    }
    svg_drawline(color, xctx->wire[i].bus, xctx->wire[i].x1,
     xctx->wire[i].y1,xctx->wire[i].x2,xctx->wire[i].y2, 0);
    svg_clr_hilight();
  }

  {
    double x1, y1, x2, y2;
    Wireentry *wireptr;
    int i;
    Iterator_ctx ctx;
    update_conn_cues(WIRELAYER, 0, 0);
    /* draw connecting dots */
    x1 = X_TO_XSCHEM(xctx->areax1);
    y1 = Y_TO_XSCHEM(xctx->areay1);
    x2 = X_TO_XSCHEM(xctx->areax2);
    y2 = Y_TO_XSCHEM(xctx->areay2);
    for(init_wire_iterator(&ctx, x1, y1, x2, y2); ( wireptr = wire_iterator_next(&ctx) ) ;) {
      i = wireptr->n;
      color = WIRELAYER;
      if(xctx->hilight_nets && (entry=bus_hilight_hash_lookup( xctx->wire[i].node, 0, XLOOKUP))) {
        color = get_color(entry->value);
        svg_set_hilight(entry->value);   /* dots match the wire's custom-RGB hilight color (0044) */
      }
      if( xctx->wire[i].end1 >1 ) {
        svg_drawcircle(color, 1, xctx->wire[i].x1, xctx->wire[i].y1, xctx->cadhalfdotsize, 0, 360);
      }
      if( xctx->wire[i].end2 >1 ) {
        svg_drawcircle(color, 1, xctx->wire[i].x2, xctx->wire[i].y2, xctx->cadhalfdotsize, 0, 360);
      }
      svg_clr_hilight();
    }
  }

  for(i=0;i<xctx->texts; ++i)
  {
    int alay;
    textlayer = xctx->text[i].layer;
    if(text_hidden(xctx->text[i].flags, TEXT_CTX_SCHEMATIC)) continue;
    /* 0615: the schematic-own-text mirror of the instance-text site above. */
    if((alay = annot_text_layer(xctx->text[i].flags, TEXT_CTX_SCHEMATIC)) != -1) textlayer = alay;
    if(textlayer < 0 ||  textlayer >= cadlayers) textlayer = TEXTLAYER;
    /* 1608: "%s" -- see the comment at svg_font_family's declaration */
    my_snprintf(svg_font_family, S(svg_font_family), "%s", tclgetvar("svg_font_name"));
    my_snprintf(svg_font_style, S(svg_font_style), "normal");
    my_snprintf(svg_font_weight, S(svg_font_weight), "normal");
    textfont = xctx->text[i].font;
    if( (textfont && textfont[0])) {
      /* 1608: "%s" -- see the comment at svg_font_family's declaration */
      my_snprintf(svg_font_family, S(svg_font_family), "%s", textfont);
    }
    if( xctx->text[i].flags & TEXT_BOLD)
      my_snprintf(svg_font_weight, S(svg_font_weight), "bold");
    if( xctx->text[i].flags & TEXT_ITALIC)
      my_snprintf(svg_font_style, S(svg_font_style), "italic");
    if( xctx->text[i].flags & TEXT_OBLIQUE)
      my_snprintf(svg_font_style, S(svg_font_style), "oblique");

    overbar_arm(xctx->text[i].flags & TEXT_OVERBAR); /* issue 2389 */
    if(text_svg)
      svg_draw_string(textlayer, get_text_floater(i),
        xctx->text[i].rot, xctx->text[i].flip, xctx->text[i].hcenter, xctx->text[i].vcenter,
        xctx->text[i].x0,xctx->text[i].y0,
        xctx->text[i].xscale, xctx->text[i].yscale);
    else
      old_svg_draw_string(textlayer, get_text_floater(i),
        xctx->text[i].rot, xctx->text[i].flip, xctx->text[i].hcenter, xctx->text[i].vcenter,
        xctx->text[i].x0,xctx->text[i].y0,
        xctx->text[i].xscale, xctx->text[i].yscale);
    overbar_arm(0);
  }

  if(op_values_mark_shown()) { /* issue 1962: the print holds the line the screen holds, at the same place */
    if(text_svg)
      svg_draw_string(PINLAYER, op_values_mark_text(), 0, 0, 0, 0,
        X_TO_XSCHEM(xctx->xrect[0].x + 8), Y_TO_XSCHEM(xctx->xrect[0].y + 6), 0.3 * xctx->zoom, 0.3 * xctx->zoom);
    else
      old_svg_draw_string(PINLAYER, op_values_mark_text(), 0, 0, 0, 0,
        X_TO_XSCHEM(xctx->xrect[0].x + 8), Y_TO_XSCHEM(xctx->xrect[0].y + 6), 0.3 * xctx->zoom, 0.3 * xctx->zoom);
  }
  dbg(1, "svg_draw(): INT_LINE_W(lw)=%d\n",INT_LINE_W(xctx->lw));
  fprintf(fd, "</svg>\n");
  {
    /* issue 2158: the file is written: a line `Nothing was written` of a refused export before
     * it is taken off the status line (export_wrote, src/action_registry.tcl). Only when the
     * stream took every write and its close is good: a device that is full wrote nothing */
    int wrote = !ferror(fd);
    if(fclose(fd)) wrote = 0;
    if(wrote) tcleval("if {[info procs ::export_wrote] ne {}} {export_wrote}");
  }
  tclsetboolvar("draw_grid", old_grid);
  my_free(_ALLOC_ID_, &svg_colors);
  my_free(_ALLOC_ID_, &unused_layer);
  Tcl_SetResult(interp,"",TCL_STATIC);
}

