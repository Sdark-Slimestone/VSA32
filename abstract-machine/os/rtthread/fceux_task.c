// RT-Thread task + msh command wrapper for FCEUX-AM's C++ main(const char*).
// The image boots straight into the RT-Thread shell; FCEUX is started manually:
//   msh /> mario      (alias: fceux)
// Built only into the combined RT-Thread+FCEUX image (VSA_FCEUX_RTOS).
#include <rtthread.h>
#include <finsh.h>

extern int fceux_cpp_main(const char *romname) __asm__("_Z4mainPKc");

/* FCEUX's main sits >1 MiB after this RT-Thread port in the combined image;
 * a direct jal cannot reach it (RISC-V JAL range is +/-1 MiB) and the VSA32
 * assembler does not relax far calls.  Call through a volatile pointer so the
 * compiler emits an indirect jalr with a full-range auipc/addi address load. */
static int fceux_call_main(const char *romname) {
  int (*volatile entry)(const char *) = fceux_cpp_main;
  return entry(romname);
}

#ifndef VSA_FCEUX_STACK_SIZE
#define VSA_FCEUX_STACK_SIZE (128 * 1024)
#endif

static char fceux_rom_name[64] = "mario";

static void fceux_thread_entry(void *parameter) {
  const char *rom = (parameter && *(const char *)parameter) ? (const char *)parameter : "mario";
  int ret = fceux_call_main(rom);
  rt_kprintf("[fceux] main returned %d\n", ret);
}

int fceux_task_start(void) {
  rt_thread_t tid = rt_thread_create("fceux", fceux_thread_entry, fceux_rom_name,
                                     VSA_FCEUX_STACK_SIZE, 20, 0x7fffffff);
  if (tid == RT_NULL) return -1;
  rt_thread_startup(tid);
  return 0;
}

static int fceux_started = 0;

static int fceux_start_cmd(int argc, char **argv) {
  (void)argc; (void)argv;
  const char *rom = (argc >= 2 && argv[1] && argv[1][0]) ? argv[1] : "mario";
  if (fceux_started) {
    rt_kprintf("%s: FCEUX already started\n", rom);
    return 0;
  }
  {
    int i = 0;
    while (i < 63 && rom[i]) { fceux_rom_name[i] = rom[i]; i++; }
    fceux_rom_name[i] = 0;
  }
  if (fceux_task_start() != 0) {
    rt_kprintf("%s: thread create failed\n", fceux_rom_name);
    return -1;
  }
  fceux_started = 1;
  rt_kprintf("[fceux] starting %s\n", fceux_rom_name);
  return 0;
}
MSH_CMD_EXPORT_ALIAS(fceux_start_cmd, mario, start FCEUX (default: mario));
MSH_CMD_EXPORT_ALIAS(fceux_start_cmd, fceux, start FCEUX: fceux <rom>);
MSH_CMD_EXPORT_ALIAS(fceux_start_cmd, am_fceux_am, AM fceux_am);

// Called from the AM runtime (AM_INPUT_KEYBRD / GPU sync); cooperative yield lets
// the shell run between FCEUX emulated frames without starving the game task.
void vsa_coop_yield(void) {
  rt_thread_t self = rt_thread_self();
  if (self != RT_NULL && rt_interrupt_get_nest() == 0)
    rt_thread_yield();
}
