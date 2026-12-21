// VSA32 v0.14 minimal 16550-compatible UART device for RT-Thread serial core
// TX: THR write (putch, via rt_hw_console_output for the console fallback).
// RX: polled only -- LSR.DR (bit0) then RBR read.  The VSA32 UART model has
// no RX FIFO, no RX interrupt and no baud timing; bytes come from the
// emulator's --input stream (vsa.py / vsa32) or are absent (DR=0).
#include <rtthread.h>
#include <rtdevice.h>
#include <am.h>
#include <klib.h>

#define UART_BASE 0x10000000u
#define UART_RBR  (UART_BASE + 0u)   /* read: receive buffer register */
#define UART_LSR  (UART_BASE + 5u)   /* line status: bit0 = DR */
#define UART_LSR_DR 0x01u

struct device_uart {
  rt_ubase_t hw_base;
  rt_uint32_t irqno;
};

static struct rt_serial_device serial0;
static struct device_uart uart0;

static rt_err_t _uart_configure(struct rt_serial_device *serial,
                                struct serial_configure *cfg) {
  return RT_EOK;
}

static rt_err_t _uart_control(struct rt_serial_device *serial, int cmd,
                              void *arg) {
  return RT_EOK;
}

static int _uart_putc(struct rt_serial_device *serial, char c) {
  putch(c);
  return 1;
}

static int _uart_getc(struct rt_serial_device *serial) {
  /* RISC-V ysyx BSP auto-feeds this boot command stream before real RX. */
  static const char boot_cmds[] =
      "help\ndate\nversion\nfree\nps\npwd\nls\n"
      "memtrace\nmemcheck\nutest_list\n"
#ifdef RT_BOOT_AUTO_FCEUX
      "am_fceux_am mario\n"
#endif
      ;
  static const char *boot_p = boot_cmds;
  if (*boot_p != '\0') return (int)(unsigned char)*boot_p++;
  /* Polling RX: no data -> give up this poll.  The stock finsh_getchar()
   * loop retries rt_device_read() in a tight loop, so sleep one tick here
   * when the RX stream is empty; this keeps ticks/other threads alive and
   * avoids a busy spin waiting for input.  When DR=1 the byte is returned
   * immediately (the --input stream is available without timing delay). */
  if ((*(volatile rt_uint8_t *)UART_LSR & UART_LSR_DR) == 0) {
    if (rt_interrupt_get_nest() == 0)
      rt_thread_yield();
    return -1;
  }
  return (int)*(volatile rt_uint8_t *)UART_RBR;
}

static const struct rt_uart_ops _uart_ops = {
    _uart_configure,
    _uart_control,
    _uart_putc,
    _uart_getc,
    RT_NULL,
};

int rt_hw_uart_init(void) {
  struct rt_serial_device *serial;
  struct device_uart *uart;
  struct serial_configure config = RT_SERIAL_CONFIG_DEFAULT;

  serial = &serial0;
  uart = &uart0;
  serial->ops = &_uart_ops;
  serial->config = config;
  serial->config.baud_rate = 115200;
  uart->hw_base = UART_BASE;
  uart->irqno = 0x0a;

  rt_hw_serial_register(serial, RT_CONSOLE_DEVICE_NAME,
                        RT_DEVICE_FLAG_STREAM | RT_DEVICE_FLAG_RDWR, uart);
  return 0;
}
