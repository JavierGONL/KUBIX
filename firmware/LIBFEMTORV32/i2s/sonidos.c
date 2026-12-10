/* sonidos.c: tabla de sonidos para hal_sonido (KUBIX).
 *
 * El mezclador trata cada sonido como un puntero a muestras u8 (128 = silencio)
 * a Fs = FCIA_FPGA / (32 * DIV_SONIDO).  Dos origenes posibles:
 *
 *   - RAM:   un arreglo const uint8_t[] enlazado en el firmware (efectos cortos).
 *   - Flash: la musica no cabe en RAM, asi que se graba en la SPI flash y se
 *            apunta por la flash MAPEADA en memoria de KUBIX:
 *               SPI_FLASH_BASE (0x00800000) + offset.
 *            El mezclador la lee como si fuera RAM (solo es un puntero); no se
 *            necesita el controlador de flash del grupo D (por eso SONIDO_FLASH=0).
 *
 * Para oir una cancion:
 *   1. convertir a crudo u8 mono a la Fs del I2S:
 *        ffmpeg -i cancion.wav -ac 1 -ar 31250 -f u8 cancion.raw
 *   2. grabarla en la flash en el offset de abajo:
 *        iceprog -o 0x100000 cancion.raw      (o el grabador de la placa)
 *   3. llamarla desde el programa:
 *        SoundID m = initSound("cancion");  sonido_bucle(m);
 *      y en el bucle principal: audio_servicio();
 *
 * Ajusta CANCION_N a la cantidad real de muestras (= tamano en bytes del .raw).
 */
#include "hal_sonido.h"

/* Cancion en la SPI flash, leida por la flash mapeada de KUBIX.
 * 0x00800000 (SPI_FLASH_BASE) + 0x100000 (offset de grabado) = 0x00900000. */
#define CANCION_ADDR ((const uint8_t *)0x00900000u)
#define CANCION_N    0u          /* <-- numero de muestras del .raw grabado */

const SonidoDato sonidos_tabla[] = {
    { "cancion", CANCION_ADDR, CANCION_N },
};
const int sonidos_cantidad = (int)(sizeof(sonidos_tabla) / sizeof(sonidos_tabla[0]));
