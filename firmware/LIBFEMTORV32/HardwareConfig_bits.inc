
# Constants for memory-mapped IO registers.                      
# Decoder address scheme - each device gets 64KB aligned base address

# Device base addresses (matching RTL SOC.v mem_addr[31:16] decoder)
.equ UART_BASE,     0x00400000
.equ SQRT_BASE,     0x00410000
.equ MULT_BASE,     0x00420000
.equ DIV_BASE,      0x00430000
.equ B2BCD_BASE,    0x00440000
.equ DPRAM_BASE,    0x00450000
.equ BCD2B_BASE,    0x00460000
.equ HUB75_BASE,    0x00470000
.equ PS2_BASE,      0x00480000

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

# SSD1351 register offsets
.equ SSD1351_CNTL_OFFSET, 0x00
.equ SSD1351_CMD_OFFSET,  0x04
.equ SSD1351_DAT_OFFSET,  0x08
.equ SSD1351_DAT16_OFFSET,0x0C

# FGA register offsets
.equ FGA_CNTL_OFFSET,     0x00
.equ FGA_DAT_OFFSET,      0x04

# MAX7219 register offset
.equ MAX7219_DAT_OFFSET,  0x00

# SDCARD register offset
.equ SDCARD_OFFSET,       0x00

# BUTTONS register offset
.equ BUTTONS_OFFSET,      0x00

# HW_CONFIG register offsets
.equ HW_CONFIG_RAM_OFFSET,      0x00
.equ HW_CONFIG_DEVICES_OFFSET,  0x04
.equ HW_CONFIG_CPUINFO_OFFSET,  0x08

# MAPPED SPI FLASH base address
.equ MAPPED_SPI_FLASH_BASE, 0x00800000

#################################################################
# Full register addresses (base + offset)
.equ UART_DATA,      (UART_BASE + UART_DATA_OFFSET)
.equ UART_CTRL,      (UART_BASE + UART_CTRL_OFFSET)
.equ SQRT_CTRL,      (SQRT_BASE + 0x00)
.equ MULT_CTRL,      (MULT_BASE + 0x00)
.equ DIV_CTRL,       (DIV_BASE + 0x00)
.equ B2BCD_CTRL,     (B2BCD_BASE + 0x00)
.equ DPRAM_CTRL,     (DPRAM_BASE + 0x00)
.equ BCD2B_CTRL,     (BCD2B_BASE + 0x00)
.equ HUB75_CTRL,     (HUB75_BASE + 0x00)
.equ PS2_CTRL,       (PS2_BASE + 0x00)

.equ FGA_CNTL,       (HUB75_BASE + FGA_CNTL_OFFSET)   # FGA shares HUB75 space
.equ FGA_DAT,        (HUB75_BASE + FGA_DAT_OFFSET)

.equ SSD1351_CNTL,   (0x00490000 + SSD1351_CNTL_OFFSET)  # Assuming SSD1351 at 0x0049
.equ SSD1351_CMD,    (0x00490000 + SSD1351_CMD_OFFSET)
.equ SSD1351_DAT,    (0x00490000 + SSD1351_DAT_OFFSET)
.equ SSD1351_DAT16,  (0x00490000 + SSD1351_DAT16_OFFSET)

.equ MAX7219_DAT,    (0x004A0000 + MAX7219_DAT_OFFSET)   # Assuming MAX7219 at 0x004A
.equ SDCARD,         (0x004B0000 + SDCARD_OFFSET)        # Assuming SDCARD at 0x004B
.equ BUTTONS,        (0x004C0000 + BUTTONS_OFFSET)       # Assuming BUTTONS at 0x004C

.equ HW_CONFIG_RAM,      (0x004D0000 + HW_CONFIG_RAM_OFFSET)
.equ HW_CONFIG_DEVICES,  (0x004D0000 + HW_CONFIG_DEVICES_OFFSET)
.equ HW_CONFIG_CPUINFO,  (0x004D0000 + HW_CONFIG_CPUINFO_OFFSET)

#################################################################
# Backward compatibility aliases for old one-hot based code
.equ IO_UART_DAT,      UART_DATA
.equ IO_UART_CNTL,     UART_CTRL
.equ IO_FGA_CNTL,      FGA_CNTL
.equ IO_FGA_DAT,       FGA_DAT
.equ IO_SSD1351_CNTL,  SSD1351_CNTL
.equ IO_SSD1351_CMD,   SSD1351_CMD
.equ IO_SSD1351_DAT,   SSD1351_DAT
.equ IO_SSD1351_DAT16, SSD1351_DAT16
.equ IO_MAX7219_DAT,   MAX7219_DAT
.equ IO_SDCARD,        SDCARD
.equ IO_BUTTONS,       BUTTONS
.equ IO_HW_CONFIG_RAM,      HW_CONFIG_RAM
.equ IO_HW_CONFIG_DEVICES,  HW_CONFIG_DEVICES
.equ IO_HW_CONFIG_CPUINFO,  HW_CONFIG_CPUINFO
.equ IO_MAPPED_SPI_FLASH,   MAPPED_SPI_FLASH_BASE

# Bit position constants (for code that checks specific bits)
.equ IO_UART_DAT_bit,      1
.equ IO_UART_CNTL_bit,     2
.equ IO_SSD1351_CNTL_bit,  3
.equ IO_SSD1351_CMD_bit,   4
.equ IO_SSD1351_DAT_bit,   5
.equ IO_SSD1351_DAT16_bit, 6
.equ IO_MAX7219_DAT_bit,   7
.equ IO_SDCARD_bit,        8
.equ IO_BUTTONS_bit,       9
.equ IO_FGA_CNTL_bit,      10
.equ IO_FGA_DAT_bit,       11
.equ IO_HW_CONFIG_RAM_bit,      17
.equ IO_HW_CONFIG_DEVICES_bit,  18
.equ IO_HW_CONFIG_CPUINFO_bit,  19
.equ IO_MAPPED_SPI_FLASH_bit,   20

# FGA bit masks (actual hardware bit positions)
.equ FGA_BUSY_bit,  (1 << 28)
.equ FGA_VBL_bit,   (1 << 31)
.equ FGA_HBL_bit,   (1 << 30)
.equ FGA_DA_bit,    (1 << 29)
