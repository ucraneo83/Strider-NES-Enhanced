/* lr <core.so> <rom> <save file> <plan> <out dir>: a very small libretro frontend for tests. Plan commands, one per line:
   wait n | press <buttons a+b> <frames> <wait after> | hold <buttons|-> | till <addr hex> <value hex> <max> | tapuntil <button> <addr> <value> <max>
   shot name | poke addr value | peek addr count | check addr value text | save offset count | checksave offset value text */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdarg.h>
#include <dlfcn.h>
#include <stdint.h>
#include <stdbool.h>
#include "libretro.h"
static void *h; static unsigned pads, frame; static int fmt = RETRO_PIXEL_FORMAT_0RGB1555; static const char *out;
static uint8_t img[1024*1024*3]; static unsigned iw, ih; static int fails; static uint64_t audio;
static void logcb(enum retro_log_level l, const char *f, ...) { if (l < RETRO_LOG_WARN) return; va_list a; va_start(a, f); printf("core: "); vprintf(f, a); va_end(a); }
static bool env(unsigned c, void *d) {
  switch (c & 0xFFFF) {
    case RETRO_ENVIRONMENT_SET_PIXEL_FORMAT: fmt = *(int*)d; return true;
    case RETRO_ENVIRONMENT_GET_SYSTEM_DIRECTORY: case RETRO_ENVIRONMENT_GET_SAVE_DIRECTORY: *(const char**)d = out; return true;
    case RETRO_ENVIRONMENT_GET_LOG_INTERFACE: ((struct retro_log_callback*)d)->log = logcb; return true;
    case RETRO_ENVIRONMENT_GET_CAN_DUPE: *(bool*)d = true; return true;
    case RETRO_ENVIRONMENT_GET_VARIABLE: { struct retro_variable *v = d; const char *e = getenv(v->key); v->value = e; return e != 0; }
    case RETRO_ENVIRONMENT_GET_VARIABLE_UPDATE: *(bool*)d = false; return true; }
  return false; }
static void video(const void *p, unsigned w, unsigned hh, size_t pitch) { if (!p) return; iw = w; ih = hh;
  for (unsigned y = 0; y < hh; y++) for (unsigned x = 0; x < w; x++) { uint8_t *o = img + (y*w + x)*3; const uint8_t *r = (const uint8_t*)p + y*pitch;
    if (fmt == RETRO_PIXEL_FORMAT_XRGB8888) { uint32_t v = ((uint32_t*)r)[x]; o[0] = v >> 16; o[1] = v >> 8; o[2] = v; }
    else { uint16_t v = ((uint16_t*)r)[x]; if (fmt == RETRO_PIXEL_FORMAT_RGB565) { o[0] = (v >> 11) << 3; o[1] = (v >> 5 & 63) << 2; o[2] = (v & 31) << 3; } else { o[0] = (v >> 10 & 31) << 3; o[1] = (v >> 5 & 31) << 3; o[2] = (v & 31) << 3; } } } }
static size_t batch(const int16_t *d, size_t n) { for (size_t i = 0; i < n*2; i++) audio += abs(d[i]) > 200; return n; }
static void sample(int16_t l, int16_t r) { int16_t d[2] = {l, r}; batch(d, 1); }
static void poll(void) {}
static int16_t input(unsigned port, unsigned dev, unsigned idx, unsigned id) { if (port || (dev & 255) != RETRO_DEVICE_JOYPAD) return 0; if (id == RETRO_DEVICE_ID_JOYPAD_MASK) return pads; return pads >> id & 1; }
#define SYM(n) __typeof__(&n) p_##n = (__typeof__(&n))dlsym(h, #n)
static unsigned btn(const char *s) { static const struct { const char *n; int b; } B[] = {{"right",7},{"left",6},{"up",4},{"down",5},{"a",8},{"b",0},{"select",2},{"start",3}}; unsigned r = 0; char t[80]; strncpy(t, s, 79); t[79] = 0;
  for (char *q = strtok(t, "+"); q; q = strtok(0, "+")) for (int i = 0; i < 8; i++) if (!strcmp(q, B[i].n)) r |= 1u << B[i].b; return r; }
