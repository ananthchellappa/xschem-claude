/* File: findnet.c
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
#include <float.h>
static double distance; /* safe to keep even with multiple schematics */
static Selected sel; /* safe to keep even with multiple schematics */

/* ISSUE 2250 -- THE PICK DISTANCE OF A CLICK IS THE VIEW'S, AND A COMMAND CAN BE GIVEN ONE.
 * A wire, a line, a polygon, an arc and the border of a rectangle are found within a distance
 * of the place asked that is a fixed stretch of the SCREEN (CADWIREMINDIST pixels), so on the
 * sheet it follows the zoom. The session log's line of a click names a place on the sheet; given
 * again in a view zoomed further in, a place beside a wire lay outside the smaller distance and
 * the line found nothing (with the stock settings, where the line names the arrow's own place:
 * a click 3 beside a wire, then Delete, deleted nothing in the replay). So the line of such a
 * click carries the distance of the session's view (log_action_stash_select_at(), util.c) and
 * `xschem select_at x y -pick <d>` (scheduler.c) looks with THAT distance, whatever the view.
 * view_pick_dist()   the distance of the view as it is now, in the sheet's units
 * set_pick_dist(d)   d > 0: find_closest_obj() looks with d until set_pick_dist(0) is called;
 *                    the command sets it around its ONE look and takes it down again, so no
 *                    click, key or other command ever reads a given distance.
 * A device and a text are found by their box and read no distance themselves, but the closest
 * object of all kinds is the one taken, so what the distance reaches decides between a device
 * and a wire beside it too. A pin's own pick (pins_in_pick_radius()) is not asked by
 * `select_at` and stays the view's. */
static double pick_given = 0.0;
double view_pick_dist(void)
{
  return CADWIREMINDIST * xctx->zoom * tk_scaling;
}
void set_pick_dist(double d)
{
  pick_given = d > 0.0 ? d : 0.0;
}
/* the distance, squared (the form the wire, line, polygon and arc finders compare with) */
static double pick_dist2(void)
{
  if(pick_given > 0.0) return pick_given * pick_given;
  return CADWIREMINDIST * CADWIREMINDIST * xctx->zoom * xctx->zoom * tk_scaling * tk_scaling;
}

/* ISSUE 2385 -- WHERE A CROSSHAIR STANDS FOR THE POINTER, A WIRE ANSWERS NO FURTHER THAN A PIN DOES.
 * A pin answers from one snap step of the sheet at most (pins_in_pick_radius(), issue 2305): the
 * larger of PIN_REACH_MAX units and the snap step of the window asked. A wire answered from the
 * whole distance of the screen, which grows on the sheet as the drawing shrinks: in the view of
 * a whole sheet a place inside a device's box, out of every pin's reach, two and three snap
 * steps from the end of the wire on a pin, took the WIRE and not the device it was on.
 * So where the place asked is the crosshair's (action_follows_crosshair(), callback.c: every
 * action is then at a snap point) a wire answers from the smaller of the screen's distance and
 * that same snap step, its edge counted as there: on the wire and one snap step beside it.
 * AND NEVER FROM LESS THAN A FIXED PART OF THE SCREEN'S DISTANCE (1 / WIRE_REACH_MIN_PART of
 * it). In a view zoomed far out one snap step is a pixel or two of the screen, and a wire that
 * answered from one step only could not be hit by a hand. So there the wire answers from that
 * stretch of the screen, which is more than one step of the sheet; where one step is the larger
 * of the two it is one step, as said above. In such a far view a wire's end near a device's
 * bar is within the wire's distance again, and the wire is the nearer one there.
 * Without a crosshair the place is the arrow's own, and one snap step seen from far away is a
 * few pixels of the screen: there a wire answers from the screen's distance, as before.
 * Lines, polygons, arcs and the borders of rectangles read pick_dist2() and are not changed.
 * view_wire_pick_dist()   the distance a wire answers from in the view and the settings as
 *                         they are now, in the sheet's units: THE ONE PLACE OF THE RULE. The
 *                         look (wire_pick_dist2()) and the line of a click in the session
 *                         log (select_object()) both read it, so they cannot disagree.
 * set_wire_pick_dist(d)   d > 0: find_closest_wire() looks with d until set_wire_pick_dist(0)
 *                         is called (`xschem select_at x y -wire <d>`, around its ONE look)
 * A wire's distance given by a command goes first; then the distance a command gave for every
 * kind (`-pick <d>`: the line of a session log written before this rule carries that word
 * alone, and given again it takes what its own session took); then the view's.
 * Every door that asks find_closest_obj() follows: the dashed outline, the press and what a drag
 * from it takes, the clicks that deselect, the keys that act on what is under the pointer, and
 * the commands that are given a place (`xschem object_at`, `net_name_at`, `flylines at`,
 * `select_at` with no distance). */
#define PIN_REACH_MAX 10.0
#define WIRE_REACH_MIN_PART 3.0
static double wire_pick_given = 0.0;
double view_wire_pick_dist(void)
{
  double t = view_pick_dist();
  if(action_follows_crosshair())
    t = MINOR(t, MAJOR(MAJOR(tclgetcadsnap(), PIN_REACH_MAX), t / WIRE_REACH_MIN_PART));
  return t;
}
void set_wire_pick_dist(double d)
{
  wire_pick_given = d > 0.0 ? d : 0.0;
}
/* the distance of a wire, squared */
static double wire_pick_dist2(void)
{
  double d;
  if(wire_pick_given > 0.0) return wire_pick_given * wire_pick_given;
  if(pick_given > 0.0 || !action_follows_crosshair()) return pick_dist2();
  d = view_wire_pick_dist();
  if(d >= view_pick_dist()) return pick_dist2(); /* the screen's distance is the smaller one: as it always was */
  return d * d;
}

/* ISSUE 2420 -- EVERY OBJECT A CLICK AT ONE PLACE CAN SELECT. find_closest_obj() answers the one
 * closest object. While ring_on is set the walks above step over the objects that are in
 * ring_seen already and over locked ones, so asking again and again gives every object they
 * could answer for the place, the closest first, by their own distances. (A locked object that
 * is the closest of its kind makes a plain look answer nothing of that kind; here it only is no
 * candidate itself.) */
static int ring_on = 0;
static int ring_n = 0, ring_size = 0;
static Selected *ring_seen = NULL;

static int ring_skip(int type, int c, int i, const char *prop)
{
  int k;
  for(k = 0; k < ring_n; ++k)
    if(ring_seen[k].type == type && (int)ring_seen[k].n == i && (int)ring_seen[k].col == c) return 1;
  return !strboolcmp(get_tok_value(prop, "lock", 0), "true");
}

