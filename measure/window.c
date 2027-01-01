// How fast does a window of Kontracut's engine get its pictures on this computer, and where does the time of one
// picture go? It opens one window, shows a page that moves, counts, says one line, and closes. Nothing is read from
// the computer but the processor time of its own programs, and nothing is sent anywhere.
//
//   window <address of page.html> <width> <height> <seconds of each part>
//
// Environment: FEATURES="Name=off,Other=on" (switches of the engine), OPAQUE=1 (a window without transparency),
// ROWS=<file> (every picture with its times, in ms).
#define _GNU_SOURCE
#include <dirent.h>
#include <dlfcn.h>
#include <gdk/gdkwayland.h>
#include <gtk/gtk.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <wayland-client.h>
#include <webkit2/webkit2.h>

static double now(void) { return g_get_monotonic_time() / 1000.0; }

// One picture of the window. `came`: the page's process handed it over. `done`: the card had finished it.
// `free`: the desktop had shown the one before. `begin`, `from`, `to`, `end`: GTK paints the window.
typedef struct { double came, done, free, begin, from, to, end; } Row;
enum { MOST = 40000 };
static Row rows[MOST], at;
static int count, painted;
static GtkWidget *web;

#define REAL(name) static __typeof__(&name) real; if (!real) real = (__typeof__(&name))dlsym(RTLD_NEXT, #name)

gpointer g_source_add_unix_fd(GSource *source, gint fd, GIOCondition events) {
  REAL(g_source_add_unix_fd);
  const char *name = g_source_get_name(source);
  if (name && strstr(name, "Fence monitor") && !at.came) at.came = now();
  return real(source, fd, events);
}

static void arrived(GtkWidget *w) {
  if (w != web) return;
  if (!at.done) at.done = now();
  if (!at.came) at.came = at.done;
}
void gtk_widget_queue_draw(GtkWidget *w) { REAL(gtk_widget_queue_draw); arrived(w); real(w); }
// Without the card the page's pictures come in pieces.
void gtk_widget_queue_draw_region(GtkWidget *w, const cairo_region_t *r) { REAL(gtk_widget_queue_draw_region); arrived(w); real(w, r); }
void gtk_widget_queue_draw_area(GtkWidget *w, gint x, gint y, gint wide, gint tall) { REAL(gtk_widget_queue_draw_area); arrived(w); real(w, x, y, wide, tall); }

typedef void (*Done)(void *, struct wl_callback *, uint32_t);
typedef struct { void (**theirs)(void); void *data; } Heard;
static void heard(void *data, struct wl_callback *c, uint32_t t) {
  Heard *h = data; at.free = now();
  Done theirs = (Done)h->theirs[0]; void *d = h->data; g_free(h);
  theirs(d, c, t);
}
static const struct wl_callback_listener HEARD = { heard };
int wl_proxy_add_listener(struct wl_proxy *proxy, void (**theirs)(void), void *data) {
  REAL(wl_proxy_add_listener);
  Dl_info from;
  if (!strcmp(wl_proxy_get_class(proxy), "wl_callback") && dladdr(__builtin_return_address(0), &from) && from.dli_fname && strstr(from.dli_fname, "libgdk")) {
    Heard *h = g_new(Heard, 1); h->theirs = theirs; h->data = data;
    return real(proxy, (void (**)(void))&HEARD, h);
  }
  return real(proxy, theirs, data);
}

static void before(GdkFrameClock *c, gpointer u) { at.begin = now(); painted = 0; }
static gboolean draw_from(GtkWidget *w, cairo_t *cr, gpointer u) { at.from = now(); return FALSE; }
static gboolean draw_to(GtkWidget *w, cairo_t *cr, gpointer u) { at.to = now(); painted = 1; return FALSE; }
static void after(GdkFrameClock *c, gpointer u) {
  if (!painted) return;
  at.end = now();
  if (at.done && count < MOST) rows[count++] = at;
  memset(&at, 0, sizeof at);
}

