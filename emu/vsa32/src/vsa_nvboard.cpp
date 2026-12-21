// NVBoard host bridge for the VSA32 C emulator.
// Built only when NVBOARD=1 (links nvboard.a + SDL2).  It uses NVBoard's
// window/components (terminal, PS/2 keyboard area, VGA texture) and direct
// hooks added in nvboard/usr/include/nvboard_ext.h instead of pin-level bit
// timing, so the CPU emulator does not have to run at VGA/UART clock rates.
#include "nvboard_bridge.h"
#include <nvboard.h>
#include <nvboard_ext.h>
#include <pins.h>
#include <SDL.h>
#include <cstdio>
#include <cstring>
#include <vector>
#include <deque>
#include <string>
#include <cstdlib>
#include <cstdint>

static bool vsa_nv_initialized = false;
static uint8_t vsa_uart_tx_idle = 1;
static std::deque<uint8_t> vsa_uart_rx_q;
static std::deque<std::pair<int, int> > vsa_key_q;
/* Optional self-test: VSA_NVBOARD_AUTOINPUT="text\n..." clicks the UART
 * terminal panel then feeds SDL_TEXTINPUT / RETURN events, exercising the
 * same NVBoard focus+text path a human uses. */
static std::string vsa_auto_text;
static size_t vsa_auto_pos = 0;
static unsigned long long vsa_auto_tick = 0;
static int vsa_auto_phase = 0;
/* VSA_NVBOARD_AUTOKEYS: comma-separated SDL scancode names ("A,Q,RIGHT") fed
 * as raw SDL_KEYDOWN/UP events with the terminal unfocused (game input path). */
static std::vector<int> vsa_auto_keys;
static size_t vsa_auto_keys_pos = 0;
static int vsa_auto_key_delay = 80;
static int vsa_auto_key_hold = 20;

static void vsa_uart_rx_cb(uint8_t ch) {
  if (getenv("VSA_NVBOARD_DEBUG"))
    fprintf(stderr, "[nvboard] rx %d '%c'\n", (int)ch, (ch >= 32 && ch < 127) ? ch : '?');
  vsa_uart_rx_q.push_back(ch);
}

static void vsa_key_cb(int scancode, int keydown) {
  vsa_key_q.push_back(std::make_pair(scancode, keydown));
}

extern "C" int vsa_nvboard_init(void) {
  if (vsa_nv_initialized) return 0;
  if (!getenv("NVBOARD_HOME"))
    setenv("NVBOARD_HOME", "/home/sdark/cpu_project/nvboard", 1);
  /* Bind UART_TX while still idle high so NVBoard's pin-level UART sampler
   * does not see a stuck start bit.  Terminal output/input use the direct
   * callbacks below. */
  nvboard_bind_pin(&vsa_uart_tx_idle, 1, UART_TX);
  nvboard_init(1);
  nvboard_uart_set_rx_callback(vsa_uart_rx_cb);
  nvboard_set_key_callback(vsa_key_cb);
  nvboard_vga_set_external(1);
  const char *autoinput = getenv("VSA_NVBOARD_AUTOINPUT");
  if (autoinput && autoinput[0]) vsa_auto_text = autoinput;
  const char *autokeys = getenv("VSA_NVBOARD_AUTOKEYS");
  if (autokeys && autokeys[0]) {
    const char *p = autokeys;
    while (*p) {
      while (*p == ',' || *p == ' ') p++;
      if (!*p) break;
      const char *q = p;
      while (*q && *q != ',' && *q != ' ') q++;
      std::string name(p, (size_t)(q - p));
      SDL_Scancode sc = SDL_GetScancodeFromName(name.c_str());
      if (sc != SDL_SCANCODE_UNKNOWN) vsa_auto_keys.push_back((int)sc);
      p = q;
    }
  }
  vsa_auto_pos = 0;
  vsa_auto_tick = 0;
  vsa_auto_phase = 0;
  vsa_auto_keys_pos = 0;
  const char *kd = getenv("VSA_NVBOARD_AUTOKEYS_DELAY");
  const char *kh = getenv("VSA_NVBOARD_AUTOKEYS_HOLD");
  if (kd && kd[0]) vsa_auto_key_delay = atoi(kd);
  if (kh && kh[0]) vsa_auto_key_hold = atoi(kh);
  if (vsa_auto_key_delay < 0) vsa_auto_key_delay = 0;
  if (vsa_auto_key_hold < 1) vsa_auto_key_hold = 1;
  vsa_nv_initialized = true;
  return 0;
}

