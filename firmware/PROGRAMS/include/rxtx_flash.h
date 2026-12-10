/* rxtx_flash: API C del periferico Flash SPI de lectura (grupo KUBIX).
 *
 * NO confundir con la Flash de programa (SPI_FLASH_BASE, 0x00800000), desde
 * donde el CPU corre su codigo. Este periferico LEE datos de la Flash cuando
 * un programa se lo pide, por registros mapeados.
 *
 * Base 0x004A0000 (ventana libre de 64 KB). Decodificada en rtl/SOC.v como
 * cs[1] (mem_addr[31:16] == 0x004A). Offsets en BYTES; accesos de 32 bits.
 *
 * Protocolo (polling): escribir FLASH_ADDR dispara la lectura; sondear
 * FLASH_DONE hasta bit 0 = 1; leer FLASH_DATA. En este SoC mem_rbusy no
 * bloquea al CPU, por eso se sondea DONE (igual que PS/2 y NES).
 */
#ifndef RXTX_FLASH_H
#define RXTX_FLASH_H

#include <stdint.h>

#define FLASH_BASE 0x004A0000u
#define FLASH_REG(offset) \
    (*(volatile uint32_t *)((uintptr_t)(FLASH_BASE) + (uintptr_t)(offset)))

#define FLASH_ADDR_OFFSET 0x00u  /* W: direccion de 24 bits; escribir DISPARA. */
#define FLASH_DATA_OFFSET 0x04u  /* R: los 32 bits leidos. */
#define FLASH_DONE_OFFSET 0x08u  /* R: bit 0 = 1 cuando la lectura termino. */

#define FLASH_ADDR FLASH_REG(FLASH_ADDR_OFFSET)
#define FLASH_DATA FLASH_REG(FLASH_DATA_OFFSET)
#define FLASH_DONE FLASH_REG(FLASH_DONE_OFFSET)

#define FLASH_ADDR_MASK 0x00ffffffu
#define FLASH_DONE_MASK 0x00000001u

/* Lee 32 bits de la Flash desde la direccion 'dir' (24 bits).
 * Dispara, sondea DONE, devuelve el dato. */
uint32_t flash_read(uint32_t dir);

#endif