// The processor time of our threads and of the page's process, by the thread's name.
typedef struct { char name[40]; double ticks; } Work;
typedef struct { Work w[200]; int n; double at; } Works;
static void add(Works *s, const char *kind, const char *name, double ticks) {
  char full[40]; snprintf(full, sizeof full, "%s:%.30s", kind, name);
  if (strstr(full, "adedCompositor")) strcpy(strchr(full, ':') + 1, "compositor");
  for (char *p = full + strlen(full) - 1; p > full && (*p == ' ' || (*p >= '0' && *p <= '9') || *p == '#' || *p == '-'); p--) *p = 0;
  for (int i = 0; i < s->n; i++) if (!strcmp(s->w[i].name, full)) { s->w[i].ticks += ticks; return; }
  if (s->n < 200) { strcpy(s->w[s->n].name, full); s->w[s->n++].ticks = ticks; }
}
static int stat_of(const char *path, char *name, double *ticks, int *parent) {
  char text[1024]; FILE *f = fopen(path, "r"); if (!f) return 0;
  size_t n = fread(text, 1, sizeof text - 1, f); fclose(f); text[n] = 0;
  char *a = strchr(text, '('), *b = strrchr(text, ')'); if (!a || !b) return 0;
  *b = 0; snprintf(name, 64, "%s", a + 1);
  unsigned long u = 0, s = 0; char state; int p = 0;
  sscanf(b + 2, "%c %d %*d %*d %*d %*d %*u %*u %*u %*u %*u %lu %lu", &state, &p, &u, &s);
  *ticks = (double)(u + s); *parent = p; return 1;
}
static void tasks(Works *s, int pid, const char *kind) {
  char path[300], name[64]; double t; int p; snprintf(path, sizeof path, "/proc/%d/task", pid);
  DIR *d = opendir(path); if (!d) return;
  for (struct dirent *e; (e = readdir(d));) {
    if (e->d_name[0] == '.') continue;
    snprintf(path, sizeof path, "/proc/%d/task/%.20s/stat", pid, e->d_name);
    if (stat_of(path, name, &t, &p)) add(s, kind, atoi(e->d_name) == pid ? "main" : name, t);
  }
  closedir(d);
}
static Works works(void) {
  Works s = { .n = 0, .at = now() }; tasks(&s, getpid(), "window");
  DIR *d = opendir("/proc"); char path[300], name[64]; double t; int p;
  for (struct dirent *e; d && (e = readdir(d));) {
    int pid = atoi(e->d_name); if (!pid) continue;
    snprintf(path, sizeof path, "/proc/%d/stat", pid);
    if (stat_of(path, name, &t, &p) && p == getpid() && strstr(name, "WebKitWeb")) tasks(&s, pid, "page");
  }
  if (d) closedir(d);
  return s;
}

static int cmp(const void *a, const void *b) { double x = *(double *)a, y = *(double *)b; return x < y ? -1 : x > y; }
static double middle(double *v, int n) { if (!n) return 0; qsort(v, n, sizeof *v, cmp); return v[n / 2]; }

static void tell(const char *part, double from, double to, Works *a, Works *b) {
  static double gap[MOST], page[MOST], card[MOST], desk[MOST], rest[MOST], begin[MOST], draw[MOST], give[MOST]; int n = 0, k = 0;
  double first = 0, last = 0;
  for (int i = 1; i < count; i++) {
    Row *r = &rows[i], *p = &rows[i - 1];
    if (p->end < from || r->end > to) continue;
    if (!first) first = p->to;
    last = r->to; gap[n] = r->to - p->to; page[n] = r->came - p->to; card[n] = r->done - r->came;
    if (r->free) desk[k++] = r->free - p->end;
    double ready = r->free > r->done ? r->free : r->done;
    rest[n] = r->begin - ready; begin[n] = r->from - r->begin; draw[n] = r->to - r->from; give[n] = r->end - r->to; n++;
  }
  if (n < 2) { printf(" | %s: %d pictures", part, n); return; }
  double rate = n * 1000.0 / (last - first);
  double most = 0; for (int i = 0; i < n; i++) if (gap[i] > most) most = gap[i];
  printf(" | %s %.0f/s (%.0f) page %.1f card %.1f", part, rate, most, middle(page, n), middle(card, n));
  if (k) printf(" desktop %.1f", middle(desk, k));
  double idle = middle(rest, n); if (idle >= 0.5) printf(" wait %.1f", idle);
  printf(" window %.1f+%.1f+%.1f", middle(begin, n), middle(draw, n), middle(give, n));
  Work top[5]; memset(top, 0, sizeof top); double all = 0, hz = sysconf(_SC_CLK_TCK), secs = (b->at - a->at) / 1000;
  for (int i = 0; i < b->n; i++) {
    double t = b->w[i].ticks; for (int j = 0; j < a->n; j++) if (!strcmp(a->w[j].name, b->w[i].name)) t -= a->w[j].ticks;
    t = t / hz / secs * 100; all += t;
    Work w = b->w[i]; w.ticks = t;
    for (int j = 0; j < 4; j++) if (w.ticks > top[j].ticks) { Work x = top[j]; top[j] = w; w = x; }
  }
  printf(" cpu %.0f", all); for (int j = 0; j < 4 && top[j].ticks >= 2; j++) printf("%s%s %.0f", j ? ", " : " (", top[j].name, top[j].ticks);
  if (top[0].ticks >= 2) printf(")");
}

