// Terminal keyboard input for the VSA32 input MMIO device (no SDL/NVBoard).
// Reads single key presses from stdin (raw mode when stdin is a tty or a pipe)
// and translates them into SDL scancodes, matching what the NVBoard bridge
// produces.  Key releases are synthesized after a hold time; terminal
// key-repeat extends the hold.  Set VSA32_TTY_HOLD (guest cycles) to tune.
#include "tty_input.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <signal.h>

#ifdef __unix__
#include <termios.h>
#include <unistd.h>
#include <sys/select.h>
#endif

int vsa_tty_input_enabled = 0;

#define TTY_Q_SIZE 1024
#define TTY_KEYS 256

static unsigned char q_sc[TTY_Q_SIZE];
static unsigned char q_kd[TTY_Q_SIZE];
static int q_head = 0, q_tail = 0;
static unsigned long long up_at[TTY_KEYS];
static unsigned char down_state[TTY_KEYS];
static unsigned long long hold_cycles = 3800000ULL;

#ifdef __unix__
static struct termios saved_tio;
static int raw_active = 0;
static int atexit_installed = 0;

static void tty_restore(void) {
  if (raw_active) {
    tcsetattr(STDIN_FILENO, TCSANOW, &saved_tio);
    raw_active = 0;
  }
}

static void tty_sig_handler(int sig) {
  tty_restore();
  signal(sig, SIG_DFL);
  raise(sig);
}

static int tty_read_byte(int *out) {
  fd_set rfds;
  struct timeval tv;
  FD_ZERO(&rfds);
  FD_SET(STDIN_FILENO, &rfds);
  tv.tv_sec = 0;
  tv.tv_usec = 0;
  if (select(STDIN_FILENO + 1, &rfds, NULL, NULL, &tv) <= 0) return 0;
  unsigned char c;
  ssize_t n = read(STDIN_FILENO, &c, 1);
  if (n != 1) return 0;
  *out = c;
  return 1;
}
#endif

static void q_push(unsigned char sc, unsigned char kd) {
  int next = (q_tail + 1) % TTY_Q_SIZE;
  if (next == q_head) return; /* full: drop newest */
  q_sc[q_tail] = sc;
  q_kd[q_tail] = kd;
  q_tail = next;
}

static int ch_to_sc(int c) {
  if (c >= 'a' && c <= 'z') return 4 + (c - 'a');   /* SDL_SCANCODE_A..Z */
  if (c >= 'A' && c <= 'Z') return 4 + (c - 'A');
  if (c >= '1' && c <= '9') return 30 + (c - '1');   /* SDL_SCANCODE_1..9 */
  if (c == '0') return 39;
  if (c == '\r' || c == '\n') return 40;             /* RETURN */
  if (c == 27) return 41;                            /* ESCAPE */
  if (c == 127 || c == 8) return 42;                 /* BACKSPACE */
  if (c == '\t') return 43;                          /* TAB */
  if (c == ' ') return 44;                           /* SPACE */
  return -1;
}

static void key_press(int sc, unsigned long long now) {
  if (sc < 0 || sc >= TTY_KEYS) return;
  if (!down_state[sc]) {
    down_state[sc] = 1;
    q_push((unsigned char)sc, 1);
  }
  up_at[sc] = now + hold_cycles; /* key repeat extends the hold */
}

int vsa_tty_input_init(void) {
  q_head = q_tail = 0;
  memset(down_state, 0, sizeof(down_state));
  memset(up_at, 0, sizeof(up_at));
  const char *h = getenv("VSA32_TTY_HOLD");
  if (h && h[0]) {
    unsigned long long v = strtoull(h, NULL, 0);
    if (v >= 1000) hold_cycles = v;
  }
#ifdef __unix__
  if (tcgetattr(STDIN_FILENO, &saved_tio) == 0) {
    struct termios raw = saved_tio;
    raw.c_lflag &= ~(unsigned)(ICANON | ECHO);
    raw.c_iflag &= ~(unsigned)(IXON | ICRNL);
    raw.c_cc[VMIN] = 0;
    raw.c_cc[VTIME] = 0;
    if (tcsetattr(STDIN_FILENO, TCSANOW, &raw) == 0) raw_active = 1;
  }
  if (!atexit_installed) {
    atexit(tty_restore);
    signal(SIGINT, tty_sig_handler);
    signal(SIGTERM, tty_sig_handler);
    atexit_installed = 1;
  }
#endif
  return 0;
}

void vsa_tty_input_shutdown(void) {
#ifdef __unix__
  tty_restore();
#endif
  q_head = q_tail = 0;
  memset(down_state, 0, sizeof(down_state));
}

int vsa_tty_input_avail(void) { return q_head != q_tail; }

int vsa_tty_input_pop(int *scancode, int *keydown) {
  if (q_head == q_tail) return 0;
  if (scancode) *scancode = q_sc[q_head];
  if (keydown) *keydown = q_kd[q_head];
  q_head = (q_head + 1) % TTY_Q_SIZE;
  return 1;
}

void vsa_tty_input_poll(unsigned long long now_cycle) {
#ifdef __unix__
  int c;
  for (int n = 0; n < 32; n++) {
    if (!tty_read_byte(&c)) break;
    if (c == 27) { /* ESC or arrow sequence ESC [ A/B/C/D */
      int c2, c3;
      if (tty_read_byte(&c2) && c2 == '[') {
        if (tty_read_byte(&c3)) {
          int arrow = 0;
          if (c3 == 'A') arrow = 82; /* SDL_SCANCODE_UP */
          else if (c3 == 'B') arrow = 81; /* DOWN */
          else if (c3 == 'C') arrow = 79; /* RIGHT */
          else if (c3 == 'D') arrow = 80; /* LEFT */
          if (arrow) { key_press(arrow, now_cycle); continue; }
        }
      }
      key_press(41, now_cycle); /* bare ESC */
      continue;
    }
    int sc = ch_to_sc(c);
    if (sc >= 0) key_press(sc, now_cycle);
  }
  for (int sc = 0; sc < TTY_KEYS; sc++) {
    if (down_state[sc] && now_cycle >= up_at[sc]) {
      down_state[sc] = 0;
      q_push((unsigned char)sc, 0);
    }
  }
#endif
}
