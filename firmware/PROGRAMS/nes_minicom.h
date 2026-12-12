/* nes_minicom.h - ver los botones del NES por minicom (UART 115200 8N1).
 * Solo cabecera, sin librerias: incluyalo en main.c y llame
 *   nes_dbg_init();   una vez, al inicio de main()
 *   nes_dbg_poll();   en cada vuelta del for(;;)
 * Lee el registro de botones directamente, sin pasar por el ISR ni la cola.
 * Ajuste las direcciones si su SoC las decodifica distinto. */
#ifndef NES_MINICOM_H
#define NES_MINICOM_H
#include <stdint.h>

#ifndef NES_DATA
#define NES_DATA   0x00490010u   /* NES_BASE + NES_BUTTONS */
#endif
#ifndef UART_DAT_ADDR
#define UART_DAT_ADDR 0x00400008u
#endif
#ifndef UART_CTL_ADDR
#define UART_CTL_ADDR 0x00400010u
#endif

static inline void nes_dbg_putc(char c) {
  volatile uint32_t *dat = (volatile uint32_t *)UART_DAT_ADDR;
  volatile uint32_t *ctl = (volatile uint32_t *)UART_CTL_ADDR;
  *dat = (uint32_t)(uint8_t)c;
  *ctl = 1u;                 /* TX_WR */
  *ctl = 0u;
  while (*ctl & (1u << 9)) { /* TX_BUSY */
  }
}

static inline void nes_dbg_puts(const char *s) {
  while (*s)
    nes_dbg_putc(*s++);
}

static inline void nes_dbg_init(void) {
  nes_dbg_puts("\r\nNES minicom: presione un boton\r\n");
}

static inline void nes_dbg_poll(void) {
  static const char *const names[8] = {"A",  "B",    "Select", "Start",
                                       "Up", "Down", "Left",   "Right"};
  static uint8_t prev = 0;
  uint8_t cur = (uint8_t)(*(volatile uint32_t *)NES_DATA & 0xFFu);
  uint8_t rising = (uint8_t)(cur & (uint8_t)~prev);
  prev = cur;
  for (int i = 0; i < 8; i++) {
    if (rising & (1u << i)) {
      nes_dbg_puts(names[i]);
      nes_dbg_puts("\r\n");
    }
  }
}
#endif