/* Is the place (mx,my) ON device i, for a turn in the round? The closest walk asks every device
 * whose box WITH ITS TEXTS holds the place: a long value lying over a neighbour, and a frame
 * about the whole sheet, would come up at places a designer does not take for them. In the
 * round a device is asked by its drawn box without the texts, widened by the distance a click
 * reaches; and a device with no pins (a frame, a title block, a logo) by that box's EDGE alone.
 * `d` is the square of the place's distance from the edge. */
static int ring_device_there(int i, double mx, double my, double d)
{
  const xInstance *p = &xctx->inst[i];
  double q = view_pick_dist();
  if(!POINTINSIDE(mx, my, p->xx1 - q, p->yy1 - q, p->xx2 + q, p->yy2 + q)) return 0;
  if(p->ptr >= 0 && !(p->ptr + xctx->sym)->rects[PINLAYER] && d > q * q) return 0;
  return 1;
}

static void find_closest_wire(double mx, double my, int override_lock)
/* returns the net that is closest to the mouse pointer */
/* if there are nets and distance < CADWIREMINDIST */
{
 double tmp;
 int i, w=-1;
 double threshold;
 double d = distance;
 threshold = wire_pick_dist2(); /* issue 2250: the view's, or the one a command was given; issue 2385: the wire's own where a crosshair stands for the pointer */

 dbg(1, "threshold=%g\n", threshold);
 for(i=0;i<xctx->wires; ++i)
 {
  if(ring_on && ring_skip(WIRE, 0, i, xctx->wire[i].prop_ptr)) continue;
  if( (tmp = dist(xctx->wire[i].x1, xctx->wire[i].y1, xctx->wire[i].x2, xctx->wire[i].y2, mx, my)) < d )
  {
   w = i; d = tmp;
  }
 }
 if( w != -1 && d <= threshold &&
   (override_lock || strboolcmp(get_tok_value(xctx->wire[w].prop_ptr, "lock", 0), "true")) )
 {
  sel.n = w; sel.type = WIRE;
  distance = d;
 }
}

static double find_closest_bezier(double mx, double my, double d, int c, int i, int *l, int *col)
{
  const double bez_steps = 1.0/8.0; /* divide the t = [0,1] interval into 8 steps */
  int b;
  double t, t1, tmp;
  double xp, yp, xp1, yp1;
  double x0, x1, x2, y0, y1, y2;
  double ds = xctx->cadhalfdotsize;
  xPoly *p = &xctx->poly[c][i];
  int points = p->points;
  double *x = p->x;
  double *y = p->y;
  /* The control point test reads the pointer, not the place asked (mx, my): so it always did.
   * When a crosshair stands for the pointer it reads the place asked, which is then the
   * crosshair (issue 2162): the hover outline and a press at the crosshair no longer take a
   * curve because the ARROW is on one of its control points. Without one: as before.
   * Which of the two is asked only when one of them is on a control point: this runs for
   * every curve of the sheet at every pointer motion. */
  int follows = -1;

  for(b = 0; b < points; b++) {
    int at_pointer = POINTINSIDE(xctx->mousex, xctx->mousey, p->x[b] - ds, p->y[b] - ds,
                      p->x[b] + ds, p->y[b] + ds);
    int at_asked = POINTINSIDE(mx, my, p->x[b] - ds, p->y[b] - ds,
                      p->x[b] + ds, p->y[b] + ds);
    if(at_pointer || at_asked) {
      if(follows < 0) follows = action_follows_crosshair();
      if(follows ? at_asked : at_pointer) {
        *l = i; d = ds / 2.0; *col = c;
        return d;
      }
    }
  }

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
    for(t = 0; t < 1.0; t += bez_steps) {
      xp = (1 - t) * (1 - t) * x0 + 2 * (1 - t) * t * x1 + t * t * x2;
      yp = (1 - t) * (1 - t) * y0 + 2 * (1 - t) * t * y1 + t * t * y2;
      t1 = t + bez_steps;
      xp1 = (1 - t1) * (1 - t1) * x0 + 2 * (1 - t1) * t1 * x1 + t1 * t1 * x2;
      yp1 = (1 - t1) * (1 - t1) * y0 + 2 * (1 - t1) * t1 * y1 + t1 * t1 * y2;
      ORDER(xp, yp, xp1, yp1);
      if( (tmp = dist(xp, yp, xp1, yp1, mx, my)) < d )
      {
       *l = i; d = tmp; *col = c;
      }
    }
  }
  dbg(1, "find_closest_bezier(): d=%.16g  n=%d\n", d, i);
  return d;
}

static void find_closest_polygon(double mx, double my, int override_lock)
/* returns the polygon that is closest to the mouse pointer */
/* if there are lines and distance < CADWIREMINDIST */
{
 double tmp;
 int i, c, j, l=-1, col = 0, bezier;
 double x1, y1, x2, y2;
 double threshold;
 double d = distance;
 threshold = pick_dist2(); /* issue 2250: the view's, or the one a command was given */
 for(c=0;c<cadlayers; ++c)
 {
  if(!xctx->enable_layer[c]) continue;
  for(i=0;i<xctx->polygons[c]; ++i)
  {
    xPoly *p = &xctx->poly[c][i];
    if(ring_on && ring_skip(POLYGON, c, i, p->prop_ptr)) continue;
    bezier = !strboolcmp(get_tok_value(p->prop_ptr, "bezier", 0), "true");
    bezier = bezier && (p->points > 2);

    if(bezier) {
      d = find_closest_bezier(mx, my, d, c, i, &l, &col);
    } else {
      for(j=0; j<xctx->poly[c][i].points-1; ++j) {
        x1 = p->x[j];
        y1 = p->y[j];
        x2 = p->x[j+1];
        y2 = p->y[j+1];
        ORDER(x1, y1, x2, y2);
        if( (tmp = dist(x1, y1, x2, y2, mx, my)) < d )
        {
         l = i; d = tmp;col = c;
        }
      }
      dbg(1, "find_closest_polygon(): d=%.16g  n=%d\n", d, i);
    }
  } /* end for i */
 } /* end for c */
 if( d <= threshold && l!=-1 &&
   (override_lock || strboolcmp(get_tok_value(xctx->poly[col][l].prop_ptr, "lock", 0), "true")))
 {
  sel.n = l; sel.type = POLYGON; sel.col = col;
  distance = d;
 }
}