static double secs, fade_from, fade_to; static Works wa, wb;
static void run(const char *js) { webkit_web_view_evaluate_javascript(WEBKIT_WEB_VIEW(web), js, -1, NULL, NULL, NULL, NULL, NULL); }
static gboolean paint_over(gpointer u) {
  double to = now(); Works wc = works();
  tell("moves", fade_from, fade_to, &wa, &wb); tell("paints", fade_to + 250, to, &wb, &wc); printf("\n"); fflush(stdout);
  if (getenv("ROWS")) {
    FILE *f = fopen(getenv("ROWS"), "w");
    for (int i = 0; f && i < count; i++) fprintf(f, "%.2f %.2f %.2f %.2f %.2f %.2f %.2f\n", rows[i].came, rows[i].done, rows[i].free, rows[i].begin, rows[i].from, rows[i].to, rows[i].end);
    if (f) fclose(f);
  }
  gtk_main_quit(); return FALSE;
}
static gboolean fade_over(gpointer u) { fade_to = now(); wb = works(); run("go('paints')"); g_timeout_add((guint)(secs * 1000) + 250, paint_over, NULL); return FALSE; }
static gboolean fade_begins(gpointer u) { fade_from = now(); wa = works(); g_timeout_add((guint)(secs * 1000), fade_over, NULL); return FALSE; }
static void said(WebKitWebView *v, GParamSpec *p, gpointer u) {
  const char *t = webkit_web_view_get_title(v);
  if (t && !strcmp(t, "ready")) { run("go('moves')"); g_timeout_add(500, fade_begins, NULL); }
}
static gboolean died(WebKitWebView *v, WebKitWebProcessTerminationReason r, gpointer u) { printf(" | the page's process ended (%d)\n", (int)r); fflush(stdout); exit(3); return TRUE; }

static void features(WebKitSettings *s) {
  const char *want = getenv("FEATURES"); if (!want) return;
  WebKitFeatureList *l = webkit_settings_get_all_features(); char **one = g_strsplit(want, ",", -1);
  for (char **p = one; *p; p++) {
    char *is = strchr(*p, '='); if (!is) continue;
    *is = 0;
    for (gsize i = 0; i < webkit_feature_list_get_length(l); i++) {
      WebKitFeature *f = webkit_feature_list_get(l, i);
      if (!strcmp(webkit_feature_get_identifier(f), *p)) webkit_settings_set_feature_enabled(s, f, !strcmp(is + 1, "on"));
    }
  }
  g_strfreev(one); webkit_feature_list_unref(l);
}

int main(int c, char **v) {
  gtk_init(&c, &v);
  if (c < 5) return 2;
  secs = atof(v[4]); int w = atoi(v[2]), h = atoi(v[3]), opaque = getenv("OPAQUE") != NULL;
  GtkWidget *window = gtk_window_new(GTK_WINDOW_TOPLEVEL);
  gtk_window_set_title(GTK_WINDOW(window), "Kontracut"); gtk_window_set_decorated(GTK_WINDOW(window), FALSE);
  if (!opaque) { GdkVisual *deep = gdk_screen_get_rgba_visual(gtk_widget_get_screen(window)); if (deep) gtk_widget_set_visual(window, deep); }
  // As Kontracut's window: whatever GTK lays behind the page is clear.
  GtkCssProvider *css = gtk_css_provider_new(); gtk_css_provider_load_from_data(css, opaque ? "window { background: #181818 }" : "window { background: transparent }", -1, NULL);
  gtk_style_context_add_provider(gtk_widget_get_style_context(window), GTK_STYLE_PROVIDER(css), GTK_STYLE_PROVIDER_PRIORITY_APPLICATION);
  web = webkit_web_view_new();
  WebKitSettings *s = webkit_web_view_get_settings(WEBKIT_WEB_VIEW(web));
  webkit_settings_set_hardware_acceleration_policy(s, WEBKIT_HARDWARE_ACCELERATION_POLICY_ALWAYS);
  webkit_settings_set_enable_write_console_messages_to_stdout(s, FALSE); features(s);
  GdkRGBA clear = { 0.094, 0.094, 0.094, opaque ? 1 : 0 }; webkit_web_view_set_background_color(WEBKIT_WEB_VIEW(web), &clear);
  // A window that cannot change its size floats on every desktop, also where windows are laid as tiles.
  gtk_widget_set_size_request(web, w, h); gtk_window_set_resizable(GTK_WINDOW(window), FALSE);
  gtk_container_add(GTK_CONTAINER(window), web);
  g_signal_connect(web, "draw", G_CALLBACK(draw_from), NULL); g_signal_connect_after(web, "draw", G_CALLBACK(draw_to), NULL);
  g_signal_connect(web, "notify::title", G_CALLBACK(said), NULL); g_signal_connect(web, "web-process-terminated", G_CALLBACK(died), NULL);
  g_signal_connect(window, "destroy", G_CALLBACK(exit), NULL);
  gtk_widget_show_all(window);
  GdkFrameClock *clock = gtk_widget_get_frame_clock(window);
  g_signal_connect(clock, "before-paint", G_CALLBACK(before), NULL); g_signal_connect(clock, "after-paint", G_CALLBACK(after), NULL);
  webkit_web_view_load_uri(WEBKIT_WEB_VIEW(web), v[1]);
  gtk_main();
  return 0;
}