static void vsa_auto_push_click(void) {
  SDL_Event ev;
  SDL_zero(ev);
  ev.type = SDL_MOUSEBUTTONDOWN;
  ev.button.x = 700; ev.button.y = 150;
  ev.button.button = SDL_BUTTON_LEFT;
  ev.button.state = SDL_PRESSED;
  SDL_PushEvent(&ev);
  SDL_zero(ev);
  ev.type = SDL_MOUSEBUTTONUP;
  ev.button.x = 700; ev.button.y = 150;
  ev.button.button = SDL_BUTTON_LEFT;
  ev.button.state = SDL_RELEASED;
  SDL_PushEvent(&ev);
}

static void vsa_auto_push_char(char c) {
  SDL_Event ev;
  SDL_zero(ev);
  if (c == '\n') {
    ev.type = SDL_KEYDOWN;
    ev.key.keysym.sym = SDLK_RETURN;
    ev.key.keysym.scancode = SDL_GetScancodeFromKey(SDLK_RETURN);
    ev.key.state = SDL_PRESSED;
    SDL_PushEvent(&ev);
    SDL_zero(ev);
    ev.type = SDL_KEYUP;
    ev.key.keysym.sym = SDLK_RETURN;
    ev.key.keysym.scancode = SDL_GetScancodeFromKey(SDLK_RETURN);
    ev.key.state = SDL_RELEASED;
    SDL_PushEvent(&ev);
  } else {
    ev.type = SDL_TEXTINPUT;
    ev.text.text[0] = c;
    ev.text.text[1] = '\0';
    SDL_PushEvent(&ev);
  }
}

extern "C" void vsa_nvboard_tick(void) {
  if (!vsa_nv_initialized) return;
  nvboard_update();
  if (vsa_auto_text.empty() && !vsa_auto_keys.empty()) {
    /* tap each requested key without clicking the UART terminal */
    vsa_auto_tick++;
    if (vsa_auto_phase == 0 && vsa_auto_tick >= (unsigned long long)vsa_auto_key_delay) {
      SDL_Scancode sc = (SDL_Scancode)vsa_auto_keys[vsa_auto_keys_pos];
      SDL_Event ev; SDL_zero(ev);
      ev.type = SDL_KEYDOWN;
      ev.key.keysym.scancode = sc;
      ev.key.keysym.sym = SDL_GetKeyFromScancode(sc);
      ev.key.state = SDL_PRESSED;
      SDL_PushEvent(&ev);
      vsa_auto_phase = 1;
      vsa_auto_tick = 0;
    } else if (vsa_auto_phase == 1 && vsa_auto_tick >= (unsigned long long)vsa_auto_key_hold) {
      SDL_Scancode sc = (SDL_Scancode)vsa_auto_keys[vsa_auto_keys_pos];
      SDL_Event ev; SDL_zero(ev);
      ev.type = SDL_KEYUP;
      ev.key.keysym.scancode = sc;
      ev.key.keysym.sym = SDL_GetKeyFromScancode(sc);
      ev.key.state = SDL_RELEASED;
      SDL_PushEvent(&ev);
      vsa_auto_keys_pos++;
      vsa_auto_phase = 0;
      vsa_auto_tick = 0;
      if (vsa_auto_keys_pos >= vsa_auto_keys.size()) vsa_auto_phase = 2;
    }
    return;
  }
  if (vsa_auto_text.empty()) return;
  vsa_auto_tick++;
  if (vsa_auto_phase == 0 && vsa_auto_tick >= 80) {
    if (getenv("VSA_NVBOARD_DEBUG")) fprintf(stderr, "[nvboard] push click\n");
    vsa_auto_push_click();
    vsa_auto_phase = 1;
    vsa_auto_tick = 0;
  } else if (vsa_auto_phase == 1 && vsa_auto_tick >= 40) {
    /* space characters ~10 ticks apart so the guest shell can keep up */
    if (vsa_auto_tick >= (unsigned long long)(40 + vsa_auto_pos * 10)) {
      if (vsa_auto_pos < vsa_auto_text.size()) {
        char c = vsa_auto_text[vsa_auto_pos++];
        if (getenv("VSA_NVBOARD_DEBUG")) fprintf(stderr, "[nvboard] push char %d\n", (int)c);
        vsa_auto_push_char(c);
      } else {
        vsa_auto_phase = 2;
      }
    }
  }
}

