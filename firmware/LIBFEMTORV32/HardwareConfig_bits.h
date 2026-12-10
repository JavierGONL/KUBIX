/* Constants for memory-mapped IO registers.                      */
/* Decoder address scheme - each device gets 64KB aligned base address */

// Device base addresses (matching RTL SOC.v mem_addr[31:16] decoder)
#define UART_BASE     0x00400000
#define HUB75_BASE    0x00470000
#define PS2_BASE      0x00480000
#define NES_BASE 0x00490000u

// UART register offsets (matching peripheral_uart.v addr[4:0])
#define UART_DATA_OFFSET  0x08
#define UART_CTRL_OFFSET  0x10
#define UART_TX_WR_BIT    0
#define UART_RX_ACK_BIT   1
#define UART_LEDOUT_BIT   2
#define UART_TX_WR        (1 << UART_TX_WR_BIT)
#define UART_RX_ACK       (1 << UART_RX_ACK_BIT)
#define UART_LEDOUT       (1 << UART_LEDOUT_BIT)
#define UART_RX_ERROR_BIT 7
#define UART_RX_AVAIL_BIT 8
#define UART_TX_BUSY_BIT  9
#define UART_RX_ERROR     (1 << UART_RX_ERROR_BIT)
#define UART_RX_AVAIL     (1 << UART_RX_AVAIL_BIT)
#define UART_TX_BUSY      (1 << UART_TX_BUSY_BIT)

// HW_CONFIG register offsets
#define HW_CONFIG_RAM_OFFSET      0x00
#define HW_CONFIG_DEVICES_OFFSET  0x04
#define HW_CONFIG_CPUINFO_OFFSET  0x08

// MAPPED SPI FLASH base address
#define MAPPED_SPI_FLASH_BASE 0x00800000

// Full register addresses (base + offset)
#define UART_DATA      (UART_BASE + UART_DATA_OFFSET)
#define UART_CTRL      (UART_BASE + UART_CTRL_OFFSET)
#define HUB75_CTRL     (HUB75_BASE + 0x00)
#define PS2_CTRL       (PS2_BASE + 0x00)

#define HW_CONFIG_RAM      (0x004D0000 + HW_CONFIG_RAM_OFFSET)
#define HW_CONFIG_DEVICES  (0x004D0000 + HW_CONFIG_DEVICES_OFFSET)
#define HW_CONFIG_CPUINFO  (0x004D0000 + HW_CONFIG_CPUINFO_OFFSET)

/* Backward compatibility aliases for old one-hot based code */
#define IO_UART_DAT      UART_DATA
#define IO_UART_CNTL     UART_CTRL
#define IO_HW_CONFIG_RAM      HW_CONFIG_RAM
#define IO_HW_CONFIG_DEVICES  HW_CONFIG_DEVICES
#define IO_HW_CONFIG_CPUINFO  HW_CONFIG_CPUINFO
#define IO_MAPPED_SPI_FLASH   MAPPED_SPI_FLASH_BASE

/* Bit position constants (for code that checks specific bits) */
#define IO_UART_DAT_bit      1
#define IO_UART_CNTL_bit     2
#define IO_HW_CONFIG_RAM_bit      17
#define IO_HW_CONFIG_DEVICES_bit  18
#define IO_HW_CONFIG_CPUINFO_bit  19
#define IO_MAPPED_SPI_FLASH_bit   20

/* FGA bit masks (actual hardware bit positions) */
#define FGA_BUSY_bit  (1 << 28)
#define FGA_VBL_bit   (1 << 31)
#define FGA_HBL_bit   (1 << 30)
#define FGA_DA_bit    (1 << 29)
