#################################################################################

# Mapped IO constants - Decoder address scheme

.equ UART_BASE,         0x00400000  # UART base address
.equ IO_BASE,           UART_BASE   # Default gp base for UART access

# UART register offsets (matching peripheral_uart.v addr[4:0])
.equ UART_DATA_OFFSET,  0x08
.equ UART_CTRL_OFFSET,  0x10

# UART CTRL register bit masks (direct values)
.equ UART_TX_WR,        1
.equ UART_RX_ACK,       2
.equ UART_LEDOUT,       4

# UART STATUS register bit masks (direct values)
.equ UART_RX_ERROR,     128
.equ UART_RX_AVAIL,     256
.equ UART_TX_BUSY,      512

################################################################################
