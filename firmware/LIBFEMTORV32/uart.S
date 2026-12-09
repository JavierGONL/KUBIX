.include "femtorv32.inc"

.text

################################################################################
# UART support
#
# UART_BASE = 0x00400000 (gp register points here)
#
# DATA = UART_BASE + UART_DATA_OFFSET (0x08)
# CTRL = UART_BASE + UART_CTRL_OFFSET (0x10)
#
# CTRL write:
#   bit 0 (UART_TX_WR)   = tx_wr
#   bit 1 (UART_RX_ACK)  = rx_ack
#   bit 2 (UART_LEDOUT)  = ledout
#
# CTRL read (STATUS):
#   bit 7 (UART_RX_ERROR) = rx_error
#   bit 8 (UART_RX_AVAIL) = rx_avail
#   bit 9 (UART_TX_BUSY)  = tx_busy
################################################################################

# Offsets and bit masks come from HardwareConfig_bits.inc (included via femtorv32.inc)


################################################################################
# UART_putchar
#
# Input:
#   a0 = character to transmit
#
# Process:
#   1. Write character to DATA.
#   2. Activate tx_wr.
#   3. Deactivate tx_wr.
#   4. Wait until tx_busy becomes zero.
#
# Output:
#   a0 = original character
################################################################################

.global UART_putchar
.type UART_putchar, @function

UART_putchar:

    # Load character into UART DATA register
    sw a0, UART_DATA_OFFSET(gp)

    # Generate tx_wr pulse
    li t0, UART_TX_WR
    sw t0, UART_CTRL_OFFSET(gp)

    # Deactivate tx_wr
    sw zero, UART_CTRL_OFFSET(gp)


.Luart_tx_wait:

    # Read UART status
    lw t1, UART_CTRL_OFFSET(gp)

    # Check tx_busy (bit 9)
    andi t1, t1, UART_TX_BUSY

    # Continue waiting while transmitter is busy
    bnez t1, .Luart_tx_wait

    ret


################################################################################
# UART_getchar
#
# Process:
#   1. Wait for rx_avail.
#   2. Read DATA.
#   3. Generate rx_ack pulse.
#   4. Ignore LF (ASCII 10).
#
# Output:
#   a0 = received character
################################################################################

.global UART_getchar
.type UART_getchar, @function

UART_getchar:

.Luart_rx_wait:

    # Read UART status
    lw t0, UART_CTRL_OFFSET(gp)

    # Check rx_avail (bit 8)
    andi t1, t0, UART_RX_AVAIL

    # Wait until data is available
    beqz t1, .Luart_rx_wait

    # Read received character
    lw a0, UART_DATA_OFFSET(gp)

    # Extract byte
    andi a0, a0, 255

    # Generate rx_ack pulse
    li t0, UART_RX_ACK
    sw t0, UART_CTRL_OFFSET(gp)

    # Deactivate rx_ack
    sw zero, UART_CTRL_OFFSET(gp)

    # Ignore LF (ASCII 10)
    li t0, 10
    beq a0, t0, .Luart_rx_wait

    ret
