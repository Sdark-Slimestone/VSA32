/* Bare-metal AM entry wrapper for FCEUX-AM's C++ main(const char*).
 * crt0 passes vsa_mainargs ("mario") in r8; FCEUX picks its embedded ROM by name. */
#include <stdio.h>
extern int fceux_cpp_main(const char *romname) __asm__("_Z4mainPKc");
int main(const char *arg) {
  int (*volatile fp)(const char *) = fceux_cpp_main;
  return fp((arg && arg[0]) ? arg : "mario");
}
