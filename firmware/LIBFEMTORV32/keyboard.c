#include "femtorv32.h"
#include "keyboard.h"

int UART_pollkey() {
  uint64_t t0;
  int k1,k2;

  // Status (rx_avail) lives in the UART CTRL register, data in UART DATA.
  k1 = IO_IN(UART_CTRL);
  if(!(k1 & UART_RX_AVAIL)) {
    return 0;  // no data ready
  }

  k1 = IO_IN(UART_DATA) & 0xff;
  if(k1 != 27) {
    return k1;
  }

  // Two-character escape sequence
  t0 = milliseconds();
  while(milliseconds()-t0 < 10);
  while(milliseconds()-t0 < 100) {
    k2 = IO_IN(UART_CTRL);
    if(k2 & UART_RX_AVAIL) {
      k2 = IO_IN(UART_DATA) & 0xff;
      return (27 << 8) | k2;
    }
  }

  // If no other character appears in
  // 100 ms, then it is just the escape key
  return 27;
}
