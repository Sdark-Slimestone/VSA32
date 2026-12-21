/* Bare-metal AM entry wrapper for FCEUX-AM's C++ main(const char*).
 * crt0 passes vsa_mainargs ("mario") in r8; FCEUX picks its embedded ROM by name. */
#include <stdio.h>
extern int fceux_cpp_main(const char *romname) __asm__("_Z4mainPKc");
int main(const char *arg) {
  printf("[fceux-am] direct AM boot (no RT-Thread)\n");
  return fceux_cpp_main((arg && arg[0]) ? arg : "mario");
}