int main(int c, char **v) {
  if (c < 6) return 2; out = v[5]; h = dlopen(v[1], RTLD_NOW); if (!h) { puts(dlerror()); return 2; }
  SYM(retro_set_environment); SYM(retro_set_video_refresh); SYM(retro_set_audio_sample); SYM(retro_set_audio_sample_batch); SYM(retro_set_input_poll); SYM(retro_set_input_state);
  SYM(retro_init); SYM(retro_load_game); SYM(retro_run); SYM(retro_get_memory_data); SYM(retro_get_memory_size); SYM(retro_get_system_info); SYM(retro_get_region);
  p_retro_set_environment(env); p_retro_set_video_refresh(video); p_retro_set_audio_sample(sample); p_retro_set_audio_sample_batch(batch); p_retro_set_input_poll(poll); p_retro_set_input_state(input); p_retro_init();
  struct retro_system_info si = {0}; p_retro_get_system_info(&si); static uint8_t rom[1 << 20]; FILE *f = fopen(v[2], "rb"); struct retro_game_info g = {v[2], rom, 0, 0}; g.size = fread(rom, 1, sizeof rom, f); fclose(f);
  if (!p_retro_load_game(&g)) { puts("FAIL  the ROM is not accepted"); return 1; }
  size_t ss = p_retro_get_memory_size(RETRO_MEMORY_SAVE_RAM); uint8_t *sr = p_retro_get_memory_data(RETRO_MEMORY_SAVE_RAM), *ram = p_retro_get_memory_data(RETRO_MEMORY_SYSTEM_RAM);
  printf("%s %s, save memory %zu bytes, region %s, ram %s\n", si.library_name, si.library_version, ss, p_retro_get_region() ? "PAL" : "NTSC", ram ? "yes" : "no");
  if (ss && (f = fopen(v[3], "rb"))) { size_t n = fread(sr, 1, ss, f); fclose(f); printf("save file read: %zu bytes\n", n); }
  #define RUN(n) for (int i_ = 0; i_ < (n); i_++) { p_retro_run(); frame++; }
  f = fopen(v[4], "r"); char l[200], w[8][64];
  while (fgets(l, 200, f)) { int n = sscanf(l, "%63s %63s %63s %63s %63s", w[0], w[1], w[2], w[3], w[4]); if (n < 1 || l[0] == '#') continue; unsigned a = strtoul(n > 1 ? w[1] : "0", 0, 16), b = strtoul(n > 2 ? w[2] : "0", 0, 16);
    if (!strcmp(w[0], "wait")) RUN(atoi(w[1])) else if (!strcmp(w[0], "press")) { pads = btn(w[1]); RUN(atoi(w[2])) pads = 0; RUN(atoi(w[3])) }
    else if (!strcmp(w[0], "hold")) pads = btn(w[1]); else if (!strcmp(w[0], "poke")) ram[a] = b;
    else if (!strcmp(w[0], "till")) { int m = atoi(w[3]); while (m-- > 0 && ram[a] != b) RUN(1) if (ram[a] != b) { fails++; printf("FAIL  waited for %s", l); } }
    else if (!strcmp(w[0], "tapuntil")) { a = strtoul(w[2], 0, 16); b = strtoul(w[3], 0, 16); int m = atoi(w[4]); while (m > 0 && ram[a] != b) { pads = btn(w[1]); RUN(4) pads = 0; RUN(40) m -= 44; } if (ram[a] != b) { fails++; printf("FAIL  %s", l); } }
    else if (!strcmp(w[0], "peek")) { printf("%04X:", a); for (int i = 0; i < atoi(w[2]); i++) printf(" %02X", ram[a+i]); puts(""); }
    else if (!strcmp(w[0], "save")) { printf("save %02X:", a); for (int i = 0; i < atoi(w[2]); i++) printf(" %02X", ss ? sr[a+i] : 0); puts(""); }
    else if (!strcmp(w[0], "check") || !strcmp(w[0], "checksave")) { int s = w[0][5] == 's'; int g_ = s ? (ss ? sr[a] : -1) : ram[a]; char *t = strstr(l, w[2]) + strlen(w[2]); if (g_ != (int)b) fails++; printf("%s %s%s", g_ == (int)b ? "ok   " : "FAIL ", g_ == (int)b ? "" : "(other value) ", t); }
    else if (!strcmp(w[0], "shot")) { char p[300]; snprintf(p, 300, "%s/%s.ppm", out, w[1]); FILE *o = fopen(p, "wb"); fprintf(o, "P6 %u %u 255\n", iw, ih); fwrite(img, 3, iw*ih, o); fclose(o); }
    else printf("? %s", l); }
  if (ss) { FILE *o = fopen(v[3], "wb"); fwrite(sr, 1, ss, o); fclose(o); }
  printf("%s: %d failed, %u frames, sound %s\n", fails ? "FAIL" : "PASS", fails, frame, audio > 1000 ? "heard" : "silent"); return fails != 0; }
