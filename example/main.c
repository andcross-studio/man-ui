// Opens a window on the postcards, with Blood's own renderer (pkg/ui in a checkout of Blood).
//   postcards                    drag or wheel to scroll, draw a row to the left to remove it, up and down arrows to go from stop to stop
//   postcards --picture out.png  no window: plays a short script and draws where it ends, and says the stops in view
// FONTS names a folder with Inter-Regular.ttf and Inter-SemiBold.ttf (or any two faces under those names).
#define _GNU_SOURCE  // the clock, on Linux
#include "postcards.h"
#include "ui_host_abi.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

static int offscreen;
void cards_present(uint64_t h, const void *boxes, size_t nb, const void *words, size_t nw, const uint8_t *text, size_t n) {
    blood_ui_present_frame(h, boxes, nb, NULL, 0, NULL, 0, words, nw, text, n, NULL, 0, NULL, 0, NULL, 0, offscreen ? UI_PRESENT_OFFSCREEN : 0, 0);
}
void cards_say(uint64_t h, uint64_t stop, const uint8_t *text, size_t n, bool heading, uint64_t place, uint64_t of, bool focus) {
    (void)h;
    printf("%c %014llx  %.*s%s, %llu of %llu\n", focus ? '>' : ' ', (unsigned long long)stop, (int)n, text, heading ? ", heading" : "", (unsigned long long)place, (unsigned long long)of);
}
static double now(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return (double)t.tv_sec + (double)t.tv_nsec / 1e9; }

static int picture(uint64_t host, uint64_t app, double w, double h, const char *out) {
    double t = 1;
    cards_frame(app, host, w, h, t);
    // a throw, left to come to rest
    cards_touch(app, 0, 200, 600, t);
    for (int i = 1; i < 12; i++) cards_touch(app, 1, 200, 600 - 34 * i, t += 1.0 / 120);
    cards_touch(app, 2, 200, 226, t);
    for (int i = 0; i < 600; i++) cards_frame(app, host, w, h, t += 1.0 / 120);
    // one row drawn all the way and gone; another drawn a little, and left open
    for (int k = 0; k < 2; k++) {
        double y = k ? 330 : 520, far = k ? 80 : 300;
        cards_touch(app, 0, 360, y, t);
        for (int i = 1; i <= 10; i++) cards_touch(app, 1, 360 - far * i / 10, y, t += 0.02);
        cards_touch(app, 2, 360 - far, y, t += 0.06);
        for (int i = 0; i < 100; i++) cards_frame(app, host, w, h, t += 1.0 / 120);
    }
    // and three stops on by key
    for (int k = 0; k < 6; k++) { cards_walk(app, true); for (int i = 0; i < 4; i++) cards_frame(app, host, w, h, t += 1.0 / 120); }
    cards_stops(app, host);
    if (blood_ui_screenshot(host, (const uint8_t *)out, strlen(out))) { printf("%s\n", out); return 0; }
    fprintf(stderr, "couldn't write %s\n", out);
    return 1;
}

int main(int argc, char **argv) {
    offscreen = argc > 2 && !strcmp(argv[1], "--picture");
    double w = 390, h = 720;
    uint64_t host = blood_ui_open((uint64_t)w, (uint64_t)h, (const uint8_t *)"Postcards", 9, offscreen ? UI_WINDOW_HEADLESS_DAEMON : UI_WINDOW_STANDARD | UI_WINDOW_LIGHT);
    if (!host) { fprintf(stderr, "no window: is there a display, and a GPU driver?\n"); return 2; }
    const char *dir = getenv("FONTS");
    for (int f = 0; f < 2; f++) {
        char path[1024];
        int n = snprintf(path, sizeof path, "%s/Inter-%s.ttf", dir ? dir : ".", f ? "SemiBold" : "Regular");
        if (n < 0 || (size_t)n >= sizeof path || !blood_ui_font(host, 16 + (uint64_t)f, (const uint8_t *)path, (uint64_t)n, 0)) { fprintf(stderr, "no font at %s: set FONTS\n", path); return 2; }
    }
    uint64_t app = cards_open(w, h);
    if (offscreen) { int rc = picture(host, app, w, h, argv[2]); cards_close(app); blood_ui_close(host); return rc; }
    bool down = false;
    for (bool open = true; open;) {
        double wait = cards_frame(app, host, w, h, now());
        HostEvent ev[64];
        // while something moves, a frame every 8 ms; else the thread sleeps until there's an event, or the notice goes
        uint64_t n = blood_ui_poll(host, wait < 0 ? 60000 : wait < 0.008 ? 8 : (uint64_t)(wait * 1000) + 1, ev, 64);
        for (uint64_t i = 0; i < n; i++) {
            double x = ev[i].a / 16.0, y = ev[i].b / 16.0, t = now();
            switch (ev[i].kind) {
                case 2: w = x; h = y; break;                                                  // the window's new size
                case 3: if (down) cards_touch(app, 1, x, y, t); break;
                case 4: down = true; cards_touch(app, 0, x, y, t); break;
                case 5: if (down) cards_touch(app, 2, x, y, t); down = false; break;
                case 6: cards_wheel(app, -y); break;
                case 7: if (ev[i].a == UI_KEY_DOWN || ev[i].a == UI_KEY_UP) cards_walk(app, ev[i].a == UI_KEY_DOWN); break;
                case 10: open = false; break;
                case UI_EV_BLUR: if (down) cards_touch(app, 3, 0, 0, t); down = false; break;
            }
        }
    }
    cards_close(app);
    blood_ui_close(host);
    return 0;
}