static void find_closest_line(double mx, double my, int override_lock)
/* returns the line that is closest to the mouse pointer */
/* if there are lines and distance < CADWIREMINDIST */
{
 double tmp;
 int i, c, l = -1, col = 0;
 double threshold;
 double d = distance;
 threshold = pick_dist2(); /* issue 2250: the view's, or the one a command was given */
 for(c=0;c<cadlayers; ++c)
 {
  if(!xctx->enable_layer[c]) continue;
  for(i=0;i<xctx->lines[c]; ++i)
  {
   if(ring_on && ring_skip(LINE, c, i, xctx->line[c][i].prop_ptr)) continue;
   if( (tmp = dist(xctx->line[c][i].x1, xctx->line[c][i].y1, xctx->line[c][i].x2, xctx->line[c][i].y2, mx, my))
         < d )
   {
    l = i; d = tmp;col = c;
    dbg(1, "find_closest_line(): d=%.16g  n=%d\n", d, i);
   }
  } /* end for i */
 } /* end for c */
 if( d <= threshold && l!=-1 &&
   (override_lock || strboolcmp(get_tok_value(xctx->line[col][l].prop_ptr, "lock", 0), "true")))
 {
  sel.n = l; sel.type = LINE; sel.col = col;
  distance = d;
 }
}


/* snap wire to closest pin or net endpoint (if it is inside the current screen viewport) */
/* use spatial hash table iterators to avoid O(N) */
int find_closest_net_or_symbol_pin(double mx, double my, double *x, double *y)
{
  double x1, y1, x2, y2;
  Iterator_ctx ctx;
  Instentry *instanceptr;
  Wireentry *wireptr;
  double curr_dist = DBL_MAX;
  double xx, yy, dist, min_dist_x = xctx->mousex_snap, min_dist_y = xctx->mousey_snap;
  int found_net_or_pin = 0;

  x1 = X_TO_XSCHEM(xctx->areax1);
  y1 = Y_TO_XSCHEM(xctx->areay1);
  x2 = X_TO_XSCHEM(xctx->areax2);
  y2 = Y_TO_XSCHEM(xctx->areay2);

  hash_instances();
  hash_wires();

  init_inst_iterator(&ctx, x1, y1, x2, y2);
  while(1) {
    int i, j, rects;
    xInstance * const inst = xctx->inst;
    if( !(instanceptr = inst_iterator_next(&ctx))) break;
    i = instanceptr->n;
    if(!((inst[i].ptr+ xctx->sym)->type)) continue;
    rects = (inst[i].ptr+ xctx->sym)->rects[PINLAYER];
    for(j = 0; j < rects; j++) {
      get_inst_pin_coord(i, j,  &xx, &yy);
      if(!POINTINSIDE(xx, yy, x1, y1, x2, y2)) continue;
      dist = (mx - xx) * (mx - xx) + (my - yy) * (my - yy);
      if(dist < curr_dist) {
        curr_dist = dist;
        min_dist_x = xx;
        min_dist_y = yy;
        found_net_or_pin = 1;
      }
    }
  }

  init_wire_iterator(&ctx, x1, y1, x2, y2);
  while(1) {
    int i;
    xWire * const wire = xctx->wire;
    if( !(wireptr = wire_iterator_next(&ctx))) break;
    i = wireptr->n;
    xx = wire[i].x1;
    yy = wire[i].y1;
    if(!POINTINSIDE(xx, yy, x1, y1, x2, y2)) continue;
    dist = (mx - xx) * (mx - xx) + (my - yy) * (my - yy);
    if(dist < curr_dist) {
      curr_dist = dist;
      min_dist_x = xx;
      min_dist_y = yy;
      found_net_or_pin = 1;
    }
    xx = wire[i].x2;
    yy = wire[i].y2;
    if(!POINTINSIDE(xx, yy, x1, y1, x2, y2)) continue;
    dist = (mx - xx) * (mx - xx) + (my - yy) * (my - yy);
    if(dist < curr_dist) {
      curr_dist = dist;
      min_dist_x = xx;
      min_dist_y = yy;
      found_net_or_pin = 1;
    }
  }

  *x = min_dist_x;
  *y = min_dist_y;
  return found_net_or_pin;
}

#if 0
void xfind_closest_net_or_symbol_pin(double mx, double my, double *x, double *y)
{
  int i, j, no_of_pin_rects;
  double x0, x1, x2, y0, y1, y2, xx, yy, dist, min_dist_x = 0, min_dist_y = 0;
  xRect rect;
  short rot, flip;
  char *type = NULL;
  double curr_dist;

  curr_dist = DBL_MAX;
  for(i = 0;i < xctx->instances; ++i) {
    x0=xctx->inst[i].x0;
    y0=xctx->inst[i].y0;
    rot = xctx->inst[i].rot;
    flip = xctx->inst[i].flip;
    my_strdup(_ALLOC_ID_, &type, (xctx->inst[i].ptr+ xctx->sym)->type);
    if(!type) continue;

    no_of_pin_rects = (xctx->inst[i].ptr+ xctx->sym)->rects[PINLAYER];
    if(IS_LABEL_OR_PIN(type)) no_of_pin_rects=1;
    for(j=0; j<no_of_pin_rects; ++j) {
      rect = ((xctx->inst[i].ptr+ xctx->sym)->rect[PINLAYER])[j];
      ROTATION(rot, flip, 0.0, 0.0, rect.x1, rect.y1, x1, y1);
      ROTATION(rot, flip, 0.0, 0.0, rect.x2, rect.y2, x2, y2);
      x1 += x0;
      y1 += y0;
      x2 += x0;
      y2 += y0;
      xx = (x1+x2)/2;
      yy = (y1+y2)/2;
      dist = (mx - xx) * (mx - xx) + (my - yy) * (my - yy);
      if(dist < curr_dist) {
        curr_dist = dist;
        min_dist_x = xx;
        min_dist_y = yy;
      }
    }
  }
  for(i = 0;i < xctx->wires; ++i) {
    xx = xctx->wire[i].x1;
    yy = xctx->wire[i].y1;
    dist = (mx - xx) * (mx - xx) + (my - yy) * (my - yy);
    if(dist < curr_dist) {
      curr_dist = dist;
      min_dist_x = xx;
      min_dist_y = yy;
    }
    xx = xctx->wire[i].x2;
    yy = xctx->wire[i].y2;
    dist = (mx - xx) * (mx - xx) + (my - yy) * (my - yy);
    if(dist < curr_dist) {
      curr_dist = dist;
      min_dist_x = xx;
      min_dist_y = yy;
    }
  }
  *x = min_dist_x;
  *y = min_dist_y;
  my_free(_ALLOC_ID_, &type);
}
#endif

