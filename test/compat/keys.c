/* LD_PRELOAD helper: types keys into an SDL2 program by the clock. KEYS = file with lines "<ms from start> <ms held> <scancode> <keycode>" */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <SDL2/SDL.h>
#include <stdio.h>
#include <stdlib.h>
static struct { unsigned t, d; int sc, kc, st; } K[400]; static int n = -1; static Uint8 st[SDL_NUM_SCANCODES]; static Uint32 t0;
static void tick(void) { if (n < 0) { n = 0; t0 = SDL_GetTicks(); FILE *f = fopen(getenv("KEYS"), "r"); while (f && n < 400 && fscanf(f, "%u %u %d %d", &K[n].t, &K[n].d, &K[n].sc, &K[n].kc) == 4) n++; if (f) fclose(f); }
  Uint32 t = SDL_GetTicks() - t0; for (int i = 0; i < n; i++) { int want = t < K[i].t ? 0 : t < K[i].t + K[i].d ? 1 : 2; if (want > K[i].st) { K[i].st = want; SDL_Event e; SDL_memset(&e, 0, sizeof e); e.type = want == 1 ? SDL_KEYDOWN : SDL_KEYUP; e.key.state = want == 1; e.key.windowID = 1; e.key.keysym.scancode = K[i].sc; e.key.keysym.sym = K[i].kc; st[K[i].sc] = want == 1; SDL_PushEvent(&e); } } }
int SDL_PollEvent(SDL_Event *e) { static int (*f)(SDL_Event*); if (!f) f = dlsym(RTLD_NEXT, "SDL_PollEvent"); tick(); return f(e); }
const Uint8 *SDL_GetKeyboardState(int *c) { tick(); if (c) *c = SDL_NUM_SCANCODES; return st; }
