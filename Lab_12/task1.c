#include <stdio.h>

int str_len(const char *str)
{
    int res;
    asm (
        "mov x0, #0\n"
        "loop:\n"
        "ldrb w2, [%1, x0]\n"
        "cmp w2, #0\n"
        "b.eq end\n"
        "add x0, x0, #1\n"
        "b loop\n"
        "end:\n"
        "str x0, %0"
        : "=m" (res)
        : "r" (str)
        : "x0", "w2"
    );
    return res;
}

int main()
{
    char str[256];
    printf("Введите строку: ");
    scanf("%s", str);

    printf("Длина строки: %d\n", str_len(str));

    return 0;
}