static void find_closest_arc(double mx, double my, int override_lock)
{
 double dist, angle, angle1, angle2;
 int i, c, r=-1, col;
 int match;
 double threshold;
 double d = distance;
 threshold = pick_dist2(); /* issue 2250: the view's, or the one a command was given */

 for(c=0;c<cadlayers; ++c)
 {
  if(!xctx->enable_layer[c]) continue;
  for(i=0;i<xctx->arcs[c]; ++i)
  {
    if(ring_on && ring_skip(ARC, c, i, xctx->arc[c][i].prop_ptr)) continue;
    dist = sqrt(pow(mx-xctx->arc[c][i].x, 2) + pow(my-xctx->arc[c][i].y, 2)) - xctx->arc[c][i].r;
    dist *= dist; /* square d */
    angle = fmod(atan2(xctx->arc[c][i].y-my, mx-xctx->arc[c][i].x)*180./XSCH_PI, 360.);
    if(angle<0.) angle +=360.;
    if(xctx->arc[c][i].b < 0) {
      angle1 = fmod(xctx->arc[c][i].a + xctx->arc[c][i].b, 360.);
      if(angle1 < 0.) angle1 += 360.;
      angle2 = fmod(xctx->arc[c][i].a, 360.);
      if(angle2 < 0.) angle2 += 360.;
    } else {
      angle1 = fmod(xctx->arc[c][i].a, 360.);
      if(angle1 < 0.) angle1 += 360.;
      angle2 = fmod(xctx->arc[c][i].a + xctx->arc[c][i].b, 360.);
      if(angle2 < 0.) angle2 += 360.;
    }
    match=0;
    if(dist < d) {
      if(fabs(xctx->arc[c][i].b)==360.) match=1;
      if(angle2<angle1) {
        if(angle >= angle1 || angle<= angle2) {
          match=1;
        }
      } else {
        if(angle >= angle1 && angle <= angle2) {
          match =1;
        }
      }
    }
    dbg(1, "find_closest_arc(): dist = %g, angle = %g, angle1=%g, angle2=%g\n", dist, angle, angle1, angle2);
    dbg(1, "find_closest_arc(): center=%g, %g: mouse: %g:%g\n",
                             xctx->arc[c][i].x, xctx->arc[c][i].y, mx, my);
    if(match ) {
      dbg(1, "find_closest_arc(): i = %d\n", i);
      r = i;
      d = dist;
      col = c;
    }
  } /* end for i */
 } /* end for c */
 if(r!=-1 && d <= threshold &&
    strboolcmp(get_tok_value(xctx->arc[col][r].prop_ptr, "lock", 0), "true"))
 {
  sel.n = r; sel.type = ARC; sel.col = col;
  distance = d;
 }
}


static void find_closest_box(double mx ,double my, int override_lock)
{
 double tmp;
 double threshold = pick_given > 0.0 ? pick_given : CADWIREMINDIST * xctx->zoom * tk_scaling; /* issue 2250 */
 int i, c, r=-1, col = 0;
 double d = distance;

 /* correction for very small boxes */
 for(c=0;c<cadlayers; ++c)
 {
  if(!xctx->enable_layer[c]) continue;
  for(i=0;i<xctx->rects[c]; ++i)
  {
   /* Hit test: inside the box grown by the pick threshold. Ordinary rects select on their
    * BORDER ring only (also outside the box SHRUNK by threshold), so a click in open
    * interior misses. Symbol PINS (PINLAYER) are tiny 5x5 filled handles, so select them
    * on the whole BODY -- otherwise, once zoomed in enough that threshold < the pin
    * half-size, the inner box reappears and the pin centre becomes an unselectable dead
    * zone (cadence_pin_name_text.md D-sel). */
   int hit = POINTINSIDE(mx, my, xctx->rect[c][i].x1 - threshold, xctx->rect[c][i].y1 - threshold,
                         xctx->rect[c][i].x2 + threshold, xctx->rect[c][i].y2 + threshold);
   if(c != PINLAYER)
     hit = hit && !POINTINSIDE(mx, my, xctx->rect[c][i].x1 + threshold, xctx->rect[c][i].y1 + threshold,
                         xctx->rect[c][i].x2 - threshold, xctx->rect[c][i].y2 - threshold);
   if(hit && !(ring_on && ring_skip(xRECT, c, i, xctx->rect[c][i].prop_ptr)))
   {
    tmp=dist_from_rect(mx, my, xctx->rect[c][i].x1, xctx->rect[c][i].y1,
                                  xctx->rect[c][i].x2, xctx->rect[c][i].y2);
    /* A symbol PIN is a tiny solid handle whose stub line crosses its centre at distance 0.
     * dist_from_rect measures distance to the nearest EDGE, so a centre click scores the pin
     * FARTHER than the line and the line wins. Treat a click anywhere INSIDE the pin body as
     * distance 0, and let pins win distance TIES (<=) against the equidistant stub line found
     * earlier in the cascade -- so clicking anywhere on the pin body grabs the PIN, needed for
     * verb-noun copy/move and noun-verb pin selection (cadence_pin_name_text.md D-sel). The
     * stub line stays selectable on the portion that lies outside the pin body. */
    if(c == PINLAYER &&
       POINTINSIDE(mx, my, xctx->rect[c][i].x1, xctx->rect[c][i].y1,
                           xctx->rect[c][i].x2, xctx->rect[c][i].y2)) {
      tmp = 0.0;
    }
    if(tmp < d || (c == PINLAYER && tmp <= d))
    {
     r = i; d = tmp;col = c;
    }
   }
  } /* end for i */
 } /* end for c */
 dbg(1, "find_closest_box(): d=%.16g\n", d);
 if( r!=-1 &&  (override_lock || strboolcmp(get_tok_value(xctx->rect[col][r].prop_ptr, "lock", 0), "true"))) {
  sel.n = r; sel.type = xRECT; sel.col = col;
  distance = d;
 }
}

static void find_closest_element(double mx, double my, int override_lock)
{
  double tmp;
  int i, r=-1;
  double d = distance;
  for(i = 0;i < xctx->instances; ++i)
  {
    dbg(2, "find_closest_element(): %s: %g %g %g %g\n",
           xctx->inst[i].instname, xctx->inst[i].x1, xctx->inst[i].y1, xctx->inst[i].x2, xctx->inst[i].y2);
    if( POINTINSIDE(mx, my, xctx->inst[i].x1, xctx->inst[i].y1, xctx->inst[i].x2, xctx->inst[i].y2) )
    {
      if(ring_on && ring_skip(ELEMENT, 0, i, xctx->inst[i].prop_ptr)) continue;
      tmp=dist_from_rect(mx, my, xctx->inst[i].xx1, xctx->inst[i].yy1, xctx->inst[i].xx2, xctx->inst[i].yy2);
      if(ring_on && !ring_device_there(i, mx, my, tmp)) continue;
      if(tmp < d)
      {
        r = i; d = tmp;
      }
      dbg(2, "find_closest_element(): finding closest element, instances=%d, dist=%.16g\n", i, tmp);
    }
  } /* end for i */
  if( r != -1 &&  (override_lock || strboolcmp(get_tok_value(xctx->inst[r].prop_ptr, "lock", 0), "true")) ) {
    distance = d;
    sel.n = r; sel.type = ELEMENT;
  }
}

