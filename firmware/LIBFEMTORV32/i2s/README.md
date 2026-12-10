# Audio I2S — firmware (KUBIX)

Capa de software para el periférico `perip_i2s` (ver `rtl/cores/i2s/`).

## Archivos

| Archivo | Qué es |
|---|---|
| `i2s.h`, `i2s.c` | Driver de bajo nivel: registros del periférico (`i2s_config`, `i2s_start/stop`, `i2s_write`, `i2s_put`, `i2s_nivel`). |
| `hal_sonido.h`, `hal_sonido.c` | Reproductor: mezcla hasta 4 voces y llena la FIFO. API `initSound` / `playSound` / `sonido_bucle` / `audio_servicio`. |
| `sonidos.c` | Tabla de sonidos (`sonidos_tabla[]`): cada entrada es un nombre + puntero a muestras u8 + longitud. |

`SONIDO_FLASH = 0`: KUBIX no usa el controlador de flash del grupo D. La música
grande vive en la SPI flash y se apunta por la **flash mapeada** en memoria
(`SPI_FLASH_BASE 0x00800000 + offset`), que el mezclador lee como si fuera RAM.

## Reproducir una canción

1. Convertir a crudo u8 mono a la Fs del I2S (31 250 Hz con DIV_SONIDO=27 a 27 MHz):
   ```bash
   ffmpeg -i cancion.wav -ac 1 -ar 31250 -f u8 cancion.raw
   ```
2. Grabar en la flash en un offset libre (p. ej. 0x100000):
   ```bash
   iceprog -o 0x100000 cancion.raw
   ```
3. En `sonidos.c`, ajustar `CANCION_N` al número de muestras (= bytes del `.raw`).
4. Desde el programa:
   ```c
   SoundID m = initSound("cancion");
   sonido_bucle(m);               // o playSound(m) para una sola vez
   for (;;) {
       audio_servicio();          // rellena la FIFO cada iteración (obligatorio)
       /* ... resto del juego ... */
   }
   ```

Un efecto corto va igual pero como arreglo `const uint8_t[]` enlazado en RAM,
añadiendo su entrada a `sonidos_tabla[]`.

## Parámetros (hal_sonido.h)

- `DIV_SONIDO = 27` → Fs = 27 MHz / (32·27) = 31 250 Hz. Para otra placa, ajustar.
- `SONIDO_VOCES = 4`, `SONIDO_NIVEL = 512` (≈32 ms de colchón en la FIFO).

> Esta capa está lista pero ningún juego la usa todavía: la integración (qué
> sonido suena en qué evento) se hace en cada juego llamando a la API de arriba.
