#################################################################################

# Mapped IO constants - Decoder address scheme

.equ UART_BASE,         0x00400000  # UART base address
.equ IO_BASE,           UART_BASE   # Default gp base for UART access

.include "HardwareConfig_bits.inc" # generated from RTL/DEVICES/HardwareConfig_bits.v

################################################################################
