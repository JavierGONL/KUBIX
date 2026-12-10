# Audio I2S — firmware (KUBIX)

Capa de software para el periférico `perip_i2s` (ver `rtl/cores/i2s/`).
Driver y reproductor son del Equipo I (repo I2S), reutilizados aquí.

## Archivos

| Archivo | Qué es | Origen |
|---|---|---|
| `i2s.h`, `i2s.c` | Driver de bajo nivel: registros del periférico (`i2s_config`, `i2s_start/stop`, `i2s_write`, `i2s_put`, `i2s_nivel`). | repo I2S (`i2s.h` con `I2S_BASE`/`FCIA_FPGA` adaptados a KUBIX) |
| `hal_sonido.h`, `hal_sonido.c` | Reproductor: mezcla hasta 4 voces y llena la FIFO. API `initSound` / `playSound` / `sonido_bucle` / `audio_servicio`. | repo I2S (`DIV_SONIDO`/`SONIDO_FLASH` adaptados) |
| `sonidos_vacio.c` | Tabla de sonidos **vacía** (`sonidos_cantidad = 0`). | repo I2S (idéntico) |
| `sonidos.c` | **Ejemplo/plantilla temporal**: tabla con un efecto corto embebido (`const`→flash). Reemplazar por los sonidos reales (ver abajo). | generado con `mksonidos.py` |

**Enlazar solo UNA tabla**: `sonidos.c` (con sonidos) **o** `sonidos_vacio.c`
(vacía). Las dos definen `sonidos_tabla[]`/`sonidos_cantidad`, así que incluir
ambas da error de símbolo duplicado.

`SONIDO_FLASH = 0`: KUBIX no usa el controlador de flash del grupo D. Tanto los
efectos como la música son arreglos `const` que el linker pone en `.rodata`, y
`.rodata` corre desde la **SPI flash** (igual que `assets.c`): la CPU los lee
por la flash mapeada, sin consumir RAM.

## Agregar sonidos / canciones

El reproductor busca los sonidos en la tabla `sonidos_tabla[]`. Por defecto esa
tabla está vacía (`sonidos_vacio.c`). Para tener sonidos hay que **enlazar un
`sonidos.c` propio en vez de `sonidos_vacio.c`**, con una entrada por sonido:

```c
#include "hal_sonido.h"

/* Canción en la SPI flash, leída por la flash mapeada de KUBIX:
 * 0x00800000 (SPI_FLASH_BASE) + 0x100000 (offset de grabado) = 0x00900000. */
#define CANCION_ADDR ((const uint8_t *)0x00900000u)
#define CANCION_N    408576u          /* nº de muestras = bytes del .raw */

const SonidoDato sonidos_tabla[] = {
    { "cancion", CANCION_ADDR, CANCION_N },
};
const int sonidos_cantidad = 1;
```

Pasos para una canción:

1. Convertir a crudo u8 mono a la Fs del I2S (31 250 Hz con DIV_SONIDO=27 a 27 MHz):
   ```bash
   ffmpeg -i cancion.wav -ac 1 -ar 31250 -f u8 cancion.raw
   ```
2. Grabar en la flash en un offset libre (p. ej. 0x100000):
   ```bash
   iceprog -o 0x100000 cancion.raw
   ```
3. En el `sonidos.c` propio, poner `CANCION_N` = nº de bytes del `.raw`
   (`ls -l cancion.raw`) y la dirección `0x00800000 + offset`.
4. Desde el programa:
   ```c
   SoundID m = initSound("cancion");
   sonido_bucle(m);               // o playSound(m) para una sola vez
   for (;;) {
       audio_servicio();          // rellena la FIFO cada iteración (obligatorio)
       /* ... resto del juego ... */
   }
   ```

Un efecto corto va igual, pero como arreglo `const uint8_t[]` enlazado en RAM
(sin flash). La herramienta `tools/mksonidos.py` del repo I2S genera un
`sonidos.c` con los arrays a partir de una carpeta de `.wav`.

Varias canciones: cada una en su offset de flash y su entrada en la tabla.

## Parámetros (hal_sonido.h)

- `DIV_SONIDO = 27` → Fs = 27 MHz / (32·27) = 31 250 Hz. Para otra placa, ajustar.
- `SONIDO_VOCES = 4`, `SONIDO_NIVEL = 512` (≈32 ms de colchón en la FIFO).

> Esta capa está lista pero ningún juego la usa todavía: la integración (qué
> sonido suena en qué evento) se hace en cada juego llamando a la API de arriba,
> y enlazando un `sonidos.c` con la tabla en vez de `sonidos_vacio.c`.
