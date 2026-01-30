#include "../inc/my_strlen.h"

size_t my_strlen(const char *const string)
{
    size_t len = 0;
    __asm__(
        "mov $-1, %%rcx       \n\t"
        "xor %%al, %%al       \n\t"
        "repne scasb          \n\t"

        "not %%rcx            \n\t"
        "dec %%rcx            \n\t"
        "mov %%rcx, %0        \n\t"
        : "=r"(len)
        : "D"(string)
        : "rcx", "rax");

    return len;
}