static void find_closest_text(double mx, double my, int override_lock)
{
 short rot, flip;
 double xx1, xx2, yy1, yy2;
 int i, r=-1, tmp;
 double dtmp;
 #if HAS_CAIRO==1
 int customfont;
 #endif
 char *estr = NULL;
 double d = distance;
  for(i=0;i<xctx->texts; ++i)
  {
   if(ring_on && ring_skip(xTEXT, 0, i, xctx->text[i].prop_ptr)) continue;
   rot = xctx->text[i].rot;
   flip = xctx->text[i].flip;
   #if HAS_CAIRO==1
   customfont = set_text_custom_font(&xctx->text[i]);
   #endif
   estr = my_expand(get_text_floater(i), tclgetintvar("tabstop"));
   text_bbox(estr,
             xctx->text[i].xscale, xctx->text[i].yscale, rot, flip,
              xctx->text[i].hcenter, xctx->text[i].vcenter,
             xctx->text[i].x0, xctx->text[i].y0,
             &xx1, &yy1, &xx2, &yy2, &tmp, &dtmp);
   overbar_grow_text(i, estr, rot, &xx1, &yy1); /* issue 2389: a click on the bar's row too */
   my_free(_ALLOC_ID_, &estr);
   #if HAS_CAIRO==1
   if(customfont) {
     cairo_restore(xctx->cairo_ctx);
   }
   #endif
   if(POINTINSIDE(mx, my, xx1, yy1, xx2, yy2))
   {
    dtmp = dist_from_rect(mx, my, xx1, yy1, xx2, yy2);
    if(dtmp < d) {
      d = dtmp;
      r = i;
      dbg(2, "find_closest_text(): finding closest text, texts=%d, dist=%.16g\n", i, d);
    }
   }
  } /* end for i */

 if( r != -1 &&
   (override_lock || strboolcmp(get_tok_value(xctx->text[r].prop_ptr, "lock", 0), "true")) )
 {
  sel.n = r; sel.type = xTEXT;
  distance = d;
 }
}

Selected find_closest_obj(double mx, double my, int override_lock)
{
 sel.n = 0L; sel.col = 0; sel.type = 0;
 distance = DBL_MAX;
 find_closest_line(mx, my, override_lock);
 find_closest_polygon(mx, my, override_lock);
 /* dbg(1, "1 find_closest_obj(): sel.n=%d, sel.col=%d, sel.type=%d\n", sel.n, sel.col, sel.type); */
 find_closest_box(mx, my, override_lock);
 find_closest_arc(mx, my, override_lock);
 /* dbg(1, "2 find_closest_obj(): sel.n=%d, sel.col=%d, sel.type=%d\n", sel.n, sel.col, sel.type); */
 find_closest_text(mx, my, override_lock);
 find_closest_wire(mx, my, override_lock);
 find_closest_element(mx, my, override_lock);
 return sel;    /*sel.type = 0 if nothing found */
}

/* Instance-only point query (doc/claude/issues/0200-descend-has-no-verb-noun-pick.md):
 * the index of the instance whose bbox contains (mx,my), or -1.
 *
 * Deliberately NOT find_closest_obj() + "is it an ELEMENT?": that cascade returns the
 * closest object of ANY type, so a wire or a text crossing the symbol would win the
 * comparison and the caller would see a miss where the user clearly clicked a device.
 * The verb-noun descend pick wants "which instance did she click", nothing else.
 *
 * Read-only: like find_closest_obj() it writes neither .sel nor sel_array -- picking an
 * instance to descend into is not selecting it. Resets the file-static scratch the same
 * way find_closest_obj() does. */
int find_closest_instance(double mx, double my, int override_lock)
{
 sel.n = 0L; sel.col = 0; sel.type = 0;
 distance = DBL_MAX;
 find_closest_element(mx, my, override_lock);
 if(sel.type == ELEMENT) return sel.n;
 return -1;
}

/* One instance pin inside the pin pick radius of a point: instance index, pin
 * index and the SQUARED distance from the point (the walk never takes a root). */
typedef struct
{
  int n;
  int pin;
  double d;
} Pin_near;

/* 1 when (mx,my) lies inside the drawn rectangle of pin j of instance i, edges
 * included. The rectangle is the symbol's PINLAYER rect carried through the
 * instance's rotation, flip and origin, the way get_inst_pin_coord() carries its
 * centre. A coordinate that is not a number is outside: every comparison with a
 * NaN is false. */
static int point_in_inst_pin_rect(int i, int j, double mx, double my)
{
  const xRect *rct = (xctx->inst[i].ptr + xctx->sym)->rect[PINLAYER] + j;
  const int rot = xctx->inst[i].rot, flip = xctx->inst[i].flip;
  double x1, y1, x2, y2, tmp;

  ROTATION(rot, flip, 0.0, 0.0, rct->x1, rct->y1, x1, y1);
  ROTATION(rot, flip, 0.0, 0.0, rct->x2, rct->y2, x2, y2);
  x1 += xctx->inst[i].x0; y1 += xctx->inst[i].y0;
  x2 += xctx->inst[i].x0; y2 += xctx->inst[i].y0;
  if(x1 > x2) { tmp = x1; x1 = x2; x2 = tmp; }
  if(y1 > y2) { tmp = y1; y1 = y2; y2 = tmp; }
  return mx >= x1 && mx <= x2 && my >= y1 && my <= y2;
}

