/* Constants for memory-mapped IO registers.                      */
/* Decoder address scheme - each device gets 64KB aligned base address */

// Device base addresses (matching RTL SOC.v mem_addr[31:16] decoder)
#define UART_BASE     0x00400000
#define SQRT_BASE     0x00410000
#define MULT_BASE     0x00420000
#define DIV_BASE      0x00430000
#define B2BCD_BASE    0x00440000
#define DPRAM_BASE    0x00450000
#define BCD2B_BASE    0x00460000
#define HUB75_BASE    0x00470000
#define PS2_BASE      0x00480000

// UART register offsets (matching peripheral_uart.v addr[4:0])
#define UART_DATA_OFFSET  0x08
#define UART_CTRL_OFFSET  0x10

// UART CTRL register bit positions
#define UART_TX_WR_BIT    0
#define UART_RX_ACK_BIT   1
#define UART_LEDOUT_BIT   2

// UART CTRL register bit masks
#define UART_TX_WR        (1 << UART_TX_WR_BIT)
#define UART_RX_ACK       (1 << UART_RX_ACK_BIT)
#define UART_LEDOUT       (1 << UART_LEDOUT_BIT)

// UART STATUS register bit positions (read from CTRL offset)
#define UART_RX_ERROR_BIT 7
#define UART_RX_AVAIL_BIT 8
#define UART_TX_BUSY_BIT  9

// UART STATUS register bit masks
#define UART_RX_ERROR     (1 << UART_RX_ERROR_BIT)
#define UART_RX_AVAIL     (1 << UART_RX_AVAIL_BIT)
#define UART_TX_BUSY      (1 << UART_TX_BUSY_BIT)

// FGA register offsets
#ifndef FGA_CNTL_OFFSET
#define FGA_CNTL_OFFSET   0x00
#endif
#ifndef FGA_DAT_OFFSET
#define FGA_DAT_OFFSET    0x04
#endif

// FGA CNTL register bit masks (from FGA.h - actual hardware bit positions)
#define FGA_BUSY_BIT      28
#define FGA_VBL_BIT       31
#define FGA_HBL_BIT       30
#define FGA_DA_BIT        29

#define FGA_BUSY          (1 << FGA_BUSY_BIT)
#define FGA_VBL           (1 << FGA_VBL_BIT)
#define FGA_HBL           (1 << FGA_HBL_BIT)
#define FGA_DA            (1 << FGA_DA_BIT)

// SSD1351 register offsets
#define SSD1351_CNTL_OFFSET  0x00
#define SSD1351_CMD_OFFSET   0x04
#define SSD1351_DAT_OFFSET   0x08
#define SSD1351_DAT16_OFFSET 0x0C

// MAX7219 register offset
#define MAX7219_DAT_OFFSET  0x00

// SDCARD register offset
#define SDCARD_OFFSET       0x00

// BUTTONS register offset
#define BUTTONS_OFFSET      0x00

// HW_CONFIG register offsets
#define HW_CONFIG_RAM_OFFSET      0x00
#define HW_CONFIG_DEVICES_OFFSET  0x04
#define HW_CONFIG_CPUINFO_OFFSET  0x08

// MAPPED SPI FLASH base address
#define MAPPED_SPI_FLASH_BASE 0x00800000

// Full register addresses (base + offset)
#define UART_DATA      (UART_BASE + UART_DATA_OFFSET)
#define UART_CTRL      (UART_BASE + UART_CTRL_OFFSET)
#define SQRT_CTRL      (SQRT_BASE + 0x00)
#define MULT_CTRL      (MULT_BASE + 0x00)
#define DIV_CTRL       (DIV_BASE + 0x00)
#define B2BCD_CTRL     (B2BCD_BASE + 0x00)
#define DPRAM_CTRL     (DPRAM_BASE + 0x00)
#define BCD2B_CTRL     (BCD2B_BASE + 0x00)
#define HUB75_CTRL     (HUB75_BASE + 0x00)
#define PS2_CTRL       (PS2_BASE + 0x00)

#define FGA_CNTL       (HUB75_BASE + FGA_CNTL_OFFSET)   // FGA shares HUB75 space
#define FGA_DAT        (HUB75_BASE + FGA_DAT_OFFSET)

#define SSD1351_CNTL   (0x00490000 + SSD1351_CNTL_OFFSET)  // Assuming SSD1351 at 0x0049
#define SSD1351_CMD    (0x00490000 + SSD1351_CMD_OFFSET)
#define SSD1351_DAT    (0x00490000 + SSD1351_DAT_OFFSET)
#define SSD1351_DAT16  (0x00490000 + SSD1351_DAT16_OFFSET)

#define MAX7219_DAT    (0x004A0000 + MAX7219_DAT_OFFSET)   // Assuming MAX7219 at 0x004A
#define SDCARD         (0x004B0000 + SDCARD_OFFSET)        // Assuming SDCARD at 0x004B
#define BUTTONS        (0x004C0000 + BUTTONS_OFFSET)       // Assuming BUTTONS at 0x004C

#define HW_CONFIG_RAM      (0x004D0000 + HW_CONFIG_RAM_OFFSET)
#define HW_CONFIG_DEVICES  (0x004D0000 + HW_CONFIG_DEVICES_OFFSET)
#define HW_CONFIG_CPUINFO  (0x004D0000 + HW_CONFIG_CPUINFO_OFFSET)

/* Backward compatibility aliases for old one-hot based code */
#define IO_UART_DAT      UART_DATA
#define IO_UART_CNTL     UART_CTRL
#define IO_FGA_CNTL      FGA_CNTL
#define IO_FGA_DAT       FGA_DAT
#define IO_SSD1351_CNTL  SSD1351_CNTL
#define IO_SSD1351_CMD   SSD1351_CMD
#define IO_SSD1351_DAT   SSD1351_DAT
#define IO_SSD1351_DAT16 SSD1351_DAT16
#define IO_MAX7219_DAT   MAX7219_DAT
#define IO_SDCARD        SDCARD
#define IO_BUTTONS       BUTTONS
#define IO_HW_CONFIG_RAM      HW_CONFIG_RAM
#define IO_HW_CONFIG_DEVICES  HW_CONFIG_DEVICES
#define IO_HW_CONFIG_CPUINFO  HW_CONFIG_CPUINFO
#define IO_MAPPED_SPI_FLASH   MAPPED_SPI_FLASH_BASE

/* Bit position constants (for code that checks specific bits) */
#define IO_UART_DAT_bit      1
#define IO_UART_CNTL_bit     2
#define IO_SSD1351_CNTL_bit  3
#define IO_SSD1351_CMD_bit   4
#define IO_SSD1351_DAT_bit   5
#define IO_SSD1351_DAT16_bit 6
#define IO_MAX7219_DAT_bit   7
#define IO_SDCARD_bit        8
#define IO_BUTTONS_bit       9
#define IO_FGA_CNTL_bit      10
#define IO_FGA_DAT_bit       11
#define IO_HW_CONFIG_RAM_bit      17
#define IO_HW_CONFIG_DEVICES_bit  18
#define IO_HW_CONFIG_CPUINFO_bit  19
#define IO_MAPPED_SPI_FLASH_bit   20

/* FGA bit masks (actual hardware bit positions) */
#define FGA_BUSY_bit  (1 << 28)
#define FGA_VBL_bit   (1 << 31)
#define FGA_HBL_bit   (1 << 30)
#define FGA_DA_bit    (1 << 29)
