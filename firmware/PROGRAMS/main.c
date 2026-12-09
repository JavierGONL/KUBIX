#include <femtorv32.h>

int main(void)
{
    printf("================================\r\n");
    printf("       UART TEST - FEMTORV32\r\n");
    printf("================================\r\n");

    printf("UART initialized successfully!\r\n");

    printf("Integer test: %d\r\n", 12345);

    printf("Hexadecimal test: %x\r\n", 0xABCD);

    putchar('>');
    putchar(' ');

  for (;;){
    printf("It's working");
    }

    return 0;
}