/* THE ONE PIN HIT RULE, shared by find_closest_pin() and find_pins_at() so the two
 * cannot disagree about which pins a point reaches: walk every instance pin within
 * the pick radius of (mx,my). The radius equals the ordinary wire/box pick distance
 * (CADWIREMINDIST), scaled by zoom so it stays a fixed on-screen tolerance, and it
 * is inclusive.
 *
 * The radius is never more than one snap step of the sheet (issue 2305): the larger
 * of PIN_REACH_MAX units (the step of the default snap) and the snap step of the
 * window asked. That step is the Tcl variable `cadsnap`, which every tab and window
 * keeps for itself and which is the asked window's own while that window is the
 * current one; it is read through tclgetcadsnap(). A distance on the screen does not
 * shrink when the drawing does: seen from far away it reached from a small device's
 * pin to the device's middle, so a click on the middle took a pin. Where the
 * screen's distance is the smaller of the two it is the rule, as before.
 * Why the snap step is in the bound: a crosshair that stands for the pointer acts at
 * snap points only, and under a snap coarser than PIN_REACH_MAX a pin that is off
 * that snap's grid can lie further than PIN_REACH_MAX from every snap point, while
 * no place of the sheet lies as far as one snap step from the nearest snap point. A
 * snap finer than PIN_REACH_MAX does not shrink the reach, and a snap that is not a
 * number above PIN_REACH_MAX counts as PIN_REACH_MAX. Every caller gets the same
 * reach, so the hover outline, the press, the deselect click, the same-net pick and
 * `xschem pin_at` cannot disagree.
 *
 * A point inside a pin's own drawn rectangle reaches that pin as well, whatever
 * the zoom (issue 1724). The radius is a distance on the screen, so zoomed far
 * in it is smaller than the pin's square, and a click on the square's corner
 * then missed the pin it was plainly on. The distance recorded for such a pin is
 * still the one to its centre, so the nearest-first order is unchanged.
 *
 * *best gets the nearest pin (n = -1 when no pin is in range); on an exact tie the
 * lowest instance index, then the lowest pin index, because the walk is in that
 * order and only a strictly smaller distance replaces the holder.
 * With `all` non-NULL every pin in range is also appended to *all, in walk order
 * (instance, then pin), and *nall counts them; the array is my_realloc'd as it
 * grows and the caller frees it. `all` NULL allocates nothing, which is what the
 * click gestures calling find_closest_pin() need.
 * Returns the number of pins in range. */
static int pins_in_pick_radius(double mx, double my, Pin_near *best, Pin_near **all, int *nall)
{
  double t, threshold, d, xx, yy;
  int i, j, rects, count = 0, size = 0;

  best->n = -1; best->pin = -1; best->d = DBL_MAX;
  if(all) { *all = NULL; *nall = 0; }
  /* pins live on PINLAYER: if that layer is disabled the pins are not drawn, so
   * (like find_closest_box/find_closest_arc) do not hit-test invisible pins */
  if(!xctx->enable_layer[PINLAYER]) return 0;
  t = CADWIREMINDIST * xctx->zoom * tk_scaling;  /* linear tolerance (user units) */
  t = MINOR(t, MAJOR(tclgetcadsnap(), PIN_REACH_MAX)); /* never further than one snap step (issue 2305) */
  threshold = t * t;                             /* squared, to compare with d     */
  for(i = 0; i < xctx->instances; ++i) {
    if(xctx->inst[i].ptr < 0) continue;
    /* honour the instance lock (as find_closest_element does): a lock=true device
     * must not be grabbed for pin selection / wire-start either */
    if(!strboolcmp(get_tok_value(xctx->inst[i].prop_ptr, "lock", 0), "true")) continue;
    /* cheap reject: pin lies within the instance bbox; widen it by the tolerance
     * so a pin sitting on the bbox edge is not missed */
    if(!POINTINSIDE(mx, my, xctx->inst[i].x1 - t, xctx->inst[i].y1 - t,
                            xctx->inst[i].x2 + t, xctx->inst[i].y2 + t)) continue;
    rects = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    for(j = 0; j < rects; ++j) {
      get_inst_pin_coord(i, j, &xx, &yy);
      d = (mx - xx) * (mx - xx) + (my - yy) * (my - yy);
      /* IN RANGE is "d could become the best AND (d <= threshold OR the point is
       * inside the pin's own rectangle)", spelled so a distance that is not a
       * number is OUT: every comparison with a NaN is false, so the plain
       * `d > threshold` let a pin at a NaN coordinate through, counted but never
       * the holder, and find_closest_pin() answered instance -1. The first test
       * also keeps a pin out when both d and the threshold overflowed. */
      if(!(d < DBL_MAX)) continue;
      if(!(d <= threshold) && !point_in_inst_pin_rect(i, j, mx, my)) continue;
      if(d < best->d) { best->d = d; best->n = i; best->pin = j; }
      if(all) {
        if(count >= size) {
          size = size ? 2 * size : 8;
          my_realloc(_ALLOC_ID_, all, (size_t)size * sizeof(Pin_near));
        }
        (*all)[count].n = i; (*all)[count].pin = j; (*all)[count].d = d;
      }
      ++count;
    }
  }
  if(all) *nall = count;
  return count;
}

/* Pin selection (doc/claude/specs/pin_selection.md): find the instance pin whose
 * point is within a tight pick radius of (mx,my). On hit, fill *r with
 * type=INST_PIN, n=instance index, col=pin index and return 1; else return 0.
 *
 * Deliberately NOT part of the find_closest_obj() cascade: its callers are the
 * en_pin_select-gated click gestures and the hover outline, which asks what a plain
 * press would take (hover_press_pin(), under the same gate; both in callback.c), the
 * same-net pick (select.c) and the read-only `xschem pin_at` probe, so the other
 * find_closest_obj callers (move-start, net-highlight) are unaffected. Because a pin
 * is a point, the cursor must sit essentially on the pin for it to win; the radius
 * and the tie-break are pins_in_pick_radius()'s. */
int find_closest_pin(double mx, double my, Selected *r)
{
  Pin_near best;

  if(!pins_in_pick_radius(mx, my, &best, NULL, NULL)) return 0;
  r->type = INST_PIN; r->n = best.n; r->col = (unsigned int)best.pin;
  return 1;
}

