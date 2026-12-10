/* rxtx_flash: driver C del periferico Flash SPI de lectura (grupo KUBIX).
 * Ver contrato en include/rxtx_flash.h. Estilo de un .c por periferico,
 * incluible desde main.c (patron del repo) o enlazable aparte.
 */
#include "include/rxtx_flash.h"

/* Lee 32 bits desde 'dir':
 *   1. escribe la direccion en FLASH_ADDR -> dispara la lectura;
 *   2. sondea FLASH_DONE hasta que el bit 0 valga 1;
 *   3. lee FLASH_DATA (una sola vez) y lo devuelve.
 * volatile obliga los accesos MMIO; no genera espera por si mismo.
 */
uint32_t flash_read(uint32_t dir)
{
    FLASH_ADDR = dir & FLASH_ADDR_MASK;          /* dispara */
    while ((FLASH_DONE & FLASH_DONE_MASK) == 0u) /* espera: sondea DONE */
        ;
    return FLASH_DATA;                           /* dato listo */
}