static void vsa_dump_fb(const char *path);
extern "C" void vsa_nvboard_shutdown(void) {
  if (vsa_nv_initialized) {
    const char *dump = getenv("VSA_NVBOARD_FB_DUMP");
    if (dump && dump[0]) vsa_dump_fb(dump);
    nvboard_quit();
    vsa_nv_initialized = false;
  }
}

extern "C" int vsa_nvboard_uart_rx_avail(void) {
  if (getenv("VSA_NVBOARD_DEBUG") && !vsa_uart_rx_q.empty())
    fprintf(stderr, "[nvboard] avail=%d\n", (int)vsa_uart_rx_q.size());
  return (int)vsa_uart_rx_q.size();
}

extern "C" int vsa_nvboard_uart_rx_peek(int idx) {
  if (idx < 0 || idx >= (int)vsa_uart_rx_q.size()) return 0;
  return (int)vsa_uart_rx_q[(size_t)idx];
}

extern "C" void vsa_nvboard_uart_rx_drop(int n) {
  if (getenv("VSA_NVBOARD_DEBUG") && n > 0)
    fprintf(stderr, "[nvboard] guest consumed %d byte(s), %d left\n", n, (int)vsa_uart_rx_q.size() - n);
  while (n-- > 0 && !vsa_uart_rx_q.empty()) vsa_uart_rx_q.pop_front();
}

extern "C" void vsa_nvboard_uart_tx_byte(uint8_t ch) {
  nvboard_uart_tx_byte(ch);
}

extern "C" int vsa_nvboard_key_avail(void) {
  return (int)vsa_key_q.size();
}

extern "C" int vsa_nvboard_key_pop(int *scancode, int *keydown) {
  if (vsa_key_q.empty()) return 0;
  if (scancode) *scancode = vsa_key_q.front().first;
  if (keydown) *keydown = vsa_key_q.front().second;
  vsa_key_q.pop_front();
  return 1;
}

static const uint32_t *vsa_last_fb = NULL;
static int vsa_last_fb_w = 0, vsa_last_fb_h = 0;

static void vsa_dump_fb(const char *path) {
  if (!path || !path[0] || !vsa_last_fb) return;
  FILE *f = fopen(path, "wb");
  if (!f) return;
  fprintf(f, "P6\n%d %d\n255\n", vsa_last_fb_w, vsa_last_fb_h);
  for (int i = 0; i < vsa_last_fb_w * vsa_last_fb_h; i++) {
    uint32_t px = vsa_last_fb[i];
    unsigned char rgb[3] = {
      (unsigned char)((px >> 16) & 0xffu),
      (unsigned char)((px >> 8) & 0xffu),
      (unsigned char)(px & 0xffu)
    };
    fwrite(rgb, 1, 3, f);
  }
  fclose(f);
}

extern "C" void vsa_nvboard_vga_present(const uint32_t *pixels, int w, int h) {
  if (!vsa_nv_initialized) return;
  vsa_last_fb = pixels;
  vsa_last_fb_w = w;
  vsa_last_fb_h = h;
  nvboard_vga_set_rgb32(pixels, w, h, 1);
  if (getenv("VSA_NVBOARD_FB_DUMP_EACH"))
    vsa_dump_fb(getenv("VSA_NVBOARD_FB_DUMP"));
}