/* THE BODY OF A SMALL DEVICE GOES BEFORE ITS PIN (issue 2396).
 * A pin answers a place up to one snap step from itself (pins_in_pick_radius()). A device
 * whose whole drawn body lies within that step of its own pins has then no place of the
 * body that takes the device: a bus tap is one line between its two pins, and a click on
 * the line took the pin at the nearer end in every view, so a hand could not select the
 * tap by its body. At the stock snap step the kinds of the tree's libraries that are so
 * are the bus tap, the no-connect mark and the simulator's probe (one pin and a short stub).
 * The body is measured AS DRAWN and against the reach IN FORCE, so two more are small:
 *   - a sheet pin drawn at half its stock size (pin_scale, issue 2284; the smallest size
 *     there is): a click on its body takes its symbol and a press and a drag there moves it,
 *     as on the body of the stock-size pin; its point, its lead beside the point and the
 *     wire's side of the point take the pin and begin a wire, as before;
 *   - the reach grows with the snap step (pins_in_pick_radius(), issue 2305): at snap 20 a
 *     ground, and any body that lies within 20 of its own pins.
 *
 * 1 when pin j of instance i gives way to the instance itself for a pointer at (rx,ry),
 * the RAW pointer in the sheet's units (not the snap point a crosshair acts at: on such a
 * device the snap points are the pins, and only the pointer says which part is meant):
 *   - the pointer is on the instance's box, the one find_closest_element() measures,
 *     and outside the pin's own drawn square (which takes the pin at any zoom, issue 1724);
 *   - the instance has a drawn body: lines, polygons, arcs and boxes of its symbol; the
 *     pins' squares and the texts are not the body. A net label has none, and nothing
 *     changes for it;
 *   - the pointer is strictly nearer to the middle of the body's rectangle than to the
 *     pin's point. Nearer the pin, and on the wire beside it, the pin is taken as before;
 *   - no place of the body's rectangle lies further than the reach's bound from the
 *     nearest pin of the instance: PIN_REACH_MAX or the snap step, the bound of
 *     pins_in_pick_radius(), its edge counted as there. Asked on a lattice laid over the
 *     rectangle (SMALL_BODY_CELLS cells a side, the corners and the middle among its
 *     points). A device with one place of its body out of every pin's reach is taken by a
 *     click there already, and no click on it is changed.
 * Read-only. Asked through pin_gives_way_to() by the pointer's own doors, where a pin would
 * be taken before the object: the plain press, Shift and a press (handle_button_press()),
 * the click that takes an object off the selection (unselect_at_mouse_pos(),
 * deselect_mode_click()) and the dashed outline (hover_press_pin()), all in callback.c. A place given by a command (`xschem pin_at`,
 * `xschem select_same_net`) has no pointer and is answered as before. */
#define SMALL_BODY_CELLS 16
static int pin_yields_to_body(int i, int j, double rx, double ry)
{
  const xInstance *inst;
  const xSymbol *sym;
  double bx1 = 0.0, by1 = 0.0, bx2 = 0.0, by2 = 0.0, x1, y1, x2, y2, tmp;
  double px, py, mx, my, reach, ps, qx, qy, d;
  int c, k, p, have = 0, rects, a, b, in, rot, flip;

  if(i < 0 || i >= xctx->instances || xctx->inst[i].ptr < 0) return 0;
  inst = &xctx->inst[i];
  sym = inst->ptr + xctx->sym;
  rot = inst->rot; flip = inst->flip;
  rects = sym->rects[PINLAYER];
  if(j < 0 || j >= rects) return 0;
  if(!(rx >= inst->xx1 && rx <= inst->xx2 && ry >= inst->yy1 && ry <= inst->yy2)) return 0;
  if(point_in_inst_pin_rect(i, j, rx, ry)) return 0;
  /* the body's rectangle, in the symbol's own units */
#define BODY_PT(x, y) { \
    if(!have) { bx1 = bx2 = (x); by1 = by2 = (y); have = 1; } \
    else { \
      if((x) < bx1) bx1 = (x); \
      if((x) > bx2) bx2 = (x); \
      if((y) < by1) by1 = (y); \
      if((y) > by2) by2 = (y); \
    } \
  }
  for(c = 0; c < cadlayers; ++c) {
    for(k = 0; k < sym->lines[c]; ++k) {
      BODY_PT(sym->line[c][k].x1, sym->line[c][k].y1);
      BODY_PT(sym->line[c][k].x2, sym->line[c][k].y2);
    }
    if(c != PINLAYER) for(k = 0; k < sym->rects[c]; ++k) {
      BODY_PT(sym->rect[c][k].x1, sym->rect[c][k].y1);
      BODY_PT(sym->rect[c][k].x2, sym->rect[c][k].y2);
    }
    for(k = 0; k < sym->polygons[c]; ++k)
      for(p = 0; p < sym->poly[c][k].points; ++p) BODY_PT(sym->poly[c][k].x[p], sym->poly[c][k].y[p]);
    for(k = 0; k < sym->arcs[c]; ++k) {
      BODY_PT(sym->arc[c][k].x - sym->arc[c][k].r, sym->arc[c][k].y - sym->arc[c][k].r);
      BODY_PT(sym->arc[c][k].x + sym->arc[c][k].r, sym->arc[c][k].y + sym->arc[c][k].r);
    }
  }
#undef BODY_PT
  if(!have) return 0;
  /* on the sheet: turned, flipped and sized as the instance is drawn (issue 2284) */
  ps = inst_pin_scale(i);
  ROTATION_PS(ps, rot, flip, bx1, by1, x1, y1);
  ROTATION_PS(ps, rot, flip, bx2, by2, x2, y2);
  x1 += inst->x0; y1 += inst->y0;
  x2 += inst->x0; y2 += inst->y0;
  if(x1 > x2) { tmp = x1; x1 = x2; x2 = tmp; }
  if(y1 > y2) { tmp = y1; y1 = y2; y2 = tmp; }
  mx = (x1 + x2) / 2.0; my = (y1 + y2) / 2.0;
  get_inst_pin_coord(i, j, &px, &py);
  /* spelled so that a distance that is not a number says no */
  if(!((rx - mx) * (rx - mx) + (ry - my) * (ry - my) < (rx - px) * (rx - px) + (ry - py) * (ry - py))) return 0;
  reach = MAJOR(tclgetcadsnap(), PIN_REACH_MAX);
  for(a = 0; a <= SMALL_BODY_CELLS; ++a) {
    qx = x1 + (x2 - x1) * a / (double)SMALL_BODY_CELLS;
    for(b = 0; b <= SMALL_BODY_CELLS; ++b) {
      qy = y1 + (y2 - y1) * b / (double)SMALL_BODY_CELLS;
      in = 0;
      for(p = 0; p < rects && !in; ++p) {
        get_inst_pin_coord(i, p, &px, &py);
        d = (qx - px) * (qx - px) + (qy - py) * (qy - py);
        if(d <= reach * reach) in = 1;
      }
      if(!in) return 0;
    }
  }
  return 1;
}

/* THE DEVICE A FOUND PIN GIVES WAY TO for a pointer at (rx,ry), or -1 where the pin is taken
 * (issue 2396). The pin's own device first: pin_yields_to_body(). Then a small device with a
 * pin on the very point of the found pin: a probe that stands on another device's pin, a tap
 * whose pin is on a device's pin. Where pins share a point find_closest_pin() names the pin of
 * the lowest instance, so the small device's own pin is not the one found there, and its body
 * took that other pin. Only where the pointer is NOT on the found pin's device (its drawn
 * box, texts not counted): a press on that device is as it was. A locked instance is not
 * looked at, as in pins_in_pick_radius(). Read-only. */
