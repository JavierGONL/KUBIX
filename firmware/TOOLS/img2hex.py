import argparse
import os
from PIL import Image


def convert_pixel(r, g, b, format_type):
    if format_type == "rgb565":
        return ((r >> 3) << 11) | ((g >> 2) << 5) | (b >> 3)
    elif format_type == "rgb444":
        return ((r >> 4) << 8) | ((g >> 4) << 4) | (b >> 4)
    elif format_type == "rgb332":
        return ((r >> 5) << 5) | ((g >> 5) << 2) | (b >> 6)
    return 0


def format_hex_value(val, format_type):
    # rgb332 ocupa 8 bits (2 dígitos hex); rgb444 y rgb565 caben en 16 bits (4 dígitos hex)
    if format_type == "rgb332":
        return f"{val:02X}"
    return f"{val:04X}"


def image_to_hex_file(image_path, hex_output_path, format_type="rgb444"):
    out_dir = os.path.dirname(hex_output_path)
    if out_dir and not os.path.exists(out_dir):
        os.makedirs(out_dir)

    img = Image.open(image_path).convert("RGB")
    width, height = img.size

    with open(hex_output_path, "w", encoding="utf-8") as f:
        for y in range(height):
            for x in range(width):
                r, g, b = img.getpixel((x, y))
                val = convert_pixel(r, g, b, format_type)
                f.write(format_hex_value(val, format_type) + "\n")

    print(f"HEX generado: {image_path} -> {hex_output_path} ({width}x{height}, {format_type})")


def append_images_to_assets(images_dir, output_path="./include/assets.h", format_type="rgb444"):
    if not os.path.exists(images_dir):
        print(f"Error: El directorio '{images_dir}' no existe.")
        return

    out_dir = os.path.dirname(output_path)
    if out_dir and not os.path.exists(out_dir):
        os.makedirs(out_dir)

    append_content = ""
    processed_count = 0

    for filename in sorted(os.listdir(images_dir)):
        if filename.lower().endswith(".png"):
            image_path = os.path.join(images_dir, filename)
            output_name = os.path.splitext(filename)[0]

            try:
                img = Image.open(image_path).convert("RGB")
                width, height = img.size

                append_content += f"const uint16_t {output_name}[{width * height}] = {{\n"

                for y in range(height):
                    row_str = "    "
                    for x in range(width):
                        r, g, b = img.getpixel((x, y))
                        val = convert_pixel(r, g, b, format_type)
                        row_str += f"0x{val:04X}, "
                    append_content += row_str + "\n"

                append_content += "};\n\n"
                processed_count += 1
                print(f"Convertida: {filename} -> {output_name} ({width}x{height})")
            except Exception as e:
                print(f"Error procesando {filename}: {e}")

    if processed_count > 0:
        with open(output_path, "w", encoding="utf-8") as f:
            f.write(append_content)
        print(f"\n¡Éxito! Archivo generado en: {output_path}")
    else:
        print("No se encontraron imágenes PNG válidas para procesar.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(
        description="Convierte imágenes PNG a arreglos C (.h) o a archivos .hex."
    )

    parser.add_argument(
        "-i", "--input",
        required=True,
        help="Ruta de una imagen PNG (para --hex) o directorio con PNGs (para .h)."
    )
    parser.add_argument(
        "-o", "--output",
        default=None,
        help="Ruta de salida (.hex si usas --hex; por defecto ./include/assets.h para .h)."
    )
    parser.add_argument(
        "-f", "--format",
        default="rgb444",
        choices=["rgb565", "rgb444", "rgb332"],
        help="Formato de color (rgb565, rgb444 o rgb332)."
    )
    parser.add_argument(
        "--hex",
        action="store_true",
        help="Exporta la imagen de entrada a un archivo .hex (un píxel por línea)."
    )

    args = parser.parse_args()

    if args.hex:
        if not os.path.isfile(args.input):
            print(f"Error: Con --hex, '-i' debe ser un archivo de imagen válido: '{args.input}'")
            raise SystemExit(1)

        hex_out = args.output
        if not hex_out:
            base_name = os.path.splitext(args.input)[0]
            hex_out = f"{base_name}.hex"
        elif not hex_out.lower().endswith(".hex"):
            hex_out = f"{hex_out}.hex"

        try:
            image_to_hex_file(args.input, hex_out, format_type=args.format)
        except Exception as e:
            print(f"Error generando .hex desde '{args.input}': {e}")
            raise SystemExit(1)
    else:
        header_out = args.output if args.output else "./include/assets.h"
        append_images_to_assets(
            images_dir=args.input,
            output_path=header_out,
            format_type=args.format
        )