int pin_gives_way_to(int i, int j, double rx, double ry)
{
  double px, py, x, y;
  int k, p, rects;

  if(i < 0 || i >= xctx->instances || xctx->inst[i].ptr < 0) return -1;
  if(j < 0 || j >= (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER]) return -1;
  if(pin_yields_to_body(i, j, rx, ry)) return i;
  if(rx >= xctx->inst[i].xx1 && rx <= xctx->inst[i].xx2 &&
     ry >= xctx->inst[i].yy1 && ry <= xctx->inst[i].yy2) return -1;
  get_inst_pin_coord(i, j, &px, &py);
  for(k = 0; k < xctx->instances; ++k) {
    if(k == i || xctx->inst[k].ptr < 0) continue;
    if(!(rx >= xctx->inst[k].xx1 && rx <= xctx->inst[k].xx2 &&
         ry >= xctx->inst[k].yy1 && ry <= xctx->inst[k].yy2)) continue;
    if(!strboolcmp(get_tok_value(xctx->inst[k].prop_ptr, "lock", 0), "true")) continue;
    rects = (xctx->inst[k].ptr + xctx->sym)->rects[PINLAYER];
    for(p = 0; p < rects; ++p) {
      get_inst_pin_coord(k, p, &x, &y);
      if(x == px && y == py && pin_yields_to_body(k, p, rx, ry)) return k;
    }
  }
  return -1;
}

/* qsort order for find_pins_at(): nearest first; at equal distance the lowest
 * instance index, then the lowest pin index -- find_closest_pin()'s own tie-break,
 * spelled out because qsort() is not stable. */
static int pin_near_cmp(const void *a, const void *b)
{
  const Pin_near *pa = (const Pin_near *)a;
  const Pin_near *pb = (const Pin_near *)b;

  if(pa->d < pb->d) return -1;
  if(pa->d > pb->d) return 1;
  if(pa->n != pb->n) return pa->n < pb->n ? -1 : 1;
  if(pa->pin != pb->pin) return pa->pin < pb->pin ? -1 : 1;
  return 0;
}

/* EVERY instance pin find_closest_pin() could have answered for (mx,my) -- the same
 * radius, lock and PINLAYER rule, because it is the same walk -- nearest first, so
 * element 0 is find_closest_pin()'s answer. For a caller that must choose among
 * pins sharing a point (a device pin abutting a label's), which the single nearest
 * pin cannot express. Read-only: it writes neither .sel nor sel_array.
 *
 * Returns the number of pins and sets *hits to a my_malloc'd array of that many
 * Selected (type=INST_PIN, n=instance, col=pin) which the caller my_free's; with
 * no pin in range it returns 0 and *hits is NULL. */
int find_pins_at(double mx, double my, Selected **hits)
{
  Pin_near best, *all = NULL;
  int i, n = 0;

  *hits = NULL;
  pins_in_pick_radius(mx, my, &best, &all, &n);
  if(n > 0) {
    qsort(all, (size_t)n, sizeof(Pin_near), pin_near_cmp);
    *hits = my_malloc(_ALLOC_ID_, (size_t)n * sizeof(Selected));
    for(i = 0; i < n; ++i) {
      (*hits)[i].type = INST_PIN;
      (*hits)[i].n = all[i].n;
      (*hits)[i].col = (unsigned int)all[i].pin;
    }
  }
  my_free(_ALLOC_ID_, &all);
  return n;
}

/* one more entry of a ring, unless it is there */
static void ring_add(Selected **ring, int *n, int *size, int type, int i, int c)
{
  int k;
  for(k = 0; k < *n; ++k)
    if((*ring)[k].type == type && (int)(*ring)[k].n == i && (int)(*ring)[k].col == c) return;
  if(*n >= *size) {
    *size = *size ? 2 * *size : 8;
    my_realloc(_ALLOC_ID_, ring, (size_t)*size * sizeof(Selected));
  }
  (*ring)[*n].type = (unsigned short)type;
  (*ring)[*n].n = i;
  (*ring)[*n].col = (unsigned int)c;
  ++*n;
}

/* THE ROUND OF THE CLICKS AT ONE PLACE (issue 2420, doc/claude/specs/click_cycles_objects.md):
 * the nearest pin, that pin's device (with no pin: the nearest device), the nearest wire, then
 * everything else within a click's reach of (mx,my): the other pins, each with its device, and
 * the other objects, the nearest first. `pins`: 0 where a click selects no pin. Each object
 * once; no locked one. At most RING_MAX objects are looked for (every one is a walk over the
 * sheet). Read-only. Returns the count, with a my_malloc'd array in *ring (NULL at 0). */
#define RING_MAX 100
int find_click_ring(double mx, double my, int pins, Selected **ring)
{
  Selected *pin = NULL;
  int i, npin = 0, n = 0, size = 0;

  *ring = NULL;
  ring_n = 0;
  ring_on = 1;
  while(ring_n < RING_MAX) {
    Selected s = find_closest_obj(mx, my, 0);
    if(!s.type) break;
    /* the closest walk leaves the layer of a shape it passed in a wire, a text, an instance */
    if(s.type == WIRE || s.type == xTEXT || s.type == ELEMENT) s.col = 0;
    if(ring_n >= ring_size) {
      ring_size = ring_size ? 2 * ring_size : 8;
      my_realloc(_ALLOC_ID_, &ring_seen, (size_t)ring_size * sizeof(Selected));
    }
    ring_seen[ring_n++] = s;
  }
  ring_on = 0;
  if(pins) npin = find_pins_at(mx, my, &pin);

  if(npin) {
    ring_add(ring, &n, &size, INST_PIN, pin[0].n, pin[0].col);
    ring_add(ring, &n, &size, ELEMENT, pin[0].n, 0);
  } else {
    for(i = 0; i < ring_n; ++i) if(ring_seen[i].type == ELEMENT) {
      ring_add(ring, &n, &size, ELEMENT, ring_seen[i].n, 0);
      break;
    }
  }
  for(i = 0; i < ring_n; ++i) if(ring_seen[i].type == WIRE) {
    ring_add(ring, &n, &size, WIRE, ring_seen[i].n, 0);
    break;
  }
  for(i = 1; i < npin; ++i) {
    ring_add(ring, &n, &size, INST_PIN, pin[i].n, pin[i].col);
    ring_add(ring, &n, &size, ELEMENT, pin[i].n, 0);
  }
  for(i = 0; i < ring_n; ++i)
    ring_add(ring, &n, &size, ring_seen[i].type, ring_seen[i].n, ring_seen[i].col);
  my_free(_ALLOC_ID_, &pin);
  my_free(_ALLOC_ID_, &ring_seen);
  ring_n = ring_size = 0;
  return n;
}
